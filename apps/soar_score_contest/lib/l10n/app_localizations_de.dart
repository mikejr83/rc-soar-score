// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get aboutHeading => 'Über';

  @override
  String get aboutLicencesOnThisDevice => 'Lizenzen auf diesem Gerät';

  @override
  String get aboutLicencesOnThisDeviceHint =>
      'Funktioniert ohne Netzwerkverbindung';

  @override
  String get aboutLinkFailed =>
      'Der Link konnte nicht geöffnet werden. Bitte überprüfen Sie Ihre Netzwerkverbindung und versuchen Sie es erneut.';

  @override
  String get aboutOpenSourceLicences => 'Open-Source-Lizenzen';

  @override
  String get aboutOpenSourceLicencesHint =>
      'Öffnet die Liste auf der RC Soar Score-Website';

  @override
  String get aboutPrivacyPolicy => 'Datenschutzerklärung';

  @override
  String get aboutSourceCode => 'Quellcode (AGPL-3.0)';

  @override
  String get aboutSupport => 'Support erhalten';

  @override
  String get aboutTermsOfService => 'Nutzungsbedingungen';

  @override
  String get accountSyncIntro =>
      'Entscheidungen, die Ihre Geräte nicht selbst treffen konnten, warten hier.';

  @override
  String activityActorAccount(String id) {
    return 'Konto $id';
  }

  @override
  String get activityActorSystem => 'System';

  @override
  String get activityActorYou => 'Sie';

  @override
  String activityCloseScoring(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Sie haben die Teilnehmerbewertung geschlossen',
      'other': 'Die Teilnehmerbewertung wurde geschlossen',
    });
    return '$_temp0';
  }

  @override
  String activityComplete(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Sie haben den Wettbewerb abgeschlossen. Die Teilnehmerbewertung wurde geschlossen.',
      'other': 'Der Wettbewerb wurde abgeschlossen. Die Teilnehmerbewertung wurde geschlossen.',
    });
    return '$_temp0';
  }

  @override
  String activityConfigurationSaved(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Sie haben die Wettkampfkonfiguration gespeichert',
      'other': 'Die Wettkampfkonfiguration wurde gespeichert',
    });
    return '$_temp0';
  }

  @override
  String get activityEmpty => 'Noch nichts passiert';

  @override
  String get activityFailed =>
      'Aktuelle Aktivitäten konnten nicht geladen werden.';

  @override
  String get activityFilterAll => 'Alles';

  @override
  String get activityFilterConfiguration => 'Konfiguration';

  @override
  String get activityFilterContest => 'Wettbewerb und Piloten';

  @override
  String get activityFilterLabel => 'Anzeigen';

  @override
  String get activityFilterMatrix => 'Matrix';

  @override
  String get activityFilterPublication => 'Veröffentlichung';

  @override
  String get activityFilterScores => 'Punktkorrekturen';

  @override
  String get activityHeading => 'Aktuelle Aktivitäten';

  @override
  String get activityLoading => 'Aktuelle Aktivitäten werden geladen…';

  @override
  String activityLock(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Sie haben die Verwaltung gesperrt',
      'other': 'Die Verwaltung wurde gesperrt',
    });
    return '$_temp0';
  }

  @override
  String activityMatrixDrawn(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Sie haben die Matrix gezogen',
      'other': 'Die Matrix wurde gezogen',
    });
    return '$_temp0';
  }

  @override
  String activityOpenScoring(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Sie haben die Teilnehmerbewertung geöffnet',
      'other': 'Die Teilnehmerbewertung wurde geöffnet',
    });
    return '$_temp0';
  }

  @override
  String get activityPageEmpty => 'Noch nichts passiert';

  @override
  String get activityPageEmptyFiltered => 'Keine Aktivitäten dieser Art';

  @override
  String get activityPageEmptyFilteredBody =>
      'Wählen Sie eine andere Art oder zeigen Sie alles an.';

  @override
  String get activityPageEnd => 'Das ist alles';

  @override
  String get activityPageFailed => 'Aktivitäten konnten nicht geladen werden';

  @override
  String get activityPageIncomplete =>
      'Veröffentlichte Ergebnisse konnten nicht geladen werden, daher fehlen möglicherweise Veröffentlichungen in dieser Liste.';

  @override
  String get activityPageIntro =>
      'Alles, was die Wettbewerbsleiter getan haben, neueste zuerst. Zeiten sind in der Zeitzone des Wettbewerbs.';

  @override
  String get activityPageLoadMore => 'Mehr laden';

  @override
  String get activityPageLoading => 'Aktivitäten werden geladen…';

  @override
  String get activityPageMoreFailed =>
      'Weitere Aktivitäten konnten nicht geladen werden.';

  @override
  String get activityPageNotFound => 'Dieser Wettbewerb wurde nicht gefunden';

  @override
  String get activityPageOffline =>
      'Sie sind offline. Es wird angezeigt, was geladen wurde; Erneut versuchen funktioniert, sobald Sie wieder online sind.';

  @override
  String get activityPageShowEverything => 'Alles anzeigen';

  @override
  String activityPilotReinstated(String actor, String pilot) {
    String _temp0 = intl.Intl.selectLogic(pilot, {
      'none': 'einen Piloten',
      'other': 'Pilot $pilot',
    });
    String _temp1 = intl.Intl.selectLogic(pilot, {
      'none': 'Ein Pilot',
      'other': 'Pilot $pilot',
    });
    String _temp2 = intl.Intl.selectLogic(actor, {
      'you': 'Sie haben $_temp0 wiederhergestellt',
      'other': '$_temp1 wurde wiederhergestellt',
    });
    return '$_temp2';
  }

  @override
  String activityPilotRetired(String actor, String pilot, int round) {
    String _temp0 = intl.Intl.selectLogic(pilot, {
      'none': 'einen Piloten',
      'other': 'Pilot $pilot',
    });
    String _temp1 = intl.Intl.selectLogic(pilot, {
      'none': 'Ein Pilot',
      'other': 'Pilot $pilot',
    });
    String _temp2 = intl.Intl.selectLogic(actor, {
      'you': 'Sie haben $_temp0 aus Runde $round zurückgezogen',
      'other': '$_temp1 wurde aus Runde $round zurückgezogen',
    });
    return '$_temp2';
  }

  @override
  String activityPublication(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Sie haben die veröffentlichten Ergebnisse aktualisiert',
      'other': 'Die veröffentlichten Ergebnisse wurden aktualisiert',
    });
    return '$_temp0';
  }

  @override
  String get activityRetry => 'Erneut versuchen';

  @override
  String activityScoreCorrected(String actor, String pilot, int round) {
    String _temp0 = intl.Intl.selectLogic(pilot, {
      'none': 'einen Piloten',
      'other': 'Pilot $pilot',
    });
    String _temp1 = intl.Intl.selectLogic(pilot, {
      'none': 'einen Piloten',
      'other': 'Pilot $pilot',
    });
    String _temp2 = intl.Intl.selectLogic(actor, {
      'you': 'Sie haben einen Punkt für $_temp0 in Runde $round korrigiert',
      'other': 'Ein Punkt wurde für $_temp1 in Runde $round korrigiert',
    });
    return '$_temp2';
  }

  @override
  String activityUnlock(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Sie haben die Verwaltung entsperrt',
      'other': 'Die Verwaltung wurde entsperrt',
    });
    return '$_temp0';
  }

  @override
  String get activityViewAll => 'Alle anzeigen';

  @override
  String get appearanceDescription =>
      'Wählen Sie ein helles oder dunkles Design oder folgen Sie Ihrem Gerät. Dies wird auf diesem Gerät für Ihr Konto gespeichert und nicht mit anderen Geräten geteilt.';

  @override
  String get appearanceHeading => 'Darstellung';

  @override
  String get cancelButton => 'Abbrechen';

  @override
  String get cardsAddTeam => 'Team hinzufügen';

  @override
  String get cardsAddTeamHint => 'Piloten eines Teams zur Auswahl hinzufügen';

  @override
  String get cardsAutomatic => 'Automatisch';

  @override
  String cardsCardSemantics(String pilot) {
    return 'Bewertungskarte, $pilot';
  }

  @override
  String get cardsClearShown => 'Angezeigte aufheben';

  @override
  String get cardsFourPerPage => 'Vier pro Seite';

  @override
  String get cardsGroup => 'Karten';

  @override
  String get cardsHalfPage => 'Halbseiten-Karten';

  @override
  String get cardsIncludeRetired => 'Ruhende Piloten einbeziehen';

  @override
  String get cardsIncludeRetiredHelp =>
      'Ruhende Piloten werden auf ihren Karten mit „Ruhend“ markiert.';

  @override
  String cardsMarginLabel(String label) {
    return '$label Rand';
  }

  @override
  String get cardsMarginStandard => 'Standard';

  @override
  String get cardsMarginStandardHelp => '6,35 mm (¼ Zoll) vom Papierrand.';

  @override
  String get cardsMarginWide => 'Breit';

  @override
  String get cardsMarginWideHelp =>
      '10 mm vom Papierrand, für einen Drucker, der die Karten ausschneidet.';

  @override
  String get cardsNoCards => 'Keine Karten';

  @override
  String cardsNoPilotMatches(String query) {
    return 'Kein Pilot entspricht „$query“.';
  }

  @override
  String get cardsNoPilotsYet => 'Noch keine Piloten in diesem Wettbewerb.';

  @override
  String get cardsNoRoundsInRange => 'Keine Runden im Bereich.';

  @override
  String get cardsOptions => 'Optionen';

  @override
  String cardsPageLabel(int page, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Karten',
      one: 'Karte',
    );
    return 'Seite $page, $count $_temp0';
  }

  @override
  String cardsPilotCount(int count, int total) {
    return '$count von $total ausgewählt';
  }

  @override
  String get cardsPilotList => 'Pilotenliste';

  @override
  String get cardsPilotsHeading => 'Piloten';

  @override
  String get cardsPrefill => 'Vorausfüllen';

  @override
  String get cardsPrefillHelp =>
      'Druckt die bereits eingegebenen Punkte aus, damit Piloten sie überprüfen können.';

  @override
  String get cardsPrefillUnavailable =>
      'Es wurden noch keine Punkte eingegeben.';

  @override
  String get cardsQrLabel => 'QR-Code, scannen zum Eingeben der Punkte';

  @override
  String get cardsQuarterPage => 'Viertelseiten-Karten';

  @override
  String get cardsRetired => 'Ruhend';

  @override
  String cardsRetiredLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Piloten werden',
      one: 'Pilot wird',
    );
    return '$count $_temp0 ausgeschlossen.';
  }

  @override
  String cardsRoundsFitFour(int rounds, int max) {
    return '$rounds Runden passen vier pro Seite (bis zu $max bei 8 mm Zeilen).';
  }

  @override
  String cardsRoundsHalfPage(int rounds, int max) {
    return '$rounds Runden auf halben Seiten. Bis zu $max passen.';
  }

  @override
  String cardsRoundsNotFour(int rounds, int max) {
    return '$rounds Runden passen nicht vier pro Seite; zwei werden verwendet. Vier fassen bis zu $max.';
  }

  @override
  String get cardsRowsUnderEight => 'Zeilen wären unter 8 mm';

  @override
  String get cardsScanToEnter => 'Scannen zum Eingeben der Punkte';

  @override
  String cardsScoresNotPrintedLead(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Punkte für die Runden $rounds nicht gedruckt.',
      one: 'Punkte für Runde $rounds nicht gedruckt.',
    );
    return '$_temp0';
  }

  @override
  String get cardsScoresNotPrintedText =>
      'Dort zählt ein Wiederflug, und es konnte nicht bestätigt werden, welcher Flug zählt (die Ergebnisse werden neu berechnet oder konnten nicht gelesen werden). Öffnen Sie den Bericht in Kürze erneut; leere Karten sind nicht betroffen.';

  @override
  String get cardsSearchPilots => 'Piloten suchen';

  @override
  String get cardsSelectAll => 'Alle auswählen';

  @override
  String get cardsSelectNone => 'Keine auswählen';

  @override
  String cardsSelectShown(int count) {
    return '$count angezeigte auswählen';
  }

  @override
  String cardsSummary(int cards, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: 'cards',
      one: 'Karte',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'pages',
      one: 'Seite',
    );
    return '$cards $_temp0 · $pages $_temp1';
  }

  @override
  String get cardsTooManyRounds => 'Zu viele Runden';

  @override
  String cardsTooManyRoundsMessage(int max) {
    return 'Dieser Wettbewerb hat zu viele Runden für eine Bewertungskarte. Eine halbe Seite fasst bei einer Mindestzeilenhöhe von 8 mm bis zu $max Runden.';
  }

  @override
  String get cardsTwoPerPage => 'Zwei pro Seite';

  @override
  String get cardsUsingFourPerPage => 'Vier pro Seite verwenden';

  @override
  String get cardsUsingTwoPerPage => 'Zwei pro Seite verwenden';

  @override
  String get commonClose => 'Schließen';

  @override
  String get commonKeepOpen => 'Offen halten';

  @override
  String get commonOk => 'OK';

  @override
  String get commonSave => 'Speichern';

  @override
  String get commonUndo => 'Rückgängig';

  @override
  String get competitionImportCancelReading => 'Abbrechen';

  @override
  String competitionImportChosenCount(int count) {
    return '$count ausgewählt';
  }

  @override
  String get competitionImportCompleted =>
      'Wettbewerb als abgeschlossen markieren';

  @override
  String get competitionImportConfirm => 'Importieren';

  @override
  String get competitionImportContinue => 'Weiter';

  @override
  String get competitionImportFailConfigInvalid =>
      'Seine Einstellungen sind für die Bewertungsregeln ungültig.';

  @override
  String competitionImportFailDrawParticipant(String pilots) {
    return 'Piloten, die geflogen oder ausgelost wurden, wurden im Pilotenschritt nicht ausgewählt (GliderScore-Pilotennummern $pilots). Importieren Sie erneut und fügen Sie sie hinzu.';
  }

  @override
  String get competitionImportFailNoAccount =>
      'Es gibt kein Konto, das den Wettbewerb besitzen kann.';

  @override
  String get competitionImportFailNotImportable =>
      'Dieser Wettbewerb kann nicht importiert werden.';

  @override
  String get competitionImportFailOther =>
      'Etwas ist schiefgelaufen und nichts von diesem Wettbewerb wurde beibehalten.';

  @override
  String get competitionImportFailProfileMissing =>
      'Ein von Ihnen gewählter Teilnehmer ist nicht mehr in Ihrer Liste.';

  @override
  String get competitionImportFailProfileUnavailable =>
      'Für diese Klasse sind keine Bewertungsregeln verfügbar.';

  @override
  String get competitionImportNothingImportable =>
      'Diese Datei enthält keinen importierbaren Wettbewerb.';

  @override
  String competitionImportReading(String file) {
    return 'Lese $file…';
  }

  @override
  String get competitionImportReasonClassNotSupportedYet =>
      'Diese Klasse wird noch nicht importiert.';

  @override
  String get competitionImportReasonClassOutOfScope =>
      'Soar Score unterstützt diese Klasse nicht.';

  @override
  String get competitionImportReasonClassUnknown =>
      'Diese Klasse ist unbekannt.';

  @override
  String get competitionImportReasonConfigInvalid =>
      'Die Einstellungen dieses Wettbewerbs sind ungültig.';

  @override
  String get competitionImportReasonConfigMissing =>
      'Die Einstellungen dieses Wettbewerbs fehlen in der Datei.';

  @override
  String get competitionImportReasonDateMissing =>
      'Dieser Wettbewerb hat kein Datum.';

  @override
  String competitionImportReasonFlights(String detail) {
    return 'Einige Punktzahlen können nicht in Soar Score-Punktzahlen umgewandelt werden: $detail';
  }

  @override
  String get competitionImportReasonMoved =>
      'Ein Flug wurde in GliderScore in eine andere Runde verschoben. Verschiebte Flüge können nicht importiert werden.';

  @override
  String get competitionImportReasonNoParticipants =>
      'Niemand in diesem Wettbewerb kann importiert werden.';

  @override
  String get competitionImportReasonNoScores =>
      'Die Punktzahlen dieses Wettbewerbs sind nicht in der Datei.';

  @override
  String get competitionImportReasonOther =>
      'Dieser Wettbewerb kann nicht importiert werden.';

  @override
  String get competitionImportReasonReflights =>
      'Dieser Wettbewerb hat eine Wiederholung, die keine ganze Gruppe abdeckt. Diese können nicht importiert werden.';

  @override
  String get competitionImportReasonRounds =>
      'Die Runden oder Flüge dieses Wettbewerbs sind nicht in einer importierbaren Form.';

  @override
  String get competitionImportRefuseConfirm =>
      'Der Wettbewerb wurde in Soar Score geändert. Bestätigen Sie den Ersatz und versuchen Sie es erneut.';

  @override
  String get competitionImportRefuseNotRestorable =>
      'Der zu ersetzende Wettbewerb ist nicht durch einen Import erstellt worden.';

  @override
  String competitionImportRowFlights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bewertete Flüge',
      one: '1 bewerteter Flug',
      zero: 'keine bewerteten Flüge',
    );
    return '$_temp0';
  }

  @override
  String get competitionImportSelectNone => 'Keine auswählen';

  @override
  String get competitionImportSummaryCheck =>
      'Soar Score berechnet jeden Flug neu und vergleicht ihn mit der Punktzahl von GliderScore. Wenn eine abweicht, wird nichts von diesem Wettbewerb beibehalten.';

  @override
  String get competitionImportWarningDrops =>
      'Die gestrichenen Runden dieses Wettbewerbs weichen von der FAI-Regel für die Klasse ab. Der Wettbewerb behält die Einstellung von GliderScore.';

  @override
  String competitionImportWarningLanding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Landewerte sind nicht in der Landetabelle und werden ausgeschlossen.',
      one: '1 Landewert ist nicht in der Landetabelle und wird ausgeschlossen.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningReflights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Wiederholungen werden als zusätzliche Gruppen nach den regulären Gruppen ihrer Runden importiert.',
      one: '1 Wiederholung wird als zusätzliche Gruppe nach den regulären Gruppen ihrer Runde importiert.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningRestart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Flüge haben einen Motorneustart, den GliderScore nicht gezählt hat. Ihre Punktzahlen werden beibehalten.',
      one: '1 Flug hat einen Motorneustart, den GliderScore nicht gezählt hat. Seine Punktzahl wird beibehalten.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningRetirement(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Piloten sind als zurückgezogen markiert. Die Runde, aus der sie zurückgezogen sind, wird aus ihrer letzten Punktzahl übernommen.',
      one: '1 Pilot ist als zurückgezogen markiert. Die Runde, aus der er zurückgezogen ist, wird aus seiner letzten Punktzahl übernommen.',
    );
    return '$_temp0';
  }

  @override
  String get competitionImportWarningTeamNames =>
      'Teams werden als Team 1, Team 2 usw. benannt, da GliderScore keine Teamnamen hat. Sie können sie später umbenennen.';

  @override
  String competitionImportWarningUnflown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Runden haben Flüge ohne Punktzahl.',
      one: '1 Runde hat Flüge ohne Punktzahl.',
    );
    return '$_temp0';
  }

  @override
  String get competitionImportWarningWorkingTime =>
      'GliderScore erfasst für diese Klasse keine Arbeitszeit. Der Wettbewerb verwendet die FAI-Arbeitszeit von 9:00.';

  @override
  String competitionImportWarningZero(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Flüge haben keine Zeit, Landung oder Strafe und werden als Nullen importiert.',
      one: '1 Flug hat keine Zeit, Landung oder Strafe und wird als Null importiert.',
    );
    return '$_temp0';
  }

  @override
  String get configActionClosing => 'App wird geschlossen';

  @override
  String get configActionLeaving => 'Verlassen';

  @override
  String get configAdminLockedBody =>
      'Die Konfiguration ist schreibgeschützt, während die Verwaltung gesperrt ist. Entsperren Sie sie aus dem Workspace.';

  @override
  String get configAdminLockedTitle => 'Verwaltung ist gesperrt';

  @override
  String configBarErrorItem(String label, String value) {
    return '$label: $value';
  }

  @override
  String configBarFixErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fehler',
      one: '1 Fehler',
    );
    return '$_temp0 beheben, um zu speichern';
  }

  @override
  String get configBarMatrixChip => 'Macht die gezeichnete Matrix veraltet';

  @override
  String get configBarNoEffectChip =>
      'Keine Auswirkungen auf die Matrix oder Ergebnisse';

  @override
  String get configBarRecalcChip => 'Berechnet alle Ergebnisse neu';

  @override
  String get configBarRetry => 'Erneut versuchen';

  @override
  String get configBarSaveFailed =>
      'Konfiguration konnte nicht gespeichert werden';

  @override
  String configBarSaveFailedSub(String error) {
    return '$error Jeder eingegebene Wert wird beibehalten.';
  }

  @override
  String get configBarSaveShort => 'Speichern…';

  @override
  String get configBarSaving => 'Konfiguration wird gespeichert…';

  @override
  String get configBarSavingLocked =>
      'Die Seite ist gesperrt, bis das Speichern abgeschlossen ist.';

  @override
  String get configBarSavingProgress => 'Konfiguration wird gespeichert';

  @override
  String configBarSettingsNeedFixing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einstellungen müssen',
      one: '1 Einstellung muss',
    );
    return '$_temp0 vor dem Speichern behoben werden';
  }

  @override
  String configBarUnsaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ungespeicherte Änderungen',
      one: '1 ungespeicherte Änderung',
    );
    return '$_temp0';
  }

  @override
  String get configBarUnsavedLabel => 'Ungespeicherte Änderungen';

  @override
  String get configBlockedTeamProtection =>
      'Nicht verfügbar, während der Team-Schutz aktiv ist. Gesäte Gruppen werden nach Punkten gebildet, daher müssen Teamkollegen möglicherweise zusammen fliegen.';

  @override
  String get configChangeInWorkspace => 'Änderung im Workspace';

  @override
  String get configChangesDiscarded => 'Änderungen verworfen.';

  @override
  String get configChipError => 'Fehler';

  @override
  String get configChipHouseRule => 'Hausregel';

  @override
  String get configChipUnsaved => 'Ungespeichert';

  @override
  String get configCloseAndDiscard => 'Schließen und verwerfen';

  @override
  String get configCompletedBody =>
      'Die Konfiguration ist schreibgeschützt. Es bleiben nur Punktkorrekturen, und diese werden auf der Bewertungsseite vorgenommen.';

  @override
  String get configCompletedTitle => 'Wettbewerb abgeschlossen';

  @override
  String configDefaultMatches(String label) {
    return 'Jede Option entspricht dem $label';
  }

  @override
  String get configDetailsSaved => 'Wettbewerbsdetails gespeichert.';

  @override
  String get configDiscardAndLeave => 'Verwerfen und verlassen';

  @override
  String get configDrawPurposeTasks =>
      'Wie die Matrix-Seite die Piloten in Gruppen einteilt, und die Aufgabe jeder Runde.';

  @override
  String get configFixTurnOffTeamProtection => 'Team-Schutz deaktivieren';

  @override
  String get configFixedChip => 'Festgelegt';

  @override
  String configFixedChipSemantics(String reason) {
    return 'Festgelegt: $reason';
  }

  @override
  String get configGoToMatrix => 'Zur Matrix gehen';

  @override
  String get configGoToWorkspace => 'Zum Workspace gehen';

  @override
  String configHouseRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Hausregeln',
      one: '1 Hausregel',
    );
    return '$_temp0';
  }

  @override
  String get configKeepEditing => 'Weiter bearbeiten';

  @override
  String get configLandingChange => 'Tabelle ändern';

  @override
  String get configLandingChoose => 'Tabelle auswählen';

  @override
  String get configLandingEntries => 'Einträge';

  @override
  String configLandingEntriesCount(int count) {
    return '$count Einträge';
  }

  @override
  String configLandingEntriesLabel(String name) {
    return '$name Einträge';
  }

  @override
  String get configLandingHideEntries => 'Einträge ausblenden';

  @override
  String get configLandingKeyHeaderFeet => 'Distanz (ft)';

  @override
  String get configLandingKeyHeaderMeters => 'Distanz (m)';

  @override
  String get configLandingKeyHeaderPoints => 'Landungsschlüssel';

  @override
  String get configLandingNoEntries => 'Keine Einträge';

  @override
  String get configLandingNoTable =>
      'Keine Landungstabelle ausgewählt. Punkteschreiber können keine Landungsboni erfassen, bis eine festgelegt ist.';

  @override
  String get configLandingNone => 'Keine';

  @override
  String configLandingNotDefault(
    String defaultLabel,
    String name,
    String unit,
  ) {
    return 'Nicht der $defaultLabel ($name). Das ist in Ordnung; jede Tabelle funktioniert für jede Disziplin. Die Einheit ist $unit.';
  }

  @override
  String get configLandingOutdatesMatrix =>
      'Das Speichern macht die gezeichnete Matrix veraltet.';

  @override
  String get configLandingPointsRange => 'Punktbereich';

  @override
  String configLandingPointsRangeValue(int low, int high) {
    return '$low–$high Punkte';
  }

  @override
  String configLandingSaved(String name) {
    return 'Gespeichert: $name';
  }

  @override
  String get configLandingShowEntries => 'Einträge anzeigen';

  @override
  String get configLandingUnit => 'Einheit';

  @override
  String configLeaveBody(
    int count,
    String changes,
    String sections,
    String action,
  ) {
    return 'Sie haben $count ungespeicherte $changes in $sections. $action verwirft sie.';
  }

  @override
  String get configLeaveTitle => 'Ohne Speichern verlassen?';

  @override
  String get configLoadFailed =>
      'Die Konfiguration konnte nicht geladen werden.';

  @override
  String get configLoading => 'Konfiguration wird geladen';

  @override
  String get configMatrixReadiness => 'Matrix-Bereitschaft';

  @override
  String get configNotSavedBody =>
      'Dieser Wettbewerb hat keine gespeicherte Konfiguration, und seine Disziplin kann auf dieser Seite nicht ausgewählt werden. Erstellen Sie den Wettbewerb erneut mit dem Assistenten für neue Wettbewerbe, um eine festzulegen.';

  @override
  String get configNotSavedTitle => 'Konfiguration noch nicht gespeichert';

  @override
  String configNoteCleared(String label, String saved) {
    return '$label ($saved) ist ausgeblendet und wird beim Speichern gelöscht.';
  }

  @override
  String configNoteDropOne(String round1) {
    return 'Streichen Sie die schlechteste Runde nach Runde $round1.';
  }

  @override
  String configNoteDropTwo(String round1, String round2) {
    return 'Streichen Sie die schlechteste Runde nach Runde $round1 und eine zweite nach Runde $round2.';
  }

  @override
  String get configNoteDropsChecked =>
      'Gegen die auf der Matrix-Seite gezeichneten Runden geprüft.';

  @override
  String configNoteDuration(String display, int seconds) {
    return 'Eingeben als Minuten:Sekunden. $display = $seconds s.';
  }

  @override
  String configNoteExample(String result, String mode) {
    return 'Beispiel: 987,654 → $result$mode';
  }

  @override
  String configNoteHouseRule(String label, String official, String seconds) {
    return '$label: $official$seconds.';
  }

  @override
  String get configNoteMotorRestart =>
      'Eine Runde mit Motor-Neustart kann nicht gestrichen werden (Modus Motor-Neustart: Erlaubt, nicht gestrichen).';

  @override
  String get configNoteNoDrops => 'Keine Runden werden gestrichen.';

  @override
  String get configNoteNumbersFixed =>
      'Die bei der Auslosung zugewiesenen Nummern ändern sich nicht.';

  @override
  String get configNoteRecalculates =>
      'Das Speichern berechnet alle Ergebnisse neu.';

  @override
  String configNoteResetTo(String label) {
    return 'Zurücksetzen auf $label';
  }

  @override
  String get configNoteRounded => '(gerundet)';

  @override
  String configNoteSaved(String value) {
    return 'Gespeichert: $value';
  }

  @override
  String get configNoteTeamProtectionSeeded =>
      'Nicht verfügbar mit Gesätzt Mann gegen Mann. Gesäte Gruppen werden nach Punkten gebildet, daher müssen Teamkollegen möglicherweise zusammen fliegen.';

  @override
  String get configNoteTeamProtectionSize =>
      'Gruppen pro Runde, eingestellt auf der Matrix-Seite, müssen mindestens die Größe des größten Teams haben.';

  @override
  String get configNoteTruncated => '(gekürzt)';

  @override
  String get configNoteUseManOnMan => 'Mann gegen Mann verwenden';

  @override
  String get configOpenLandings => 'Landungen öffnen';

  @override
  String get configOpenParticipants => 'Teilnehmer öffnen';

  @override
  String get configParticipantsEditedThere =>
      'Teilnehmer werden dort bearbeitet.';

  @override
  String configParticipantsMinPilotsNote(int count) {
    return 'Eine Matrix benötigt mindestens 2 Punkteschreiber. Dieser Wettbewerb hat $count.';
  }

  @override
  String get configParticipantsOther => 'Andere Teilnehmer';

  @override
  String get configParticipantsScoringPilots => 'Punkteschreiber';

  @override
  String get configParticipantsTeams => 'Teams';

  @override
  String get configSaveConfirm => 'Konfiguration speichern';

  @override
  String get configSaveMatrixHead => 'Die gezeichnete Matrix wird veraltet';

  @override
  String configSaveMatrixRevision(int revision) {
    return ' (Revision $revision)';
  }

  @override
  String configSaveMatrixText(String names, String revision) {
    return '$names geändert. Die gezeichnete Matrix$revision stimmt nicht mehr überein; zeichnen Sie ungewertete Runden auf der Matrix-Seite neu.';
  }

  @override
  String configSaveOtherText(String names) {
    return 'Wird ebenfalls gespeichert, ohne Auswirkungen auf die Matrix oder Ergebnisse: $names.';
  }

  @override
  String get configSaveTitle => 'Konfiguration speichern?';

  @override
  String configSavedRevision(int revision, String warning) {
    return 'Konfiguration als Revision $revision.$warning gespeichert';
  }

  @override
  String get configScoringStartedBody =>
      'Strukturelle Einstellungen, Disziplinenoptionen und die Landungstabelle sind festgelegt. Bewertungseinstellungen können sich noch ändern; ihr Speichern berechnet alle Ergebnisse neu.';

  @override
  String get configScoringStartedTitle => 'Bewertung hat begonnen';

  @override
  String get configStateAdminLockedDetail =>
      'Die Konfiguration, Teilnehmer und Matrix sind schreibgeschützt.';

  @override
  String get configStateAdminUnlockedDetail =>
      'Der Wettbewerb kann verwaltet werden.';

  @override
  String get configStateScoringClosedDetail =>
      'Teilnehmer können keine Punktzahlen einreichen.';

  @override
  String get configStateScoringOpenDetail =>
      'Teilnehmer können Punktzahlen einreichen.';

  @override
  String get configSummaryOnly => 'Nur Zusammenfassung';

  @override
  String get configTasksChange => 'Auf der Matrix-Seite ändern';

  @override
  String get configTasksHelp =>
      'Jede Runde wird nach einer Aufgabe geflogen. Die Aufgaben werden auf der Matrix-Seite gewählt.';

  @override
  String get configTasksNone => 'Noch keine Aufgaben gewählt';

  @override
  String get configTasksTitle => 'Aufgaben der Runden';

  @override
  String configUpdatedRevision(int revision) {
    return 'Revision $revision wurde von einem anderen Gerät gespeichert. Diese Seite zeigt jetzt die neueste Version. Ihre ungespeicherten Änderungen werden beibehalten; prüfen Sie sie, bevor Sie erneut speichern.';
  }

  @override
  String get configUpdatedText =>
      'Dieser Wettbewerb wurde von einem anderen Gerät geändert. Diese Seite zeigt jetzt die neueste Version. Ihre ungespeicherten Änderungen werden beibehalten.';

  @override
  String get configUpdatedTitle => 'Konfiguration aktualisiert';

  @override
  String contestDateRange(String start, String end) {
    return '$start bis $end';
  }

  @override
  String contestListCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wettbewerbe',
      one: '1 Wettbewerb',
    );
    return '$_temp0';
  }

  @override
  String get contestListHeading => 'Wettbewerbe';

  @override
  String get contestParticipantsAddAfterDrawTitle =>
      'Nach der Auslosung hinzufügen?';

  @override
  String contestParticipantsAddBody(String name, String asRole) {
    return '$name wird dem Wettbewerb$asRole hinzugefügt.';
  }

  @override
  String contestParticipantsAddBodyLate(String name) {
    return 'Die Auslosung wurde bereits durchgeführt. $name wird dem Wettbewerb hinzugefügt. Platzieren Sie sie in einer Gruppe über die Matrix-Seite. Eine Neuzeichnung ist ebenfalls möglich.';
  }

  @override
  String get contestParticipantsAddConfirm => 'Teilnehmer hinzufügen';

  @override
  String contestParticipantsAddFailedRetry(String failure) {
    return '$failure Es wurde nichts hinzugefügt. Ein erneuter Versuch wird sie nicht doppelt hinzufügen.';
  }

  @override
  String contestParticipantsAddFailedRoom(String failure) {
    return '$failure Es wurde nichts hinzugefügt. Fügen Sie sie erneut hinzu, sobald die Gruppen geändert wurden.';
  }

  @override
  String contestParticipantsAddFailedTitle(String name) {
    return '$name konnte nicht hinzugefügt werden';
  }

  @override
  String get contestParticipantsAddRoleLabel => 'Rolle';

  @override
  String contestParticipantsAddTitle(String name) {
    return '$name hinzufügen?';
  }

  @override
  String get contestParticipantsChangeInConfiguration =>
      'Änderung in der Konfiguration.';

  @override
  String contestParticipantsChangeRoleBody(
    String roleName,
    String name,
    String verb,
    String classCleared,
  ) {
    return '$roleName ist eine nicht fliegende Rolle, daher $name$verb keine Punktezellen$classCleared.';
  }

  @override
  String get contestParticipantsChangeRoleConfirm => 'Rolle ändern';

  @override
  String get contestParticipantsChangeRoleDrawNote =>
      'Ihre Plätze in der Auslosung werden beim Speichern entfernt, und die Auslosung muss wiederholt werden.';

  @override
  String contestParticipantsChangeRoleTitle(String name, String roleName) {
    return '$name zu $roleName ändern?';
  }

  @override
  String get contestParticipantsChangeRoleUndoNote =>
      'Sie können dies vor dem Speichern noch rückgängig machen.';

  @override
  String contestParticipantsCountNonFlying(int count) {
    return ', $count nicht fliegend';
  }

  @override
  String get contestParticipantsCountNone => 'Keine Teilnehmer';

  @override
  String contestParticipantsCountPilots(int count, String nonFlying) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Piloten',
      one: '1 Pilot',
    );
    return '$_temp0$nonFlying';
  }

  @override
  String get contestParticipantsDismiss => 'Schließen';

  @override
  String get contestParticipantsEachSaves =>
      'Jeder Teilnehmer speichert eigenständig.';

  @override
  String get contestParticipantsFewPilots =>
      'Bei weniger als 3 Piloten, verwenden Sie 1 Gruppe pro Runde.';

  @override
  String contestParticipantsFixRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen',
      one: '1 Zeile',
    );
    return 'Bevor gespeichert wird, $_temp0 korrigieren.';
  }

  @override
  String get contestParticipantsLockedText =>
      'Rolle, Klasse und Team speisen die Matrix, daher sind sie während der Sperrung deaktiviert. Hinzufügen und Entfernen von Personen sind ebenfalls deaktiviert.';

  @override
  String get contestParticipantsLockedTitle =>
      'Verwaltung ist gesperrt. Entsperren zum Ändern.';

  @override
  String get contestParticipantsMinPilots =>
      'Fügen Sie vor der Auslosung mindestens 2 wertende Piloten hinzu.';

  @override
  String contestParticipantsMissingClass(String name) {
    return '$name: Klasse eingeben';
  }

  @override
  String get contestParticipantsMissingClassText =>
      'Ergebnisse werden nach Klasse gruppiert. Dies hindert Sie nicht am Speichern, Zeichnen oder Wertungsprozess.';

  @override
  String contestParticipantsMissingClassTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Teilnehmer haben',
      one: '1 Teilnehmer hat',
    );
    return '$_temp0 keine Klasse';
  }

  @override
  String get contestParticipantsNoChanges => 'Keine Änderungen zum Speichern.';

  @override
  String contestParticipantsNotPlacedEverywhere(String name) {
    return '$name ist nicht in jeder Runde';
  }

  @override
  String get contestParticipantsNotRemoved => 'Nicht entfernt';

  @override
  String get contestParticipantsOpenMatrix => 'Matrix öffnen';

  @override
  String get contestParticipantsOpenScoring => 'Wertung öffnen';

  @override
  String get contestParticipantsOptionClasses => 'Klassen';

  @override
  String get contestParticipantsOptionPilotModels => 'Pilotenmodelle';

  @override
  String get contestParticipantsOptionPilotNumbers => 'Pilotennummern';

  @override
  String get contestParticipantsOptionRoles => 'Rollen';

  @override
  String get contestParticipantsOptionTeams => 'Teams';

  @override
  String get contestParticipantsOptionsNone =>
      'Keine Teilnehmeroptionen sind aktiv.';

  @override
  String contestParticipantsOptionsOn(String options, String verb) {
    return '$options$verb aktiv.';
  }

  @override
  String contestParticipantsPartialRemoved(int removed, int total) {
    return '$removed von $total entfernt';
  }

  @override
  String get contestParticipantsPlaceAllRounds => 'In allen Runden platzieren';

  @override
  String get contestParticipantsPlaceFromMatrix =>
      'Platzieren Sie sie in diesen Runden über die Matrix-Seite.';

  @override
  String contestParticipantsPlacedEverywhere(String name) {
    return '$name ist in jeder Runde';
  }

  @override
  String contestParticipantsPlacedInRounds(
    String name,
    int count,
    String roundWord,
  ) {
    return '$name wurde in die letzte Gruppe aufgenommen, die sie aufnehmen konnte: $count$roundWord.';
  }

  @override
  String get contestParticipantsReadOnlyText =>
      'Dieser Wettbewerb ist abgeschlossen. Teilnehmer können nicht geändert werden.';

  @override
  String contestParticipantsRecalculatedText(String names) {
    return '$names geändert. Alle Ergebnisse werden neu berechnet.';
  }

  @override
  String get contestParticipantsRecalculatedTitle =>
      'Ergebnisse werden neu berechnet';

  @override
  String get contestParticipantsRedoDraw => 'Auslosung wiederholen';

  @override
  String contestParticipantsRedoDrawText(
    String names,
    String wasWere,
    String hasHave,
  ) {
    return '$names$wasWere in der Auslosung und $hasHave keine Punkte, daher wurden ihre Plätze daraus entfernt. Die Gruppen sind für die verbleibenden Piloten nicht ausgeglichen, bis die Matrix erneut ausgelost wird.';
  }

  @override
  String get contestParticipantsRedoDrawTitle =>
      'Die Auslosung muss wiederholt werden';

  @override
  String contestParticipantsRedrawBody(String name) {
    return 'Es wurden keine Punktzahlen eingegeben, daher kann die Matrix neu gezeichnet werden, um $name fair einzubeziehen. Oder behalten Sie die Matrix bei: $name wird dann in die letzte Gruppe jeder Runde innerhalb der Gruppengrößen und Team-Schutz des Wettbewerbs aufgenommen.';
  }

  @override
  String get contestParticipantsRedrawDo => 'Neu zeichnen';

  @override
  String get contestParticipantsRedrawKeep => 'Matrix beibehalten';

  @override
  String contestParticipantsRedrawTitle(String name) {
    return 'Matrix mit $name neu zeichnen?';
  }

  @override
  String get contestParticipantsRefresh => 'Aktualisieren';

  @override
  String contestParticipantsRefused(String name, String reason) {
    return '$name wurde nicht entfernt: $reason';
  }

  @override
  String contestParticipantsRemoveBody(String contestName) {
    return 'Dies entfernt sie nur aus $contestName. Ihre gespeicherten Profile bleiben erhalten, und Sie können sie später wieder hinzufügen.';
  }

  @override
  String contestParticipantsRemoveButton(int count) {
    return '$count entfernen';
  }

  @override
  String contestParticipantsRemoveInDraw(String names, String verb) {
    return '$names$verb in der Auslosung. Ihre Plätze darin werden ebenfalls entfernt, und die Auslosung muss wiederholt werden.';
  }

  @override
  String contestParticipantsRemoveTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen',
      one: '1 Person',
    );
    return '$_temp0 aus diesem Wettbewerb entfernen?';
  }

  @override
  String contestParticipantsRemovedFrom(String names, String verb) {
    return '$names$verb aus diesem Wettbewerb entfernt.';
  }

  @override
  String get contestParticipantsRetireNote =>
      'Um einen Piloten mit Punkten aus den Ergebnissen zu nehmen, setzen Sie ihn in der Wertung ab.';

  @override
  String contestParticipantsRound(String number) {
    return 'Runde $number';
  }

  @override
  String contestParticipantsRoundReason(int round, String reason) {
    return 'Runde $round: $reason.';
  }

  @override
  String contestParticipantsRounds(String numbers) {
    return 'Runden $numbers';
  }

  @override
  String get contestParticipantsRowsLocked =>
      'Zeilen sind gesperrt, bis der Vorgang abgeschlossen ist.';

  @override
  String get contestParticipantsSaveChanges => 'Änderungen speichern';

  @override
  String get contestParticipantsSaveDiscard => 'Änderungen verwerfen';

  @override
  String contestParticipantsSavedSummary(int saved, int failed) {
    return '$saved gespeichert. $failed nicht gespeichert. Ihre eingegebenen Werte werden beibehalten.';
  }

  @override
  String get contestParticipantsSavingProgress =>
      'Teilnehmer werden gespeichert';

  @override
  String contestParticipantsSavingRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Teilnehmer',
      one: '1 Teilnehmer',
    );
    return '$_temp0 wird gespeichert…';
  }

  @override
  String get contestParticipantsSavingShort => 'Speichern…';

  @override
  String get contestParticipantsShowRow => 'Zeile anzeigen';

  @override
  String get contestParticipantsStaleTitle =>
      'Jemand hat diesen Teilnehmer geändert. Aktualisieren Sie, um fortzufahren.';

  @override
  String get contestParticipantsTryAgain => 'Erneut versuchen';

  @override
  String get contestParticipantsUnlock => 'Entsperren';

  @override
  String get contestParticipantsUnplacedText =>
      'Platzieren Sie sie in die letzte Gruppe jeder Runde oder platzieren Sie sie über die Matrix-Seite. Eine Neuzeichnung ist ebenfalls möglich.';

  @override
  String contestParticipantsUnplacedTitle(String names, String isnt) {
    return '$names$isnt noch nicht platziert';
  }

  @override
  String contestParticipantsUnsavedChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Teilnehmern',
      one: '1 Teilnehmer',
    );
    return 'Ungespeicherte Änderungen an $_temp0';
  }

  @override
  String contestParticipantsZeroedRounds(
    String rounds,
    String wasWere,
    String where,
  ) {
    return '$rounds$wasWere bereits gewertet, daher erhielten sie eine Null $where. Korrigieren Sie die Punkte bei Bedarf in der Wertung.';
  }

  @override
  String get contestsEmpty => 'Noch keine Wettbewerbe.';

  @override
  String get contestsLoadFailed => 'Wettbewerbe konnten nicht geladen werden.';

  @override
  String get contestsLoading => 'Wettbewerbe werden geladen';

  @override
  String get continueConfigurationLabel => 'Konfiguration fortsetzen';

  @override
  String get createContestLabel => 'Wettkampf erstellen';

  @override
  String get delistDialogBody =>
      'Die Entfernung entfernt die Veröffentlichung aus der öffentlichen Ansicht. Ein Systemadministrator genehmigt oder lehnt die Anfrage ab, und Sie können sie zurückziehen, solange sie aussteht. Während einer ausstehenden Anfrage wird nichts im Wettbewerb schreibgeschützt.';

  @override
  String get delistDialogConfirm => 'Entfernung anfordern';

  @override
  String get delistDialogReasonLabel => 'Grund (optional)';

  @override
  String get delistDialogTitle => 'Entfernung anfordern?';

  @override
  String directoryCopyFailed(String name) {
    return '$name konnte nicht aus dem Verzeichnis hinzugefügt werden. Bitte erneut versuchen.';
  }

  @override
  String get directoryKeepMyDetails => 'Meine Daten beibehalten';

  @override
  String directoryListedNotice(String name) {
    return '$name ist im Pilotenverzeichnis aufgeführt';
  }

  @override
  String get directoryUpdateBannerTitle => 'Neuere Daten im Pilotenverzeichnis';

  @override
  String directoryUpdateNotice(String name) {
    return '$name hat neuere Daten im Pilotenverzeichnis';
  }

  @override
  String get directoryUsePilotDetails => 'Pilotendaten verwenden';

  @override
  String directoryUsePilotDetailsOf(String name) {
    return 'Daten von $name verwenden';
  }

  @override
  String get discardRecoveryConfirm => 'Eintrag abbrechen und verwerfen';

  @override
  String get discardRecoveryFailed =>
      'Die Verwerfung konnte nicht angefordert werden. Aktualisieren Sie die Seite und versuchen Sie es erneut.';

  @override
  String get discardRecoveryMessage =>
      'Ein unvollständiger Punkteintrag verhindert die Verwerfung dieser Punktzahl. Diesen Eintrag abbrechen und die Punktzahl verwerfen? Falls der Rest des Eintrags später eingeht, wird er als Konflikt erfasst.';

  @override
  String get discardRecoveryQueued =>
      'Verwerfungsanforderung in die Warteschlange gestellt.';

  @override
  String get discardRecoveryTitle => 'Unvollständiger Punkteintrag';

  @override
  String get discardedScoreWriteExplanation =>
      'Dieser Eintrag ist nach der Verwerfung der Punktzahl eingegangen. Bewahren Sie den akzeptierten Zustand bei, um die Verwerfung aufrechtzuerhalten. Falls eine Punktzahl benötigt wird, geben Sie sie auf der Bewertungsseite ein.';

  @override
  String get drawCancelButton => 'Auslosung abbrechen';

  @override
  String get drawCancelFailed =>
      'Abbruch konnte den Server nicht erreichen. Die Auslosung läuft noch. Versuchen Sie es erneut.';

  @override
  String get drawCancelled =>
      'Auslosung abgebrochen. Es wurde nichts geändert.';

  @override
  String get drawCancelling => 'Wird abgebrochen…';

  @override
  String drawProgress(int percent, int seed, int seedCount) {
    return 'Matrix wird ausgelost: $percent% (Seed $seed von $seedCount)';
  }

  @override
  String get drawProgressStarting => 'Auslosung wird gestartet…';

  @override
  String get drawRunningNote =>
      'Sie können die Auslosung abbrechen. Es ändert sich nichts, bis sie abgeschlossen ist.';

  @override
  String get editorDirectoryRetry => 'Erneut versuchen';

  @override
  String get editorDirectoryUnavailable =>
      'Remote-Matching ist derzeit nicht verfügbar';

  @override
  String get editorDirectoryUnavailableBody =>
      'Es wurden nur Ihre lokalen Profile überprüft. Das Speichern ist nicht betroffen.';

  @override
  String get exportContestButton => 'Exportieren…';

  @override
  String get exportDialogDescription =>
      'Speichert den gesamten Wettbewerb in eine .rcsoar-Datei, für den Support oder als Backup. Es wird nichts irgendwohin gesendet.';

  @override
  String exportDialogTitle(String name) {
    return 'Exportieren $name';
  }

  @override
  String get exportFailed => 'Der Wettbewerb konnte nicht exportiert werden.';

  @override
  String exportFailedWithReason(String reason) {
    return 'Der Wettbewerb konnte nicht exportiert werden. $reason';
  }

  @override
  String exportFileSaveFailed(String reason) {
    return 'Der Wettbewerb konnte nicht in eine Datei gespeichert werden. $reason';
  }

  @override
  String get exportForSupportSubtitle =>
      'Zur Fehlerbehebung. Die Datei behält E-Mail-Adressen und alle anderen Wettbewerbsdaten und enthält das App-Protokoll sowie Details zu dieser Installation.';

  @override
  String get exportForSupportTitle => 'Für den Support exportieren';

  @override
  String get exportNotice =>
      'Die Datei ist nicht verschlüsselt. Jeder, der sie hat, kann den Wettbewerb lesen. Senden Sie sie nur an Personen, denen Sie vertrauen.';

  @override
  String get exportRedactionSubtitle =>
      'Deaktivieren Sie dies für ein vollständiges Backup. Namen, Vereine und Punktzahlen werden in jedem Fall beibehalten.';

  @override
  String get exportRedactionTitle => 'E-Mail-Adressen entfernen';

  @override
  String get exportSaveButton => 'Datei speichern…';

  @override
  String exportSaved(String name) {
    return 'Gespeichert $name';
  }

  @override
  String f3kTaskDescriptionA(String time) {
    return 'Beliebig viele Starts in $time. Nur der letzte Versuch zählt, bis 5:00. Jeder neue Start verwirft die Zeit davor.';
  }

  @override
  String f3kTaskDescriptionB(String time, String max) {
    return 'Beliebig viele Starts in $time. Nur die letzten zwei Versuche zählen, jeweils bis $max.';
  }

  @override
  String f3kTaskDescriptionC(String launches) {
    return 'Die ganze Gruppe startet gemeinsam, $launches-mal. Jeder Start muss innerhalb von 3 Sekunden nach Beginn des Signals erfolgen; ein zu früher oder zu später Start zählt null. Jeder Versuch zählt, bis 3:00.';
  }

  @override
  String get f3kTaskDescriptionD =>
      'Zwei Starts in 10:00. Beide Versuche zählen, jeweils bis 5:00.';

  @override
  String f3kTaskDescriptionE(String time) {
    return 'Vor dem Start wird eine Zielzeit angesagt. Wird sie erreicht, zählt die Zielzeit, und die nächste kann angesagt werden; eine verfehlte Zielzeit muss erneut versucht werden und kann nicht geändert werden. Bis zu drei Zielzeiten zählen in $time. Die letzte Ansage darf „Ende der Rahmenzeit“ sein: nur ein Start, der die geflogene Zeit zählt, wenn das Modell am Ende noch fliegt.';
  }

  @override
  String get f3kTaskDescriptionF =>
      'Bis zu sechs Starts in 10:00. Die drei längsten Versuche zählen, jeweils bis 3:00.';

  @override
  String get f3kTaskDescriptionG =>
      'Beliebig viele Starts in 10:00. Die fünf längsten Versuche zählen, jeweils bis 2:00.';

  @override
  String get f3kTaskDescriptionH =>
      'Beliebig viele Starts in 10:00, in beliebiger Reihenfolge. Die vier längsten Versuche zählen: der längste bis 4:00, der nächste bis 3:00, dann 2:00 und 1:00.';

  @override
  String get f3kTaskDescriptionI =>
      'Beliebig viele Starts in 10:00. Die drei längsten Versuche zählen, jeweils bis 3:20.';

  @override
  String get f3kTaskDescriptionJ =>
      'Beliebig viele Starts in 10:00. Nur die letzten drei Versuche zählen, jeweils bis 3:00.';

  @override
  String get f3kTaskDescriptionK =>
      'Fünf Starts in 10:00, mit Zielzeiten von 1:00, 1:30, 2:00, 2:30 und 3:00 in dieser Reihenfolge. Jeder Versuch zählt die geflogene Zeit bis zu seiner Zielzeit. Die Zielzeit muss nicht erreicht werden.';

  @override
  String f3kTaskDescriptionL(String time, String max) {
    return 'Ein Start in $time. Er zählt bis $max.';
  }

  @override
  String get f3kTaskDescriptionM =>
      'Drei Starts in 15:00, mit Zielzeiten von 3:00, 5:00 und 7:00 in dieser Reihenfolge. Jeder Versuch zählt die geflogene Zeit bis zu seiner Zielzeit. Die Zielzeit muss nicht erreicht werden.';

  @override
  String get f3kTaskDescriptionN =>
      'Beliebig viele Starts in 10:00. Nur der längste Versuch zählt, bis 9:59.';

  @override
  String get f3kTaskNameA => 'Letzter Flug';

  @override
  String get f3kTaskNameB => 'Letzte zwei Flüge';

  @override
  String get f3kTaskNameC => 'All up, last down';

  @override
  String get f3kTaskNameD => 'Zwei Flüge';

  @override
  String get f3kTaskNameE => 'Poker';

  @override
  String get f3kTaskNameF => 'Drei längste von sechs';

  @override
  String get f3kTaskNameG => 'Fünf längste Flüge';

  @override
  String get f3kTaskNameH => 'Eins, zwei, drei, vier';

  @override
  String get f3kTaskNameI => 'Drei längste Flüge';

  @override
  String get f3kTaskNameJ => 'Letzte drei Flüge';

  @override
  String get f3kTaskNameK => 'Große Leiter';

  @override
  String get f3kTaskNameL => 'Ein Flug';

  @override
  String get f3kTaskNameM => 'Riesenleiter';

  @override
  String get f3kTaskNameN => 'Bester Flug';

  @override
  String get fileOperationRetryHint =>
      'Wählen Sie einen anderen Speicherort und versuchen Sie es erneut.';

  @override
  String get importButton => 'Wettbewerb importieren…';

  @override
  String get importConfirmButton => 'Importieren';

  @override
  String importDialogTitle(String name) {
    return 'Importieren $name';
  }

  @override
  String get importDoneEditable => 'Als bearbeitbare Kopie importiert.';

  @override
  String get importDoneInspection =>
      'Als lokale Kopie importiert. Sie wird nicht synchronisiert.';

  @override
  String importFailed(String reason) {
    return 'Der Wettbewerb wurde nicht importiert. $reason';
  }

  @override
  String importFileRefused(String name, String reason) {
    return '$name kann nicht importiert werden. $reason';
  }

  @override
  String get importModeEditableNotice =>
      'Gehört zum verwendeten Konto, wie ein hier erstellter Wettbewerb. Die ursprüngliche Installation kann den Wettbewerb weiterhin ausführen, bis er hierher verschoben wird, und die Synchronisation kann bis dahin abgelehnt werden.';

  @override
  String get importModeEditableTitle => 'Als bearbeitbare Kopie importieren';

  @override
  String get importModeInspectionNotice =>
      'Nur auf diesem Computer gespeichert. Nichts, was Sie damit tun, wird an den Dienst gesendet, unabhängig davon, wer angemeldet ist.';

  @override
  String get importModeInspectionTitle =>
      'Als lokale Kopie zur Überprüfung öffnen';

  @override
  String importOpenFailed(String reason) {
    return 'Die Datei konnte nicht geöffnet werden. $reason';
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
      other: '$participants Teilnehmer',
      one: '1 Teilnehmer',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds Runden',
      one: '1 Runde',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores Punktzahlen',
      one: '1 Punktzahl',
    );
    return 'Exportiert am $exportedAt. $_temp0, $_temp1, $_temp2. E-Mail-Adressen sind enthalten.';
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
      other: '$participants Teilnehmer',
      one: '1 Teilnehmer',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds Runden',
      one: '1 Runde',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores Punktzahlen',
      one: '1 Punktzahl',
    );
    return 'Exportiert am $exportedAt von $source. $_temp0, $_temp1, $_temp2. E-Mail-Adressen sind enthalten.';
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
      other: '$participants Teilnehmer',
      one: '1 Teilnehmer',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds Runden',
      one: '1 Runde',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores Punktzahlen',
      one: '1 Punktzahl',
    );
    return 'Exportiert am $exportedAt. $_temp0, $_temp1, $_temp2. E-Mail-Adressen wurden entfernt.';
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
      other: '$participants Teilnehmer',
      one: '1 Teilnehmer',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds Runden',
      one: '1 Runde',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores Punktzahlen',
      one: '1 Punktzahl',
    );
    return 'Exportiert am $exportedAt von $source. $_temp0, $_temp1, $_temp2. E-Mail-Adressen wurden entfernt.';
  }

  @override
  String get importWizardAdjustClasses =>
      'Pilotenklassen werden nicht importiert, weil Klassen im Wettbewerb deaktiviert sind.';

  @override
  String get importWizardAdjustDropInvalid =>
      'Eine Einstellung für gestrichene Runden ist keine gültige Rundennummer und wird ignoriert.';

  @override
  String get importWizardAdjustDrops =>
      'Nur die ersten beiden Einstellungen für gestrichene Runden werden beibehalten.';

  @override
  String get importWizardAdjustLanes =>
      'Bahnen werden zufällig zugewiesen, weil Soar Score keine Bahnanzahl hat.';

  @override
  String get importWizardAdjustLock =>
      'Die Wertungssperre in GliderScore wird nicht importiert.';

  @override
  String get importWizardAdjustModels =>
      'Modellnamen werden nicht importiert, weil Modelle im Wettbewerb deaktiviert sind.';

  @override
  String get importWizardAdjustMotorRestart =>
      'Die Regel für den Motorneustart ist in der Datei nicht festgelegt, daher wird der Standardwert verwendet.';

  @override
  String get importWizardAdjustName =>
      'Der Wettbewerb hat keinen Namen, daher wird ein Platzhalter verwendet.';

  @override
  String get importWizardAdjustOmitTeam =>
      'Einzelne Piloten aus der Teamwertung auszuschließen wird nicht unterstützt und nicht importiert.';

  @override
  String importWizardAdjustOther(String setting) {
    return 'Eine andere Einstellung wurde angepasst ($setting).';
  }

  @override
  String importWizardAdjustOutOfRange(String setting) {
    return 'Eine Einstellung liegt außerhalb dessen, was Soar Score zulässt, daher wird der Standardwert verwendet ($setting).';
  }

  @override
  String get importWizardAdjustPrelim =>
      'Die Verknüpfung zu einem Vorlaufwettbewerb wird nicht importiert.';

  @override
  String get importWizardAdjustRoleComposite =>
      'Teilnehmende mit kombinierter Rolle werden als Piloten importiert.';

  @override
  String get importWizardAdjustRoleConflict =>
      'Eine Rolle und die Piloteneinstellung widersprachen sich, daher wird die Piloteneinstellung verwendet.';

  @override
  String get importWizardAdjustRoleUnknown =>
      'Eine unbekannte Rolle wurde ersetzt.';

  @override
  String get importWizardAdjustRolesOff =>
      'Rollen sind festgelegt, obwohl sie im Wettbewerb deaktiviert sind.';

  @override
  String importWizardAdjustRounded(String setting) {
    return 'Eine Einstellung wurde auf eine ganze Zahl gerundet ($setting).';
  }

  @override
  String get importWizardAdjustStartNumber =>
      'Eine Startnummer wurde zweimal verwendet, daher hat der spätere Teilnehmende eine neue.';

  @override
  String get importWizardAdjustTeamCount =>
      'Die für ein Team gezählte Pilotenanzahl war nicht festgelegt, daher wird 1 verwendet.';

  @override
  String get importWizardAdjustTeamIgnored =>
      'Teamnummern werden ignoriert, weil Teams im Wettbewerb deaktiviert sind.';

  @override
  String get importWizardAdjustments => 'Vorgenommene Anpassungen';

  @override
  String get importWizardAllDropped =>
      'Jeder von Ihnen gewählte Wettbewerb benötigt einen übersprungenen Piloten.';

  @override
  String get importWizardAllScored =>
      'Jede geflogene Runde ist in GliderScore gewertet.';

  @override
  String get importWizardBusy =>
      'Import läuft. Sie können die Seite verlassen, wenn er fertig ist.';

  @override
  String get importWizardChangeDraw => 'Auslosung geändert';

  @override
  String get importWizardChangeParticipants => 'Teilnehmende geändert';

  @override
  String importWizardChangeScores(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eingegebene Wertungen',
      one: '1 eingegebene Wertung',
    );
    return '$_temp0';
  }

  @override
  String get importWizardChangeSettings => 'Einstellungen geändert';

  @override
  String get importWizardChangedBody =>
      'Prüfen Sie die Piloten erneut, damit der Import Ihre aktuelle Liste verwendet. Es wurde nichts geschrieben.';

  @override
  String get importWizardChangedReason =>
      'Prüfen Sie zuerst die Piloten erneut.';

  @override
  String importWizardChangedSince(String changes) {
    return 'Seitdem in Soar Score geändert: $changes. Der Import ersetzt sie.';
  }

  @override
  String get importWizardChangedTitle =>
      'Ihre Teilnehmerliste hat sich während der Prüfung geändert';

  @override
  String importWizardChoiceLabel(String name) {
    return 'Was mit $name geschehen soll';
  }

  @override
  String get importWizardChoiceOther => 'Eine andere Person…';

  @override
  String importWizardChooseCompetition(String name) {
    return '$name importieren';
  }

  @override
  String get importWizardChooseDifferent => 'Eine andere Datei wählen…';

  @override
  String get importWizardChooseOne =>
      'Wählen Sie mindestens einen Wettbewerb aus.';

  @override
  String get importWizardClose => 'Schließen';

  @override
  String get importWizardColumnCompetition => 'Wettbewerb';

  @override
  String get importWizardColumnFlights => 'Gewertete Flüge';

  @override
  String get importWizardColumnPilots => 'Piloten';

  @override
  String get importWizardColumnResult => 'Ergebnis';

  @override
  String importWizardCompared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Mit GliderScore geprüft: Alle $count gewerteten Flüge stimmen überein.',
      one: 'Mit GliderScore geprüft: Sein 1 gewerteter Flug stimmt überein.',
      zero: 'Nichts zu vergleichen: Es hat keine gewerteten Flüge.',
    );
    return '$_temp0';
  }

  @override
  String importWizardComparedDiffer(int count, int total) {
    return 'Mit GliderScore verglichen: $count von $total gewerteten Flügen weichen ab.';
  }

  @override
  String importWizardCompetitionTotal(int count, String file) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wettbewerbe in $file',
      one: '1 Wettbewerb in $file',
    );
    return '$_temp0';
  }

  @override
  String get importWizardCompletedOff =>
      'Wenn es nicht angekreuzt ist, bleibt der Wettbewerb „Laufend“, damit Sie weiterwerten können.';

  @override
  String get importWizardCompletedOn =>
      '„Abgeschlossen“ sperrt die Runden und bricht alle ab, die nicht geflogen wurden.';

  @override
  String get importWizardConfirmReason =>
      'Aktivieren Sie die Bestätigung, um zu importieren.';

  @override
  String importWizardConfirmText(String contests, String changes) {
    return 'Mir ist klar, dass dies $contests ersetzt und die Änderungen seitdem verwirft: $changes.';
  }

  @override
  String get importWizardConfirmTitle =>
      'In Soar Score vorgenommene Änderungen gehen verloren';

  @override
  String get importWizardCountryBlank =>
      'Das Land wird nicht erkannt, daher bleibt es leer. Sie können es später festlegen.';

  @override
  String importWizardDiscards(String changes) {
    return 'Verwirft die Änderungen an Soar Score seit dem letzten Import: $changes.';
  }

  @override
  String get importWizardDoneAll =>
      'Alles, was Sie ausgewählt haben, wurde importiert und auf diesem Computer gespeichert. Es wird mit Ihrem Konto synchronisiert, wenn Sie angemeldet sind.';

  @override
  String importWizardDoneFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import mit $count Fehlschlägen abgeschlossen',
      one: 'Import mit 1 Fehlschlag abgeschlossen',
    );
    return '$_temp0';
  }

  @override
  String importWizardDoneFailedBody(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Diese wurden nicht importiert, und nichts davon wurde übernommen: $names.',
      one: '$names wurde nicht importiert, und nichts davon wurde übernommen.',
    );
    return '$_temp0';
  }

  @override
  String importWizardDoneOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Die anderen $count Wettbewerbe wurden importiert und bleiben importiert.',
      one: 'Der andere Wettbewerb wurde importiert und bleibt importiert.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardDonePilots => 'Piloten importiert';

  @override
  String importWizardDonePilotsBody(int added, int updated) {
    return '$added hinzugefügt und $updated aktualisiert in Ihrer Teilnehmerliste. Die Liste wird mit Ihrem Konto synchronisiert, wenn Sie angemeldet sind.';
  }

  @override
  String get importWizardDoneSome =>
      'Was importiert wurde, ist auf diesem Computer gespeichert und wird mit Ihrem Konto synchronisiert, wenn Sie angemeldet sind. Der Rest wird unten erläutert.';

  @override
  String get importWizardDoneTitle => 'Import abgeschlossen';

  @override
  String importWizardDotCaption(
    int step,
    int total,
    String title,
    String status,
  ) {
    return 'Schritt $step von $total · $title · $status';
  }

  @override
  String importWizardDrawnIn(String competitions) {
    return 'Ausgelost für $competitions';
  }

  @override
  String importWizardDroppedLine(String competition, String pilots) {
    return '$competition: $pilots übersprungen.';
  }

  @override
  String importWizardDroppedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wettbewerbe werden nicht importiert',
      one: '1 Wettbewerb wird nicht importiert',
    );
    return '$_temp0';
  }

  @override
  String get importWizardEach => 'Wettbewerb für Wettbewerb';

  @override
  String get importWizardEmptyBody =>
      'Erstellen Sie einen Wettbewerb oder übernehmen Sie abgeschlossene Wettbewerbe aus GliderScore, um Soar Score mit Ergebnissen zu prüfen, die Sie bereits kennen.';

  @override
  String get importWizardEmptyHint =>
      'Liest eine GliderScore-.mdb-Datei auf diesem Computer. Die Datei wird niemals verändert.';

  @override
  String importWizardErrorDetail(String error) {
    return 'Details: $error';
  }

  @override
  String get importWizardFactAdded => 'Piloten hinzugefügt';

  @override
  String get importWizardFactClass => 'Klasse';

  @override
  String get importWizardFactContest => 'Wettbewerb';

  @override
  String get importWizardFactDate => 'Datum';

  @override
  String get importWizardFactInFile => 'In der Datei';

  @override
  String get importWizardFactLocalBody =>
      'Die Datei wird auf diesem Computer gelesen und niemals irgendwohin gesendet. Was Sie importieren, wird mit Ihrem Konto synchronisiert, wenn Sie angemeldet sind.';

  @override
  String get importWizardFactLocalTitle => 'Die Datei bleibt hier';

  @override
  String get importWizardFactParticipants => 'Teilnehmer';

  @override
  String get importWizardFactPilotsBody =>
      'Sie prüfen jeden Piloten, bevor sich Ihre Liste ändert. Namen werden niemals verändert.';

  @override
  String get importWizardFactPilotsTitle => 'Sie entscheiden';

  @override
  String get importWizardFactReadBody =>
      'Soar Score verändert Ihre GliderScore-Datei niemals.';

  @override
  String get importWizardFactReadTitle => 'Nur lesen';

  @override
  String get importWizardFactStatus => 'Status';

  @override
  String get importWizardFactUpdated => 'Piloten aktualisiert';

  @override
  String get importWizardFactWholeBody =>
      'Jeder Wettbewerb wird vollständig oder gar nicht importiert.';

  @override
  String get importWizardFactWholeTitle => 'Alles oder nichts';

  @override
  String get importWizardFactsTitle => 'Was mit Ihrer Datei passiert';

  @override
  String importWizardFileCompetitions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wettbewerbe',
      one: '1 Wettbewerb',
    );
    return '$_temp0';
  }

  @override
  String get importWizardFileErrorBody =>
      'Möglicherweise ist es keine GliderScore-Datenbank oder sie ist beschädigt oder in GliderScore geöffnet. GliderScore speichert Wettbewerbe in einer Datei mit der Endung .mdb. Schließen Sie GliderScore und versuchen Sie es erneut. Es wurde nichts geschrieben.';

  @override
  String importWizardFileErrorCard(String file) {
    return '$file konnte nicht gelesen werden';
  }

  @override
  String get importWizardFileErrorNoName =>
      'Datei konnte nicht geöffnet werden';

  @override
  String importWizardFileErrorTitle(String file) {
    return '„$file“ konnte nicht gelesen werden';
  }

  @override
  String importWizardFilePilots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Piloten',
      one: '1 Pilot',
    );
    return '$_temp0';
  }

  @override
  String importWizardFileReadAt(String time) {
    return 'gelesen um $time';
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
    return 'Alle ($count)';
  }

  @override
  String importWizardFilterBefore(int count) {
    return 'Früher importiert ($count)';
  }

  @override
  String importWizardFilterCant(int count) {
    return 'Nicht importierbar ($count)';
  }

  @override
  String get importWizardFilterLabel => 'Wettbewerbe anzeigen';

  @override
  String importWizardFilterReady(int count) {
    return 'Bereit ($count)';
  }

  @override
  String get importWizardFinish => 'Fertigstellen';

  @override
  String get importWizardFinished =>
      'Import abgeschlossen. Ihre Wettbewerbe sind hier aufgeführt.';

  @override
  String get importWizardFinishedPilots =>
      'Import abgeschlossen. Ihre Teilnehmer sind hier aufgeführt.';

  @override
  String importWizardFlewIn(String competitions) {
    return 'Flog bei $competitions';
  }

  @override
  String importWizardFooterNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Wettbewerbe',
      one: '1 neuer Wettbewerb',
    );
    return '$_temp0';
  }

  @override
  String importWizardFooterReplace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ersetzen Wettbewerbe',
      one: '1 ersetzt einen Wettbewerb',
    );
    return '$_temp0';
  }

  @override
  String importWizardFooterUnchanged(int count) {
    return '$count unverändert';
  }

  @override
  String importWizardGlossary(String competition, String contest) {
    return '$competition: der Wettbewerb, wie er in Ihrer Datei steht. $contest: der Wettbewerb, den Soar Score daraus erstellt. Aus jedem ausgewählten Wettbewerb der Datei wird einer in Soar Score.';
  }

  @override
  String get importWizardGroupBefore => 'Früher importiert';

  @override
  String get importWizardGroupBeforeHint =>
      'Ein erneuter Import ersetzt diesen Wettbewerb an seiner Stelle. Er behält seinen Platz in Ihrer Liste.';

  @override
  String get importWizardGroupCant => 'Nicht importierbar';

  @override
  String get importWizardGroupCantHint =>
      'Diese bleiben in GliderScore. Der Grund wird für jeden angegeben.';

  @override
  String get importWizardGroupReady => 'Bereit zum Import';

  @override
  String get importWizardGroupReadyHint =>
      'Jeder von Ihnen gewählte wird zu einem neuen Wettbewerb in Ihrer Liste.';

  @override
  String get importWizardIntroCompetitions =>
      'Wählen Sie, welche Wettbewerbe übernommen werden sollen. Jeder von Ihnen gewählte wird zu einem Wettbewerb in Soar Score. Nichts ist ausgewählt, bis Sie es wählen.';

  @override
  String get importWizardIntroFile =>
      'Wählen Sie die GliderScore-Datenbank, die Ihre Wettbewerbe enthält. Soar Score liest sie und zeigt Ihnen alles, bevor etwas geschrieben wird.';

  @override
  String get importWizardIntroFilePilots =>
      'Wählen Sie die GliderScore-Datenbank, die Ihre Piloten enthält. Soar Score liest sie und zeigt Ihnen alles, bevor etwas geschrieben wird.';

  @override
  String get importWizardIntroPilots =>
      'Dies sind die Piloten, die die gewählten Wettbewerbe nutzen. Prüfen Sie, wer neu ist, wer schon in Ihrer Liste steht, und antworten Sie für alle, die dieselbe Person sein könnten.';

  @override
  String get importWizardIntroPilotsOnly =>
      'Dies sind die Piloten in der Datei. Prüfen Sie, wer neu ist, wer schon in Ihrer Liste steht, und antworten Sie für alle, die dieselbe Person sein könnten.';

  @override
  String get importWizardIntroReview =>
      'Dies ist alles, was der Import tun wird. Es wurde noch nichts geschrieben.';

  @override
  String get importWizardIntroSummary =>
      'Was der Import getan hat, Wettbewerb für Wettbewerb.';

  @override
  String get importWizardIntroSummaryPilots =>
      'Was der Import an Ihrer Teilnehmerliste geändert hat.';

  @override
  String get importWizardKeepReviewing => 'Weiter prüfen';

  @override
  String get importWizardKnownHint =>
      'Mit neuen Angaben aus der Datei aktualisiert. Namen ändern sich niemals.';

  @override
  String get importWizardKnownTitle => 'Bereits in Ihrer Liste';

  @override
  String importWizardLeadComparison(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Die Ergebnisse stimmten für $count Flüge nicht mit GliderScore überein, daher wurde nichts von diesem Wettbewerb übernommen. Prüfen Sie diese Flüge in GliderScore und importieren Sie den Wettbewerb dann erneut.',
      one: 'Die Ergebnisse stimmten für 1 Flug nicht mit GliderScore überein, daher wurde nichts von diesem Wettbewerb übernommen. Prüfen Sie ihn in GliderScore und importieren Sie den Wettbewerb dann erneut.',
    );
    return '$_temp0';
  }

  @override
  String importWizardLeadDiscarded(String changes) {
    return 'Verworfen, was sich seit dem letzten Import geändert hat: $changes.';
  }

  @override
  String importWizardLeadImported(String name) {
    return 'Als neuer Wettbewerb „$name“ importiert.';
  }

  @override
  String importWizardLeadReplaced(String name) {
    return '„$name“ an seiner Stelle ersetzt. Er behält seinen Platz in Ihrer Liste.';
  }

  @override
  String importWizardLeadUnchanged(String name) {
    return 'Bereits auf dem neuesten Stand als „$name“. Nichts wurde geschrieben.';
  }

  @override
  String get importWizardLeaveAnswers =>
      'Ihre Antworten zu den Piloten gehen verloren.';

  @override
  String get importWizardLeaveBody =>
      'Es wurde nichts geschrieben, und Ihre GliderScore-Datei ist nicht verändert.';

  @override
  String importWizardLeaveCompetitions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ihre Auswahl von $count Wettbewerben geht verloren.',
      one: 'Ihre Auswahl von 1 Wettbewerb geht verloren.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardLeaveTitle => 'Import verlassen?';

  @override
  String get importWizardLinked => 'Verknüpft mit';

  @override
  String get importWizardLinksOnly =>
      'Es ändern sich keine Teilnehmerdaten. Der Import speichert, welcher Teilnehmer welchem GliderScore-Piloten entspricht, damit der nächste Import sie erkennt.';

  @override
  String get importWizardLinksReason =>
      'Wählen Sie zuerst, wie ohne die gemerkten Verknüpfungen importiert werden soll.';

  @override
  String get importWizardLinksTitle =>
      'Ein anderer Computer verwaltet die gemerkten Verknüpfungen';

  @override
  String importWizardMarkCompleted(String name) {
    return '$name als abgeschlossen markieren';
  }

  @override
  String get importWizardMatchesDifferent =>
      'Stimmt mit verschiedenen Personen überein';

  @override
  String get importWizardMaybeHint =>
      'Diese sehen wie Personen aus, die schon in Ihrer Liste stehen. Überspringen Sie jede Person einzeln, fügen Sie sie als neue Person hinzu oder aktualisieren Sie die Person, die Sie schon haben. Beim Aktualisieren werden fehlende Angaben ergänzt; Namen und Registrierungsnummern werden niemals überschrieben.';

  @override
  String get importWizardMaybeSame => 'Möglicherweise dieselbe Person wie';

  @override
  String get importWizardMaybeTitle => 'Möglicherweise dieselbe Person';

  @override
  String get importWizardMismatchGroup => 'Gruppe';

  @override
  String get importWizardMismatchNone => 'Kein Ergebnis';

  @override
  String get importWizardMismatchPilot => 'Pilot (GliderScore-Nr.)';

  @override
  String importWizardMismatchReflight(String group, int reflight) {
    return '$group (Wiederflug $reflight)';
  }

  @override
  String get importWizardMismatchRound => 'Runde';

  @override
  String get importWizardMismatchTitle =>
      'Flüge, die nicht mit GliderScore übereinstimmten';

  @override
  String importWizardNamesMore(String names, int count) {
    return '$names und $count weitere';
  }

  @override
  String get importWizardNeedPilotsBody =>
      'Wenn Sie einen überspringen, kann der Wettbewerb, bei dem er oder sie geflogen ist, nicht importiert werden. Jede Zeile nennt, welchen Wettbewerb das betrifft.';

  @override
  String get importWizardNeedPilotsTitle =>
      'Piloten, die geflogen oder ausgelost wurden, müssen hinzugefügt oder zugeordnet werden';

  @override
  String get importWizardNewHint =>
      'Werden zu Ihrer Teilnehmerliste hinzugefügt. Entfernen Sie das Häkchen bei allen, die Sie auslassen möchten.';

  @override
  String get importWizardNewTitle => 'Neu';

  @override
  String get importWizardNoDate => 'Kein Datum';

  @override
  String get importWizardNoFile => 'Noch keine Datei ausgewählt';

  @override
  String get importWizardNoFileCard => 'Keine Datei ausgewählt';

  @override
  String get importWizardNoFileHint =>
      'GliderScore speichert alle Ihre Wettbewerbe in einer Datenbankdatei mit der Endung .mdb.';

  @override
  String get importWizardNoNewDetails => 'Keine neuen Angaben';

  @override
  String get importWizardNoPilotChosen =>
      'Wählen Sie mindestens einen Piloten aus.';

  @override
  String get importWizardNone => 'Keine';

  @override
  String get importWizardNoneChosen => 'Keiner ausgewählt';

  @override
  String get importWizardNotAllScored =>
      'Einige geflogene Runden haben Flüge ohne Wertung in GliderScore.';

  @override
  String get importWizardNotComparedNothing =>
      'Nicht verglichen: Es wurde nichts geschrieben.';

  @override
  String get importWizardNotComparedStopped =>
      'Nicht verglichen: Der Import des Wettbewerbs wurde abgebrochen, bevor die Wertungen geprüft wurden.';

  @override
  String get importWizardNotImportedTitle => 'Was nicht importiert wurde';

  @override
  String get importWizardNotWritten => 'Nicht importiert';

  @override
  String get importWizardNoteDrops =>
      'Gestrichene Runden weichen von den Regeln ab';

  @override
  String get importWizardNoteLanding => 'Landewerte nicht in der Tabelle';

  @override
  String get importWizardNoteOther => 'Andere Einstellungen angepasst';

  @override
  String importWizardNoteOtherBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Einstellungen wurden angepasst, um zu Soar Score zu passen. Die Zusammenfassung listet jede Änderung auf.',
      one: '1 Einstellung wurde angepasst, um zu Soar Score zu passen. Die Zusammenfassung nennt sie.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardNotePartly => 'Teilweise geflogene Runden';

  @override
  String get importWizardNoteReflights =>
      'Wiederflüge werden zu zusätzlichen Gruppen';

  @override
  String get importWizardNoteRestarts => 'Motorneustarts beibehalten';

  @override
  String get importWizardNoteRetired => 'Ausgeschiedene Piloten';

  @override
  String get importWizardNoteTeams => 'Teamnamen generiert';

  @override
  String get importWizardNoteWorkingTime => 'Arbeitszeit angenommen';

  @override
  String get importWizardNoteZeros => 'Flüge als Nullen importiert';

  @override
  String importWizardNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Hinweise zu diesem Import',
      one: '1 Hinweis zu diesem Import',
    );
    return '$_temp0';
  }

  @override
  String importWizardNotesHide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Hinweise zu diesem Import ausblenden',
      one: '1 Hinweis zu diesem Import ausblenden',
    );
    return '$_temp0';
  }

  @override
  String importWizardNothingBody(int count, String file) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Alle $count Wettbewerbe in $file werden übersprungen oder abgelehnt. Der Grund für jeden ist unten aufgeführt. Es wurde nichts geschrieben.',
      one:
          'Der einzige Wettbewerb in $file wird übersprungen oder abgelehnt. Der Grund ist unten angegeben. Es wurde nichts geschrieben.',
      zero:
          'In $file sind keine Wettbewerbe enthalten. Es wurde nichts geschrieben.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardNothingKept =>
      'Es wurde nichts von diesem Wettbewerb übernommen.';

  @override
  String get importWizardNothingNewBody =>
      'Ihre Teilnehmerliste enthält bereits alle Personen, mit denselben Angaben.';

  @override
  String get importWizardNothingSince =>
      'Seit dem letzten Import wurde daran nichts geändert.';

  @override
  String get importWizardNothingTitle =>
      'Nichts in dieser Datei kann importiert werden';

  @override
  String get importWizardNothingToDoBody =>
      'Jeder von Ihnen ausgewählte Wettbewerb ist seit dem letzten Import unverändert, und keine Pilotendetails sind neu, daher würde nichts geschrieben. Gehen Sie zurück, um andere Wettbewerbe auszuwählen, oder schließen Sie den Import.';

  @override
  String get importWizardNothingToDoPilots =>
      'Kein Pilot ist neu und es haben sich keine Details geändert, daher würde nichts geschrieben. Gehen Sie zurück, um Ihre Auswahl zu ändern, oder schließen Sie den Import.';

  @override
  String get importWizardNothingToDoTitle => 'Nichts zu importieren';

  @override
  String importWizardNumberMatch(int number, String name, String date) {
    return 'Ein aus Wettbewerb Nummer $number importierter Wettbewerb existiert bereits: „$name“, $date. Ist das derselbe Wettbewerb?';
  }

  @override
  String importWizardOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count weitere Wettbewerbe in der Datei. Sie bleiben in GliderScore.',
      one: '1 weiterer Wettbewerb in der Datei. Er bleibt in GliderScore.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardOthersFine =>
      'Die anderen Wettbewerbe sind nicht betroffen.';

  @override
  String get importWizardOthersTitle =>
      'Nicht ausgewählt oder nicht importierbar';

  @override
  String get importWizardOutcome => 'Ergebnis';

  @override
  String get importWizardOutcomeImported => 'Importiert';

  @override
  String importWizardParticipants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Teilnehmende',
      one: '1 Teilnehmer',
    );
    return '$_temp0';
  }

  @override
  String get importWizardPickerNone => 'Niemand in Ihrer Liste stimmt überein.';

  @override
  String get importWizardPickerSearch => 'Durchsuchen Sie Ihre Teilnehmenden';

  @override
  String importWizardPickerTitle(String name) {
    return 'Wer ist $name?';
  }

  @override
  String get importWizardPilotAdded => 'Hinzugefügt';

  @override
  String get importWizardPilotNotes => 'Hinweise aus der Pilotenliste';

  @override
  String importWizardPilotNumber(int number) {
    return 'GliderScore-Pilot $number';
  }

  @override
  String get importWizardPilotResult => 'Ergebnis';

  @override
  String importWizardPilotRow(int row) {
    return 'Zeile $row';
  }

  @override
  String get importWizardPilotSame => 'Keine Änderung';

  @override
  String get importWizardPilotTotals => 'Pilotensummen';

  @override
  String get importWizardPilotUpdated => 'Aktualisiert';

  @override
  String importWizardPilotUpdates(String name) {
    return 'Aktualisiert $name';
  }

  @override
  String get importWizardPilotsFailedBody =>
      'Ihre Teilnehmerliste konnte nicht gelesen werden. Versuchen Sie es erneut mit „Weiter“. Es wurde nichts geschrieben.';

  @override
  String get importWizardPilotsFailedTitle =>
      'Piloten konnten nicht geprüft werden';

  @override
  String get importWizardPilotsTitle => 'Piloten importieren';

  @override
  String importWizardProgress(int index, int total) {
    return '$index von $total wird importiert';
  }

  @override
  String get importWizardProgressNote =>
      'Dies kann nach dem Start nicht abgebrochen werden. Jeder Wettbewerb wird vollständig oder gar nicht geschrieben; wenn also einer fehlschlägt, bleiben die anderen importiert.';

  @override
  String get importWizardProgressNotePilots =>
      'Dies kann nach dem Start nicht abgebrochen werden. Die Piloten werden alle zusammen oder gar nicht gespeichert.';

  @override
  String get importWizardRailNote =>
      'Es wird nichts geschrieben, bis Sie „Importieren“ wählen. Ihre GliderScore-Datei wird nur gelesen.';

  @override
  String get importWizardRailNoteDone =>
      'Dieser Import ist abgeschlossen. Um erneut zu importieren, starten Sie unter „Wettkämpfe“ einen neuen Import.';

  @override
  String get importWizardRailNoteDonePilots =>
      'Dieser Import ist abgeschlossen. Um erneut zu importieren, starten Sie unter „Teilnehmer“ einen neuen Import.';

  @override
  String get importWizardReadChecking => 'Frühere Importe werden geprüft…';

  @override
  String get importWizardReadMapping => 'Wettbewerbe werden ermittelt…';

  @override
  String get importWizardReadNote =>
      'Große Dateien können eine Minute dauern. Während des Lesens wird nichts geschrieben. Abbrechen verwirft, was bisher gelesen wurde.';

  @override
  String get importWizardReadOpening => 'Datenbank wird geöffnet…';

  @override
  String get importWizardReadPilots => 'Piloten werden gelesen…';

  @override
  String get importWizardReadStopped =>
      'Lesen gestoppt. Es wurde nichts geschrieben.';

  @override
  String get importWizardReadWait => 'Datei wird gelesen…';

  @override
  String get importWizardReaderMissingBody =>
      'Soar Score liest GliderScore-Datenbanken mit einem Hilfsprogramm, das hier nicht verfügbar ist. Installieren Sie Soar Score für Windows neu, um es hinzuzufügen, und versuchen Sie es dann erneut. Es wurde nichts gelesen oder verändert.';

  @override
  String get importWizardReaderMissingCard =>
      'Kein GliderScore-Reader auf diesem Computer';

  @override
  String get importWizardReaderMissingHint =>
      'Das Auswählen einer Datei ist deaktiviert, bis der Reader verfügbar ist.';

  @override
  String get importWizardReaderMissingReason =>
      'GliderScore-Dateien können hier nicht gelesen werden.';

  @override
  String get importWizardReaderMissingTitle =>
      'GliderScore-Dateien können auf diesem Computer nicht gelesen werden';

  @override
  String importWizardRefusedPublished(String name) {
    return '„$name“ kann nicht ersetzt werden: Die Ergebnisse sind veröffentlicht. Heben Sie die Veröffentlichung auf der Seite „Veröffentlichung“ des Wettbewerbs auf, und wählen Sie dann diese Datei erneut aus.';
  }

  @override
  String importWizardRefusedSynced(String name) {
    return '„$name“ kann nicht ersetzt werden: Der Wettbewerb wurde bereits mit dem Server synchronisiert, und ein synchronisierter Wettbewerb kann noch nicht ersetzt werden. In einer künftigen Version können Sie den Wettbewerb löschen, damit er erneut importiert werden kann.';
  }

  @override
  String get importWizardRepeat => 'Mehrfach aufgeführt';

  @override
  String importWizardReplacesLine(String name, String state) {
    return 'Ersetzt „$name“ an seiner Stelle und behält dessen Platz in Ihrer Liste · $state';
  }

  @override
  String get importWizardRequired => '(erforderlich)';

  @override
  String get importWizardRestoreNote =>
      'Ein Import ist eine Wiederherstellung zu einem bestimmten Zeitpunkt. Jeder Wettbewerb wird genau so übernommen, wie die Datei ihn jetzt enthält – vollständig oder gar nicht. Wenn Sie angemeldet sind, werden die Wettbewerbe dann mit Ihrem Konto synchronisiert, und ein synchronisierter Wettbewerb kann durch einen erneuten Import nicht ersetzt werden.';

  @override
  String get importWizardResultNew => 'Neuer Wettbewerb';

  @override
  String get importWizardResultRefused => 'Abgelehnt';

  @override
  String get importWizardResultReplaces => 'Ersetzt einen Wettbewerb';

  @override
  String get importWizardResultSkipped => 'Übersprungen';

  @override
  String get importWizardResultUnchanged => 'Unverändert';

  @override
  String importWizardRowDrops(String name, String competitions, int number) {
    return 'Solange $name übersprungen wird, kann Folgendes nicht importiert werden: $competitions. GliderScore-Pilot $number ist dort geflogen oder wurde ausgelost. Fügen Sie diesen Piloten hinzu oder aktualisieren Sie ihn, um den Import zu ermöglichen.';
  }

  @override
  String importWizardSame(String name) {
    return 'Es ist derselbe Wettbewerb: „$name“ ersetzen';
  }

  @override
  String importWizardSameAs(String name) {
    return 'Identisch mit „$name“. Nichts wird geschrieben.';
  }

  @override
  String get importWizardSameOff =>
      'Aus: wird als neuer Wettbewerb daneben importiert.';

  @override
  String get importWizardSameOn =>
      'Er wird an seiner Stelle ersetzt und behält seinen Platz in Ihrer Liste.';

  @override
  String get importWizardSaveFailedAfter =>
      'Ihre Teilnehmer wurden gespeichert, aber es wurde kein Wettbewerb importiert. Sie können es erneut versuchen.';

  @override
  String get importWizardSaveFailedBody =>
      'Ihre Teilnehmer konnten nicht gespeichert werden, daher wurde nichts geschrieben. Sie können es erneut versuchen.';

  @override
  String get importWizardSaveFailedTitle => 'Der Import ist fehlgeschlagen';

  @override
  String importWizardSelectAll(int count) {
    return 'Alle auswählen ($count)';
  }

  @override
  String get importWizardShow => 'Anzeigen';

  @override
  String importWizardShowName(String name) {
    return '$name anzeigen';
  }

  @override
  String get importWizardStatusApplied => 'Angewendet';

  @override
  String get importWizardStatusFinished => 'Abgeschlossen';

  @override
  String get importWizardStatusImporting => 'Wird importiert…';

  @override
  String get importWizardStatusReading => 'Wird gelesen…';

  @override
  String importWizardStaysColumns(String columns) {
    return 'Pilotendetails, für die Soar Score keinen Platz hat: $columns';
  }

  @override
  String get importWizardStaysHint =>
      'Soar Score speichert diese nicht, daher werden sie nicht importiert:';

  @override
  String get importWizardStaysSeeds => 'Seeds der Auslosung';

  @override
  String get importWizardStaysTeams =>
      'Teamnamen (Teams heißen Team 1, Team 2 usw.)';

  @override
  String get importWizardStaysTest => 'Testpiloten (Nachname beginnend mit ZZ)';

  @override
  String get importWizardStaysTitle => 'Bleibt in GliderScore';

  @override
  String get importWizardStepCompetitions => 'Wettbewerbe';

  @override
  String get importWizardStepFile => 'Datei auswählen';

  @override
  String get importWizardStepPilots => 'Piloten';

  @override
  String get importWizardStepReview => 'Prüfen und importieren';

  @override
  String get importWizardStepSummary => 'Importzusammenfassung';

  @override
  String importWizardSummaryDropped(String competition, String pilots) {
    return '$competition, wegen bei der Prüfung übersprungener Piloten: $pilots';
  }

  @override
  String importWizardSummarySkipped(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wettbewerbe, die nicht importiert werden können: $names',
      one: '1 Wettbewerb, der nicht importiert werden kann: $names',
    );
    return '$_temp0';
  }

  @override
  String get importWizardTileAdded => 'Hinzugefügte Teilnehmende';

  @override
  String get importWizardTileAddedSub => 'Neu in Ihrer Liste';

  @override
  String get importWizardTileCompleted => 'Als abgeschlossen markiert';

  @override
  String get importWizardTileCompletedSub => 'Runden gesperrt';

  @override
  String get importWizardTileCreated => 'Erstellte Wettbewerbe';

  @override
  String get importWizardTileCreatedShort => 'Erstellt';

  @override
  String get importWizardTileCreatedSub => 'Neu in Ihrer Liste';

  @override
  String get importWizardTileFailed => 'Fehlgeschlagen';

  @override
  String get importWizardTileFlightsLong =>
      'Wiederhergestellte gewertete Flüge';

  @override
  String get importWizardTileFlightsSub => 'Aus GliderScore wiederhergestellt';

  @override
  String get importWizardTileLeftOut => 'Ausgelassen';

  @override
  String get importWizardTileLeftOutLong => 'Ausgelassene Teilnehmer';

  @override
  String get importWizardTileLeftOutSub =>
      'Übersprungen, Testpiloten und nicht verwendbare Zeilen';

  @override
  String get importWizardTileReplaced => 'Ersetzte Wettbewerbe';

  @override
  String get importWizardTileReplacedShort => 'Ersetzt';

  @override
  String get importWizardTileReplacedSub => 'An ihrem Platz beibehalten';

  @override
  String get importWizardTileUnchangedSub => 'Nichts geschrieben';

  @override
  String get importWizardTileUpdated => 'Aktualisierte Teilnehmende';

  @override
  String get importWizardTileUpdatedSub => 'Namen ändern sich niemals';

  @override
  String get importWizardTilesContests => 'Wettbewerbe';

  @override
  String get importWizardTilesPeople => 'Teilnehmer und Ergebnisse';

  @override
  String get importWizardTilesPilots => 'Teilnehmer';

  @override
  String get importWizardTitle => 'Aus GliderScore importieren';

  @override
  String importWizardTotalLeftOut(int count) {
    return '$count ausgelassen';
  }

  @override
  String importWizardTotalNew(int count) {
    return '$count neu';
  }

  @override
  String importWizardTotalSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ohne Änderungen',
      one: '1 ohne Änderungen',
    );
    return '$_temp0';
  }

  @override
  String importWizardTotalSkipped(int count) {
    return '$count übersprungen';
  }

  @override
  String importWizardTotalUpdated(int count) {
    return '$count aktualisiert';
  }

  @override
  String get importWizardTruncatedTitle =>
      'Es konnte nur ein Teil der Pilotentabelle gelesen werden';

  @override
  String get importWizardTrust =>
      'Datei ist schreibgeschützt · noch nichts geschrieben';

  @override
  String importWizardTrustDone(String time) {
    return 'Import abgeschlossen · $time';
  }

  @override
  String get importWizardTrustShort => 'Noch nichts geschrieben';

  @override
  String get importWizardTrustWriting =>
      'Wird auf diesem Computer geschrieben…';

  @override
  String importWizardUnchangedReason(String name) {
    return 'Unverändert seit dem Import als „$name“. Es wird nichts geschrieben.';
  }

  @override
  String importWizardUnusable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Testpiloten oder nicht verwendbare Zeilen',
      one: '1 Testpilot oder nicht verwendbare Zeile',
    );
    return '$_temp0';
  }

  @override
  String get importWizardWaiting => 'Wartet';

  @override
  String get importWizardWillCreate => 'Wird erstellt';

  @override
  String importWizardWillReplace(String name) {
    return 'Ersetzt „$name“ und behält dessen Platz in Ihrer Liste.';
  }

  @override
  String get importWizardWillReplaceTitle => 'Wird ersetzt';

  @override
  String get importWizardWithoutLinksTitle =>
      'Import ohne gemerkte Verknüpfungen';

  @override
  String get importWizardWontImport => 'Wird nicht importiert';

  @override
  String importWizardWontPilot(String pilots) {
    return 'Nicht importiert, wegen der Piloten, die im Schritt Piloten übersprungen wurden: $pilots.';
  }

  @override
  String get importWizardWordCompetition => 'Wettbewerb in GliderScore';

  @override
  String get importWizardWordContest => 'Wettbewerb in Soar Score';

  @override
  String importWizardWriting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Flüge werden geschrieben…',
      one: '1 Flug wird geschrieben…',
      zero: 'Wird geschrieben…',
    );
    return '$_temp0';
  }

  @override
  String get importWizardWritten => 'Geschrieben';

  @override
  String get importedChipLabel => 'Aus GliderScore importiert';

  @override
  String importedChipTooltip(String date) {
    return 'Aus GliderScore importiert am $date';
  }

  @override
  String get importedContestNoteBody =>
      'Die Startliste, Punktzahlen, Wiederholungen und Rückzüge sind so, wie GliderScore sie zum Zeitpunkt der Dateierstellung gespeichert hatte. Das erneute Importieren des Wettbewerbs ersetzt sie.';

  @override
  String get importedContestNoteNoLanes =>
      'GliderScore hat keine Bahnen verwendet, daher sind keine festgelegt.';

  @override
  String importedContestNoteTitle(String date) {
    return 'Aus GliderScore importiert am $date';
  }

  @override
  String get inspectionChipLabel => 'Importierte Kopie, nicht synchronisiert';

  @override
  String get inspectionNotice =>
      'Dieser Wettbewerb wurde zur Überprüfung importiert. Er bleibt auf diesem Computer: Nichts davon wird an den Dienst gesendet, unabhängig davon, wer angemeldet ist.';

  @override
  String get invitationsCopyFailed => 'Der Link konnte nicht kopiert werden.';

  @override
  String invitationsCoverage(int have, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total Piloten haben',
      one: '1 Pilot hat',
    );
    return '$have von $_temp0 einen QR-Code. Das Senden erstellt die restlichen und sendet Piloten mit einer Adresse den Link per E-Mail.';
  }

  @override
  String invitationsCoverageAll(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Alle $total Piloten haben',
      one: 'Der Pilot hat',
    );
    return '$_temp0 einen QR-Code. Drucken Sie die Pilotenkarten, um sie auszuhändigen, oder senden Sie erneut, um den Link per E-Mail zu senden.';
  }

  @override
  String get invitationsHelperNeedsTeam =>
      'Fügen Sie diesen Helfer einem Team hinzu, um eine Einladung zu senden.';

  @override
  String get invitationsHelperTeamsOff =>
      'Aktivieren Sie Teams, um Helfer einzuladen.';

  @override
  String get invitationsLinkCopied => 'Link kopiert.';

  @override
  String get invitationsLinkStale =>
      'Der Link dieses Piloten wurde von jemand anderem geändert. Lade die Seite neu, um den aktuellen zu sehen.';

  @override
  String get invitationsLinkUnavailable =>
      'Der Link dieses Piloten kann gerade nicht angezeigt werden. Erzeuge ihn neu, um einen neuen zu erhalten.';

  @override
  String get invitationsLinkUncertain =>
      'Der Link dieses Piloten wurde möglicherweise gerade ersetzt. Erzeuge ihn erneut, um den aktuellen zu erhalten.';

  @override
  String get invitationsLoadFailed =>
      'Die Einladungen konnten nicht geladen werden. Prüfen Sie die Verbindung und versuchen Sie es erneut.';

  @override
  String get invitationsLoading => 'Einladungen werden geladen…';

  @override
  String get invitationsMenu => 'Einladungen';

  @override
  String get invitationsMenuSend => 'Einladungen senden';

  @override
  String invitationsMenuSendCount(int count) {
    return 'Einladungen senden ($count)';
  }

  @override
  String get invitationsNoLinkYet =>
      'Dieser Pilot hat noch keine Einladung. Senden Sie zuerst eine.';

  @override
  String get invitationsNoPilots =>
      'Fügen Sie Piloten zum Wettbewerb hinzu, um Einladungen zu senden.';

  @override
  String get invitationsNotReady => 'Einladungen werden noch geladen.';

  @override
  String get invitationsOffline =>
      'Sie sind offline, daher können Einladungen jetzt nicht gesendet werden.';

  @override
  String get invitationsOnlyPilots =>
      'Nur Piloten und Helfer erhalten Einladungen.';

  @override
  String get invitationsOpenCards => 'Pilotenkarten öffnen';

  @override
  String get invitationsRegenerateBody =>
      'Der alte Link funktioniert sofort nicht mehr, ebenso jeder QR-Code und jede E-Mail, die ihn enthält; wer ihn benutzt, wird aus der Selbstwertung abgemeldet. Ein neuer Link wird erstellt, aber nicht per E-Mail verschickt. Verschicke ihn mit „Einladungen senden“ und drucke die Pilotenkarte neu, falls du sie gedruckt hast.';

  @override
  String get invitationsRegenerateConfirm => 'Neu erzeugen';

  @override
  String invitationsRegenerateConflictNotLoadedSnack(String name) {
    return 'Der Link von $name wurde gerade von jemand anderem geändert, daher wurde hier nichts ersetzt. Die Liste konnte nicht neu geladen werden; lade die Seite neu, um den aktuellen Link zu sehen.';
  }

  @override
  String invitationsRegenerateConflictSnack(String name) {
    return 'Der Link von $name wurde gerade von jemand anderem geändert, daher wurde hier nichts ersetzt. Die Liste zeigt jetzt den aktuellen Link.';
  }

  @override
  String get invitationsRegenerateFailedSnack =>
      'Der Link konnte nicht neu erzeugt werden. Der alte Link funktioniert weiterhin. Versuche es erneut.';

  @override
  String invitationsRegenerateTitle(String name) {
    return 'Link für $name neu erzeugen?';
  }

  @override
  String invitationsRegenerateUncertainSnack(String name) {
    return 'Für $name kam keine Antwort. Der Link wurde möglicherweise schon ersetzt, der alte funktioniert also eventuell nicht mehr. Wähle erneut „Neu erzeugen“, um den aktuellen Link zu erhalten.';
  }

  @override
  String invitationsRegeneratedNotLoadedSnack(String name) {
    return 'Neuer Link für $name erstellt, aber die Liste konnte nicht neu geladen werden. Lade die Seite neu, um ihn zu sehen. Der alte Link funktioniert nicht mehr.';
  }

  @override
  String invitationsRegeneratedSnack(String name) {
    return 'Neuer Link für $name erstellt. Der alte Link funktioniert nicht mehr. Verschicke den neuen mit „Einladungen senden“.';
  }

  @override
  String get invitationsResultClose => 'Schließen';

  @override
  String get invitationsResultLead =>
      'Die Links und QR-Codes sind bereit. Kopieren Sie die Links dieser Piloten oder drucken Sie ihre Karten, um sie auszuhändigen.';

  @override
  String get invitationsResultLimit =>
      'Stündliches E-Mail-Limit erreicht. Später erneut senden';

  @override
  String get invitationsResultNoAddress => 'Keine E-Mail-Adresse vorhanden';

  @override
  String get invitationsResultNotSent => 'E-Mail nicht gesendet';

  @override
  String get invitationsResultServiceDown =>
      'Die E-Mail konnte gerade nicht gesendet werden, daher wurde niemand per E-Mail kontaktiert. Die Links und QR-Codes sind bereit: Kopieren Sie sie oder drucken Sie die Karten, oder senden Sie später erneut.';

  @override
  String get invitationsResultTitle =>
      'Einige Piloten wurden nicht per E-Mail kontaktiert';

  @override
  String get invitationsResultUnknown => 'Möglicherweise gesendet oder nicht';

  @override
  String invitationsResultUnnamed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Piloten, deren Namen nicht geladen werden konnten',
      one: '1 Pilot, dessen Name nicht geladen werden konnte',
    );
    return '$_temp0';
  }

  @override
  String get invitationsSectionTitle => 'Piloteneinladungen';

  @override
  String get invitationsSelectOne =>
      'Wählen Sie einen Piloten aus, um einen Link zu kopieren.';

  @override
  String get invitationsSelectPilots =>
      'Wählen Sie Piloten aus, um Einladungen zu senden.';

  @override
  String invitationsSendAgainNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count dieser Piloten wurden zuvor per E-Mail kontaktiert und werden erneut per E-Mail kontaktiert.',
      one: '1 dieser Piloten wurde zuvor per E-Mail kontaktiert und wird erneut per E-Mail kontaktiert.',
    );
    return '$_temp0';
  }

  @override
  String get invitationsSendEmailNote =>
      'Piloten mit einer hinterlegten E-Mail-Adresse erhalten ihren Link von der Benachrichtigungsadresse per E-Mail. Antworten an diese Adresse werden nicht gelesen. Der Link und der QR-Code funktionieren unabhängig davon, was mit der E-Mail passiert.';

  @override
  String get invitationsSendFailedSnack =>
      'Die Einladungen konnten nicht erstellt werden. Es wurde nichts gesendet. Versuchen Sie es erneut.';

  @override
  String invitationsSendMissing(int count) {
    return 'Einladungen senden ($count)';
  }

  @override
  String get invitationsSendNamesTitle => 'Senden an';

  @override
  String invitationsSentNoAddressNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Piloten haben keine hinterlegte E-Mail-Adresse.',
      one: '1 Pilot hat keine hinterlegte E-Mail-Adresse.',
    );
    return ' $_temp0';
  }

  @override
  String get invitationsSentNotLoadedSnack =>
      'Die Einladungen wurden erstellt, konnten aber nicht zurückgeladen werden. Laden Sie die Seite neu, um sie zu sehen.';

  @override
  String invitationsSentSnack(int count, int emailed) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einladungen gesendet',
      one: '1 Einladung gesendet',
    );
    String _temp1 = intl.Intl.pluralLogic(
      emailed,
      locale: localeName,
      other: '$emailed Piloten per E-Mail kontaktiert.',
      one: '1 Pilot per E-Mail kontaktiert.',
      zero: 'Niemand wurde per E-Mail kontaktiert.',
    );
    return '$_temp0. $_temp1';
  }

  @override
  String invitationsSentUnconfirmedSnack(int count, int emailed, int unknown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einladungen gesendet',
      one: '1 Einladung gesendet',
    );
    return '$_temp0. $emailed bestätigte E-Mails, $unknown nicht bestätigt: Sie wurden möglicherweise per E-Mail kontaktiert oder nicht, prüfen Sie daher vor dem erneuten Senden.';
  }

  @override
  String get invitationsServerUnreachable =>
      'Der Server kann nicht erreicht werden, daher können die Einladungen derzeit nicht gesendet werden.';

  @override
  String get landingCheckingSignIn => 'Anmeldung wird überprüft…';

  @override
  String get landingContinue => 'Fortfahren';

  @override
  String get landingContinueOffline => 'Offline fortsetzen';

  @override
  String get landingCreateAccount => 'Konto erstellen';

  @override
  String get landingEditorAddEntry => 'Eintrag hinzufügen';

  @override
  String get landingEditorCancel => 'Abbrechen';

  @override
  String get landingEditorEntries => 'Einträge';

  @override
  String get landingEditorEntryLabel => 'Bezeichnung';

  @override
  String get landingEditorEntryPoints => 'Punkte';

  @override
  String get landingEditorName => 'Name';

  @override
  String landingEditorRemoveEntry(int n) {
    return 'Eintrag $n entfernen';
  }

  @override
  String get landingEditorSave => 'Speichern';

  @override
  String get landingEditorUnitLabel => 'Was die Schlüssel bedeuten';

  @override
  String get landingHelp => 'Hilfe';

  @override
  String get landingOfflineNote =>
      'Offline-Wettbewerbe bleiben auf diesem Gerät, es sei denn, Sie veröffentlichen sie oder melden sich an, um die Synchronisierung zu aktivieren.';

  @override
  String get landingOpenExternalCancel => 'Abbrechen';

  @override
  String landingOpenExternalContent(String label) {
    return 'Sie sind dabei, Soar Score zu verlassen und \"$label\" in einem neuen Browser-Tab zu öffnen. Unspeicherte lokale Arbeit ist nicht betroffen.';
  }

  @override
  String landingOpenExternalFailed(String label) {
    return '\"$label\" konnte nicht geöffnet werden.';
  }

  @override
  String get landingOpenExternalOpen => 'Öffnen';

  @override
  String get landingOpenExternalTitle => 'Externe Seite wird geöffnet';

  @override
  String get landingPickerCreateTable => 'Tabelle in Landungen erstellen';

  @override
  String get landingPickerCurrent => 'Aktuell';

  @override
  String get landingPickerNote =>
      'Jede Tabelle funktioniert für jede Disziplin. Stellen Sie sicher, dass die Einheit mit der Messmethode Ihrer Wertrichter übereinstimmt.';

  @override
  String get landingPickerPreview => 'Vorschau';

  @override
  String get landingPickerProfileDefault => 'Profilstandard';

  @override
  String get landingPickerTitle => 'Landungstabelle auswählen';

  @override
  String get landingPickerUse => 'Diese Tabelle verwenden';

  @override
  String get landingPublicSite => 'Öffentliche Wettbewerbsseite';

  @override
  String get landingRetry => 'Erneut versuchen';

  @override
  String get landingSignIn => 'Anmelden';

  @override
  String get landingSignInUnavailable => 'Anmeldung nicht verfügbar';

  @override
  String landingSignInUnavailableDetail(String error) {
    return 'Der Identitätsanbieter ist derzeit nicht erreichbar: $error.';
  }

  @override
  String get landingSignOut => 'Abmelden';

  @override
  String landingSignedInAs(String name) {
    return 'Angemeldet als $name';
  }

  @override
  String get landingTagline =>
      'Verwalten und bewerten Sie RC-Segelflugwettbewerbe.';

  @override
  String get landingsBackToLandings => 'Zurück zu Landungen';

  @override
  String landingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tabellen',
      one: '1 Tabelle',
    );
    return '$_temp0';
  }

  @override
  String get landingsCreateCopy => 'Kopie erstellen';

  @override
  String get landingsDeleteCancel => 'Abbrechen';

  @override
  String get landingsDeleteConfirm => 'Löschen';

  @override
  String landingsDeleteConfirmContent(String name) {
    return '$name wird entfernt.';
  }

  @override
  String get landingsDeleteConfirmTitle => 'Landungstabelle löschen?';

  @override
  String landingsDeleteTooltip(String name) {
    return '$name löschen';
  }

  @override
  String get landingsEmpty => 'Noch keine Landungstabellen.';

  @override
  String landingsEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
    );
    return '$_temp0';
  }

  @override
  String get landingsLabelHeading => 'Bezeichnung';

  @override
  String get landingsLoadFailed =>
      'Landungstabellen konnten nicht geladen werden.';

  @override
  String get landingsLoading => 'Landungstabellen werden geladen';

  @override
  String get landingsLockedInUse =>
      'Gesperrt: Ein Wettbewerb verwendet diese Tabelle, daher kann sie nicht gelöscht werden.';

  @override
  String landingsLockedNote(String reason) {
    return '$reason Eine Tabelle wird nie geändert; erstellen Sie eine Kopie, um eine andere zu erstellen.';
  }

  @override
  String get landingsLockedSystem =>
      'Systemtabellen sind schreibgeschützt und können nicht entfernt werden.';

  @override
  String get landingsPointsHeading => 'Punkte';

  @override
  String get landingsSystem => 'System';

  @override
  String get landingsTitle => 'Landungen';

  @override
  String get landingsUnitFeet => 'Fuß';

  @override
  String get landingsUnitMeters => 'Meter';

  @override
  String get landingsUnitPoints => 'Punkte';

  @override
  String get landingsYours => 'Ihre';

  @override
  String get lifecycleCompleted => 'Abgeschlossen';

  @override
  String get lifecycleConfiguring => 'Wird konfiguriert';

  @override
  String get lifecycleCreated => 'Erstellt';

  @override
  String get lifecycleReady => 'Bereit';

  @override
  String get lifecycleRunning => 'Läuft';

  @override
  String get localeDe => 'Deutsch';

  @override
  String get localeDescription =>
      'Legt die Sprache und die Darstellung von Daten und Zahlen fest. Dies folgt Ihrem Konto.';

  @override
  String get localeDevice => 'Sprache dieses Geräts verwenden';

  @override
  String get localeEnUs => 'Englisch (Vereinigte Staaten)';

  @override
  String get localeEs => 'Spanisch';

  @override
  String get localeFr => 'Französisch';

  @override
  String get localeHeading => 'Sprache und Formate';

  @override
  String get localeIt => 'Italienisch';

  @override
  String get localeLabel => 'Sprache und Format';

  @override
  String get localeSaveFailed =>
      'Die Sprache konnte nicht gespeichert werden. Sie gilt, bis Sie die App schließen.';

  @override
  String get matrixActionLocked =>
      'Verwaltung ist gesperrt. Entsperren Sie den Wettbewerb, um Runden hinzuzufügen oder neu auszulosen.';

  @override
  String get matrixActionNotEditable =>
      'Runden können von der ersten Auslosung bis zur Abschluss des Wettbewerbs hinzugefügt oder neu ausgelost werden.';

  @override
  String get matrixActionReload =>
      'Laden Sie den Wettbewerb vor dem Auslosen neu.';

  @override
  String get matrixAddAction => 'Runden hinzufügen';

  @override
  String get matrixAddActionBusy => 'Runden werden hinzugefügt…';

  @override
  String get matrixAddConfirmTitle => 'Runden hinzufügen?';

  @override
  String matrixAddIntro(int last) {
    return 'Die neuen Runden folgen auf Runde $last. Piloten, die sich bereits begegnet sind, werden wie bei der ersten Auslosung getrennt, und die Fairness-Zusammenfassung zählt jede Runde. Ausgeschiedene Piloten werden nicht ausgelost.';
  }

  @override
  String get matrixAddRoundsButton => 'Runden hinzufügen';

  @override
  String matrixAddRoundsNote(String span) {
    return 'Lost $span aus.';
  }

  @override
  String get matrixAddTitle => 'Runden hinzufügen';

  @override
  String get matrixAdditionalChosenHelp =>
      'Fügt für jedes angekreuzte Element eine Spalte hinzu';

  @override
  String get matrixAdditionalDefaultHelp =>
      'Spalten für Verein, FAI-ID und nationale ID';

  @override
  String get matrixAdditionalInfo => 'Zusätzliche Piloteninformationen';

  @override
  String get matrixAdditionalKept =>
      'Wurde beibehalten. Sie gelten wieder, wenn der Kompaktmodus deaktiviert ist.';

  @override
  String get matrixAdditionalUnavailable => 'Im Kompaktmodus nicht verfügbar';

  @override
  String get matrixAdvancedSaveFailed =>
      'Die Abschnittsauswahl konnte nicht gespeichert werden. Sie gilt, bis Sie die App schließen.';

  @override
  String get matrixAdvancedSubtitle =>
      'Zufälliger Seed, Versuche pro Runde, Seed-Anzahl';

  @override
  String get matrixAdvancedTitle => 'Erweitert';

  @override
  String get matrixAllTeams => 'Alle Teams';

  @override
  String get matrixAttemptsHelp =>
      'Gruppierungen, die der Server für jede Runde versucht. Mehr Versuche können die Fairness verbessern.';

  @override
  String get matrixAttemptsLabel => 'Versuche pro Runde';

  @override
  String get matrixBackToBackLabel => 'Direkt aufeinanderfolgende Flüge';

  @override
  String get matrixBackToBackOffNote =>
      'Kein Pilot fliegt die letzte Gruppe einer Runde und die erste Gruppe der nächsten.';

  @override
  String get matrixBackToMatrix => 'Zurück zur Matrix';

  @override
  String get matrixChange => 'Ändern';

  @override
  String matrixChangeInConfig(String label) {
    return '$label in der Konfiguration ändern';
  }

  @override
  String get matrixClearHighlight => 'Hervorhebung löschen (Esc)';

  @override
  String get matrixClearSearch => 'Suche löschen';

  @override
  String get matrixClearTeamFilter => 'Teamfilter löschen';

  @override
  String get matrixClub => 'Verein';

  @override
  String get matrixColumns => 'Spalten';

  @override
  String get matrixCompactHelp => 'Zwei Spalten pro Seite, 9-pt-Text';

  @override
  String get matrixCompactMode => 'Kompaktmodus';

  @override
  String get matrixConfigChangedBanner =>
      'Konfiguration seit dieser Auslosung geändert';

  @override
  String get matrixConfigFromTitle => 'Aus der Wettkampfkonfiguration';

  @override
  String get matrixConfigReadOnlyNote =>
      'Hier nur lesbar. Ändern Sie diese in der Konfiguration.';

  @override
  String get matrixConfigRevisionLabel => 'Konfigurationsrevision';

  @override
  String get matrixConfirmAddNote =>
      'Runden können später erneut hinzugefügt werden. Die neuen Runden können neu ausgelost werden, bis sie Bewertungen haben.';

  @override
  String matrixConfirmAdds(String span) {
    return 'Fügt $span hinzu';
  }

  @override
  String get matrixConfirmCancel => 'Abbrechen';

  @override
  String matrixConfirmConfiguration(String revision) {
    return 'Konfigurationsrevision $revision';
  }

  @override
  String matrixConfirmGroups(int groups, String sizes) {
    return '$groups Gruppen pro Runde ($sizes Piloten)';
  }

  @override
  String matrixConfirmPilots(int count) {
    return '$count bewertende Piloten';
  }

  @override
  String get matrixConfirmRedrawNote =>
      'Die ersetzten Runden können nicht wiederhergestellt werden. Runden mit Bewertungen werden nicht berührt.';

  @override
  String matrixConfirmReplaces(String span) {
    return 'Lost $span neu aus';
  }

  @override
  String matrixConfirmRevision(int revision) {
    return 'Aktuelle Matrixrevision $revision';
  }

  @override
  String get matrixConflictFirstBody =>
      'Für diesen Wettbewerb wurde bereits eine Matrix ausgelost oder der Wettbewerb kann nicht mehr ausgelost werden. Laden Sie neu, um den aktuellen Stand zu sehen. Ihre Werte bleiben bis zum Neuladen erhalten.';

  @override
  String get matrixConflictTitle =>
      'Dieser Wettbewerb wurde auf dem Server geändert';

  @override
  String get matrixContestSavedBody =>
      'Die Matrix ist noch nicht ausgelost. Prüfen Sie die Werte unten und losen Sie sie hier aus.';

  @override
  String get matrixContestSavedTitle => 'Ihr Wettbewerb ist gespeichert';

  @override
  String get matrixContinued => ' (Fortsetzung)';

  @override
  String get matrixCopySeedTooltip => 'Zufälligen Seed kopieren';

  @override
  String get matrixDetailAlgorithm => 'Algorithmus';

  @override
  String get matrixDetailConfigurationRevision => 'Konfigurationsrevision';

  @override
  String get matrixDetailDrawn => 'Ausgelost';

  @override
  String get matrixDetailMatrixRevision => 'Matrixrevision';

  @override
  String get matrixDetailRandomSeed => 'Zufallszahl';

  @override
  String matrixDistinctOf(int distinct, int total) {
    return '$distinct von $total';
  }

  @override
  String get matrixDrawAction => 'Matrix auslosen';

  @override
  String get matrixDrawActionBusy => 'Matrix wird ausgelost…';

  @override
  String get matrixDrawConfirmAction => 'Matrix auslosen';

  @override
  String matrixDrawConfirmGroups(int groups, String sizes) {
    return '$groups Gruppen pro Runde ($sizes Piloten)';
  }

  @override
  String get matrixDrawConfirmNumbers =>
      'Die Pilotennummern des Wettbewerbs werden durch diese Auslosung zugewiesen.';

  @override
  String matrixDrawConfirmRounds(int count, String rounds) {
    return '$count$rounds';
  }

  @override
  String get matrixDrawConfirmRoundsWord => 'Runden';

  @override
  String get matrixDrawConfirmSeededRounds => 'Vorrunden mit Seed';

  @override
  String get matrixDrawConfirmTitle => 'Matrix auslosen?';

  @override
  String get matrixDrawConfirmWarning =>
      'Die Matrix kann nicht rückgängig gemacht werden. Unbewertete Runden können danach neu ausgelost werden.';

  @override
  String get matrixDrawDetails => 'Auslosungsdetails';

  @override
  String get matrixDrawFirstTitle => 'Erste Matrix auslosen';

  @override
  String get matrixDrawn => 'Matrix ausgelost.';

  @override
  String matrixDriftBanner(String differences) {
    return '$differences Die Matrix wurde nicht geändert. Lossen Sie die unbewerteten Runden neu aus, um diese Änderungen anzuwenden; Runden mit Bewertungen behalten ihre Auslosung.';
  }

  @override
  String matrixDriftBannerBlocked(String differences, String reason) {
    return '$differences Die Matrix wurde nicht geändert. $reason';
  }

  @override
  String matrixDropSemantics(int dropNumber) {
    return 'Verwerfung $dropNumber beginnt nach dieser Runde';
  }

  @override
  String matrixDropTooltip(int dropNumber) {
    return '$dropNumber wird verworfen: Die niedrigste Rundebewertung wird verworfen, sobald diese Runde abgeschlossen ist';
  }

  @override
  String get matrixEdited => 'Bearbeitet';

  @override
  String get matrixErrorsKept =>
      'Ihre Werte werden beibehalten. Es wurde nichts ausgelost.';

  @override
  String get matrixExactlyOnce =>
      'Jeder bewertende Pilot erscheint genau einmal in dieser Runde';

  @override
  String get matrixFaiId => 'FAI-ID';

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
    return '$unmet unbegegnete Paare · max. $maxRepeats× · MAD $mad';
  }

  @override
  String get matrixFairnessPairsTitle =>
      'Pilotenpaare nach Anzahl der Begegnungen';

  @override
  String get matrixFairnessScale =>
      '0% ist der Durchschnitt zufälliger Auslosungen, 100% ist das bestmögliche.';

  @override
  String get matrixFairnessScore => 'FAIRNESS-SCORE';

  @override
  String get matrixFindName => 'Piloten nach Name suchen';

  @override
  String get matrixFindNameOrNumber => 'Piloten nach Name oder Nummer suchen';

  @override
  String matrixFixFields(int count, String plural) {
    return '$count Feld$plural vor dem Auslosen korrigieren';
  }

  @override
  String matrixGridCellSemantics(int round, String group, int count) {
    return 'Runde $round, Gruppe $group, $count Piloten';
  }

  @override
  String get matrixGridGroups => 'Gruppen';

  @override
  String get matrixGridLabel => 'Matrixraster, scrollt in beide Richtungen';

  @override
  String matrixGridPilots(int count) {
    return '$count Piloten';
  }

  @override
  String matrixGridUpToPilots(int count) {
    return 'bis zu $count Piloten';
  }

  @override
  String matrixGroupLabel(String letter) {
    return 'Gruppe $letter';
  }

  @override
  String matrixGroupMinimum(int min, String team) {
    return 'Mindestens $min Gruppen. Team-Schutz trennt Teamkollegen, und das größte Team$team hat $min bewertende Piloten.';
  }

  @override
  String matrixGroupPilots(int count, String plural) {
    return '$count Pilot$plural';
  }

  @override
  String matrixGroupRow(String label) {
    return 'Gruppe $label';
  }

  @override
  String matrixGroupSeeded(int rounds) {
    return 'Geseedete Mann gegen Mann: Es werden nur die $rounds Vorrunden ausgelost. Die geseedeten Runden werden später aus den Vorrundenergebnissen ausgelost.';
  }

  @override
  String matrixGroupSize(int size, String word) {
    return '$size$word';
  }

  @override
  String get matrixGroupSizesEnter =>
      'Geben Sie Gruppen pro Runde ein, um die Gruppengrößen zu sehen.';

  @override
  String get matrixGroupSizesMore => 'Mehr Gruppen als bewertende Piloten';

  @override
  String matrixGroupSizesTitle(
    int groups,
    String groupsPlural,
    String sizes,
    String pilotsPlural,
  ) {
    return '$groups Gruppe$groupsPlural: $sizes Pilot$pilotsPlural';
  }

  @override
  String matrixGroupsErrorLabel(String error) {
    return 'Gruppen pro Runde: $error';
  }

  @override
  String matrixGroupsFromRound(int round) {
    return 'Aus Runde $round der aktuellen Matrix.';
  }

  @override
  String get matrixGroupsLabel => 'Gruppen pro Runde';

  @override
  String matrixGroupsText(int count) {
    return '$count Gruppen pro Runde';
  }

  @override
  String get matrixHideSummary => 'Zusammenfassung ausblenden';

  @override
  String get matrixJumpFirst => 'Zum ersten springen';

  @override
  String get matrixLaneModeLabel => 'Bahnmodus';

  @override
  String get matrixLaneNone => 'Keine';

  @override
  String get matrixLaneNoneNote => 'Piloten erhalten keine Bahnen.';

  @override
  String get matrixLaneRandom => 'Zufällig';

  @override
  String get matrixLaneRandomNote =>
      'Jeder Pilot erhält in jeder Gruppe eine Bahn.';

  @override
  String get matrixLaneUniformityLabel => 'Bahn-Uniformität';

  @override
  String get matrixLaneUniformitySub =>
      'Verteilung der Bahnnutzung, niedriger ist gleichmäßiger; Bahnen sind zufällig innerhalb jeder Gruppe';

  @override
  String matrixLiveMatches(int count) {
    return '$count Piloten entsprechen.';
  }

  @override
  String get matrixLiveNoMatches => 'Keine Piloten entsprechen.';

  @override
  String matrixLiveSelected(String name, int rounds) {
    return '$name in $rounds Runden hervorgehoben. Gegner-Panel geöffnet.';
  }

  @override
  String matrixLiveTeamFilter(String name, int count) {
    return 'Zeige nur $name: $count Piloten in jeder Runde.';
  }

  @override
  String get matrixLoadFailed => 'Die Matrix konnte nicht geladen werden.';

  @override
  String get matrixLoading => 'Matrix wird geladen…';

  @override
  String get matrixLoadingLabel => 'Matrix wird geladen';

  @override
  String get matrixMaxRepeatsLabel => 'Max. Wiederholungen';

  @override
  String get matrixMaxRepeatsSub => 'meiste Begegnungen eines Paares';

  @override
  String matrixMeanAbsDeviation(String value) {
    return 'Mittlere absolute Abweichung $value';
  }

  @override
  String get matrixMeetsAll =>
      'Begegnet jedem anderen Piloten mindestens einmal.';

  @override
  String matrixMoveBlockAlready(int round) {
    return 'Der Pilot fliegt bereits in dieser Gruppe in Runde $round.';
  }

  @override
  String get matrixMoveBlockCurrent =>
      'Der Pilot fliegt derzeit in dieser Gruppe.';

  @override
  String get matrixMoveBlockGroupLocked =>
      'Diese Gruppe ist gesperrt. Entsperren Sie zuerst die Gruppe.';

  @override
  String get matrixMoveBlockRoundLocked =>
      'Diese Runde ist gesperrt. Entsperren Sie zuerst die Runde.';

  @override
  String get matrixMoveBlockTeam =>
      'Team-Schutz ist aktiv und ein Teamkollege fliegt in dieser Gruppe.';

  @override
  String get matrixMoveCancel => 'Abbrechen';

  @override
  String get matrixMoveChanged =>
      'Die Matrix oder der Wettbewerb hat sich seit dem Laden dieser Seite geändert. Es wurde nichts verschoben. Laden Sie neu, um die aktuelle Matrix zu sehen.';

  @override
  String get matrixMoveChecking => 'Bewertungen werden geprüft…';

  @override
  String get matrixMoveConfirm => 'Piloten verschieben';

  @override
  String get matrixMoveConfirmDiscard => 'Bewertung verwerfen und verschieben';

  @override
  String matrixMoveFrom(int round, String group) {
    return 'Fliegt derzeit Runde $round, Gruppe $group.';
  }

  @override
  String matrixMoveFromLane(int round, String group, int lane) {
    return 'Fliegt derzeit Runde $round, Gruppe $group, Bahn $lane.';
  }

  @override
  String get matrixMoveGroupHeading => 'Verschieben in Gruppe';

  @override
  String matrixMoveGroupLabel(String group) {
    return 'Gruppe $group';
  }

  @override
  String get matrixMoveGroupRequired =>
      'Wählen Sie eine Gruppe, in die der Pilot verschoben werden soll.';

  @override
  String get matrixMoveLane => 'Bahn';

  @override
  String matrixMoveLaneFree(int lane) {
    return 'Bahn $lane';
  }

  @override
  String get matrixMoveLaneRequired => 'Wählen Sie eine Bahn.';

  @override
  String matrixMoveLaneTaken(int lane, String name) {
    return 'Bahn $lane, belegt von $name';
  }

  @override
  String get matrixMoveLocked =>
      'Verwaltung ist gesperrt. Entsperren Sie den Wettbewerb, um einen Piloten zu verschieben.';

  @override
  String get matrixMoveMenu => 'Verschieben';

  @override
  String get matrixMoveNetwork =>
      'Soar Score kann den Server nicht erreichen. Es wurde nichts verschoben. Versuchen Sie es erneut.';

  @override
  String get matrixMoveNotEditable =>
      'Piloten können verschoben werden, sobald die Matrix ausgelost ist und bis der Wettbewerb abgeschlossen ist.';

  @override
  String get matrixMoveNotIdeal => 'Nicht ideal';

  @override
  String get matrixMoveReasonHasScores =>
      'Piloten in dieser Gruppe haben bereits Bewertungen.';

  @override
  String get matrixMoveReasonHelp =>
      'Pflichtfeld. Wird mit dem Verschieben in der Historie gespeichert.';

  @override
  String get matrixMoveReasonLabel => 'Grund';

  @override
  String get matrixMoveReasonRequired => 'Geben Sie einen Grund an.';

  @override
  String get matrixMoveReasonRoundCompleted =>
      'Diese Runde scheint abgeschlossen zu sein.';

  @override
  String get matrixMoveReasonTeammate =>
      'Ein Teamkollege fliegt in dieser Gruppe.';

  @override
  String get matrixMoveRecommended => 'Empfohlen';

  @override
  String get matrixMoveReload => 'Neu laden';

  @override
  String get matrixMoveRound => 'Runde';

  @override
  String matrixMoveRoundOption(int round) {
    return 'Runde $round';
  }

  @override
  String get matrixMoveScoredWarning =>
      'Dieser Flug hat eine Bewertung. Das Verschieben des Piloten verwirft sie: Die Bewertung bleibt in der Historie als Zurücksetzung und zählt nicht mehr. Dies ist nicht der Standardweg, um einen Flug zu korrigieren, daher prüfen Sie, ob Sie dies wirklich möchten, bevor Sie fortfahren.';

  @override
  String matrixMoveScoresFailed(String error) {
    return 'Die Bewertungen konnten nicht geprüft werden, daher wurde der Pilot nicht verschoben. $error';
  }

  @override
  String get matrixMoveSourceGroupLocked =>
      'Die Gruppe des Piloten ist gesperrt. Entsperren Sie die Gruppe, bevor Sie den Piloten verschieben.';

  @override
  String get matrixMoveSourceRetired =>
      'Dieser Pilot ist ausgeschieden und kann nicht verschoben werden.';

  @override
  String get matrixMoveSourceScoreLocked =>
      'Die Bewertung des Piloten ist gesperrt. Entsperren Sie die Bewertung, bevor Sie den Piloten verschieben.';

  @override
  String matrixMoveTitle(String name) {
    return '$name verschieben';
  }

  @override
  String get matrixMoveWorking => 'Wird verschoben…';

  @override
  String get matrixMovedHeading => 'Verschiebungen';

  @override
  String get matrixMovedLabel => 'Verschoben';

  @override
  String matrixMovedLine(int round, String reason) {
    return 'Runde $round: $reason';
  }

  @override
  String get matrixNationalId => 'Nationale ID';

  @override
  String get matrixNeedsAttention => 'Benötigt Aufmerksamkeit';

  @override
  String get matrixNetworkFirstBody =>
      'Die Matrix wurde nicht ausgelost und die Seite hat sich nicht geändert. Ihre Werte werden beibehalten.';

  @override
  String get matrixNetworkTitle => 'Server konnte nicht erreicht werden';

  @override
  String matrixNeverMeets(int count) {
    return 'Begegnet nie ($count)';
  }

  @override
  String matrixNoGroupWith(String name) {
    return 'Piloten in keiner Gruppe mit $name.';
  }

  @override
  String get matrixNoMatrixIntro =>
      'Für diesen Wettbewerb wurde noch keine Flugmatrix ausgelost. Lossen Sie hier die erste Matrix aus; danach können Sie Runden hinzufügen und die Runden ohne Bewertungen neu auslosen.';

  @override
  String get matrixNoMatrixTitle => 'Noch keine Matrix ausgelost';

  @override
  String matrixNoPilotMatches(String query) {
    return 'Keine Piloten entsprechen „$query“';
  }

  @override
  String get matrixNoTeam => 'Kein Team';

  @override
  String matrixNonFlyingExcluded(int count, String plural) {
    return '$count nicht fliegende Teilnehmer$plural ausgeschlossen.';
  }

  @override
  String matrixNoteEdited(int configured) {
    return 'Weicht vom vorgeschlagenen Wert ($configured) ab. Eine Änderung hier ändert die Wettkampfkonfiguration nicht.';
  }

  @override
  String matrixNoteFrom(String source, String text) {
    return 'Von $source: $text';
  }

  @override
  String get matrixNoteNoValue =>
      'Die Wettkampfkonfiguration hat keinen Wert. Geben Sie hier einen ein oder setzen Sie ihn in der Konfiguration.';

  @override
  String get matrixOpen => 'Öffnen';

  @override
  String get matrixOpenConfiguration => 'Konfiguration öffnen';

  @override
  String get matrixOpponentOnce => 'einmal';

  @override
  String matrixOpponentTimes(int count) {
    return '$count Mal';
  }

  @override
  String matrixOpponentsCount(int met, int total) {
    return 'Gegner ($met von $total)';
  }

  @override
  String matrixOpponentsOf(String name) {
    return 'Gegner von $name';
  }

  @override
  String get matrixOpponentsSub =>
      'Meiste Begegnungen zuerst. Wiederholungen sind markiert.';

  @override
  String get matrixPilotActions => 'Pilotenaktionen';

  @override
  String matrixPilotMoved(String name) {
    return '$name verschoben.';
  }

  @override
  String matrixPilotNo(String number) {
    return 'Nr. $number';
  }

  @override
  String get matrixPilotsInDrawLabel => 'Piloten in der Auslosung';

  @override
  String matrixPilotsInDrawValue(int count, String plural) {
    return '$count bewertende Pilot$plural';
  }

  @override
  String matrixPilotsMatch(int count, String plural, String es) {
    return '$count Pilot$plural entsprechen$es';
  }

  @override
  String matrixPilotsOnce(int count) {
    return '$count Piloten, jeweils einmal';
  }

  @override
  String matrixPlace(int round, String group) {
    return 'R$round · $group';
  }

  @override
  String matrixPlaceLane(String place, int lane) {
    return '$place · B$lane';
  }

  @override
  String matrixReFlightGroupLabel(String letter, int number) {
    return 'Gruppe $letter, Wiederholung $number';
  }

  @override
  String matrixReFlightGroupName(String letter, int number) {
    return '$letter, Wiederholung $number';
  }

  @override
  String get matrixReasonHint => 'Wird in der Matrixhistorie gespeichert';

  @override
  String get matrixReasonLabel => 'Grund (optional)';

  @override
  String get matrixRedrawAction => 'Runden neu auslosen';

  @override
  String get matrixRedrawActionBusy => 'Runden werden neu ausgelost…';

  @override
  String get matrixRedrawAllScored =>
      'Jede Runde hat Bewertungen, daher gibt es nichts zu neu auslosen.';

  @override
  String get matrixRedrawButton => 'Unbewertete Runden neu auslosen';

  @override
  String get matrixRedrawConfirmTitle => 'Unbewertete Runden neu auslosen?';

  @override
  String matrixRedrawGroupLocked(int round) {
    return 'Eine Gruppe der Runde $round ist gesperrt. Entsperren Sie sie vor dem Neuauslosen.';
  }

  @override
  String matrixRedrawIntro(String span) {
    return 'Ersetzt die unbewerteten $span. Frühere Runden bleiben unverändert und zählen für die Begegnungen. Ausgeschiedene Piloten werden nicht ausgelost. Jedes Neuauslosen verwendet einen neuen zufälligen Seed, es sei denn, Sie setzen einen unter Erweitert.';
  }

  @override
  String matrixRedrawRoundLocked(int round) {
    return 'Runde $round ist gesperrt. Entsperren Sie sie vor dem Neuauslosen.';
  }

  @override
  String matrixRedrawRoundsNote(String span) {
    return 'Lost $span anstelle der unbewerteten Runden aus.';
  }

  @override
  String matrixRedrawRoundsRemoved(String span, String removed) {
    return 'Lost $span aus. $removed werden entfernt.';
  }

  @override
  String get matrixRedrawTitle => 'Unbewertete Runden neu auslosen';

  @override
  String get matrixReload => 'Neu laden';

  @override
  String get matrixReset => 'Zurücksetzen';

  @override
  String matrixResetTo(String value) {
    return 'Zurücksetzen auf $value';
  }

  @override
  String matrixRoundLabel(int round) {
    return 'Runde $round';
  }

  @override
  String matrixRoundLabelNotDrawn(int round) {
    return 'Runde $round · nicht ausgelost';
  }

  @override
  String get matrixRoundLocked => 'Runde gesperrt';

  @override
  String matrixRoundRow(int ordinal) {
    return 'Runde $ordinal';
  }

  @override
  String matrixRoundSpan(int count, int first, int last) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Runden $first bis $last',
      one: 'Runde $first',
    );
    return '$_temp0';
  }

  @override
  String matrixRoundTitle(int round) {
    return 'Runde $round';
  }

  @override
  String get matrixRoundsAdded => 'Runden hinzugefügt.';

  @override
  String get matrixRoundsConflict =>
      'Die Matrix wurde auf dem Server geändert. Laden Sie neu, um den aktuellen Stand zu sehen. Ihre Werte bleiben bis zum Neuladen erhalten.';

  @override
  String get matrixRoundsLabel => 'Anzahl der Runden';

  @override
  String get matrixRoundsNetworkFailure =>
      'Die Matrix wurde nicht geändert und die Seite hat sich nicht geändert. Ihre Werte werden beibehalten.';

  @override
  String get matrixRoundsRedrawn => 'Runden neu ausgelost.';

  @override
  String get matrixRoundsRejected => 'Der Server hat die Matrix nicht geändert';

  @override
  String matrixRoundsText(int count) {
    return '$count Runden';
  }

  @override
  String get matrixRoundsToAdd => 'Runden zum Hinzufügen';

  @override
  String get matrixRoundsToDraw => 'Runden zum Auslosen';

  @override
  String get matrixRowHighlighted => ', hervorgehoben';

  @override
  String matrixRowLane(int lane) {
    return ', Bahn $lane';
  }

  @override
  String matrixRowLaneShort(int lane) {
    return 'B$lane';
  }

  @override
  String get matrixRowMatched => ', Suchtreffer';

  @override
  String get matrixRowNoTeam => 'kein Team';

  @override
  String matrixRowPilot(String number, String name) {
    return 'Pilot $number, $name';
  }

  @override
  String matrixRowRoundGroup(int round, String group) {
    return ', Runde $round, Gruppe $group';
  }

  @override
  String get matrixSeedCopied => 'Zufälliger Seed kopiert.';

  @override
  String get matrixSeedCountHelp =>
      'Unabhängige Starts, die der Server durchführt. Das fairste Ergebnis wird beibehalten.';

  @override
  String get matrixSeedCountLabel => 'Seed-Anzahl';

  @override
  String get matrixSeedHelp =>
      'Derselbe Seed und dieselben Einstellungen ergeben dieselbe Matrix. Leer lassen und der Server wählt einen aus.';

  @override
  String get matrixSeedHint => 'Wähle einen für mich';

  @override
  String get matrixSeedLabel => 'Zufälliger Seed';

  @override
  String get matrixSeededOneRound =>
      'Geseedete Runden werden einzeln ausgelost.';

  @override
  String matrixSeededPrelimNote(int count) {
    return 'Nur die $count Vorrunden werden jetzt ausgelost.';
  }

  @override
  String get matrixSeededRoundsLabel => 'Vorrunden mit Seed';

  @override
  String matrixSeededRoundsText(int count) {
    return '$count Vorrunden mit Seed';
  }

  @override
  String matrixSeededStatusDone(int rounds) {
    return 'Geseedetes Duell: $rounds Vorrunden, alle bewertet. Eine geseedete Runde benötigt auch offizielle Bewertungen und aktuelle Platzierungen; der Server prüft dies beim Auslosen.';
  }

  @override
  String matrixSeededStatusWaiting(int rounds, int missing) {
    return 'Geseedetes Duell: $rounds Vorrunden, $missing Flüge benötigen noch eine Bewertung. Eine geseedete Runde kann ausgelost werden, sobald diese offiziell sind.';
  }

  @override
  String get matrixSelectAgain =>
      'Wählen Sie den Piloten erneut oder drücken Sie Esc zum Löschen.';

  @override
  String get matrixServerPrefix => 'Server: ';

  @override
  String get matrixServerRejected => 'Der Server hat die Auslosung abgelehnt';

  @override
  String get matrixShowAllDrawn => 'Alle ausgelosten Runden anzeigen';

  @override
  String get matrixShowAllRounds => 'Alle Runden anzeigen';

  @override
  String get matrixShowSummary => 'Zusammenfassung anzeigen';

  @override
  String get matrixSourceConfiguration => 'Wettkampfkonfiguration';

  @override
  String get matrixSourceWizard => 'der Assistent für neue Wettbewerbe';

  @override
  String get matrixSummarySaveFailed =>
      'Die Zusammenfassungs-Auswahl konnte nicht gespeichert werden. Sie gilt, bis Sie die App schließen.';

  @override
  String matrixTableLabel(int page) {
    return 'Seite $page';
  }

  @override
  String matrixTableLabelColumn(int page, int column) {
    return 'Seite $page, Spalte $column';
  }

  @override
  String get matrixTasksConfirmList =>
      'Aufgaben, vor der Auslosung gespeichert';

  @override
  String get matrixTasksConfirmStay => 'Diese Aufgaben bleiben';

  @override
  String get matrixTasksContestSaved =>
      'Ihr Wettbewerb und seine Aufgaben sind gespeichert';

  @override
  String matrixTasksGoToRound(int round) {
    return 'Zu Runde $round';
  }

  @override
  String get matrixTasksIntroAdd =>
      'Die Vorschläge und Warnungen berücksichtigen auch die Runden, die bereits in der Matrix sind.';

  @override
  String get matrixTasksIntroDraw =>
      'Die Auslosung entscheidet, wer mit wem fliegt. Die Aufgaben entscheiden, was jede Runde fliegt. Beim Auslosen werden Ihre Aufgaben zuerst gespeichert.';

  @override
  String get matrixTasksIntroRedraw =>
      'Die Gruppen werden neu ausgelost. Die Aufgaben bleiben, und Sie können sie hier weiterhin ändern.';

  @override
  String get matrixTasksKeptAdd =>
      'Ihre Aufgaben sind gespeichert. Die Runden wurden nicht hinzugefügt.';

  @override
  String get matrixTasksKeptCancelled =>
      'Sie haben die Auslosung abgebrochen. Unten ist alles so, wie Sie es verlassen haben.';

  @override
  String get matrixTasksKeptDraw =>
      'Ihre Aufgaben sind gespeichert. Die Matrix wurde nicht ausgelost.';

  @override
  String get matrixTasksKeptFailed =>
      'Unten ist alles so, wie Sie es verlassen haben. Sie können es erneut versuchen.';

  @override
  String get matrixTasksKeptNoAnswer =>
      'Der Server hat nicht geantwortet. Unten ist alles so, wie Sie es verlassen haben. Sie können es erneut versuchen.';

  @override
  String get matrixTasksKeptRedraw =>
      'Ihre Aufgaben sind gespeichert. Die Runden wurden nicht neu ausgelost.';

  @override
  String get matrixTasksLeaveBody =>
      'Die von Ihnen geänderten Aufgaben sind nicht gespeichert und gehen verloren.';

  @override
  String get matrixTasksLeaveDiscard => 'Ohne Speichern verlassen';

  @override
  String get matrixTasksLeaveKeep => 'Weiter bearbeiten';

  @override
  String get matrixTasksLeaveTitle => 'Ohne Speichern der Aufgaben verlassen?';

  @override
  String get matrixTasksNeedRounds =>
      'Geben Sie eine gültige Anzahl von Runden ein, um deren Aufgaben zu wählen.';

  @override
  String matrixTasksNeeded(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die Runden $rounds brauchen eine Aufgabe.',
      one: 'Runde $rounds braucht eine Aufgabe.',
    );
    return '$_temp0';
  }

  @override
  String get matrixTasksNotSaved => 'Ihre Aufgaben wurden nicht gespeichert';

  @override
  String matrixTasksNotSavedBody(String reason) {
    return '$reason Die von Ihnen gewählten Aufgaben bleiben hier erhalten.';
  }

  @override
  String get matrixTasksNotSavedChanged =>
      'Der Wettbewerb wurde auf dem Server geändert. Laden Sie neu, um die neueste Version zu erhalten. Die von Ihnen gewählten Aufgaben bleiben hier erhalten.';

  @override
  String get matrixTasksNotSavedDraw =>
      'Ihre Aufgaben wurden nicht gespeichert, daher wurde nichts ausgelost';

  @override
  String get matrixTasksRemovalFailed =>
      'Die Runden wurden neu ausgelost, aber die Aufgaben der entfernten Runden konnten nicht entfernt werden. Sie werden vorgeschlagen, wenn Sie Runden hinzufügen.';

  @override
  String matrixTasksRemovedDraw(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Speichern oder Auslosen entfernt diese Aufgaben:',
      one: 'Speichern oder Auslosen entfernt diese Aufgabe:',
    );
    return '$_temp0';
  }

  @override
  String get matrixTasksRemovedHint =>
      'Erhöhen Sie die Anzahl der Runden erneut, um dies rückgängig zu machen.';

  @override
  String matrixTasksRemovedRedraw(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die neue Auslosung entfernt diese Runden und ihre Aufgaben:',
      one: 'Die neue Auslosung entfernt diese Runde und ihre Aufgabe:',
    );
    return '$_temp0';
  }

  @override
  String matrixTasksRoundsEdited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die gespeicherten Aufgaben betreffen $count Runden.',
      one: 'Die gespeicherten Aufgaben betreffen 1 Runde.',
    );
    return '$_temp0';
  }

  @override
  String get matrixTasksRoundsEmpty => 'Jede Runde bekommt unten eine Aufgabe.';

  @override
  String matrixTasksRoundsFromTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Runden',
      one: '1 Runde',
    );
    return 'Aus den gespeicherten Aufgaben: $_temp0';
  }

  @override
  String matrixTasksRoundsFull(int max) {
    return 'Dieser Wettbewerb hat bereits $max Runden, mehr sind nicht möglich.';
  }

  @override
  String get matrixTasksSave => 'Aufgaben speichern';

  @override
  String get matrixTasksSavedOnly =>
      'Aufgaben gespeichert. Die Matrix ist noch nicht ausgelost.';

  @override
  String get matrixTasksSaving => 'Aufgaben werden gespeichert …';

  @override
  String get matrixTasksStored => 'Die Aufgaben sind gespeichert';

  @override
  String get matrixTasksUnsaved =>
      'Ihre Änderungen an den Aufgaben sind noch nicht gespeichert';

  @override
  String matrixTeamFilterLabel(String name) {
    return 'Team: $name';
  }

  @override
  String get matrixTeamProtectionNote =>
      'Teamkollegen fliegen nie in derselben Gruppe.';

  @override
  String get matrixTeamProtectionSeededOffNote =>
      'Deaktiviert, da Seed-Reihenfolge aktiv ist.';

  @override
  String get matrixTeamsOutlinedNote =>
      'Teams 13 und höher verwenden umrandete Marker. Ihre Buchstaben bleiben eindeutig.';

  @override
  String get matrixTryAgain => 'Erneut versuchen';

  @override
  String get matrixUnavailableBody =>
      'Soar Score kann den Server nicht erreichen, daher kann die Matrix nicht angezeigt werden. An diesem Wettbewerb hat sich nichts geändert.';

  @override
  String get matrixUnavailableTitle => 'Matrix nicht verfügbar';

  @override
  String get matrixUnmetLabel => 'Unbegegnete Gegner';

  @override
  String get matrixUnmetSub => 'Paare, die sich nie begegnen';

  @override
  String get matrixValueOff => 'Aus';

  @override
  String get matrixValueOn => 'An';

  @override
  String get modelsAddButton => 'Ein Modell hinzufügen';

  @override
  String modelsCellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Modelle',
      one: '1 Modell',
    );
    return '$_temp0';
  }

  @override
  String get modelsCellNone => 'Keine Modelle eingegeben';

  @override
  String get modelsCellNoneTooltip =>
      'Ein Pilot ohne Modell ist in Ordnung. Modelle können jederzeit hinzugefügt werden.';

  @override
  String modelsDetailContestId(String value) {
    return 'Wettbewerb $value';
  }

  @override
  String modelsDetailModelId(String value) {
    return 'ID $value';
  }

  @override
  String get modelsDialogEmpty =>
      'Noch keine Modelle. Der Wettbewerb kann ohne sie fortgesetzt werden.';

  @override
  String modelsDialogTitle(String name) {
    return 'Modelle für $name';
  }

  @override
  String get modelsDone => 'Fertig';

  @override
  String get modelsDuplicate =>
      'Dieser Pilot hat bereits ein Modell mit demselben Namen, Hersteller und ID.';

  @override
  String modelsEditEntry(String model) {
    return '$model bearbeiten';
  }

  @override
  String modelsEditTooltip(String name) {
    return 'Modelle für $name bearbeiten';
  }

  @override
  String get modelsFieldContestId => 'Wettbewerbskennung';

  @override
  String get modelsFieldContestIdHelper =>
      'Von Ihnen für diesen Wettbewerb beantragt, z. B. eine Seriennummer';

  @override
  String get modelsFieldManufacturer => 'Hersteller';

  @override
  String get modelsFieldModelId => 'Modell-ID';

  @override
  String get modelsFieldModelIdHelper =>
      'Die Kennzeichnung, die der Pilot am Modell angebracht hat';

  @override
  String get modelsFieldName => 'Modellname *';

  @override
  String get modelsFormCancel => 'Abbrechen';

  @override
  String get modelsNameRequired => 'Geben Sie einen Modellnamen ein.';

  @override
  String get modelsPickHint => 'Oder geben Sie unten ein neues ein';

  @override
  String get modelsPickLabel => 'Wählen Sie eines ihrer Modelle';

  @override
  String get modelsProfileRetry => 'Erneut versuchen';

  @override
  String get modelsProfileUnavailable =>
      'Ihre gespeicherten Modelle konnten nicht geladen werden. Sie können trotzdem ein Modell eingeben.';

  @override
  String modelsRemoveEntry(String model) {
    return '$model entfernen';
  }

  @override
  String get modelsSaveAdd => 'Modell hinzufügen';

  @override
  String get modelsSaveEdit => 'Modell speichern';

  @override
  String modelsSaveFailed(String error) {
    return 'Das Modell konnte nicht gespeichert werden. $error';
  }

  @override
  String get modelsStale =>
      'Die Modelle dieses Piloten wurden woanders geändert. Schließen Sie dieses Fenster, um sie zu aktualisieren, und versuchen Sie es erneut.';

  @override
  String get panelsDescription =>
      'Panels, die Sie ausblenden oder minimieren (z. B. die Matrixübersicht), bleiben auf diesem Gerät für Ihr Konto in jedem Wettbewerb in diesem Zustand.';

  @override
  String get panelsHeading => 'Panels';

  @override
  String get panelsResetButton =>
      'Panels auf Standardeinstellungen zurücksetzen';

  @override
  String get panelsResetDone =>
      'Die Panels wurden auf die Standardeinstellungen zurückgesetzt.';

  @override
  String get panelsResetSaveFailed =>
      'Der Reset konnte nicht gespeichert werden. Er gilt, bis Sie die App schließen.';

  @override
  String get participantActionCopy => 'Einladungs-URL kopieren';

  @override
  String get participantActionRegenerate => 'Einladungs-URL neu erzeugen';

  @override
  String get participantActionRemove => 'Entfernen';

  @override
  String get participantActionSend => 'Einladung senden';

  @override
  String get participantActions => 'Teilnehmeraktionen';

  @override
  String get participantBulkNothing => 'Noch nichts eingegeben';

  @override
  String get participantBulkSelectionHasFlights =>
      'Die Auswahl enthält einen Piloten mit Flügen.';

  @override
  String get participantClassNone => 'Keine Klasse';

  @override
  String get participantClassNotScored => 'Nicht gewertet';

  @override
  String get participantClassRequired => 'Erforderlich';

  @override
  String participantClassSemantics(String name) {
    return 'Klasse für $name';
  }

  @override
  String get participantColumnClass => 'Klasse *';

  @override
  String get participantColumnEmail => 'E-Mail';

  @override
  String get participantColumnModels => 'Modelle';

  @override
  String get participantColumnName => 'Name';

  @override
  String get participantColumnPilotNo => 'Piloten-Nr.';

  @override
  String get participantColumnRole => 'Rolle';

  @override
  String get participantColumnStatus => 'Status';

  @override
  String get participantColumnTeam => 'Team';

  @override
  String get participantDiscardAndLeave => 'Verwerfen und verlassen';

  @override
  String get participantEditorAddTitle => 'Teilnehmer hinzufügen';

  @override
  String get participantEditorAddToContest => 'Zu Wettbewerb hinzufügen';

  @override
  String participantEditorAddedSnack(String name) {
    return '$name hinzugefügt';
  }

  @override
  String get participantEditorBackToWizard =>
      'Zurück zur Wettbewerbseinstellung';

  @override
  String get participantEditorCancel => 'Abbrechen';

  @override
  String get participantEditorChangeEmail => 'E-Mail ändern';

  @override
  String get participantEditorChooseOption =>
      'Wählen Sie oben eine Option, um fortzufahren.';

  @override
  String get participantEditorClearKept => 'Löschen';

  @override
  String get participantEditorCountry => 'Land';

  @override
  String get participantEditorDiscard => 'Verwerfen';

  @override
  String get participantEditorDiscardAndClose => 'Schließen und verwerfen';

  @override
  String get participantEditorDiscardBody =>
      'Ihre nicht gespeicherten Änderungen gehen verloren.';

  @override
  String get participantEditorDiscardClosing =>
      'Wenn Sie die App schließen, gehen Ihre nicht gespeicherten Änderungen zu diesem Teilnehmer verloren.';

  @override
  String get participantEditorDiscardTitle => 'Änderungen verwerfen?';

  @override
  String participantEditorDuplicateAdds(String name) {
    return 'Fügt $name zu diesem Wettbewerb hinzu. Es wird nichts Neues erstellt und Ihre Eingaben hier werden nicht gespeichert.';
  }

  @override
  String get participantEditorDuplicateCompare =>
      'Vergleichen Sie die beiden und wählen Sie. Die Übereinstimmung unterscheidet nicht zwischen Groß- und Kleinschreibung.';

  @override
  String get participantEditorDuplicateEntered => 'Ihre Eingabe';

  @override
  String get participantEditorDuplicateExisting => 'Bestehender Teilnehmer';

  @override
  String get participantEditorDuplicateLead =>
      'Entscheidung erforderlich. Es wurde nichts gespeichert.';

  @override
  String participantEditorDuplicateNote(String name) {
    return 'Zwei Teilnehmer können keine gemeinsame E-Mail-Adresse haben. Gehen Sie zurück und geben Sie eine andere für $name ein.';
  }

  @override
  String participantEditorDuplicateOpens(String name) {
    return 'Öffnet $name. Es wird nichts Neues erstellt und Ihre Eingaben hier werden nicht gespeichert.';
  }

  @override
  String get participantEditorDuplicateTitle =>
      'Jemand mit dieser E-Mail-Adresse existiert bereits';

  @override
  String participantEditorEmailPrefix(String letter) {
    return 'E-Mail verborgen, beginnt mit $letter';
  }

  @override
  String get participantEditorKeepClubLocation =>
      'Verein und Ort für den nächsten Teilnehmer beibehalten';

  @override
  String get participantEditorKeepClubLocationSub =>
      'Wird von „Speichern und weiteren hinzufügen“ verwendet, sodass eine Reihe von Piloten aus einem Verein sie nur einmal benötigt.';

  @override
  String get participantEditorKeepEditing => 'Weiter bearbeiten';

  @override
  String participantEditorKeptTitle(String name) {
    return 'Verein und Ort wurden von $name übernommen.';
  }

  @override
  String get participantEditorLoadFailedTitle =>
      'Diesen Teilnehmer konnte nicht geladen werden';

  @override
  String get participantEditorLoading => 'Teilnehmer wird geladen';

  @override
  String get participantEditorLoadingText => 'Teilnehmer wird geladen…';

  @override
  String get participantEditorNoClub => 'Kein Verein';

  @override
  String get participantEditorNoLocation => 'Kein Ort';

  @override
  String get participantEditorNoName => 'Kein Name';

  @override
  String get participantEditorReloadLatest => 'Ihre Version neu laden';

  @override
  String get participantEditorResolveConflict =>
      'Lösen Sie den oben genannten Konflikt, um zu speichern.';

  @override
  String get participantEditorReuseDetails =>
      'Details werden in jedem Wettbewerb wiederverwendet, dem Sie sie hinzufügen.';

  @override
  String get participantEditorReviewApply =>
      'Mit diesen Auswahlmöglichkeiten speichern';

  @override
  String get participantEditorReviewBlank => '(leer)';

  @override
  String get participantEditorReviewBody =>
      'Wählen Sie für jedes Feld, das sich unterscheidet, den Wert, der beibehalten werden soll. Felder, die Sie geändert haben, beginnen mit Ihrer Version; Felder, die nur sie geändert haben, beginnen mit ihrer Version.';

  @override
  String get participantEditorReviewReload => 'Ihre Version neu laden';

  @override
  String get participantEditorReviewStart => 'Unterschiede überprüfen';

  @override
  String get participantEditorReviewTheirVersion => 'Ihre Version';

  @override
  String get participantEditorReviewTitle => 'Unterschiede überprüfen';

  @override
  String get participantEditorReviewYourVersion => 'Ihre Version';

  @override
  String get participantEditorSaveAnother =>
      'Speichern und weiteren hinzufügen';

  @override
  String get participantEditorSaveChanges => 'Änderungen speichern';

  @override
  String get participantEditorSaveFailedKept =>
      'Es wurde nichts gespeichert und Ihre Eingaben bleiben erhalten, daher können Sie es sicher erneut versuchen.';

  @override
  String get participantEditorSaveFailedTitle => 'Speichern fehlgeschlagen';

  @override
  String get participantEditorSaveFailedTry => 'Erneut versuchen';

  @override
  String get participantEditorSaving => 'Wird gespeichert…';

  @override
  String participantEditorStaleBody(String fields, String verb) {
    return '$fields$verb wurde woanders geändert. Es wurde nichts gespeichert und Ihre Änderungen bleiben erhalten.';
  }

  @override
  String get participantEditorStaleTitle =>
      'Dieser Teilnehmer wurde seit dem Öffnen woanders geändert.';

  @override
  String participantEditorStorage(String storage) {
    return 'Speicher: $storage';
  }

  @override
  String get participantEditorThisPerson => 'diese Person';

  @override
  String get participantEditorUnsaved => 'Nicht gespeicherte Änderungen';

  @override
  String get participantEditorUseExisting => 'Bestehenden Teilnehmer verwenden';

  @override
  String get participantEditorWas => 'wurde';

  @override
  String get participantEditorWere => 'wurden';

  @override
  String get participantEmailHas => 'Hat E-Mail';

  @override
  String get participantEmailHasExplanation => 'E-Mail im Profil';

  @override
  String get participantEmailNone => 'Keine';

  @override
  String get participantEmailNoneExplanation => 'Keine E-Mail im Profil';

  @override
  String get participantEmailPrivate => 'Privat';

  @override
  String get participantEmailPrivateExplanation =>
      'Diese Person hat nicht erlaubt, dass ihre E-Mail-Adresse angezeigt wird.';

  @override
  String participantLeaveBody(int count, String plural, String action) {
    return 'Sie haben ungespeicherte Änderungen an $count Teilnehmer$plural. $action verwirft sie.';
  }

  @override
  String get participantLeaveClosing => 'App wird geschlossen';

  @override
  String get participantLeaveLeaving => 'Seite wird verlassen';

  @override
  String get participantLeaveTitle =>
      'Mit ungespeicherten Änderungen verlassen?';

  @override
  String get participantLoadFailed =>
      'Die Teilnehmer konnten nicht geladen werden.';

  @override
  String get participantLoading => 'Teilnehmer werden geladen';

  @override
  String get participantNameFlights => 'Hat Flüge';

  @override
  String participantNeeds(String issues) {
    return 'Benötigt $issues';
  }

  @override
  String get participantNoApi => 'Kein API-Client verfügbar.';

  @override
  String get participantReady => 'Bereit';

  @override
  String get participantRemoveHasFlights =>
      'Piloten mit Flügen können nicht entfernt werden.';

  @override
  String get participantRemoveUnavailable =>
      'Teilnehmer können derzeit nicht aus diesem Wettbewerb entfernt werden.';

  @override
  String participantRoleNotAvailable(String role) {
    return '$role (nicht verfügbar: hat Flüge)';
  }

  @override
  String participantRoleSemantics(String name) {
    return 'Rolle für $name';
  }

  @override
  String participantSelect(String name) {
    return '$name auswählen';
  }

  @override
  String get participantSelectAll => 'Alle auswählen';

  @override
  String get participantStatusNonFlying => 'Nicht fliegend';

  @override
  String get participantStay => 'Bleiben';

  @override
  String get participantTeamNone => 'Kein Team';

  @override
  String participantTeamSemantics(String name) {
    return 'Team für $name';
  }

  @override
  String get participantThisContest => 'dieser Wettbewerb';

  @override
  String get participantsBackToParticipants => 'Zurück zu den Teilnehmern';

  @override
  String get participantsCity => 'Stadt';

  @override
  String get participantsClub => 'Verein';

  @override
  String participantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Teilnehmer',
      one: '1 Teilnehmer',
    );
    return '$_temp0';
  }

  @override
  String participantsCountOf(int shown, int total) {
    return '$shown von $total';
  }

  @override
  String get participantsCountry => 'Land';

  @override
  String get participantsDeleteCancel => 'Abbrechen';

  @override
  String get participantsDeleteConfirm => 'Löschen';

  @override
  String participantsDeleteContent(String name) {
    return '$name wird aus Ihrer Teilnehmerliste entfernt.';
  }

  @override
  String get participantsDeleteTitle => 'Teilnehmer löschen?';

  @override
  String participantsDeleteTooltip(String name) {
    return '$name löschen';
  }

  @override
  String get participantsEdit => 'Bearbeiten';

  @override
  String get participantsEmailPrivate =>
      'E-Mail (privat, nur für Zuordnung verwendet)';

  @override
  String get participantsEmpty => 'Noch keine Teilnehmer.';

  @override
  String get participantsEmptyImportHint =>
      'Haben Sie eine Pilotenliste? Importieren Sie sie aus einer CSV-Datei.';

  @override
  String get participantsEmptyText =>
      'Fügen Sie Personen hinzu, die Sie zuvor gespeichert haben, oder erstellen Sie eine neue.';

  @override
  String get participantsEmptyTitle => 'Noch keine Teilnehmer';

  @override
  String get participantsFaiNumber => 'FAI-Nummer';

  @override
  String get participantsLabelLocal => 'Lokal';

  @override
  String get participantsLabelRemote => 'Remote';

  @override
  String get participantsLoadFailed =>
      'Teilnehmer konnten nicht geladen werden.';

  @override
  String get participantsLoading => 'Teilnehmer werden geladen';

  @override
  String get participantsNationalOrgId => 'ID der nationalen Organisation';

  @override
  String get participantsNoMatch => 'Keine passenden Teilnehmer.';

  @override
  String get participantsRefreshDetails => 'Aktualisieren';

  @override
  String participantsRefreshDetailsTooltip(String name) {
    return 'Details von $name im Pilotenverzeichnis prüfen';
  }

  @override
  String get participantsSearchHint =>
      'Suche nach Name, E-Mail, FAI-Nummer oder nationaler ID';

  @override
  String get participantsSectionContact => 'Kontakt';

  @override
  String get participantsSectionIdentification => 'Identifikation';

  @override
  String get participantsSectionLocation => 'Standort';

  @override
  String get participantsState => 'Bundesland/Provinz';

  @override
  String get participantsTableLabel => 'Wettkampfteilnehmer';

  @override
  String get participantsTitle => 'Teilnehmer';

  @override
  String get pilotAccountsCheckRest => 'Den Rest prüfen';

  @override
  String get pilotAccountsFindButton => 'Pilotenkonten suchen';

  @override
  String pilotAccountsFoundHeading(int count) {
    return 'Gefundene Pilotenkonten: $count';
  }

  @override
  String get pilotAccountsFoundHint =>
      'Beim Verknüpfen wird das Konto des Piloten mit Ihrem Piloteneintrag verbunden. Die Angaben Ihres Piloten werden nicht geändert.';

  @override
  String pilotAccountsLinkButton(int count) {
    return '$count ausgewählte verknüpfen';
  }

  @override
  String pilotAccountsLinkFailed(int count) {
    return 'Nicht verknüpft: $count. Möglicherweise sind sie nicht mehr aufgelistet. Sie können es erneut versuchen.';
  }

  @override
  String pilotAccountsLinked(int count) {
    return 'Verknüpft: $count.';
  }

  @override
  String get pilotAccountsLinking => 'Pilotenkonten werden verknüpft …';

  @override
  String get pilotAccountsNoneFound =>
      'Es wurde kein aufgelistetes Pilotenkonto gefunden.';

  @override
  String pilotAccountsNotChecked(int count) {
    return 'Noch nicht geprüft: $count.';
  }

  @override
  String get pilotAccountsOffer =>
      'Einige dieser Piloten haben vielleicht schon ein RC-Soar-Score-Konto. Sie können sie im Pilotenverzeichnis suchen und verknüpfen. Es werden nur Piloten gefunden, die sich haben auflisten lassen.';

  @override
  String pilotAccountsRateLimited(int count) {
    return 'Vorerst zu viele Anfragen. Noch nicht erledigt: $count. Versuchen Sie es in einigen Minuten erneut.';
  }

  @override
  String get pilotAccountsSearching =>
      'Das Pilotenverzeichnis wird durchsucht …';

  @override
  String pilotAccountsSkipped(int count) {
    return 'Nicht gesucht: $count (keine E-Mail, FAI-Nummer oder nationale ID, oder bereits verknüpft).';
  }

  @override
  String get pilotAccountsUnavailable =>
      'Das Pilotenverzeichnis ist nicht erreichbar. Versuchen Sie es später erneut.';

  @override
  String get pilotCardsCancel => 'Abbrechen';

  @override
  String get pilotCardsDismiss => 'Schließen';

  @override
  String get pilotCardsFailedLead => 'QR-Codes konnten nicht erstellt werden.';

  @override
  String get pilotCardsFailedText =>
      'Es wurden keine QR-Codes hinzugefügt. Prüfen Sie die Verbindung und versuchen Sie es erneut, oder drucken Sie ohne QR-Codes.';

  @override
  String get pilotCardsLoadCodes => 'QR-Codes laden';

  @override
  String get pilotCardsLoadFailedLead =>
      'QR-Codes konnten nicht geladen werden.';

  @override
  String get pilotCardsLoadFailedText =>
      'Die Karten werden ohne QR-Codes gedruckt, bis sie geladen sind. Prüfen Sie die Verbindung und versuchen Sie es erneut.';

  @override
  String get pilotCardsMissingAll =>
      'Einige Karten haben keinen QR-Code. Senden Sie Einladungen, um sie hinzuzufügen.';

  @override
  String pilotCardsMissingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Karten haben',
      one: '1 Karte hat',
    );
    return '$_temp0 keinen QR-Code. Senden Sie Einladungen, um sie hinzuzufügen.';
  }

  @override
  String get pilotCardsMissingLead => 'Kein QR-Code.';

  @override
  String pilotCardsMissingReason(String reason) {
    return '$reason Sie können weiterhin ohne QR-Codes drucken.';
  }

  @override
  String get pilotCardsNotLoadedLead => 'QR-Codes wurden erstellt.';

  @override
  String get pilotCardsNotLoadedText =>
      'Die QR-Codes konnten nicht geladen werden, daher zeigen die Karten sie noch nicht. Es ist nicht nötig, sie erneut zu erstellen: Sie existieren bereits.';

  @override
  String get pilotCardsOfflineLead => 'Offline.';

  @override
  String get pilotCardsOfflineText =>
      'Verbinden Sie sich, um Einladungen zu senden. Bereits ausgestellte QR-Codes werden weiterhin gedruckt.';

  @override
  String pilotCardsQrCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count QR-Codes',
      one: '1 QR-Code',
    );
    return '$_temp0';
  }

  @override
  String pilotCardsReminderNone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Keine dieser $count Karten hat noch einen QR-Code.',
      one: 'Diese Karte hat noch keinen QR-Code.',
    );
    return '$_temp0 Piloten ohne einen können nicht scannen, um Punktzahlen einzugeben.';
  }

  @override
  String get pilotCardsReminderOffline =>
      'Sie sind offline, daher können Einladungen jetzt nicht gesendet werden. Bereits ausgestellte QR-Codes werden weiterhin gedruckt.';

  @override
  String get pilotCardsReminderSend => 'Einladungen senden und drucken';

  @override
  String pilotCardsReminderSome(int missing, int selected) {
    String _temp0 = intl.Intl.pluralLogic(
      selected,
      locale: localeName,
      other: '$selected Karten',
      one: '1 Karte',
    );
    String _temp1 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: 'haben',
      one: 'hat',
    );
    return '$missing von $_temp0 $_temp1 noch keinen QR-Code. Piloten ohne einen können nicht scannen, um Punktzahlen einzugeben.';
  }

  @override
  String get pilotCardsReminderTitle =>
      'Einige Karten werden ohne QR-Codes gedruckt.';

  @override
  String get pilotCardsReminderUnsynced =>
      'Dieser Wettbewerb wurde nicht synchronisiert, daher können QR-Codes noch nicht erstellt werden.';

  @override
  String get pilotCardsReminderWithout => 'Ohne QR-Codes drucken';

  @override
  String get pilotCardsResendLead => 'Jede Karte hat einen QR-Code.';

  @override
  String get pilotCardsResendText =>
      'Um diesen Piloten ihren Link erneut per E-Mail zu senden, senden Sie Einladungen. Es wird nichts Neues erstellt.';

  @override
  String get pilotCardsRetry => 'Erneut versuchen';

  @override
  String get pilotCardsSendAction => 'Einladungen senden';

  @override
  String get pilotCardsSendBody =>
      'Für jeden dieser Piloten, der keinen hat, werden ein Link und ein QR-Code erstellt, damit die Karten sie tragen können. Piloten mit einer hinterlegten E-Mail-Adresse erhalten ihren Link auch per E-Mail.';

  @override
  String get pilotCardsSendConfirm => 'Einladungen senden';

  @override
  String get pilotCardsSendCountNote =>
      ' — einer pro Pilot, bei jedem Nachdruck gleich.';

  @override
  String get pilotCardsSendTitle => 'Einladungen senden?';

  @override
  String get pilotCardsSendingLead => 'QR-Codes werden erstellt.';

  @override
  String pilotCardsSendingText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count QR-Codes',
      one: '1 QR-Code',
    );
    return '$_temp0 werden erstellt. Das Drucken ist pausiert, bis die Codes bereit sind; Sie können weiterhin Optionen ändern.';
  }

  @override
  String get pilotCardsSentLead => 'QR-Codes erstellt.';

  @override
  String get pilotCardsSentText => 'Die Karten tragen sie jetzt.';

  @override
  String get pilotCardsUnavailableLinks =>
      'Einige Einladungen können nicht als QR-Codes angezeigt werden, da das Einladungsgeheimnis des Servers nach ihrer Ausstellung geändert wurde.';

  @override
  String get pilotCardsUnavailableServer =>
      'Dieser Server stellt keine Einladungen aus, daher können keine QR-Codes erstellt werden.';

  @override
  String get pilotCardsUnavailableSignIn =>
      'Melden Sie sich an, um Einladungen zu senden.';

  @override
  String get pilotCardsUnavailableVersion =>
      'Das Senden von Einladungen ist in dieser App-Version noch nicht verfügbar.';

  @override
  String get pilotCardsUnsyncedLead => 'Noch keine QR-Codes.';

  @override
  String get pilotCardsUnsyncedText =>
      'Dieser Wettbewerb wurde offline organisiert und wurde nicht synchronisiert. Synchronisieren Sie ihn zuerst, um QR-Codes zu erstellen. Karten werden ohne sie gedruckt.';

  @override
  String get pilotImportButton => 'Piloten aus GliderScore importieren…';

  @override
  String get pilotImportChangedDuringReview =>
      'Ihre Teilnehmer wurden während der Überprüfung geändert. Überprüfen Sie erneut, bevor Sie importieren.';

  @override
  String get pilotImportChoiceAdd => 'Als neu hinzufügen';

  @override
  String get pilotImportChoiceSkip => 'Überspringen';

  @override
  String pilotImportChoiceUpdate(String name) {
    return '$name aktualisieren';
  }

  @override
  String get pilotImportChooseAgain => 'Datei erneut auswählen';

  @override
  String get pilotImportChooseButton => 'Datei auswählen…';

  @override
  String get pilotImportConfirm => 'Importieren';

  @override
  String get pilotImportConflict =>
      'Ihre E-Mail- und Registrierungsnummern stimmen mit verschiedenen Personen in Ihrer Liste überein.';

  @override
  String pilotImportCountryNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Piloten haben kein anerkanntes Land.',
      one: '1 Pilot hat kein anerkanntes Land.',
    );
    return '$_temp0';
  }

  @override
  String pilotImportCsvBadEmails(int count, String rows) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Die E-Mail-Adressen in den Zeilen $rows sind ungültig und wurden leer gelassen.',
      one:
          'Die E-Mail-Adresse in Zeile $rows ist ungültig und wurde leer gelassen.',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportCsvButton => 'Piloten aus CSV importieren…';

  @override
  String pilotImportCsvDuplicateOfRow(int row) {
    return 'Sieht aus wie der Pilot in Zeile $row.';
  }

  @override
  String get pilotImportCsvEmpty =>
      'Die Datei ist leer. Fügen Sie eine Kopfzeile und einen Piloten pro Zeile hinzu.';

  @override
  String get pilotImportCsvIntro =>
      'Wählen Sie eine CSV-Datei mit einem Piloten pro Zeile. Die Datei wird hier gelesen, und Sie prüfen die Piloten, bevor etwas gespeichert wird.';

  @override
  String get pilotImportCsvLinkFailed =>
      'Der Link konnte nicht geöffnet werden.';

  @override
  String pilotImportCsvMissingColumn(String columns) {
    return 'In der Kopfzeile fehlt: $columns.';
  }

  @override
  String get pilotImportCsvSchemaLink => 'So formatieren Sie die Datei';

  @override
  String pilotImportCsvSkippedRows(int count, String rows) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Die Zeilen $rows haben keinen Vor- oder Nachnamen und wurden ausgelassen.',
      one: 'Zeile $rows hat keinen Vor- oder Nachnamen und wurde ausgelassen.',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportCsvTemplateLink => 'Vorlage herunterladen';

  @override
  String get pilotImportCsvTitle => 'Piloten aus CSV importieren';

  @override
  String pilotImportCsvTooLarge(int kb) {
    return 'Die Datei ist größer als $kb KB. Teilen Sie die Datei und importieren Sie die Teile.';
  }

  @override
  String pilotImportCsvTooManyRows(int count, int max) {
    return 'Die Datei enthält $count Piloten, ein Import nimmt aber höchstens $max. Teilen Sie die Datei und importieren Sie die Teile.';
  }

  @override
  String get pilotImportCsvUnreadable =>
      'Die Datei konnte nicht als UTF-8-Text gelesen werden. Speichern Sie sie als CSV (UTF-8) und versuchen Sie es erneut.';

  @override
  String pilotImportCsvUnusedColumns(String columns) {
    return 'Nicht verwendete Spalten: $columns.';
  }

  @override
  String pilotImportDone(int added, int updated, int unchanged, int skipped) {
    return '$added hinzugefügt, $updated aktualisiert, $unchanged unverändert, $skipped ausgeschlossen.';
  }

  @override
  String get pilotImportDoneButton => 'Fertig';

  @override
  String pilotImportDroppedDetails(String columns) {
    return 'Nicht importiert, da Teilnehmer keinen Platz dafür haben: $columns.';
  }

  @override
  String get pilotImportDuplicateInFile =>
      'Sieht aus wie ein anderer Pilot weiter oben in dieser Datei.';

  @override
  String pilotImportFailed(String reason) {
    return 'Der Import hat nicht funktioniert. $reason';
  }

  @override
  String get pilotImportFieldCity => 'Stadt';

  @override
  String get pilotImportFieldClub => 'Verein';

  @override
  String get pilotImportFieldCountry => 'Land';

  @override
  String get pilotImportFieldEmail => 'E-Mail';

  @override
  String get pilotImportFieldFai => 'FAI-Nummer';

  @override
  String get pilotImportFieldFirstName => 'Vorname';

  @override
  String get pilotImportFieldLastName => 'Nachname';

  @override
  String get pilotImportFieldNationalId => 'nationale ID';

  @override
  String get pilotImportFieldState => 'Bundesland';

  @override
  String get pilotImportLinkReview =>
      'Warten auf Ihre Entscheidung in der Kontosynchronisation: Zwei Geräte haben diesen Piloten mit verschiedenen Teilnehmern verknüpft.';

  @override
  String get pilotImportLinkReviewPending =>
      'Ein Pilot in diesem Import wurde auf zwei Geräten mit verschiedenen Teilnehmern verknüpft. Entscheiden Sie die Verknüpfung in der Kontosynchronisation und überprüfen Sie dann erneut.';

  @override
  String get pilotImportManagedElsewhere =>
      'Ein anderer Computer verwaltet die gespeicherten GliderScore-Pilotenverknüpfungen für dieses Konto, daher kann dieser Import sie nicht wiederverwenden oder ändern. Sie können ohne gespeicherte Verknüpfungen importieren: Sie bestätigen jede Übereinstimmung selbst und die gespeicherten Verknüpfungen bleiben unverändert.';

  @override
  String get pilotImportManagedElsewhereNow =>
      'Ein anderer Computer verwaltet jetzt die gespeicherten Pilotenverknüpfungen, daher wurde nichts gespeichert. Überprüfen Sie erneut und importieren Sie dann ohne gespeicherte Verknüpfungen.';

  @override
  String get pilotImportNoPilots =>
      'In dieser Datei wurden keine Piloten gefunden.';

  @override
  String pilotImportReading(String file) {
    return 'Lese $file…';
  }

  @override
  String get pilotImportReviewAgain => 'Erneut überprüfen';

  @override
  String get pilotImportSaving => 'Piloten werden gespeichert…';

  @override
  String pilotImportSkippedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Zeilen konnten nicht verwendet werden (kein Name oder Pilotennummer).',
      one: '1 Zeile konnte nicht verwendet werden (kein Name oder Pilotennummer).',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportSourceChanged =>
      'GliderScore-Details wurden geändert. Wählen Sie, um diesen Import zu genehmigen.';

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
          '$count GliderScore-Testpiloten (Nachname beginnt mit ZZ) wurden ausgeschlossen.',
      one: '1 GliderScore-Testpilot (Nachname beginnt mit ZZ) wurde ausgeschlossen.',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportTitle => 'Piloten aus GliderScore importieren';

  @override
  String get pilotImportTruncated =>
      'Die Datei enthält mehr Piloten, als gelesen werden konnten. Einige fehlen.';

  @override
  String get pilotImportUnavailable =>
      'Importieren aus GliderScore ist auf diesem Computer nicht verfügbar.';

  @override
  String pilotImportWillUpdate(String fields) {
    return 'Wird aktualisiert: $fields';
  }

  @override
  String get pilotImportWithoutLinks =>
      'Importieren ohne gespeicherte Verknüpfungen';

  @override
  String get pilotImportWithoutLinksActive =>
      'Importieren ohne gespeicherte Verknüpfungen: Bestätigen Sie jede Übereinstimmung unten. Die gespeicherten Verknüpfungen bleiben unverändert.';

  @override
  String get pilotLinkReviewChanged =>
      'Die Verknüpfung dieses Piloten wurde während der Überprüfung geändert. Der Vergleich wird aktualisiert; entscheiden Sie erneut.';

  @override
  String get pilotLinkReviewIntro =>
      'Zwei Geräte haben diesen Piloten mit verschiedenen Teilnehmern verknüpft. Wählen Sie den Teilnehmer, mit dem dieser Pilot auf jedem Gerät verknüpft ist.';

  @override
  String pilotLinkReviewKeep(String name) {
    return '$name beibehalten';
  }

  @override
  String pilotLinkReviewKept(String name) {
    return 'Verknüpfung, die das Konto jetzt hat: $name';
  }

  @override
  String get pilotLinkReviewNoParticipant =>
      'ein Teilnehmer, der nicht in Ihrer Liste ist';

  @override
  String pilotLinkReviewOther(String name) {
    return 'Verknüpfung vom anderen Gerät: $name';
  }

  @override
  String get pilotLinkReviewPick => 'Oder einen anderen Teilnehmer auswählen';

  @override
  String get pilotLinkReviewPickRefused =>
      'Dieser Teilnehmer ist nicht mehr verfügbar. Wählen Sie einen anderen Teilnehmer.';

  @override
  String pilotLinkReviewTitle(int number) {
    return 'GliderScore-Pilot $number';
  }

  @override
  String pilotLinkReviewUse(String name) {
    return '$name verwenden';
  }

  @override
  String get pilotLinkReviewUsePicked => 'Diesen Teilnehmer verwenden';

  @override
  String get preferencesNeedSignIn =>
      'Melden Sie sich an, um dies auf Ihrem Konto zu speichern. Es gilt, bis Sie die App schließen.';

  @override
  String get publicDialogBody =>
      'Die Ergebnisse werden auf der öffentlichen Website gelistet, wo sie jeder finden kann.';

  @override
  String get publicDialogConfirm => 'Öffentlich machen';

  @override
  String get publicDialogTitle => 'Ergebnisse öffentlich machen?';

  @override
  String get publicationActionMakePublic => 'Öffentlich machen';

  @override
  String get publicationActionMakeUnlisted => 'Nicht gelistet machen';

  @override
  String get publicationActionOpenPage => 'Veröffentlichungsseite öffnen';

  @override
  String get publicationActionPublish => 'Ergebnisse veröffentlichen';

  @override
  String get publicationActionRequestDelisting => 'Entfernung anfordern';

  @override
  String get publicationActionRetry => 'Erneut versuchen';

  @override
  String get publicationActionUpdate => 'Update veröffentlichen';

  @override
  String get publicationActionWithdrawDelisting =>
      'Entfernungsanfrage zurückziehen';

  @override
  String get publicationCardTitle => 'Veröffentlichung';

  @override
  String get publicationChangePolicy => 'Änderung in der Konfiguration';

  @override
  String get publicationDelistRequestedDone => 'Entfernung angefordert.';

  @override
  String get publicationDelistWithdrawnDone =>
      'Entfernungsanfrage zurückgezogen.';

  @override
  String get publicationDialogCancel => 'Abbrechen';

  @override
  String get publicationFailDelisted =>
      'Diese Veröffentlichung wurde entfernt und kann nicht mehr geändert werden.';

  @override
  String get publicationFailNetwork =>
      'Der Server konnte nicht erreicht werden. Prüfen Sie Ihre Verbindung und versuchen Sie es erneut.';

  @override
  String get publicationFailNotDirector =>
      'Nur der Leiter des Wettbewerbs kann ihn veröffentlichen.';

  @override
  String get publicationFailNotPublic =>
      'Eine Entfernung kann nur für eine öffentliche Veröffentlichung angefordert werden.';

  @override
  String get publicationFailNotReady =>
      'Der Wettbewerb ist noch nicht bereit zur Veröffentlichung.';

  @override
  String get publicationFailNotSynced =>
      'Der Server hat diesen Wettbewerb noch nicht. Warten Sie auf die Synchronisierung und veröffentlichen Sie erneut.';

  @override
  String get publicationFailNothingPending =>
      'Es liegt keine ausstehende Entfernungsanfrage mehr vor.';

  @override
  String get publicationFailOther =>
      'Veröffentlichung fehlgeschlagen. Versuchen Sie es erneut.';

  @override
  String get publicationFailSignIn =>
      'Melden Sie sich an, um diesen Wettbewerb zu veröffentlichen.';

  @override
  String get publicationFailSignInExpired =>
      'Ihre Anmeldung ist abgelaufen. Melden Sie sich erneut an, um diesen Wettbewerb zu veröffentlichen.';

  @override
  String get publicationFailStaleContest =>
      'Der Wettbewerb hat sich seit dem Öffnen dieser Seite geändert. Prüfen Sie ihn und veröffentlichen Sie erneut.';

  @override
  String get publicationFailStaleResults =>
      'Die Ergebnisse sind veraltet. Berechnen Sie sie neu und veröffentlichen Sie erneut.';

  @override
  String get publicationFailUnavailable =>
      'Dieser Server veröffentlicht keine Wettbewerbe.';

  @override
  String get publicationNeedsConnection => 'Erfordert eine Verbindung.';

  @override
  String get publicationNotCompletedHint =>
      'Sie können jederzeit veröffentlichen. Die meisten Leiter veröffentlichen, sobald der Wettbewerb abgeschlossen ist.';

  @override
  String publicationPageCopyNumber(String number) {
    return 'Kopie $number';
  }

  @override
  String publicationPageDelistPending(String time) {
    return 'Entfernung angefordert $time. Ein Systemadministrator wird entscheiden.';
  }

  @override
  String publicationPageFromRevision(String revision) {
    return 'Erstellt aus Wettbewerbsrevision $revision';
  }

  @override
  String get publicationPageHistoryAutomatic => 'Automatisch aktualisiert';

  @override
  String get publicationPageHistoryByDirector =>
      'Veröffentlicht von einem Leiter';

  @override
  String get publicationPageHistoryByYou => 'Von Ihnen veröffentlicht';

  @override
  String publicationPageHistoryEntry(
    String number,
    String revision,
    String time,
  ) {
    return 'Kopie $number, aus Wettbewerbsrevision $revision, $time';
  }

  @override
  String get publicationPageHistoryFailed =>
      'Der Veröffentlichungsverlauf konnte nicht gelesen werden.';

  @override
  String get publicationPageHistoryTitle => 'Veröffentlichungsverlauf';

  @override
  String get publicationPageLatestCopy => 'Zuletzt veröffentlichte Kopie';

  @override
  String get publicationPageLoadFailed =>
      'Der Wettbewerb konnte nicht geladen werden.';

  @override
  String get publicationPageNoCopy => 'Es wurde noch nichts veröffentlicht.';

  @override
  String publicationPagePublishedAt(String time) {
    return 'Veröffentlicht $time';
  }

  @override
  String get publicationPolicyAutomatic =>
      'Öffentliche Updates: automatisch nach jeder Wertung.';

  @override
  String get publicationPolicyManual =>
      'Öffentliche Updates: nur bei Veröffentlichung.';

  @override
  String get publicationPolicyRoundCompletion =>
      'Öffentliche Updates: nach jeder abgeschlossenen Runde.';

  @override
  String get publicationPolicyUnknown =>
      'Öffentliche Updates: noch nicht festgelegt.';

  @override
  String get publicationPolicyUnreadable =>
      'Öffentliche Updates: Die Richtlinie konnte nicht gelesen werden.';

  @override
  String get publicationPublishedDone => 'Ergebnisse veröffentlicht.';

  @override
  String get publicationPublishedListingUnconfirmed =>
      'Ergebnisse veröffentlicht, aber die öffentliche Listung konnte nicht bestätigt werden. Prüfen Sie die Sichtbarkeit und verwenden Sie „Öffentlich machen“, falls sie noch „Nicht gelistet“ ist.';

  @override
  String get publicationPublishedPublicDone =>
      'Ergebnisse veröffentlicht und öffentlich gelistet.';

  @override
  String publicationScopePublished(String time) {
    return 'Zuletzt veröffentlicht $time.';
  }

  @override
  String get publicationScopeUnpublished =>
      'Beim Veröffentlichen wird eine Kopie der Ergebnisse auf der öffentlichen Website abgelegt. Sie entscheiden, ob sie öffentlich gelistet oder nur per Link geteilt wird.';

  @override
  String get publicationSignInReason =>
      'Melden Sie sich an, um zu veröffentlichen. Die Veröffentlichung erfolgt über den gehosteten Server.';

  @override
  String publicationStatePublished(String visibility) {
    return 'Veröffentlicht, $visibility';
  }

  @override
  String publicationStatePublishedDelistPending(String visibility) {
    return 'Veröffentlicht, $visibility. Entfernung angefordert.';
  }

  @override
  String get publicationStateSignIn => 'Anmeldung erforderlich';

  @override
  String get publicationStateUnavailable => 'Nicht verfügbar';

  @override
  String get publicationStateUnknown => 'Unbekannt';

  @override
  String get publicationStateUnpublished => 'Nicht veröffentlicht';

  @override
  String get publicationUnavailableReason =>
      'Dieser Server veröffentlicht keine Wettbewerbe.';

  @override
  String get publicationUnknownReason =>
      'Die Veröffentlichung konnte nicht gelesen werden, daher wird ihr Zustand nicht angezeigt.';

  @override
  String get publicationVisibilityDelisted => 'Entfernt';

  @override
  String publicationVisibilityDone(String visibility) {
    return 'Sichtbarkeit ist jetzt $visibility.';
  }

  @override
  String get publicationVisibilityPublic => 'Öffentlich';

  @override
  String get publicationVisibilityUnlisted => 'Nicht gelistet';

  @override
  String get publishDialogBody =>
      'Dies kopiert den Wettbewerb in seinem aktuellen Zustand auf die öffentliche Website.';

  @override
  String get publishDialogConfirm => 'Veröffentlichen';

  @override
  String get publishDialogListPublicly => 'Auf der öffentlichen Website listen';

  @override
  String get publishDialogListPubliclyHint =>
      'Jeder kann die Ergebnisse finden.';

  @override
  String publishDialogRevision(String revision) {
    return 'Wettbewerbsrevision: $revision';
  }

  @override
  String get publishDialogTitle => 'Ergebnisse veröffentlichen?';

  @override
  String publishDialogVisibility(String visibility) {
    return 'Sichtbarkeit: $visibility';
  }

  @override
  String get reFlightDetailClaimed => 'Wiederflug in Anspruch genommen';

  @override
  String get reFlightDetailCounts => 'Zählt für die Runde';

  @override
  String get reFlightDetailFlightsHeading => 'Flüge in dieser Runde';

  @override
  String reFlightDetailLine(String source, int number) {
    return 'Gruppe $source, Wiederflug $number';
  }

  @override
  String get reFlightDetailNoFlights =>
      'Kein Flug dieses Piloten hat noch ein Ergebnis.';

  @override
  String get reFlightDetailNotClaimed =>
      'Wiederflug nicht in Anspruch genommen';

  @override
  String get reFlightDetailNotCounted => 'Zählt nicht';

  @override
  String reFlightDetailOriginalFlight(String group) {
    return 'Gruppe $group, Originalflug';
  }

  @override
  String get reFlightDetailPilotClaimed => 'Diesem Piloten wurde er gewährt';

  @override
  String reFlightDetailReFlight(String group) {
    return 'Gruppe $group, Wiederflug';
  }

  @override
  String get reFlightDetailReFlightsHeading => 'Wiederflüge dieser Runde';

  @override
  String reFlightDetailScore(String score) {
    return '$score in seiner eigenen Gruppe';
  }

  @override
  String reFlightDetailTitle(int round, String pilot) {
    return 'Ergebnis der Runde $round, $pilot';
  }

  @override
  String reFlightGroupName(String source, int number) {
    return '$source, Wiederholung $number';
  }

  @override
  String get reFlightStatusCancelled => 'storniert';

  @override
  String get reFlightStatusFinalized => 'geflogen';

  @override
  String get reFlightStatusPending => 'wird organisiert';

  @override
  String get reFlightStatusReady => 'flugbereit';

  @override
  String reFlightTypeMoveToGroup(String group) {
    return 'in Gruppe $group verschoben';
  }

  @override
  String reFlightTypeRandomDraw(String group) {
    return 'Zufallsziehung, geflogen als Gruppe $group';
  }

  @override
  String reFlightTypeReflyGroup(String group) {
    return 'gesamte Gruppe erneut geflogen als Gruppe $group';
  }

  @override
  String get reFlyAlreadyNote => 'Bereits aus dieser Gruppe wiederholt';

  @override
  String get reFlyBack => 'Zurück zur Bewertung';

  @override
  String reFlyBandBetterText(String pilot, String name, int round) {
    return '$pilot fliegt auch in $name. Die bessere der beiden Wertungen ist die Wertung für Durchgang $round.';
  }

  @override
  String get reFlyBandBetterTitle => 'Besserer von zwei Flügen';

  @override
  String get reFlyBandCounts => 'Zählt';

  @override
  String reFlyBandFlightText(String pilot, int round, String other) {
    return 'Dieser Flug ist die Wertung von $pilot für Durchgang $round. Der Flug in $other zählt nicht.';
  }

  @override
  String reFlyBandGo(String name) {
    return 'Zu $name';
  }

  @override
  String get reFlyBandGrantedTitle => 'Wiederholung gewährt';

  @override
  String get reFlyBandNotCounted => 'Zählt nicht';

  @override
  String get reFlyBandNotFlown => 'Noch nicht geflogen';

  @override
  String reFlyBandOriginalText(
    String pilot,
    String where,
    int round,
    String here,
  ) {
    return '$pilot fliegt erneut in $where. Dieser Flug ist die Wertung für Durchgang $round; der Flug in $here zählt nicht.';
  }

  @override
  String get reFlyBandWaiting => 'Ausstehend';

  @override
  String get reFlyBlockedNoGrant =>
      'Schalten Sie „Wiederholung gewährt“ für mindestens einen Piloten ein.';

  @override
  String get reFlyBlockedNoReason => 'Geben Sie einen Grund ein.';

  @override
  String get reFlyCancelConfirm => 'Wiederholung abbrechen';

  @override
  String reFlyCancelDone(String name) {
    return '$name abgebrochen. Die ursprünglichen Wertungen zählen.';
  }

  @override
  String get reFlyCancelFailedTitle =>
      'Die Wiederholung wurde nicht abgebrochen';

  @override
  String reFlyCancelGroupBody(String name) {
    return '$name wird abgebrochen und die Gruppe verschwindet. Für jeden Piloten zählt wieder die ursprüngliche Wertung. Der Abbruch bleibt im Verlauf gespeichert.';
  }

  @override
  String get reFlyCancelKeep => 'Wiederholung behalten';

  @override
  String get reFlyCancelMenu => 'Wiederholung abbrechen…';

  @override
  String reFlyCancelMoveBody(String pilot, String group) {
    return 'Die Verschiebung von $pilot in Gruppe $group wird abgebrochen und dieser Flug verschwindet. Der ursprüngliche Flug zählt wieder. Der Abbruch bleibt im Verlauf gespeichert.';
  }

  @override
  String get reFlyCancelNoteFinalized =>
      'Abgeschlossene Wiederholungen können hier nicht abgebrochen werden';

  @override
  String get reFlyCancelNoteFollowUp =>
      'Es folgt eine spätere Wiederholung. Brechen Sie zuerst diese ab';

  @override
  String get reFlyCancelNoteScores =>
      'In dieser Wiederholung sind Wertungen erfasst';

  @override
  String get reFlyCancelPending => 'Die Wiederholung wird noch abgebrochen.';

  @override
  String get reFlyCancelReason => 'Wiederholung abgebrochen';

  @override
  String get reFlyCancelTitle => 'Diese Wiederholung abbrechen?';

  @override
  String get reFlyChipFinalized => 'Abgeschlossen';

  @override
  String get reFlyChipPending => 'In Vorbereitung';

  @override
  String get reFlyChipReady => 'Bereit zum Fliegen';

  @override
  String get reFlyCountsSemantic => 'Zählt als Wertung des Durchgangs';

  @override
  String get reFlyCreate => 'Gruppe erstellen';

  @override
  String reFlyCreated(String group) {
    return '$group erstellt. Sie ist bereit zum Fliegen.';
  }

  @override
  String get reFlyDialogBody =>
      'Eine Wiederholung dieser Gruppe kann in ihrem aktuellen Zustand durchgeführt werden. Die ursprünglichen Ergebnisse bleiben erhalten und das Endergebnis der Runde für den Piloten ist das bessere der beiden. Nicht eingetragene Ergebnisse werden als Null gezählt. Wählen Sie „Nein“, wenn eine Wiederholung per Losung durchgeführt werden soll. Wählen Sie die Schaltfläche „Abbrechen“ und verwenden Sie das Aktionsmenü in der Zeile eines Piloten, um einzelne Piloten in eine spätere Gruppe zu verschieben.';

  @override
  String get reFlyDialogNo => 'Nein';

  @override
  String get reFlyDialogTitle => 'Ganze Gruppe wiederholen?';

  @override
  String get reFlyDialogYes => 'Ja';

  @override
  String get reFlyDrawAccepts => 'Akzeptiert';

  @override
  String reFlyDrawAddedRandom(String name) {
    return '$name zufällig hinzugefügt. Wählen Sie „Akzeptiert“ oder „Lehnt ab“.';
  }

  @override
  String reFlyDrawAddedSearch(String name) {
    return '$name hinzugefügt, Wiederholung gewährt.';
  }

  @override
  String reFlyDrawBlockedChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Piloten brauchen eine Wahl.',
      one: '1 Pilot braucht eine Wahl.',
    );
    return '$_temp0';
  }

  @override
  String get reFlyDrawBlockedDeviation => 'Haken Sie zuerst „Ich verstehe“ an.';

  @override
  String get reFlyDrawBlockedGrant =>
      'Markieren Sie mindestens einen Piloten als „Wiederholung gewährt“.';

  @override
  String reFlyDrawBlockedPilot(String name, String reason) {
    return '$name: $reason';
  }

  @override
  String get reFlyDrawBlockedSmall => 'Bestätigen Sie die kleinere Gruppe.';

  @override
  String get reFlyDrawBlockedTwo => 'Fügen Sie mindestens 2 Piloten hinzu.';

  @override
  String get reFlyDrawCannotGrant => 'Kann keine Wiederholung erhalten';

  @override
  String reFlyDrawChoiceFor(String name) {
    return 'Wahl für $name';
  }

  @override
  String reFlyDrawCount(int count, int size) {
    return '$count von $size Plätzen belegt';
  }

  @override
  String reFlyDrawDeclinedCount(int count) {
    return '$count abgelehnt, nicht gezählt';
  }

  @override
  String get reFlyDrawDeclines => 'Lehnt ab';

  @override
  String reFlyDrawDevBody(String name, String group) {
    return 'Auch das Verschieben von $name in Gruppe $group würde eine Wiederholung innerhalb dieser Runde ermöglichen, ohne zusätzliche Piloten zu ziehen.';
  }

  @override
  String get reFlyDrawDevConfirm =>
      'Ich verstehe, stattdessen eine Wiederholungsgruppe erstellen';

  @override
  String get reFlyDrawDevTitle =>
      'Das Verschieben des Piloten war die bevorzugte Option';

  @override
  String get reFlyDrawEmptyBody =>
      'Finden Sie jeden oben. Verwenden Sie dann „Zufällig hinzufügen“, um die Gruppe mit per Zufallsziehung bestimmten Piloten zu füllen.';

  @override
  String get reFlyDrawEmptyTitle =>
      'Fügen Sie die Piloten hinzu, denen eine Wiederholung gewährt wurde';

  @override
  String reFlyDrawEyebrow(int round) {
    return 'Runde $round · Wiederholung per Los';
  }

  @override
  String reFlyDrawFailedBody(String reason) {
    return '$reason Es wurde nichts gespeichert, und Ihre Gruppe bleibt hier erhalten. Prüfen Sie sie und versuchen Sie es erneut.';
  }

  @override
  String get reFlyDrawFull => 'Gruppe ist voll';

  @override
  String get reFlyDrawHowRandom => 'Zufällig hinzugefügt';

  @override
  String get reFlyDrawHowRow => 'Aus dem Zeilenmenü';

  @override
  String get reFlyDrawHowSearch => 'Per Suche hinzugefügt';

  @override
  String reFlyDrawIntro(int round) {
    return 'Fügen Sie die Piloten hinzu, denen eine Wiederholung gewährt wurde, und füllen Sie die Gruppe dann mit ausgelosten Piloten. Piloten mit gewährter Wiederholung erhalten deren Ergebnis; die anderen behalten das bessere ihrer beiden Ergebnisse. Die Gruppe wird am Ende von Runde $round angefügt.';
  }

  @override
  String get reFlyDrawLarger => 'Größere Gruppe';

  @override
  String get reFlyDrawListTitle => 'Piloten in dieser Wiederholung';

  @override
  String get reFlyDrawListed => 'Bereits aufgelistet';

  @override
  String get reFlyDrawMinNone =>
      'Eine Wiederholungsgruppe braucht mindestens 2 Piloten.';

  @override
  String get reFlyDrawMinOne =>
      'Eine Wiederholungsgruppe braucht mindestens 2 Piloten. Fügen Sie einen weiteren hinzu oder verwenden Sie „Zufällig hinzufügen“.';

  @override
  String get reFlyDrawMixed =>
      'Fliegt in einer anderen Wiederholung als die bereits gewählten Piloten';

  @override
  String reFlyDrawNoMatch(String query) {
    return 'Kein Pilot entspricht „$query“.';
  }

  @override
  String get reFlyDrawNotFlying => 'Fliegt in dieser Runde nicht';

  @override
  String get reFlyDrawNoteChoose =>
      'Wählen Sie „Akzeptiert“ oder „Lehnt ab“ für diesen Piloten.';

  @override
  String get reFlyDrawNoteDeclined =>
      'Abgelehnt. Bleibt aufgelistet, zählt nicht zur Gruppengröße und „Zufällig hinzufügen“ wird diesen Piloten nicht erneut wählen.';

  @override
  String get reFlyDrawOfflineBody =>
      'Sie können die Gruppe trotzdem erstellen. Sie wird auf diesem Gerät gespeichert und synchronisiert, wenn Sie wieder online sind.';

  @override
  String get reFlyDrawOfflineTitle => 'Sie sind offline';

  @override
  String reFlyDrawOriginal(String group) {
    return 'Ursprüngliche Gruppe: Gruppe $group';
  }

  @override
  String get reFlyDrawOtherDraw =>
      'Eine andere Ziehung für diesen Piloten ist im Gange';

  @override
  String get reFlyDrawOverBody =>
      'Die anderen Piloten sind zurückgezogen, bereits aufgelistet oder Teamkollegen bereits aufgelisteter Piloten.';

  @override
  String reFlyDrawOverTitle(int count) {
    return 'Nur $count Piloten können in dieser Gruppe fliegen.';
  }

  @override
  String get reFlyDrawRandom => 'Zufällig hinzufügen';

  @override
  String get reFlyDrawRandomFull =>
      'Die Gruppe ist voll. Entfernen Sie einen Piloten oder vergrößern Sie die Gruppe, um weitere hinzuzufügen.';

  @override
  String get reFlyDrawRandomHelp =>
      'Fügt jeweils einen Piloten hinzu, gezogen aus Piloten, die nicht in dieser Gruppe sind. Wählt niemals zurückgezogene Piloten, Teamkollegen bereits aufgelisteter Piloten oder jemanden, der abgelehnt hat.';

  @override
  String get reFlyDrawRandomNone =>
      'Kein Pilot ist mehr zur Ziehung verfügbar.';

  @override
  String get reFlyDrawRedrawBody =>
      'Die auslosbaren Piloten haben sich geändert. Zufällig hinzugefügte Piloten wurden entfernt, außer wenn ihnen eine Wiederholung gewährt wurde oder sie abgelehnt haben. Verwenden Sie erneut „Zufällig hinzufügen“.';

  @override
  String get reFlyDrawRedrawTitle =>
      'Zufällig gezogene Piloten wurden entfernt';

  @override
  String reFlyDrawRemove(String name) {
    return '$name entfernen';
  }

  @override
  String reFlyDrawRemoved(String name) {
    return '$name entfernt.';
  }

  @override
  String get reFlyDrawRetired => 'Zurückgezogen';

  @override
  String get reFlyDrawSearchHint => 'Piloten nach Name oder Nummer suchen';

  @override
  String get reFlyDrawSearchLabel =>
      'Piloten suchen, um eine Wiederholung zu gewähren';

  @override
  String reFlyDrawShortTitle(int count, int size) {
    return '$count von $size Plätzen sind belegt.';
  }

  @override
  String get reFlyDrawShow => 'Anzeigen';

  @override
  String reFlyDrawSizeHelp(int round, int median, int max) {
    return 'Median Runde $round: $median · Wettbewerb erlaubt bis zu $max';
  }

  @override
  String get reFlyDrawSizeLabel => 'Gruppengröße';

  @override
  String reFlyDrawSizeNote(int recommended, int size) {
    return 'Die Gruppengröße der Disziplin beträgt $recommended. Diese Wiederholungsgruppe hat $size Plätze.';
  }

  @override
  String reFlyDrawSmallConfirm(int count, int size) {
    return 'Gruppe mit $count statt $size erstellen';
  }

  @override
  String reFlyDrawSmallTitle(int count, int recommended) {
    return 'Diese Gruppe wird $count Piloten haben, weniger als die Gruppengröße von $recommended.';
  }

  @override
  String get reFlyDrawSmaller => 'Kleinere Gruppe';

  @override
  String reFlyDrawTeammate(String names) {
    return 'Teamkollege von $names';
  }

  @override
  String get reFlyEarlierBody =>
      'Ein früherer Versuch hat den Server erreicht. Ihre späteren Änderungen wurden nicht gespeichert. Prüfen Sie die Gruppe auf der Wertungsseite.';

  @override
  String get reFlyEarlierOpen => 'Gruppe öffnen';

  @override
  String get reFlyEarlierTitle => 'Die Gruppe wurde bereits erstellt';

  @override
  String get reFlyEarlierUnreadBody =>
      'Ein früherer Versuch hat den Server erreicht, und Ihre späteren Änderungen wurden nicht gespeichert. Die Gruppe konnte noch nicht gelesen werden. Versuchen Sie es erneut.';

  @override
  String get reFlyExistingBody =>
      'Soll diesem Piloten eine Wiederholung in einer kommenden Gruppe gewährt werden? Wählen Sie „Nein“, wenn der Pilot eine Wiederholung in einer ausgelosten Gruppe erhalten soll.';

  @override
  String get reFlyExistingTitle => 'In bestehender Gruppe wiederholen?';

  @override
  String reFlyFailedBody(String reason) {
    return '$reason Es wurde nichts gespeichert. Laden Sie die Bewertungseite neu, um die neuesten Ergebnisse zu sehen, und versuchen Sie es erneut.';
  }

  @override
  String get reFlyFailedTitle => 'Die Wiederholungsgruppe wurde nicht erstellt';

  @override
  String reFlyGrantedCount(int granted, int total) {
    return '$granted von $total Wiederholung gewährt';
  }

  @override
  String get reFlyGrantedLabel => 'Wiederholung gewährt';

  @override
  String reFlyGrantedSemantic(String pilot) {
    return 'Wiederholung für $pilot gewährt';
  }

  @override
  String get reFlyGroupMenu => 'Gruppe wiederholen…';

  @override
  String get reFlyKeepEditing => 'Weiter bearbeiten';

  @override
  String get reFlyLeave => 'Verlassen';

  @override
  String get reFlyLeaveBody => 'Ihre Auswahl auf dieser Seite geht verloren.';

  @override
  String get reFlyLeaveTitle => 'Ohne Erstellung der Gruppe verlassen?';

  @override
  String get reFlyLoadFailed => 'Die Gruppe konnte nicht geladen werden';

  @override
  String get reFlyLoading => 'Gruppe wird geladen…';

  @override
  String get reFlyMarkAccepted => 'Angenommen · bessere von 2';

  @override
  String get reFlyMarkGranted => 'Wiederholung gewährt';

  @override
  String reFlyMoveBody(String name, int round) {
    return '$name fliegt noch einmal in der gewählten Gruppe, innerhalb von Runde $round. Nur Gruppen, die noch nicht geflogen sind, werden aufgelistet.';
  }

  @override
  String get reFlyMoveConfirm => 'Pilot verschieben';

  @override
  String reFlyMoveDone(String name, String group) {
    return '$name wurde für eine Wiederholung in Gruppe $group verschoben.';
  }

  @override
  String get reFlyMoveEarlierTitle => 'Der Pilot wurde bereits verschoben';

  @override
  String get reFlyMoveFailedTitle => 'Der Pilot wurde nicht verschoben';

  @override
  String reFlyMoveFull(int count, int max) {
    return 'Voll: $count von $max Plätzen belegt';
  }

  @override
  String get reFlyMoveGroupLabel => 'Gruppe';

  @override
  String reFlyMoveGroupOption(String group) {
    return 'Gruppe $group';
  }

  @override
  String get reFlyMoveHelp =>
      'Gruppen, die als „Nicht ideal“ markiert sind, können dennoch ausgewählt werden.';

  @override
  String get reFlyMoveLaneLabel => 'Bahn';

  @override
  String get reFlyMoveLoadFailed => 'Die Gruppen konnten nicht geladen werden';

  @override
  String get reFlyMoveLoading => 'Gruppen werden gesucht';

  @override
  String reFlyMoveNone(String name) {
    return 'Keine Gruppe in dieser Runde kann $name für eine Wiederholung aufnehmen.';
  }

  @override
  String get reFlyMoveNotIdeal => 'Nicht ideal';

  @override
  String reFlyMovePlaces(int count, int max) {
    return '$count von $max Plätzen belegt · noch nicht geflogen';
  }

  @override
  String get reFlyMoveReason => 'Wiederholung gewährt';

  @override
  String reFlyMoveTeammate(String names) {
    return 'Teammitglied in dieser Gruppe: $names';
  }

  @override
  String get reFlyMoveTitle => 'Gruppe auswählen';

  @override
  String reFlyMoveWhy(String reason) {
    return 'Nicht ideal: $reason';
  }

  @override
  String reFlyMovedMark(String group) {
    return 'Wiederholung aus Gruppe $group';
  }

  @override
  String get reFlyNoteAdminLocked => 'Verwaltung zuerst entsperren';

  @override
  String get reFlyNoteAllReFlown => 'Jeder Pilot hier wurde bereits wiederholt';

  @override
  String get reFlyNoteCompleted => 'Dieser Wettbewerb ist abgeschlossen';

  @override
  String get reFlyNoteLocked => 'Gruppe oder Runde zuerst entsperren';

  @override
  String get reFlyNoteNotFlown => 'Diese Gruppe hat noch nicht geflogen';

  @override
  String get reFlyNoteScoresLocked =>
      'Zuerst die Punktzahlen der Piloten entsperren';

  @override
  String reFlyPilotNumberSub(int number, String group) {
    return '#$number · Ursprüngliche Gruppe: Gruppe $group';
  }

  @override
  String reFlyPilotSub(String group) {
    return 'Ursprüngliche Gruppe: Gruppe $group';
  }

  @override
  String reFlyPilotsHeading(String group) {
    return 'Piloten der Gruppe $group';
  }

  @override
  String get reFlyReasonHelp =>
      'Wird mit der Wiederholung im Ergebnisverlauf gespeichert. Sie können es so lassen, wie es ist.';

  @override
  String get reFlyReasonLabel => 'Grund';

  @override
  String get reFlyReload => 'Bewertungsseite neu laden';

  @override
  String get reFlyRetiredNote =>
      'Ausgeschieden, daher kann keine Wiederholung gewährt werden';

  @override
  String reFlyRowFliesIn(String name) {
    return 'Fliegt in $name';
  }

  @override
  String reFlyRowFliesInRound(String group) {
    return 'Fliegt in diesem Durchgang in Gruppe $group';
  }

  @override
  String get reFlyRowMenu => 'Für Wiederholung auswählen…';

  @override
  String get reFlyRowNotEditable => 'Hier nicht bearbeitbar';

  @override
  String get reFlyRowNoteGranted => 'Wiederholung bereits gewährt';

  @override
  String get reFlyRowNoteScoreLocked =>
      'Erst die Punktzahl des Piloten entsperren';

  @override
  String get reFlyScoreLockedNote =>
      'Punktzahl gesperrt. Entsperren, um eine Wiederholung zu gewähren';

  @override
  String get reFlySelectionTitle => 'Auswahl der Wiederholungsgruppe';

  @override
  String get reFlyStillCreating =>
      'Die Gruppe wird noch erstellt. Warten Sie, bis der Vorgang abgeschlossen ist.';

  @override
  String get reFlyStillMoving =>
      'Der Pilot wird noch verschoben. Warten Sie, bis der Vorgang abgeschlossen ist.';

  @override
  String reFlyStripDraw(String group) {
    return 'Ausgeloste Wiederholung für Gruppe $group';
  }

  @override
  String reFlyStripIncludes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enthält $count Wiederholungen',
      one: 'Enthält 1 Wiederholung',
    );
    return '$_temp0';
  }

  @override
  String reFlyStripReason(String reason) {
    return 'Grund: $reason';
  }

  @override
  String reFlyStripWhole(String group) {
    return 'Wiederholung der ganzen Gruppe $group';
  }

  @override
  String get reFlyTryAgain => 'Erneut versuchen';

  @override
  String get reFlyUnavailableTitle =>
      'Diese Gruppe kann nicht wiederholt werden';

  @override
  String reFlyUnreachableBody(String reason) {
    return '$reason Ihre Auswahl wird beibehalten. Versuchen Sie es erneut.';
  }

  @override
  String reFlyWholeEyebrow(int round, String group) {
    return 'Runde $round · Wiederholung der gesamten Gruppe $group';
  }

  @override
  String reFlyWholeIntro(String group) {
    return 'Jeder in Gruppe $group fliegt in einer neuen Gruppe direkt danach erneut. Schalten Sie „Wiederholung gewährt“ für jeden Piloten ein, dem sie gewährt wurde: Sie erhalten das Wiederholungsergebnis. Alle anderen behalten das bessere ihrer beiden Ergebnisse.';
  }

  @override
  String get reFlyWholeReason => 'Ganze Gruppe wiederholen';

  @override
  String refreshSemanticsLabel(String status) {
    return 'Aktualisieren: $status';
  }

  @override
  String get refreshStatusFailed => 'Aktualisierung fehlgeschlagen';

  @override
  String get refreshStatusReady => 'Aktualisieren';

  @override
  String get refreshStatusRefreshing => 'Wird aktualisiert';

  @override
  String get refreshTooltipAction =>
      'Klicken Sie, um jetzt zu aktualisieren. Die Seite aktualisiert sich auch alle paar Minuten von selbst, wenn sich etwas geändert hat.';

  @override
  String refreshTooltipLast(String time) {
    return 'Zuletzt aktualisiert $time';
  }

  @override
  String get reportCardBlocked =>
      'Ihr Browser hat den neuen Tab blockiert. Erlauben Sie Pop-ups für Soar Score oder öffnen Sie den Bericht hier und verwenden Sie Zurück, um zurückzukehren.';

  @override
  String get reportCardNeedsMatrix => 'Benötigt eine Matrix';

  @override
  String get reportCardNeedsScores => 'Benötigt Scores';

  @override
  String get reportCardNoScoresNeeded => 'Keine Scores erforderlich';

  @override
  String get reportCardOpen => 'Öffnen';

  @override
  String get reportCardOpenHere => 'Hier öffnen';

  @override
  String get reportCardOpened => 'In einem neuen Tab geöffnet';

  @override
  String get reportOptionsDescription =>
      'Die Berichtsoptionen werden jedes Mal gespeichert, wenn Sie sie ändern. Sie können alle auf die Standardeinstellungen zurücksetzen.';

  @override
  String get reportOptionsHeading => 'Berichtsoptionen';

  @override
  String get reportOptionsResetButton => 'Berichtsoptionen zurücksetzen';

  @override
  String get reportOptionsResetDone =>
      'Die Berichtsoptionen wurden auf die Standardeinstellungen zurückgesetzt.';

  @override
  String get reportOptionsResetSaveFailed =>
      'Der Reset konnte nicht gespeichert werden.';

  @override
  String get reportsBuiltFrom => 'Berichte werden erstellt aus';

  @override
  String get reportsFactCompleted =>
      'Abgeschlossen · Ergebnisse sind endgültig';

  @override
  String get reportsFactConfiguration => 'Konfiguration';

  @override
  String get reportsFactLifecycle => 'Lebenszyklus';

  @override
  String get reportsFactMatrix => 'Matrix';

  @override
  String get reportsFactNoMatrix => 'Keine Matrix gezeichnet';

  @override
  String get reportsFactNoneSaved => 'Keine gespeichert';

  @override
  String get reportsFactScoringProgress => 'Bewertungsfortschritt';

  @override
  String get reportsLoadingLabel => 'Berichte werden geladen';

  @override
  String get reportsLoadingText => 'Berichte werden geladen…';

  @override
  String get reportsOfflineLocalOnly => 'Basierend auf lokalen Daten.';

  @override
  String reportsOfflinePending(int count, String change) {
    return 'Basierend auf lokalen Daten, $count$change wurden noch nicht synchronisiert.';
  }

  @override
  String get reportsOfflineSuffix => 'Berichte zeigen, was dieses Gerät hat.';

  @override
  String get reportsOpenSync => 'Synchronisierung öffnen';

  @override
  String reportsResultStatusLabel(String status) {
    return 'Ergebnisstatus: $status';
  }

  @override
  String get reportsResultStatusLead => 'Aktuell erstellte Platzierungen wären';

  @override
  String get reportsUnavailableBody =>
      'Die Berichtsliste benötigt die Matrix und Scores des Wettbewerbs, und sie konnten nicht von diesem Gerät oder dem Server geladen werden. Es hat sich nichts geändert.';

  @override
  String get reportsUnavailableRetry => 'Erneut versuchen';

  @override
  String get reportsUnavailableTitle =>
      'Die Daten dieses Wettbewerbs können nicht gelesen werden';

  @override
  String get resultStatusHelpButton => 'Was bedeuten diese?';

  @override
  String get resultStatusHelpFooter =>
      'Jede gedruckte Seite wiederholt den Status in ihrem Fußbereich.';

  @override
  String get resultStatusHelpTitle => 'Ergebnisstatus';

  @override
  String get resultStatusOfficial =>
      'Jede Runde bis zur letzten angezeigten Runde ist abgeschlossen: Jeder Pilot hat einen offiziellen Score und es sind keine Bewertungen offen. Gedruckte Seiten tragen keinen Stempel.';

  @override
  String get resultStatusPreliminary =>
      'Eine Runde bis zur letzten angezeigten Runde hat einen fehlenden Score, einen Score, der noch nicht als offiziell markiert wurde, oder eine offene Bewertung. Jede Seite ist mit VORLÄUFIG gestempelt.';

  @override
  String resultsCardHidden(int round, String time) {
    return 'Ausgeblendet bis Runde $round, endet um $time';
  }

  @override
  String get resultsCardHiddenMessage =>
      'Ergebnisse ausgeblendet. Sie werden nach 24 Stunden wieder angezeigt, wenn Sie sie anzeigen oder der Wettbewerb abgeschlossen ist.';

  @override
  String get resultsCardHide => 'Ergebnisse ausblenden';

  @override
  String get resultsCardHideBusy => 'Wird ausgeblendet…';

  @override
  String get resultsCardNeedsConnection => 'Verbindung erforderlich.';

  @override
  String get resultsCardNoApi => 'Kein API-Client verfügbar.';

  @override
  String get resultsCardNotRunning =>
      'Ergebnisse können nur ausgeblendet werden, während der Wettbewerb läuft.';

  @override
  String resultsCardRemaining(String time) {
    return '$time bis die Ergebnisse wieder angezeigt werden.';
  }

  @override
  String resultsCardRemainingHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours Stunden',
      one: '1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String resultsCardRemainingMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes Minuten',
      one: '1 Minute',
    );
    return '$_temp0';
  }

  @override
  String get resultsCardScopeHidden =>
      'Gesamtpunktzahlen und Platzierungen sind von der öffentlichen Website und den Teilnehmeransichten ausgeblendet. Das Ausblenden endet automatisch 24 Stunden nach der Aktivierung oder wenn der Wettbewerb abgeschlossen ist. Das Anzeigen der Ergebnisse beendet es sofort.';

  @override
  String get resultsCardScopeVisible =>
      'Durch das Ausblenden werden die Gesamtpunktzahlen und Platzierungen von der öffentlichen Website und den Teilnehmeransichten entfernt. Rundenergebnisse bleiben sichtbar.';

  @override
  String get resultsCardShow => 'Ergebnisse anzeigen';

  @override
  String get resultsCardShowBusy => 'Wird angezeigt…';

  @override
  String get resultsCardShownMessage => 'Ergebnisse sind wieder sichtbar.';

  @override
  String get resultsCardVisible => 'Sichtbar';

  @override
  String get resultsCardWhat => 'Ausblenden der Ergebnisse';

  @override
  String get reviewAlreadyDecided =>
      'Dieser Antrag wurde bereits anders entschieden. Die Liste wurde aktualisiert.';

  @override
  String get reviewApprove => 'Genehmigen';

  @override
  String get reviewApproveTooltip =>
      'Die vorgeschlagene Wertung offiziell machen.';

  @override
  String get reviewApproved =>
      'Antrag genehmigt. Die vorgeschlagene Wertung ist offiziell.';

  @override
  String reviewBaseRevision(int base, int current) {
    return 'Basiert auf Wertungsversion $base; die Wertung hat jetzt Version $current.';
  }

  @override
  String get reviewChipTooltip =>
      'Ein Prüfungsantrag liegt vor. Auswählen, um zu entscheiden.';

  @override
  String get reviewChipTooltipLocked =>
      'Diese Wertung ist gesperrt. Auswählen, um den Prüfungsantrag zu öffnen.';

  @override
  String get reviewClose => 'Antrag schließen';

  @override
  String get reviewCloseTooltip =>
      'Den Antrag schließen, ohne die Wertung zu ändern.';

  @override
  String get reviewClosedSnack => 'Prüfungsantrag geschlossen.';

  @override
  String get reviewCurrentLabel => 'Aktuelle Wertung';

  @override
  String get reviewDecisionMessageHelper =>
      'Der Pilot liest sie, wenn du den Antrag ablehnst.';

  @override
  String get reviewDecisionMessageLabel =>
      'Deine Nachricht an den Piloten (optional)';

  @override
  String reviewDialogTitle(String pilot) {
    return 'Prüfungsantrag · $pilot';
  }

  @override
  String reviewDialogWhere(int round, String group) {
    return 'Runde $round, $group';
  }

  @override
  String get reviewLoadFailed =>
      'Die Prüfungsanträge konnten nicht gelesen werden.';

  @override
  String get reviewLockedNote =>
      'Diese Wertung ist gesperrt. Um den Antrag zu genehmigen, wähle im Zeilenmenü „Punktwert entsperren“, genehmige und sperre sie danach wieder. Den Antrag ablehnen kannst du weiterhin.';

  @override
  String get reviewLockedNoteBoth =>
      'Diese Wertung und ihre Gruppe oder Runde sind gesperrt. Um den Antrag zu genehmigen, hebe jede geltende Sperre auf: „Punktwert entsperren“ im Zeilenmenü sowie „Gruppe entsperren“ und „Runde entsperren“ im Menü „Weitere Gruppenaktionen“. Genehmige dann und stelle jede Sperre wieder her. Den Antrag ablehnen kannst du weiterhin.';

  @override
  String get reviewLockedNoteGroup =>
      'Diese Wertung liegt in einer gesperrten Gruppe oder Runde. Um den Antrag zu genehmigen, hebe im Menü „Weitere Gruppenaktionen“ mit „Gruppe entsperren“ und „Runde entsperren“ jede geltende Sperre auf, genehmige und stelle danach jede Sperre wieder her. Den Antrag ablehnen kannst du weiterhin.';

  @override
  String get reviewLockedNoteStale =>
      'Diese Wertung ist gesperrt. Den Antrag schließen kannst du weiterhin.';

  @override
  String get reviewMessageHeading => 'Nachricht des Antragstellers';

  @override
  String get reviewNeedsHostedService =>
      'Prüfungsanträge werden auf dem gehosteten Dienst entschieden. Verbinde dich damit und versuche es erneut.';

  @override
  String get reviewNoCurrentScore => 'Noch nichts ist offiziell.';

  @override
  String get reviewNoLongerOpen =>
      'Dieser Prüfungsantrag ist nicht mehr offen. Die Liste wurde aktualisiert.';

  @override
  String get reviewNowStale =>
      'Die Wertung hat sich inzwischen geändert. Schließe den Antrag, um die aktuelle Wertung zu behalten.';

  @override
  String get reviewProposedLabel => 'Vorgeschlagene Wertung';

  @override
  String get reviewPublicUpdatePending =>
      'Die öffentliche Aktualisierung ist fehlgeschlagen und wird erneut versucht; die öffentlichen Ergebnisse können kurz zurückliegen.';

  @override
  String get reviewReject => 'Ablehnen';

  @override
  String get reviewRejectTooltip =>
      'Die aktuelle Wertung behalten und den Piloten informieren.';

  @override
  String get reviewRejected => 'Antrag abgelehnt. Die Wertung bleibt bestehen.';

  @override
  String reviewRequestedByHelper(String time) {
    return 'Vom Helfer des Piloten beantragt · $time';
  }

  @override
  String reviewRequestedByPilot(String time) {
    return 'Vom Piloten beantragt · $time';
  }

  @override
  String get reviewRetiredNote =>
      'Dieser Pilot ist ausgeschieden. Die Entscheidung gilt weiterhin für diesen Flug.';

  @override
  String get reviewStaleNote =>
      'Die Wertung hat sich nach diesem Antrag geändert und kann daher nicht mehr genehmigt oder abgelehnt werden. Schließe den Antrag, um die aktuelle Wertung zu behalten.';

  @override
  String get rolesBackToRoles => 'Zurück zu den Rollen';

  @override
  String rolesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Rollen',
      one: '1 Rolle',
    );
    return '$_temp0';
  }

  @override
  String get rolesCreate => 'Erstellen';

  @override
  String get rolesDelete => 'Löschen';

  @override
  String rolesDeleteBody(String name) {
    return '$name wird aus Ihren Rollen entfernt. Wettbewerbe sind nicht betroffen.';
  }

  @override
  String get rolesDeleteTitle => 'Rolle löschen?';

  @override
  String rolesDeleteTooltip(String name) {
    return '$name löschen';
  }

  @override
  String get rolesInUseExplanation =>
      'Eine Rolle, die Teilnehmer haben, kann nicht gelöscht werden. Weisen Sie diese Teilnehmer zuerst einer anderen Rolle zu.';

  @override
  String get rolesInUseTooltip => 'In Verwendung, kann nicht gelöscht werden';

  @override
  String get rolesLoadFailed => 'Rollen konnten nicht geladen werden.';

  @override
  String get rolesLoading => 'Rollen werden geladen';

  @override
  String get rolesNameError => 'Geben Sie einen Namen für die Rolle ein.';

  @override
  String get rolesNameLabel => 'Rollenname';

  @override
  String get rolesNew => 'Neue Rolle';

  @override
  String get rolesNoScores => 'Keine Punktzahlen';

  @override
  String get rolesNonFlier => 'Nicht-Flieger';

  @override
  String get rolesOwner => 'Eigentümer';

  @override
  String get rolesOwnerSystem => 'System';

  @override
  String get rolesOwnerYou => 'Sie';

  @override
  String get rolesPilot => 'Pilot';

  @override
  String get rolesPilotExplanation =>
      'Die Pilotenrolle ist festgelegt. Jeder Teilnehmer beginnt als Pilot, und nur Piloten fliegen und erhalten Punktzahlen, daher kann sie nicht umbenannt oder gelöscht werden.';

  @override
  String get rolesReceivesScores => 'Erhält Punktzahlen';

  @override
  String get rolesRename => 'Rolle umbenennen';

  @override
  String get rolesRenameButton => 'Umbenennen';

  @override
  String get rolesScores => 'Punktzahlen';

  @override
  String get rolesSystemExplanation =>
      'Dies ist eine Systemrolle, die von jedem Regisseur geteilt wird, daher kann sie nicht umbenannt oder gelöscht werden.';

  @override
  String get rolesSystemRole => 'Systemrolle';

  @override
  String get rolesTitle => 'Rollen';

  @override
  String get rolesType => 'Typ';

  @override
  String get rolesUsageEmpty => 'Noch kein Wettbewerb verwendet diese Rolle.';

  @override
  String rolesUsageItem(String contest, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Teilnehmer',
      one: '1 Teilnehmer',
    );
    return '$contest: $_temp0';
  }

  @override
  String rolesUsageLoadFailed(String error) {
    return 'Nutzung konnte nicht geladen werden. $error';
  }

  @override
  String get rolesUsageTitle => 'Wo sie verwendet wird';

  @override
  String get rolesYourRole => 'Ihre Rolle';

  @override
  String get roundTaskChangeButton => 'Aufgabe ändern';

  @override
  String get roundTaskChangeNote =>
      'Eine Änderung wird sofort gespeichert. Die Gruppen bleiben, wie sie sind.';

  @override
  String roundTaskChanged(int round, String task) {
    return 'Runde $round fliegt jetzt $task';
  }

  @override
  String roundTaskChangedBody(String task) {
    return 'Die Gruppen bleiben unverändert. Früher gedruckte Wertungskarten und Bögen zeigen für diese Runde noch $task.';
  }

  @override
  String roundTaskChangedMeanwhile(String task) {
    return 'Diese Runde wurde auf $task geändert, während Sie gewählt haben. Wählen Sie erneut, wenn Sie weiterhin eine andere Aufgabe möchten.';
  }

  @override
  String get roundTaskChosenBody =>
      'Die Gruppen bleiben unverändert. Früher gedruckte Wertungskarten und Bögen zeigen für diese Runde keine Aufgabe.';

  @override
  String get roundTaskClose => 'Schließen';

  @override
  String get roundTaskCompleted =>
      'Der Wettbewerb ist abgeschlossen, daher können seine Aufgaben nicht geändert werden.';

  @override
  String get roundTaskDismiss => 'Ausblenden';

  @override
  String roundTaskFixedBody(int round) {
    return 'Die Aufgabe kann wieder geändert werden, wenn alle Wertungen von Runde $round entfernt sind.';
  }

  @override
  String get roundTaskLocked =>
      'Der Wettbewerb ist gesperrt, daher können seine Aufgaben nicht geändert werden. Entsperren Sie ihn in der Konfiguration.';

  @override
  String get roundTaskMissingBody =>
      'Eine Runde ohne Aufgabe kann keine Wertungen annehmen. Die Wahl einer Aufgabe lässt die Gruppen unverändert.';

  @override
  String roundTaskMissingTitle(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die Runden $rounds brauchen eine Aufgabe',
      one: 'Runde $rounds braucht eine Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String get roundTaskNeeded => 'Braucht eine Aufgabe';

  @override
  String roundTaskNotChanged(int round) {
    return 'Die Aufgabe von Runde $round wurde nicht geändert';
  }

  @override
  String roundTaskOpen(int round, String task, String time) {
    return 'Aufgabe von Runde $round: $task, $time. Details anzeigen';
  }

  @override
  String roundTaskOpenFixed(int round, String task, String time) {
    return 'Aufgabe von Runde $round: $task, $time. Kann nicht geändert werden. Details anzeigen';
  }

  @override
  String roundTaskOpenMissing(int round) {
    return 'Runde $round braucht eine Aufgabe. Aufgabe wählen';
  }

  @override
  String get roundTaskRefused =>
      'Der Wettbewerb hat sich seit dem Öffnen dieser Seite geändert, zum Beispiel weil eine Wertung eingegangen ist. Die Seite zeigt jetzt die neueste Version.';

  @override
  String get scoreAcceptedAutomatically => 'Offiziell · auto';

  @override
  String get scoreAdoptionWaiting =>
      'Markierung als offiziell ist in der Warteschlange';

  @override
  String get scoreAttemptAnyOrder => 'beliebige Reihenfolge';

  @override
  String scoreAttemptCounts(String time) {
    return 'zählt $time';
  }

  @override
  String scoreAttemptCredited(int number) {
    return 'Angerechnete Zeit $number';
  }

  @override
  String get scoreAttemptFormat => 'm:ss.t';

  @override
  String get scoreAttemptFormatWhole => 'm:ss';

  @override
  String get scoreAttemptGap =>
      'Leer vor einem späteren Versuch. Schiebe die Zeiten nach links.';

  @override
  String scoreAttemptLabel(int number) {
    return 'Versuch $number';
  }

  @override
  String scoreAttemptMatched(String target) {
    return 'Zugeordnet zu $target';
  }

  @override
  String scoreAttemptMatchedCounts(String target, String counted) {
    return 'Zugeordnet zu $target · zählt $counted';
  }

  @override
  String scoreAttemptNotFlownAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Versuche',
      one: '$count Versuch',
    );
    return 'Nicht geflogen? Erneutes Enter speichert $_temp0.';
  }

  @override
  String scoreAttemptReads(String time) {
    return 'Gelesen als $time';
  }

  @override
  String scoreAttemptReadsCounts(String time, String counted) {
    return 'Gelesen als $time, zählt $counted';
  }

  @override
  String get scoreAttemptScoredZero => 'Null Punkte';

  @override
  String get scoreAttemptSecondsTooHigh =>
      'Sekunden können nicht über 59 liegen.';

  @override
  String get scoreAttemptSemEmpty => 'nicht geflogen';

  @override
  String get scoreAttemptSemZero => 'null Punkte';

  @override
  String scoreAttemptSemantics(String attempt, String pilot, String state) {
    return '$attempt, $pilot, $state';
  }

  @override
  String scoreAttemptTarget(String time) {
    return 'Ziel $time';
  }

  @override
  String scoreAttemptTooLong(String time) {
    return 'Länger als die $time Arbeitszeit.';
  }

  @override
  String scoreAttemptTooLongWindow(String time) {
    return 'Länger als $time, vom Startsignal bis zum Ende des Landefensters.';
  }

  @override
  String scoreAttemptTooPrecise(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dezimalstellen',
      one: '$count Dezimalstelle',
    );
    return 'Höchstens $_temp0.';
  }

  @override
  String get scoreAttemptUnreadable =>
      'Gib Minuten und Sekunden ein, z. B. 158.2 für 1:58.2.';

  @override
  String get scoreAttemptWholeSeconds =>
      'Dieser Wettbewerb verwendet ganze Sekunden.';

  @override
  String get scoreAttemptZeroRefused =>
      'Poker akzeptiert keine 0. Lass ein nicht erreichtes Ziel leer.';

  @override
  String get scoreAttemptsEnterHint =>
      'Enter wechselt zum nächsten Versuch und speichert nach dem letzten. Bei einem leeren Versuch speichert Enter zweimal die bisherigen Versuche.';

  @override
  String get scoreAttemptsEnterHintOne =>
      'Enter speichert und öffnet den nächsten Piloten.';

  @override
  String scoreAttemptsEntered(int count, int total) {
    return '$count von $total Versuchen';
  }

  @override
  String get scoreAttemptsHeading => 'Versuche';

  @override
  String get scoreAttemptsHeadingNoTask => 'durch die Aufgabe festgelegt';

  @override
  String scoreAttemptsTotalTooLong(String total, String limit) {
    return 'Die Versuche ergeben zusammen $total, mehr als die $limit Arbeitszeit. Prüfe den Zettel.';
  }

  @override
  String scoreAttemptsZeroAll(String pilot) {
    return '0 Punkte für $pilot speichern? Jeder Versuch ist eine Null. Enter bestätigt.';
  }

  @override
  String scoreAttemptsZeroCredited(String pilot) {
    return '0 Punkte für $pilot speichern? Es ist keine angerechnete Zeit eingegeben. Enter bestätigt.';
  }

  @override
  String scoreAttemptsZeroNone(String pilot) {
    return '0 Punkte für $pilot speichern? Es sind keine Versuche eingegeben. Enter bestätigt.';
  }

  @override
  String get scoreAutomaticLocked =>
      'Offiziell (auto). Dieser Punktwert ist gesperrt.';

  @override
  String get scoreAutomaticNote =>
      'Bestätigen Sie, um die Überprüfung zu schließen.';

  @override
  String scoreCheckClean(int count) {
    return 'Alle $count Piloten eingegeben, nichts außerhalb des Bereichs.';
  }

  @override
  String get scoreCheckClose => 'Schließen';

  @override
  String scoreCheckCount(int count) {
    return 'Prüfung: $count';
  }

  @override
  String scoreCheckFewerAttempts(int count, int total) {
    return '$count von $total Versuchen eingegeben';
  }

  @override
  String scoreCheckFindings(int findings, int pilots, int checked) {
    return '$findings zu prüfen für $pilots von $checked Piloten.';
  }

  @override
  String get scoreCheckInformation => 'Information';

  @override
  String get scoreCheckInformationNote =>
      'Informationen blockieren Speichern, Als offiziell markieren und Sperren nie.';

  @override
  String get scoreCheckNoCredited => 'Keine angerechnete Zeit';

  @override
  String scoreCheckSummary(int resolve, int information) {
    return 'Punktprüfung · $resolve zu klären, $information zur Information';
  }

  @override
  String get scoreCheckZeroNoAttempts =>
      'Null Punkte, keine Versuche eingegeben';

  @override
  String get scoreClearAttempts => 'Versuche löschen';

  @override
  String get scoreConfirm => 'Bestätigen';

  @override
  String get scoreConfirmChanged =>
      'Nicht bestätigt: Der Punktwert wurde seit dem Öffnen dieser Zeile geändert. Prüfen Sie die angezeigten Werte und bestätigen Sie erneut.';

  @override
  String scoreConfirmQueued(String pilot) {
    return 'Bestätigung für $pilot ist in der Warteschlange und wird entschieden, wenn dieses Gerät synchronisiert.';
  }

  @override
  String get scoreConfirmQueuedNote =>
      'Bestätigung ist in der Warteschlange; der Dienst entscheidet, wenn dieses Gerät synchronisiert.';

  @override
  String scoreConfirmRefused(String message) {
    return 'Nicht bestätigt: $message';
  }

  @override
  String get scoreConfirmReloadFailed =>
      'Nicht bestätigt: Der Punktwert wurde geändert und die neueren Werte konnten nicht gelesen werden. Aktualisieren Sie, um sie anzuzeigen.';

  @override
  String scoreConfirmTooltip(String pilot) {
    return 'Den automatisch akzeptierten Punktwert von $pilot als Entscheidung des Leiters bestätigen.';
  }

  @override
  String get scoreConfirmTryAgain =>
      'Konnte nicht bestätigt werden. Der Server war beschäftigt oder nicht erreichbar, daher wurde die Bestätigung möglicherweise aufgezeichnet oder nicht. Prüfen Sie die Zeile und versuchen Sie es erneut.';

  @override
  String get scoreConfirmWaiting => 'Bestätigung in der Warteschlange';

  @override
  String get scoreConfirmZero => 'Null bestätigen';

  @override
  String get scoreConfirming => 'Wird bestätigt…';

  @override
  String get scoreConflictChip => 'Konflikt';

  @override
  String get scoreConflictTooltip =>
      'Ein Pilot oder Helfer hat für diesen Flug eine andere Wertung eingegeben. Ihre bleibt bestehen. Prüfen Sie sie unter Eingabekonflikte.';

  @override
  String scoreCrumbRound(int round) {
    return 'Lauf $round';
  }

  @override
  String scoreCumulativePenalty(int count) {
    return '$count gesamt';
  }

  @override
  String get scoreCumulativePenaltyTitle => 'Kumulierte Strafe';

  @override
  String get scoreDiscardAuditReason => 'Vom Wettbewerbsleiter verworfen.';

  @override
  String scoreDiscardDone(String pilot) {
    return 'Punktwert für $pilot verworfen.';
  }

  @override
  String get scoreDiscardFailed =>
      'Der Punktwert konnte nicht verworfen werden. Aktualisieren Sie und versuchen Sie es erneut.';

  @override
  String get scoreDiscardMenu => 'Punktwert verwerfen';

  @override
  String scoreDiscardMessage(String pilot, int round, int group) {
    return 'Punktwert für $pilot in Runde $round, Gruppe $group löschen? Der Flug wird als unbewertet angezeigt.';
  }

  @override
  String get scoreDiscardOfficial =>
      'Dieser Punktwert wurde als offiziell markiert.';

  @override
  String scoreDiscardQueued(String pilot) {
    return 'Verwerfen angefordert für $pilot. Der Punktwert wird gelöscht, wenn der Wettbewerbsdienst es akzeptiert.';
  }

  @override
  String get scoreDiscardTitle => 'Punktwert verwerfen?';

  @override
  String get scoreEnterHint =>
      'Enter geht weiter. Enter auf der Strafe speichert und öffnet den nächsten Piloten.';

  @override
  String scoreEnteredAt(String time) {
    return 'Eingegeben $time';
  }

  @override
  String scoreEnteredBy(String name, String time) {
    return 'Eingegeben von $name · $time';
  }

  @override
  String get scoreFixToSave => 'Korrigieren zum Speichern';

  @override
  String get scoreFlagLateLanding => 'Späte Landung';

  @override
  String get scoreFlagLimiterInvalid => 'Begrenzer ungültig';

  @override
  String get scoreFlagMotorRestart => 'Motorneustart';

  @override
  String get scoreFlagNoAltitude => 'Keine Höhe';

  @override
  String get scoreFlagNoLandingBonus => 'Kein Landebonus';

  @override
  String get scoreFlagOutOfBounds => 'Außerhalb der Grenzen';

  @override
  String get scoreFlagOverThirty => 'Über 30 s zu spät';

  @override
  String get scoreFlagOverflight => 'Überflug';

  @override
  String scoreFlightPenalty(int count) {
    return '$count Flug';
  }

  @override
  String get scoreFlightPenaltyTitle => 'Flugstrafe';

  @override
  String get scoreGroupLabel => 'Gruppenpunktwert';

  @override
  String get scoreHeightLabel => 'Starthöhe (m)';

  @override
  String scoreHighLaunch(int height) {
    return '$height m ist eine hohe Starthöhe. Ist das korrekt? Sie können trotzdem speichern.';
  }

  @override
  String get scoreHistoryAuthorityAdmin => 'Administrator';

  @override
  String get scoreHistoryAuthorityDirector => 'Leiter';

  @override
  String get scoreHistoryAuthorityHelper => 'Helfer';

  @override
  String get scoreHistoryAuthorityParticipant => 'Teilnehmer';

  @override
  String get scoreHistoryAuthoritySystem => 'System';

  @override
  String get scoreHistoryAutomatic => 'System (automatisch)';

  @override
  String get scoreHistoryConfirmed => 'Vom Leiter bestätigt';

  @override
  String get scoreHistoryCurrent => 'Aktuell';

  @override
  String get scoreHistoryDirector => 'Leiter';

  @override
  String get scoreHistoryDiscarded => 'Verworfen';

  @override
  String scoreHistoryDiscardedBy(String actor, String time) {
    return 'Verworfen von $actor · $time';
  }

  @override
  String get scoreHistoryEmpty => 'Es wurden noch keine Punkte eingegeben.';

  @override
  String get scoreHistoryGroupTitle => 'Gruppenverlauf';

  @override
  String scoreHistoryMadeOfficialBy(String who) {
    return 'Offiziell gemacht von $who';
  }

  @override
  String get scoreHistoryMenu => 'Punktverlauf';

  @override
  String get scoreHistoryNotAdopted => 'Nicht übernommen';

  @override
  String get scoreHistoryPending => 'Entscheidung ausstehend';

  @override
  String scoreHistoryReason(String reason) {
    return 'Grund: $reason';
  }

  @override
  String get scoreHistoryReplaced => 'Ersetzt';

  @override
  String scoreHistoryRevision(int revision) {
    return 'Revision $revision';
  }

  @override
  String get scoreHistorySubmission => 'Einreichung';

  @override
  String scoreHistorySubmittedBy(String who) {
    return 'Eingereicht von $who';
  }

  @override
  String scoreHistoryTimesZone(String zone) {
    return 'Zeiten sind in der Wettbewerbszeitzone ($zone).';
  }

  @override
  String scoreHistoryTitle(String pilot) {
    return 'Punktverlauf · $pilot';
  }

  @override
  String get scoreIncomplete => 'Unvollständig';

  @override
  String get scoreIndicatorsLabel => 'Indikatoren';

  @override
  String scoreLandingBad(String value, String hint) {
    return '$value ist nicht in der Landungstabelle. Verwenden Sie $hint';
  }

  @override
  String scoreLandingBand(String display, int points) {
    return '$display · $points';
  }

  @override
  String get scoreLandingFollows =>
      'Folgt dem Feld „Landung“ · Tabellenpunkte eingeben, ↑↓ zum Schalten';

  @override
  String get scoreLandingHeading => 'Landung';

  @override
  String get scoreLandingLabel => 'Landung (Pkt)';

  @override
  String get scoreLandingLate => '0 · spät';

  @override
  String get scoreLandingNoBonus => '0 · kein Bonus';

  @override
  String get scoreLandingOffNoBonus =>
      'Kein Landebonus: Es wird keine Landung eingegeben';

  @override
  String scoreLandingSelected(String display, int points) {
    return '$display · $points Pkt';
  }

  @override
  String scoreLandingTypeHint(String hint) {
    return 'Tabellenpunkte eingeben: $hint';
  }

  @override
  String get scoreLateLanding => 'Späte Landung';

  @override
  String get scoreLateLandingNote => 'Landungsbonus wird nicht vergeben.';

  @override
  String get scoreLimiterInvalid => 'Startbegrenzer ungültig';

  @override
  String get scoreLimiterInvalidNote =>
      'Die Einstellungen des Loggers wichen von den vorgeschriebenen ab. Ergibt 0 Punkte.';

  @override
  String get scoreLoadFailed => 'Die Punkte konnten nicht geladen werden.';

  @override
  String get scoreLoading => 'Punkte werden geladen';

  @override
  String scoreLockAlready(String lock) {
    String _temp0 = intl.Intl.selectLogic(lock, {
      'lock': 'Es ist bereits gesperrt.',
      'other': 'Es ist bereits entsperrt.',
    });
    return '$_temp0 Es ändert sich nichts.';
  }

  @override
  String scoreLockBodyGroup(int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: 'Sperrt die $scores Punktwerte dieser Gruppe.',
      one: 'Sperrt den 1 Punktwert dieser Gruppe.',
    );
    return '$_temp0 Bis zur Entsperrung kann niemand sie eingeben, korrigieren, verschieben oder prüfen.';
  }

  @override
  String scoreLockBodyRound(int groups, int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups Gruppen',
      one: '1 Gruppe',
    );
    String _temp1 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores Punktwerte',
      one: '1 Punktwert',
    );
    return 'Sperrt $_temp0 und $_temp1 dieser Runde. Bis zur Entsperrung kann niemand sie eingeben, korrigieren, verschieben oder prüfen.';
  }

  @override
  String scoreLockBodyScore(int round, String group) {
    return 'Bis zur Entsperrung kann niemand diesen Punktwert in Runde $round, Gruppe $group eingeben, korrigieren, verschieben oder prüfen.';
  }

  @override
  String get scoreLockClose => 'Schließen';

  @override
  String get scoreLockConfirm => 'Sperren';

  @override
  String get scoreLockCoverageChanged =>
      'Was gesperrt wird, hat sich geändert, während der Dialog offen war. Die Zahlen oben sind aktualisiert; prüfen Sie sie und bestätigen Sie erneut.';

  @override
  String get scoreLockDoneGroup => 'Gruppe gesperrt.';

  @override
  String get scoreLockDoneRound => 'Runde gesperrt.';

  @override
  String get scoreLockDoneScore => 'Punktwert gesperrt.';

  @override
  String get scoreLockFailed => 'Die Sperre konnte nicht geändert werden.';

  @override
  String get scoreLockFollowUpFailed =>
      'Entsperrt, aber die Ergebnisse konnten nicht aktualisiert werden. Versuchen Sie es erneut, um abzuschließen.';

  @override
  String get scoreLockMenuGroup => 'Gruppe sperren';

  @override
  String get scoreLockMenuRound => 'Runde sperren';

  @override
  String get scoreLockMenuScore => 'Punktwert sperren';

  @override
  String get scoreLockNoteAdmin => 'Verwaltung gesperrt: Zuerst entsperren';

  @override
  String get scoreLockNoteHelp => 'Nur Wettbewerbsleiter sehen diese Notiz.';

  @override
  String get scoreLockNoteLabel => 'Notiz (optional)';

  @override
  String get scoreLockNoteUnsavedRow =>
      'Zuerst die Änderungen dieser Zeile speichern oder verwerfen';

  @override
  String get scoreLockNoteUnsavedRows =>
      'Zuerst die nicht gespeicherten Zeilen speichern oder verwerfen';

  @override
  String get scoreLockRetry => 'Erneut versuchen';

  @override
  String get scoreLockStale =>
      'Dies wurde geändert, während der Dialog offen war. Die Seite zeigt jetzt den gespeicherten Stand; versuchen Sie es erneut.';

  @override
  String scoreLockTitleGroup(String group, int round) {
    return 'Gruppe $group von Runde $round sperren?';
  }

  @override
  String scoreLockTitleRound(int round) {
    return 'Runde $round sperren?';
  }

  @override
  String scoreLockTitleScore(String pilot) {
    return 'Punktwert von $pilot sperren?';
  }

  @override
  String get scoreLockToolbarHint =>
      'Sperrt diese Gruppe, sodass nichts darin geändert werden kann.';

  @override
  String get scoreLockedLater =>
      'Gesperrten Punktwert korrigieren · Spätere Version';

  @override
  String scoreLockedScoresChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Punktwerte gesperrt',
      one: '1 Punktwert gesperrt',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen wurden seit dem Öffnen geändert.',
      one: '1 Zeile wurde seit dem Öffnen geändert.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen als offiziell markiert.',
      one: '1 Zeile als offiziell markiert.',
    );
    return '$_temp0';
  }

  @override
  String get scoreMarkAllNoneValid =>
      'Keine Zeile ist bereit, als offiziell markiert zu werden. Speichern oder verwerfen Sie bearbeitete Zeilen, warten Sie auf ein laufendes Speichern oder öffnen Sie zuerst eine Überprüfung.';

  @override
  String get scoreMarkAllNothing => 'Nichts wurde als offiziell markiert.';

  @override
  String get scoreMarkAllOfficial =>
      'Alle gültigen Zeilen als offiziell markieren';

  @override
  String scoreMarkAllQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen warten auf die Synchronisierung.',
      one: '1 Zeile wartet auf die Synchronisierung.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllRefused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen wurden abgelehnt.',
      one: '1 Zeile wurde abgelehnt.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllRetry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen wurden nicht markiert; versuchen Sie sie erneut.',
      one: '1 Zeile wurde nicht markiert; versuchen Sie es erneut.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipClosed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gesperrte Zeilen werden ausgelassen.',
      one: '1 gesperrte Zeile wird ausgelassen.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipEdited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen mit ungespeicherten Änderungen werden ausgelassen.',
      one: '1 Zeile mit ungespeicherten Änderungen wird ausgelassen.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipRetired(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zurückgetretene Piloten werden ausgelassen.',
      one: '1 zurückgetretener Pilot wird ausgelassen.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen mit einer offenen Überprüfung werden ausgelassen.',
      one: '1 Zeile mit einer offenen Überprüfung wird ausgelassen.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Zeilen warten bereits auf die Synchronisierung und werden ausgelassen.',
      one: '1 Zeile wartet bereits auf die Synchronisierung und wird ausgelassen.',
    );
    return '$_temp0';
  }

  @override
  String get scoreMarkOfficial => 'Als offiziell markieren';

  @override
  String get scoreMarkOfficialChanged =>
      'Nicht als offiziell markiert: Die Eingabe des Piloten oder der Punktwert wurde seit dem Öffnen dieser Zeile geändert. Prüfen Sie die angezeigten Werte und markieren Sie sie erneut als offiziell.';

  @override
  String get scoreMarkOfficialClosed =>
      'Die Eingabe ist für diese Zeile geschlossen.';

  @override
  String get scoreMarkOfficialEdited =>
      'Speichern oder verwerfen Sie zuerst Ihre Änderungen.';

  @override
  String scoreMarkOfficialFailed(String message) {
    return 'Nicht als offiziell markiert. $message';
  }

  @override
  String get scoreMarkOfficialMarking => 'Wird als offiziell markiert…';

  @override
  String scoreMarkOfficialQueued(String pilot) {
    return 'Die Markierung als offiziell für $pilot ist in der Warteschlange und wird überprüft, wenn dieses Gerät synchronisiert.';
  }

  @override
  String get scoreMarkOfficialRefresh => 'Aktualisieren';

  @override
  String scoreMarkOfficialRefused(String message) {
    return 'Nicht als offiziell markiert: $message';
  }

  @override
  String get scoreMarkOfficialRefusedNoReason =>
      'Nicht als offiziell markiert: Der Server hat es abgelehnt.';

  @override
  String get scoreMarkOfficialReloadFailed =>
      'Nicht als offiziell markiert: Die Eingabe des Piloten oder der Punktwert wurde geändert und die neueren Werte konnten nicht gelesen werden. Aktualisieren Sie, um sie anzuzeigen.';

  @override
  String get scoreMarkOfficialRetry => 'Erneut versuchen';

  @override
  String scoreMarkOfficialTooltip(String pilot) {
    return 'Die Eingabe von $pilot als offiziellen Punktwert akzeptieren.';
  }

  @override
  String get scoreMarkOfficialTryAgain =>
      'Nicht als offiziell markiert. Der Server ist beschäftigt oder nicht erreichbar. Es wurde nichts geändert; versuchen Sie es erneut.';

  @override
  String get scoreMarkOfficialWaiting =>
      'In der Warteschlange; der Dienst entscheidet, wenn dieses Gerät synchronisiert.';

  @override
  String scoreMoreTooltip(String pilot) {
    return 'Mehr für $pilot';
  }

  @override
  String get scoreMotorRestart => 'Motorneustart';

  @override
  String get scoreMotorRestartNonDroppable =>
      'Bewertet mit 0, und die Null kann nicht verworfen werden.';

  @override
  String get scoreMotorRestartZero => 'Bewertet mit 0.';

  @override
  String get scoreNoAltitude => 'Keine Höhe aufgezeichnet';

  @override
  String get scoreNoAltitudeNote => 'Bewertet mit 0.';

  @override
  String get scoreNoApiClient => 'Kein API-Client verfügbar.';

  @override
  String get scoreNoAttempts => 'Null Punkte, keine Versuche';

  @override
  String get scoreNoLandingBonus => 'Kein Landebonus';

  @override
  String get scoreNoLandingBonusNote =>
      'Laut Regeln gibt es für diese Landung keinen Bonus. Die Flugzeit zählt.';

  @override
  String get scoreNoLandingTable => 'Keine Landungstabelle';

  @override
  String get scoreNoLandingTableBand =>
      'Der Wettbewerb hat keine Landungstabelle. Wählen Sie eine auf der Konfigurationsseite.';

  @override
  String get scoreNoMatrixBody =>
      'Zeichnen Sie zuerst die Matrix. Dann können hier Punkte eingegeben werden.';

  @override
  String get scoreNoMatrixTitle => 'Dieser Wettbewerb hat noch keine Matrix.';

  @override
  String get scoreNoPilotsBody =>
      'Jeder Pilot, der hier zugewiesen ist, ist abwesend oder zurückgetreten.';

  @override
  String get scoreNoPilotsTitle => 'Keine Piloten in dieser Gruppe.';

  @override
  String get scoreNoTaskAction => 'Aufgabe auf der Matrix-Seite wählen';

  @override
  String get scoreNoTaskBody =>
      'Die Aufgabe legt fest, welche Versuche eingegeben werden und wie sie gewertet werden. Dieser Lauf kann daher noch keine Ergebnisse annehmen. Die Piloten sind unten aufgeführt und für die Eingabe gesperrt.';

  @override
  String scoreNoTaskRow(int round) {
    return 'Gesperrt für die Eingabe, bis Lauf $round eine Aufgabe hat';
  }

  @override
  String scoreNoTaskTitle(int round) {
    return 'Lauf $round hat keine Aufgabe';
  }

  @override
  String get scoreNoTeam => 'Kein Team';

  @override
  String scoreNotCountedSemantic(String score) {
    return '$score, zählt nicht für die Runde';
  }

  @override
  String get scoreNotSavedNote => 'nicht gespeichert';

  @override
  String get scoreOffLateLanding => 'Aus, solange „Späte Landung“ aktiv ist';

  @override
  String get scoreOffLimiterInvalid =>
      'Aus, solange „Startbegrenzer ungültig“ aktiv ist';

  @override
  String get scoreOffOverThirty =>
      'Aus, solange „Mehr als 30 Sekunden zu spät“ aktiv ist';

  @override
  String get scoreOpenForEntry => 'Offen für Eingabe';

  @override
  String get scoreOpenMatrix => 'Matrix öffnen';

  @override
  String get scoreOutOfBounds => 'Außerhalb der Grenzen';

  @override
  String get scoreOutOfBoundsNote =>
      'Mehr als 75 m vom Marker gelandet. Bewertet mit 0.';

  @override
  String get scoreOutOfBoundsZoneNote =>
      'Außerhalb der vom Wettbewerbsleiter festgelegten Landezone gelandet. Ergibt 0 Punkte.';

  @override
  String get scoreOverThirty => 'Mehr als 30 Sekunden zu spät';

  @override
  String get scoreOverThirtyNote =>
      'Mehr als 30 Sekunden nach dem Ende der Arbeitszeit gelandet. Ergibt 0 Punkte.';

  @override
  String get scoreOverflight => 'Überflug > 1 Min';

  @override
  String get scoreOverflightHint =>
      'Die Zeit liegt mehr als eine Minute über der Zielzeit. War der Flug so weit darüber, markieren Sie ihn als Überflug, der 0 Punkte ergibt.';

  @override
  String get scoreOverflightNote =>
      'Mehr als eine Minute über der Zielzeit. Ergibt 0 Punkte.';

  @override
  String get scorePenaltiesLabel => 'Strafen';

  @override
  String scorePenaltyCumulativeApplied(String count) {
    return 'Angewendet: $count Punkte von der Wettbewerbssumme.';
  }

  @override
  String get scorePenaltyCumulativeContestTotal => 'Wettbewerbssumme';

  @override
  String get scorePenaltyCumulativeHelp1 => 'Abgezogen von der ';

  @override
  String get scorePenaltyCumulativeHelp2 => '. ';

  @override
  String get scorePenaltyCumulativeHelp3 =>
      ', und zählt weiterhin, wenn dieser Flug wiederholt wird.';

  @override
  String get scorePenaltyCumulativeInvalid =>
      'Eine ganze Anzahl von Punkten, 0 oder mehr.';

  @override
  String get scorePenaltyCumulativeNeverDropped => 'Nie verworfen';

  @override
  String get scorePenaltyCumulativeNone => 'Keine kumulierte Strafe.';

  @override
  String get scorePenaltyCumulativeOnly =>
      'Vom Endergebnis abgezogen. Bleibt bestehen, wenn dieser Lauf gestrichen wird. Diese Disziplin hat keine Flugstrafe.';

  @override
  String get scorePenaltyCumulativeRemoved =>
      'Entfernt. Das Entfernen wird als offizielle Korrektur aufgezeichnet.';

  @override
  String get scorePenaltyFlightDropped => 'Verworfen';

  @override
  String get scorePenaltyFlightHelp1 => 'Abgezogen von ';

  @override
  String get scorePenaltyFlightHelp2 => ' (nie unter 0). ';

  @override
  String get scorePenaltyFlightHelp3 => ', wenn diese Runde verworfen wird.';

  @override
  String get scorePenaltyFlightThisFlight => 'dieser Flug';

  @override
  String get scorePenaltyGuidance =>
      'Hinweise zu Strafen (nur zur Orientierung)';

  @override
  String get scorePenaltyGuideLastLaunch =>
      'Landung nach dem Fenster des letzten Starts von Aufgabe C';

  @override
  String get scorePenaltyGuideNote =>
      'Für einen Versuch zählt nur die höchste Sicherheitsstrafe. Bodenkontakt in einer Sicherheitszone ist keine Null: Der Versuch behält seine Zeit.';

  @override
  String get scorePenaltyGuideObject =>
      'Modell berührt einen Gegenstand oder den Boden innerhalb einer Sicherheitszone';

  @override
  String get scorePenaltyGuideOutside =>
      'Flugmodell berührt außerhalb einer Sicherheitszone eine andere Person als seinen Piloten';

  @override
  String get scorePenaltyGuidePerson =>
      'Flugmodell berührt eine Person innerhalb einer Sicherheitszone';

  @override
  String get scorePenaltyGuideRetrieve =>
      'Start außerhalb des Feldes beim Bergen eines Modells';

  @override
  String get scorePenaltyGuideTime =>
      'Flug außerhalb der Prüfzeit, Arbeitszeit oder des Landefensters';

  @override
  String get scorePenaltyNone => 'Keine';

  @override
  String get scorePenaltyRemoveBody =>
      'Das Entfernen ist eine offizielle Punktkorrektur. Geben Sie den Grund an, um ihn aufzuzeichnen.';

  @override
  String get scorePenaltyRemoveButton => 'Strafe entfernen';

  @override
  String get scorePenaltyRemoveReason => 'Korrekturgrund';

  @override
  String scorePenaltyRemoveTitleMany(int count) {
    return 'Strafen von $count entfernen?';
  }

  @override
  String scorePenaltyRemoveTitleOne(String pilot) {
    return 'Strafe von $pilot entfernen?';
  }

  @override
  String get scorePenaltyRemoved => 'Entfernt';

  @override
  String get scorePickerCanChange => 'Aufgabe kann noch geändert werden';

  @override
  String get scorePickerGoTo => 'Gehe zu…';

  @override
  String get scorePickerNoTask => 'Keine Aufgabe';

  @override
  String get scorePickerNoTaskNote =>
      'Keine Aufgabe festgelegt: kann keine Ergebnisse annehmen';

  @override
  String get scorePilotEntryChip => 'Piloteneingabe';

  @override
  String get scorePilotEntryTooltip =>
      'Eingetragen von einem Piloten oder Helfer.';

  @override
  String scorePilotNo(int number) {
    return 'Nr. $number';
  }

  @override
  String scorePointsNote(String points) {
    return '$points Pkt';
  }

  @override
  String get scorePreviewTooltip =>
      'Vorschau. Wird gespeichert, wenn Sie die Zeile speichern.';

  @override
  String scoreRawFrom(String sum) {
    return 'aus $sum';
  }

  @override
  String get scoreRawLabel => 'Rohpunktwert';

  @override
  String get scoreReFlightDetailsMenu => 'Wiederflug-Details';

  @override
  String get scoreReFlightGranted => 'Wiederflug für Piloten gewährt';

  @override
  String scoreReenterForTask(String task) {
    return 'Für Aufgabe $task neu eingeben';
  }

  @override
  String get scoreRefresh => 'Aktualisieren';

  @override
  String scoreReinstateBody(String pilot, int round) {
    return '$pilot wird ab Runde $round wieder fliegen. Ihre unbewerteten Flüge zählen wieder als fehlend.';
  }

  @override
  String get scoreReinstateButton => 'Piloten wiederherstellen';

  @override
  String scoreReinstateMenu(int round) {
    return 'Piloten wiederherstellen (aus Runde $round zurückgetreten)';
  }

  @override
  String scoreReinstateTitle(String pilot) {
    return '$pilot wiederherstellen?';
  }

  @override
  String scoreReinstated(String pilot) {
    return '$pilot wiederhergestellt.';
  }

  @override
  String scoreRetireAnyway(int round) {
    return 'Trotzdem ab Runde $round ausscheiden lassen';
  }

  @override
  String scoreRetireBody(String pilot, int round) {
    return '$pilot tritt ab Runde $round zurück. Ihre unbewerteten Flüge ab dann fehlen nicht, und die Punkteingabe ist für sie geschlossen.';
  }

  @override
  String get scoreRetireButton => 'Piloten zurücktreten lassen';

  @override
  String scoreRetireChoiceHeading(int round) {
    return 'Ausscheiden ab Runde $round:';
  }

  @override
  String scoreRetireInstead(int round) {
    return 'Stattdessen ab Runde $round ausscheiden lassen';
  }

  @override
  String scoreRetireKeptScores(int count, int round) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count bereits eingegebene Punktwerte ab Runde $round bleiben und zählen weiterhin.',
      one:
          '1 bereits eingegebener Punktwert ab Runde $round bleibt und zählt weiterhin.',
    );
    return '$_temp0';
  }

  @override
  String get scoreRetireMenu => 'Piloten ab dieser Runde zurücktreten lassen';

  @override
  String get scoreRetireNoChanges => 'Keine Änderungen an der Rundenzahl.';

  @override
  String scoreRetireStranded(String pilot, int round) {
    return '$pilot hat bereits Einträge ab Runde $round, würde also vor ihnen ausscheiden:';
  }

  @override
  String scoreRetireStrandedEntry(int round, int group, String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'waiting': 'wartet auf Sie',
      'other': 'offiziell',
    });
    return 'Runde $round, Gruppe $group: $_temp0';
  }

  @override
  String scoreRetireStrandedHint(int round) {
    return 'Ein Ausscheiden ab Runde $round behält jeden Eintrag in einer Runde, die der Pilot geflogen ist.';
  }

  @override
  String scoreRetireTitle(String pilot) {
    return '$pilot zurücktreten lassen?';
  }

  @override
  String scoreRetiredFromRound(String pilot, int round) {
    return '$pilot ist aus Runde $round zurückgetreten.';
  }

  @override
  String scoreRetiredNote(int round) {
    return 'Aus Runde $round zurückgetreten';
  }

  @override
  String get scoreRevert => 'Zurücksetzen';

  @override
  String get scoreReviewChip => 'Überprüfung';

  @override
  String get scoreReviewChipLocked => 'Überprüfung · gesperrt';

  @override
  String get scoreRoundInProgress => 'Runde in Bearbeitung';

  @override
  String get scoreRoundNotFlown => 'Runde nicht geflogen';

  @override
  String get scoreRoundScored => 'Runde bewertet';

  @override
  String scoreRowNotCounted(String pilot) {
    return '$pilot: Dieser Flug zählt nicht für die Runde';
  }

  @override
  String scoreSaveAllZeroBody(int count, String pilots) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Diese $count Zeilen werden als Nullen gespeichert: $pilots.',
      one: 'Diese Zeile wird als Null gespeichert: $pilots.',
    );
    return '$_temp0';
  }

  @override
  String get scoreSaveAllZeroCancel => 'Zurück';

  @override
  String get scoreSaveAllZeroConfirm => 'Bestätigen und speichern';

  @override
  String get scoreSaveAllZeroTitle => 'Nullwerte bestätigen';

  @override
  String get scoreSaveKeepMine => 'Meine Werte beibehalten';

  @override
  String get scoreSaveNeedsZeroConfirm =>
      'Bestätigen Sie die Null oben, um „Zeile speichern“ zu aktivieren.';

  @override
  String scoreSaveNotSaved(String message) {
    return 'Nicht gespeichert. $message Ihre Werte werden beibehalten.';
  }

  @override
  String get scoreSaveNothingEntered => 'nichts eingegeben';

  @override
  String get scoreSaveRefresh => 'Aktualisieren';

  @override
  String scoreSaveRefused(String reason) {
    return 'Abgelehnt: $reason. Ihre Werte werden beibehalten.';
  }

  @override
  String get scoreSaveRefusedNoReason => 'die Eingabe wurde nicht akzeptiert';

  @override
  String get scoreSaveRetry => 'Erneut versuchen';

  @override
  String get scoreSaveRow => 'Zeile speichern';

  @override
  String scoreSaveStaleText(String mine, String newer) {
    return 'Diese Zeile wurde seit dem Öffnen geändert. Ihre Werte: $mine. Neuere Werte: $newer.';
  }

  @override
  String get scoreSaveTakeNewer => 'Neuere Werte übernehmen';

  @override
  String scoreSavedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zeilen',
      one: 'Zeile',
    );
    return '$count $_temp0 gespeichert.';
  }

  @override
  String get scoreSaving => 'Wird gespeichert…';

  @override
  String scoreSavingRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen werden gespeichert…',
      one: '1 Zeile wird gespeichert…',
    );
    return '$_temp0';
  }

  @override
  String get scoreSemAcceptedAuto => 'automatisch akzeptiert';

  @override
  String get scoreSemLocked => 'gesperrt';

  @override
  String get scoreSemNotEntered => 'nicht eingegeben';

  @override
  String get scoreSemOfficial => 'offiziell';

  @override
  String get scoreSemRetired => 'zurückgetreten';

  @override
  String get scoreSemSubmitted => 'von einem Teilnehmer eingereicht';

  @override
  String get scoreSemUnsaved => 'ungespeicherte Änderungen';

  @override
  String get scoreStaleAnyOrder =>
      'Die Zeiten werden vom längsten zum kürzesten verglichen, da diese Aufgabe sie in beliebiger Reihenfolge annimmt.';

  @override
  String get scoreStaleAttempt => 'Versuch';

  @override
  String scoreStaleDiffers(String value) {
    return '$value · unterschiedlich';
  }

  @override
  String get scoreStaleKeep => 'Meine behalten und speichern';

  @override
  String get scoreStalePenalty => 'Kumulative Strafe';

  @override
  String get scoreStaleTake => 'Gespeicherte Versuche verwenden';

  @override
  String get scoreStaleTheirs => 'Auf dem anderen Gerät gespeichert';

  @override
  String scoreStaleTime(int number) {
    return 'Zeit $number';
  }

  @override
  String get scoreStaleTitle =>
      'Diese Zeile wurde während der Eingabe auf einem anderen Gerät gespeichert.';

  @override
  String get scoreStaleYours => 'Deine (nicht gespeichert)';

  @override
  String get scoreStatusLocked => 'Gesperrt';

  @override
  String get scoreStatusNotEntered => 'Nicht eingegeben';

  @override
  String get scoreStatusOfficial => 'Offiziell';

  @override
  String get scoreStatusRetired => 'Zurückgetreten';

  @override
  String get scoreStatusSubmitted => 'Eingereicht';

  @override
  String get scoreStatusUnsaved => 'Ungespeichert';

  @override
  String get scoreSumAttempt => 'Versuch';

  @override
  String get scoreSumCounts => 'Zählt';

  @override
  String scoreSumLimited(String time, int count) {
    return 'Begrenzt auf die Arbeitszeit minus 1 s für jeden gewerteten Versuch: $time − $count s';
  }

  @override
  String scoreSumMatched(String time) {
    return '$time (zugeordnet)';
  }

  @override
  String get scoreSumMost => 'Höchstwert';

  @override
  String get scoreSumNotFlown => 'Nicht geflogen';

  @override
  String scoreSumPoints(String points) {
    return '$points Punkte';
  }

  @override
  String get scoreSumRaw => 'Rohpunktzahl';

  @override
  String scoreSumTarget(String time) {
    return '$time (Ziel)';
  }

  @override
  String get scoreSumTitlePreview =>
      'So setzt sich die Punktzahl zusammen · Vorschau, nicht gespeichert';

  @override
  String get scoreSumTitleSaved =>
      'So setzt sich die Punktzahl zusammen · gespeichert';

  @override
  String get scoreSumTotal => 'Gesamt, gewertet';

  @override
  String get scoreSumTyped => 'Wie eingegeben';

  @override
  String get scoreSumZero => '0 (null Punkte)';

  @override
  String get scoreTaskChange => 'Aufgabe auf der Matrix-Seite ändern';

  @override
  String scoreTaskChanged(int round, String now, String was) {
    return 'Die Aufgabe von Lauf $round wurde auf einem anderen Gerät geändert: jetzt Aufgabe $now (zuvor Aufgabe $was).';
  }

  @override
  String get scoreTaskChangedCleared =>
      'Diese nicht gespeicherten Zeiten wurden für die alte Aufgabe eingegeben und gelöscht. Gib sie anhand der Zettel erneut ein:';

  @override
  String scoreTaskChangedEnter(String pilot) {
    return 'Zeiten von $pilot eingeben';
  }

  @override
  String scoreTaskChangedFromNone(int round, String now) {
    return 'Lauf $round hat jetzt eine Aufgabe: Aufgabe $now.';
  }

  @override
  String scoreTaskChangedRow(String pilot, String times) {
    return '$pilot: $times';
  }

  @override
  String scoreTaskChangedToNone(int round, String was) {
    return 'Die Aufgabe von Lauf $round wurde auf einem anderen Gerät entfernt (zuvor Aufgabe $was). Er kann erst wieder Ergebnisse annehmen, wenn eine Aufgabe gewählt wird.';
  }

  @override
  String scoreTaskEnterAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gib alle $count Versuche ein, in der Reihenfolge des Fliegens',
      one: 'Gib den Versuch ein',
    );
    return '$_temp0';
  }

  @override
  String scoreTaskEnterLast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Gib die letzten $count Versuche ein, in der Reihenfolge des Fliegens',
      one: 'Gib den letzten Versuch ein',
    );
    return '$_temp0';
  }

  @override
  String scoreTaskEnterLongest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gib die $count längsten Versuche ein, in beliebiger Reihenfolge',
      one: 'Gib den längsten Versuch ein',
    );
    return '$_temp0';
  }

  @override
  String get scoreTaskEnterOnly => 'Gib den einen Versuch ein';

  @override
  String get scoreTaskEnterTargets =>
      'Gib für jedes erreichte Ziel eine angerechnete Zeit ein';

  @override
  String scoreTaskEyebrow(int round, String task) {
    return 'Aufgabe von Lauf $round · Aufgabe $task';
  }

  @override
  String get scoreTaskFixed => 'Festgelegt: Dieser Lauf hat Ergebnisse';

  @override
  String get scoreTaskLongest => 'Längste akzeptierte Zeit';

  @override
  String get scoreTaskMost => 'Höchstwert pro Versuch';

  @override
  String scoreTaskMostRising(String first, String last) {
    return '$first bis $last';
  }

  @override
  String get scoreTaskMostTarget => 'Das Ziel';

  @override
  String get scoreTaskPokerHint =>
      'Gib die angerechnete Zeit ein: das vom Piloten gerufene und erreichte Ziel, nicht die geflogene Zeit. Bei einem letzten Aufruf von „Ende der Arbeitszeit“ gib die bis zum Ende geflogene Zeit ein. Ein nicht erreichtes Ziel bleibt leer; 0 wird nicht akzeptiert.';

  @override
  String get scoreTaskTotal => 'Gesamt';

  @override
  String scoreTaskTotalLimit(String time) {
    return 'höchstens $time − 1 s pro gewertetem Versuch';
  }

  @override
  String get scoreTaskTotalNone => 'keine Begrenzung';

  @override
  String get scoreTaskWorking => 'Arbeitszeit';

  @override
  String get scoreTaskWorkingNone =>
      'Keine · jeder Start hat sein eigenes Fenster';

  @override
  String get scoreTimeLabel => 'Flugzeit (m:ss)';

  @override
  String get scoreToolbarFirstGroup => 'Erste Gruppe';

  @override
  String get scoreToolbarFirstRound => 'Erste Runde';

  @override
  String scoreToolbarGroupChoice(String letter) {
    return 'Gruppe $letter';
  }

  @override
  String get scoreToolbarGroupHistory => 'Gruppenverlauf';

  @override
  String scoreToolbarGroupTitle(String letter, int count) {
    return 'Gruppe $letter von $count';
  }

  @override
  String scoreToolbarGroups(int count) {
    return '$count Gruppen';
  }

  @override
  String get scoreToolbarLastGroup => 'Letzte Gruppe';

  @override
  String get scoreToolbarLastRound => 'Letzte Runde';

  @override
  String get scoreToolbarLock => 'Sperren…';

  @override
  String get scoreToolbarLockHint =>
      'Sperren ist in diesem Build noch nicht verfügbar.';

  @override
  String get scoreToolbarMoreTooltip => 'Weitere Gruppenaktionen';

  @override
  String get scoreToolbarNextGroup => 'Nächste Gruppe';

  @override
  String get scoreToolbarNextRound => 'Nächste Runde';

  @override
  String scoreToolbarPilots(int count) {
    return '$count Piloten';
  }

  @override
  String get scoreToolbarPrevGroup => 'Vorherige Gruppe';

  @override
  String get scoreToolbarPrevRound => 'Vorherige Runde';

  @override
  String scoreToolbarRoundChoice(int ordinal) {
    return 'Runde $ordinal';
  }

  @override
  String scoreToolbarRoundTitle(int current, int total) {
    return 'Runde $current von $total';
  }

  @override
  String get scoreToolbarSave => 'Speichern';

  @override
  String scoreToolbarSaveRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zeilen',
      one: 'Zeile',
    );
    return '$count $_temp0 speichern';
  }

  @override
  String get scoreToolbarScoreCheck => 'Punktprüfung';

  @override
  String get scoreToolbarShowFocusOrder => 'Tastaturreihenfolge anzeigen';

  @override
  String get scoreTurnOnNoAltitude => '„Keine Höhe aufgezeichnet“ aktivieren';

  @override
  String get scoreTurnOnOverflight => '„Überflug > 1 Min“ aktivieren';

  @override
  String scoreUnlockBodyGroup(int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other:
          'Hebt die eigene Sperre dieser Gruppe für ihre $scores Punktwerte auf.',
      one: 'Hebt die eigene Sperre dieser Gruppe für ihren 1 Punktwert auf.',
    );
    return '$_temp0 Einzeln gesperrte Punktwerte bleiben gesperrt, und die Eingabe hängt weiterhin von Runde und Wettbewerb ab.';
  }

  @override
  String scoreUnlockBodyRound(int groups, int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups Gruppen',
      one: '1 Gruppe',
    );
    String _temp1 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores Punktwerte',
      one: '1 Punktwert',
    );
    return 'Hebt die Sperre dieser Runde für $_temp0 und $_temp1 auf. Einzeln gesperrte Gruppen und Punktwerte bleiben gesperrt, und die Eingabe hängt weiterhin vom Wettbewerb ab.';
  }

  @override
  String scoreUnlockBodyScore(int round, String group) {
    return 'Hebt die eigene Sperre dieses Punktwerts in Runde $round, Gruppe $group auf. Die Eingabe hängt auch von Gruppe, Runde und Wettbewerb ab: Ist eines davon gesperrt oder der Wettbewerb abgeschlossen, bleibt die Eingabe geschlossen.';
  }

  @override
  String get scoreUnlockConfirm => 'Entsperren';

  @override
  String get scoreUnlockDoneGroup => 'Gruppe entsperrt.';

  @override
  String get scoreUnlockDoneRound => 'Runde entsperrt.';

  @override
  String get scoreUnlockDoneScore => 'Punktwert entsperrt.';

  @override
  String get scoreUnlockMenuGroup => 'Gruppe entsperren';

  @override
  String get scoreUnlockMenuRound => 'Runde entsperren';

  @override
  String get scoreUnlockMenuScore => 'Punktwert entsperren';

  @override
  String scoreUnlockTitleGroup(String group, int round) {
    return 'Gruppe $group von Runde $round entsperren?';
  }

  @override
  String scoreUnlockTitleRound(int round) {
    return 'Runde $round entsperren?';
  }

  @override
  String scoreUnlockTitleScore(String pilot) {
    return 'Punktwert von $pilot entsperren?';
  }

  @override
  String get scoreUnsavedActionClose => 'App schließen';

  @override
  String get scoreUnsavedActionLeave => 'diese Gruppe verlassen';

  @override
  String scoreUnsavedBody(int count, String action) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Zeilen haben nicht gespeicherte Bewertungen. Soll ich sie speichern, bevor Sie $action?',
      one:
          '1 Zeile hat nicht gespeicherte Bewertungen. Soll ich sie speichern, bevor Sie $action?',
    );
    return '$_temp0';
  }

  @override
  String get scoreUnsavedCloseTitle => 'RC Soar Score schließen?';

  @override
  String get scoreUnsavedDiscard => 'Verwerfen';

  @override
  String scoreUnsavedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ungespeicherte Zeilen',
      one: '1 ungespeicherte Zeile',
    );
    return '$_temp0';
  }

  @override
  String get scoreUnsavedStay => 'Bleiben';

  @override
  String get scoreUnsavedTitle => 'Ungespeicherte Punkte';

  @override
  String get scoreZeroConfirmed =>
      'Null bestätigt. Speichern Sie die Zeile, um sie aufzuzeichnen.';

  @override
  String get scoreZeroHeight =>
      '0 m ist keine Starthöhe. Beim Speichern als „Keine Höhe aufgezeichnet“ wird mit 0 bewertet.';

  @override
  String get scoreZeroLimiterInvalid => 'Ergibt 0: Startbegrenzer ungültig';

  @override
  String get scoreZeroOverThirty => 'Ergibt 0: mehr als 30 Sekunden zu spät';

  @override
  String get scoreZeroStatusConfirmed => '0 Punkte · bestätigt';

  @override
  String get scoreZeroStatusCredited => '0 Punkte · keine angerechnete Zeit';

  @override
  String get scoreZeroWhy =>
      'Beim Speichern wird für diesen Piloten mit 0 bewertet.';

  @override
  String get scoreZeroWhyBlank =>
      'Nichts ist eingegeben. Beim Speichern wird „Kein Flug“, eine Null, aufgezeichnet.';

  @override
  String get scoreZeroWhyLandingNoTime =>
      'Landung ergibt ohne Flugzeit 0 Punkte. Gib die Zeit ein oder bestätige die Null.';

  @override
  String get scoreZeroWhyLateNoTime =>
      'Späte Landung ergibt ohne Flugzeit 0 Punkte. Gib die Zeit ein oder bestätige die Null.';

  @override
  String get scoreZeroWhyNoBonusNoTime =>
      '„Kein Landebonus“ ergibt ohne Flugzeit 0 Punkte. Gib die Zeit ein oder bestätige die Null.';

  @override
  String get scoresBecomeOfficialEndOfGroup => 'Am Ende der Fluggruppe';

  @override
  String get scoresBecomeOfficialEndOfGroupHelp =>
      'Wenn alle Punkte einer Fluggruppe eingereicht wurden, akzeptiert der Wettbewerb sie.';

  @override
  String get scoresBecomeOfficialEndOfRound => 'Am Ende der Runde';

  @override
  String get scoresBecomeOfficialEndOfRoundHelp =>
      'Wenn alle Punkte einer Runde eingereicht wurden, akzeptiert der Wettbewerb sie. Dies ist die Standardeinstellung für einen neuen Wettbewerb.';

  @override
  String get scoresBecomeOfficialHelp =>
      'Eingereichte Punkte sind vorläufig, bis sie offiziell werden. Dies ändert sich nicht, wenn Ergebnisse veröffentlicht werden.';

  @override
  String get scoresBecomeOfficialLabel => 'Punkte werden offiziell';

  @override
  String get scoresBecomeOfficialManual => 'Manuell';

  @override
  String get scoresBecomeOfficialManualHelp =>
      'Nur Sie machen Punkte offiziell, jeweils einen Piloten oder eine Gruppe auf einmal.';

  @override
  String scoringEnteredOfficialCount(int entered, int total, int official) {
    return '$entered von $total eingegeben · $official offiziell';
  }

  @override
  String get searchAlready => 'Bereits in diesem Wettbewerb';

  @override
  String get searchClear => 'Suche zurücksetzen';

  @override
  String get searchDirectoryFailed =>
      'Das Verzeichnis konnte nicht durchsucht werden. Bitte erneut versuchen.';

  @override
  String searchDirectoryId(String id) {
    return 'ID $id';
  }

  @override
  String get searchDirectoryLookup =>
      'Im Verzeichnis nach exakter E-Mail-Adresse, FAI-Nummer oder nationaler ID suchen';

  @override
  String searchDirectoryNone(String text) {
    return 'Niemand im Verzeichnis entspricht exakt „$text“.';
  }

  @override
  String get searchDirectoryOffline =>
      'Das Verzeichnis kann nur online durchsucht werden';

  @override
  String get searchDirectoryRateLimited =>
      'Zu viele Verzeichnissuchen gerade eben. Bitte warten Sie ein paar Minuten und versuchen Sie es erneut.';

  @override
  String searchDirectoryResults(String text) {
    return 'Verzeichnisergebnisse für „$text“';
  }

  @override
  String searchDirectorySharedId(String id) {
    return 'Teilt sich die ID $id mit einem anderen Piloten';
  }

  @override
  String searchEmailPrefix(String status) {
    return 'E-Mail: $status';
  }

  @override
  String get searchHeaderProfiles => 'Hinzufügen aus gespeicherten Profilen';

  @override
  String get searchHeaderRemote =>
      'Hinzufügen aus dem Verzeichnis und Ihren Profilen';

  @override
  String get searchHint =>
      'Namen oder E-Mail-Adresse eingeben, um zu suchen oder zu filtern';

  @override
  String get searchLoading => 'Personen werden geladen…';

  @override
  String get searchNoClub => 'Kein Club';

  @override
  String get searchOffline => 'Offline: Suche nur in Ihren Profilen';

  @override
  String get searchOnline =>
      'Online: Findet auch aufgeführte Piloten per exakter E-Mail-Adresse, FAI-Nummer oder nationaler ID';

  @override
  String get searchProfiles => 'Suche in Ihren Teilnehmerprofilen';

  @override
  String get searchRemote => 'Verzeichnis';

  @override
  String get searchYourProfiles => 'Ihre Profile';

  @override
  String get sheetClubHelp =>
      'Standardmäßig deaktiviert. Versteckt: Ihre Breite geht an die Schreibfelder.';

  @override
  String sheetColumnsContinue(int across, int more) {
    String _temp0 = intl.Intl.pluralLogic(
      more,
      locale: localeName,
      other: 'Seiten',
      one: 'Seite',
    );
    return 'Die Spalten benötigen mehr als die $across mm über diese Seite: Sie setzen sich auf $more weitere $_temp0 für dieselben Zeilen fort.';
  }

  @override
  String get sheetContinued => ' (Fortsetzung)';

  @override
  String get sheetIncludeRetiredHelp =>
      'Rückgetretene Piloten bleiben in jeder Runde, markiert mit (R).';

  @override
  String get sheetPrefillOff =>
      'Druckt die bereits eingegebenen Punkte, damit das Blatt mit ihnen abgeglichen werden kann.';

  @override
  String get sheetPrefillOn =>
      'Druckt die bereits eingegebenen Punkte. * markiert Werte, die noch nicht offiziell sind.';

  @override
  String sheetRetiredLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Piloten sind',
      one: 'Pilot ist',
    );
    return '$count $_temp0 nach ihrem Rücktritt aus den Runden ausgeschlossen.';
  }

  @override
  String sheetTableBlank(String label) {
    return '$label. Die Punktezellen sind leer, damit die Offiziellen sie ausfüllen können.';
  }

  @override
  String sheetTablePrefilled(String label) {
    return '$label. Bereits eingegebene Punkte werden in den Punktezellen gedruckt; die anderen Punktezellen sind leer, damit die Offiziellen sie ausfüllen können.';
  }

  @override
  String sheetTargetTime(String time) {
    return 'Zielzeit $time';
  }

  @override
  String get sheetValidated => 'Validiert';

  @override
  String get sheetValidatedHelp =>
      'Ein leeres Feld für die Initialen oder Notizen der Offiziellen.';

  @override
  String sheetWorkingTime(String time) {
    return 'Arbeitszeit $time';
  }

  @override
  String sheetWritingCells(int writing, int across) {
    return 'Schreibfelder $writing mm von $across mm über die Seite';
  }

  @override
  String get shellAccountMenu => 'Kontomenü';

  @override
  String get shellAccountSettingsAndSignIn => 'Einstellungen und Anmeldung';

  @override
  String shellAccountTooltip(String name) {
    return 'Konto: $name';
  }

  @override
  String get shellAddParticipant => 'Teilnehmer hinzufügen';

  @override
  String get shellAdminLocked => 'Gesperrt';

  @override
  String get shellAdminUnlocked => 'Entsperrt';

  @override
  String get shellCollapseNav => 'Navigation einklappen';

  @override
  String get shellContestFallback => 'Wettkampf';

  @override
  String get shellCrumbEdit => 'Bearbeiten';

  @override
  String get shellCrumbNew => 'Neu';

  @override
  String get shellCrumbNewContest => 'Neuer Wettkampf';

  @override
  String get shellCrumbReFlight => 'Neuflug';

  @override
  String get shellExpandNav => 'Navigation erweitern';

  @override
  String get shellNavAccountSync => 'Kontosynchronisierung';

  @override
  String get shellNavActivity => 'Aktivität';

  @override
  String get shellNavConfiguration => 'Konfiguration';

  @override
  String get shellNavContests => 'Wettkämpfe';

  @override
  String get shellNavLandings => 'Landungen';

  @override
  String get shellNavMatrix => 'Matrix';

  @override
  String get shellNavParticipants => 'Teilnehmer';

  @override
  String get shellNavPublication => 'Veröffentlichung';

  @override
  String get shellNavReports => 'Berichte';

  @override
  String get shellNavRoles => 'Rollen';

  @override
  String get shellNavScoring => 'Bewertung';

  @override
  String get shellNavSettings => 'Einstellungen';

  @override
  String get shellNavSync => 'Synchronisierung';

  @override
  String get shellNavWorkspace => 'Arbeitsbereich';

  @override
  String get shellNewLanding => 'Neue Landung';

  @override
  String get shellNewRole => 'Neue Rolle';

  @override
  String get shellNotBuiltDetail =>
      'Diese Seite wurde noch nicht erstellt. Bitte schauen Sie bald wieder vorbei.';

  @override
  String get shellRoundFinished => 'Beendet';

  @override
  String shellRoundGroupValue(int round, int total, String group) {
    return '$round von $total, Gruppe $group';
  }

  @override
  String get shellRoundLabel => 'Runde';

  @override
  String get shellRoundNotStarted => 'Nicht gestartet';

  @override
  String shellRoundSemantics(String label, String value) {
    return '$label: $value. Zur Bewertung gehen';
  }

  @override
  String shellRoundValue(int round, int total) {
    return '$round von $total';
  }

  @override
  String get shellScoringClosed => 'Geschlossen';

  @override
  String get shellScoringOpen => 'Offen';

  @override
  String get shellSignIn => 'Anmelden';

  @override
  String get shellSignOut => 'Abmelden';

  @override
  String get shellSignedIn => 'Angemeldet';

  @override
  String get shellStatusAdministration => 'Verwaltung';

  @override
  String get shellStatusLifecycle => 'Status';

  @override
  String get shellStatusPanelLabel => 'Wettkampfstatus';

  @override
  String get shellStatusScoring => 'Teilnehmerbewertung';

  @override
  String shellStatusSemantics(String label, String value, String target) {
    String _temp0 = intl.Intl.selectLogic(target, {
      'lifecycle': 'Zur Statussteuerung gehen',
      'scoring': 'Zur Teilnehmerbewertungssteuerung gehen',
      'administration': 'Zur Verwaltungssteuerung gehen',
      'other': 'Zur Steuerung gehen',
    });
    return '$label: $value. $_temp0';
  }

  @override
  String get standingsClaimantSemantic =>
      'Punktzahl als Anspruchsberechtigter eines Wiederflugs';

  @override
  String get standingsColClass => 'Klasse';

  @override
  String get standingsColLineSemantic => 'Zeile';

  @override
  String get standingsColNo => 'Nr.';

  @override
  String get standingsColNoSemantic => 'Pilotennummer';

  @override
  String get standingsColPct => 'Proz.';

  @override
  String get standingsColPctSemantic => 'Prozentsatz des Siegers';

  @override
  String get standingsColPenalty => 'Strafe';

  @override
  String get standingsColPilot => 'Pilot';

  @override
  String get standingsColRank => 'Rang';

  @override
  String get standingsColRaw => 'Roh';

  @override
  String get standingsColRawSemantic => 'Rohpunktzahl';

  @override
  String get standingsColTeam => 'Team';

  @override
  String get standingsColTotal => 'Gesamt';

  @override
  String standingsContinuePage(String text, int page) {
    return '$text weiter auf Seite $page';
  }

  @override
  String standingsContinuesPage(String text, int page) {
    return '$text weiter auf Seite $page';
  }

  @override
  String get standingsDetail => 'Details';

  @override
  String get standingsDetailHeight => 'Höhe';

  @override
  String get standingsDetailLanding => 'Landung';

  @override
  String get standingsDetailTime => 'Zeit';

  @override
  String standingsDroppedLabel(String score) {
    return 'Verworfene Runde, $score';
  }

  @override
  String get standingsFilter => 'Filter';

  @override
  String get standingsFlightDetails => 'Flugdetails';

  @override
  String get standingsFlightDetailsF3J =>
      'Fügt Flugzeit und Landepunkte unter jeder Rundenzahl hinzu.';

  @override
  String get standingsFlightDetailsF5J =>
      'Fügt Flugzeit, Landepunkte und Starthöhe unter jeder Rundenzahl hinzu.';

  @override
  String get standingsFromRound => 'Ab Runde';

  @override
  String get standingsImprovedSemantic =>
      'verbessert, da der Wiederflug gezählt wurde';

  @override
  String standingsIndicator(int start, int end, String rounds) {
    return 'Piloten $start bis $end · $rounds';
  }

  @override
  String get standingsIndicatorPenalty => ' + Strafe';

  @override
  String get standingsKeyClaimant =>
      '† = Punktzahl als Anspruchsberechtigter eines Wiederflugs';

  @override
  String get standingsKeyDropped => '* = verworfene Runde (schraffiert)';

  @override
  String get standingsKeyFlightDetails =>
      'Flugdetails: Zeit m:ss, Landepunkte; — = nicht erfasst';

  @override
  String get standingsKeyFlightDetailsHeight =>
      'Flugdetails: Zeit m:ss, Landepunkte, Starthöhe; — = nicht erfasst';

  @override
  String get standingsKeyHeading => 'Legende';

  @override
  String get standingsKeyImproved =>
      '‡ = Punktzahl verbessert, da der Wiederflug gezählt wurde';

  @override
  String get standingsKeyNoScore => '— = keine Punktzahl';

  @override
  String standingsKeyPartial(int round, String partial) {
    return 'R$round teilw.: $partial';
  }

  @override
  String get standingsKeyPct => 'Proz. = Gesamtsumme als % des Siegers';

  @override
  String get standingsKeyPenalty =>
      'Strafe: Von der Gesamtsumme abgezogen, nicht verworfen';

  @override
  String get standingsKeyRaw => 'Roh = Gesamtsumme plus verworfene Runden';

  @override
  String get standingsKeyRetired =>
      'R = zurückgezogen: zählt als 0, kein Flug erwartet';

  @override
  String get standingsKeyRoundsNone => 'Keine Runden';

  @override
  String get standingsKeyRoundsPenalty => 'Strafe';

  @override
  String standingsKeyRoundsRange(int from, int to) {
    return 'Runden $from bis $to';
  }

  @override
  String get standingsKeyTied => 'Gleichrangige Piloten teilen sich einen Rang';

  @override
  String get standingsNoRounds =>
      'Es können noch keine Runden angezeigt werden.';

  @override
  String get standingsNoScore => 'keine Punktzahl';

  @override
  String get standingsOptions => 'Optionen';

  @override
  String get standingsPenaltySub =>
      'Von der Gesamtsumme abgezogen; nicht verworfen';

  @override
  String get standingsPercentage => 'Prozentsatz der Gesamtsumme';

  @override
  String get standingsPercentageHelp =>
      'Jede Gesamtsumme als Prozentsatz der des Siegers';

  @override
  String get standingsPilotClass => 'Pilotenklasse';

  @override
  String get standingsPilotNumber => 'Pilotennummer';

  @override
  String standingsProvHelpFull(int full) {
    return 'Nur vollständig bewertete Runden (1 bis $full) sind offiziell.';
  }

  @override
  String get standingsProvHelpNoFull =>
      'Noch keine Runde ist vollständig bewertet.';

  @override
  String get standingsProvHelpNone =>
      'Zeigt Runden bis zur letzten mit irgendeinem Punkt.';

  @override
  String standingsProvHelpPartial(int partial) {
    return 'Runde $partial ist teilweise bewertet. Zeigt Runden bis zur letzten mit irgendeinem Punkt.';
  }

  @override
  String get standingsProvisional => 'Vorläufig';

  @override
  String standingsRangeText(int to) {
    return 'Rang und Gesamtsumme sind die Wertung bis Runde $to. Nur Runden mit Punkten werden aufgelistet.';
  }

  @override
  String standingsRankCell(int place) {
    return 'Rang $place';
  }

  @override
  String get standingsRaw => 'Rohpunktzahl';

  @override
  String get standingsRawHelp =>
      'Gesamtsumme plus die verworfenen Runden. Nicht die Punktzahl jeder Runde.';

  @override
  String get standingsRetiredSemantic => 'zurückgezogen, zählt als 0';

  @override
  String get standingsReviewChip => 'Überprüfung';

  @override
  String get standingsReviewChipSemantic =>
      'Nur Bildschirm. Überprüfung offen.';

  @override
  String standingsRoundColumn(int round) {
    return 'R$round';
  }

  @override
  String standingsRoundColumnPartial(int round) {
    return 'R$round teilw.';
  }

  @override
  String standingsRoundLabel(int round) {
    return 'Runde $round';
  }

  @override
  String standingsRoundLabelPartial(int round) {
    return 'Runde $round (teilweise bewertet)';
  }

  @override
  String standingsRoundSemantic(int round) {
    return 'Runde $round';
  }

  @override
  String get standingsScoreCell => 'Punktzahl';

  @override
  String standingsStatusMoreRounds(int count) {
    return '$count weitere Runden fehlen Punktzahlen';
  }

  @override
  String get standingsStatusNotFinal =>
      'einige Punktzahlen sind noch nicht endgültig.';

  @override
  String get standingsStatusOpenScoring => 'Bewertung öffnen';

  @override
  String standingsStatusProvisionalHint(int round) {
    return ' Vorläufig ausschalten, um Runden 1 bis $round als Offiziell zu drucken.';
  }

  @override
  String standingsStatusReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Piloten haben',
      one: 'Pilot hat',
    );
    return '$count $_temp0 eine Punktzahl in Überprüfung';
  }

  @override
  String standingsStatusRoundMissing(int round, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Punktzahlen',
      one: 'Punktzahl',
    );
    return 'Runde $round hat $count fehlende $_temp0';
  }

  @override
  String get standingsStatusStale =>
      'diese Ergebnisse wurden vor der letzten Änderung der Punktzahlen, der Konfiguration oder der Matrix berechnet.';

  @override
  String standingsTableSemantics(int page) {
    return 'Gesamtergebnisse, Seite $page';
  }

  @override
  String get standingsTeam => 'Team';

  @override
  String get standingsToRound => 'Bis Runde';

  @override
  String get startupInitializing => 'System wird initialisiert...';

  @override
  String get startupSplashDescription =>
      'Wird beim nächsten Start der App wirksam.';

  @override
  String get startupSplashHeading => 'Startbildschirm';

  @override
  String get startupSplashSaveFailed =>
      'Die Einstellung konnte nicht gespeichert werden. Sie bleibt unverändert.';

  @override
  String get startupSplashSwitch => 'Startbildschirm anzeigen';

  @override
  String get startupStarting => 'Startet...';

  @override
  String get startupUpdating => 'System wird aktualisiert...';

  @override
  String get storageDetailClose => 'OK';

  @override
  String storageDetailError(String error) {
    return 'Fehler: $error';
  }

  @override
  String storageDetailLastObserved(String time) {
    return 'Zuletzt beobachtet: $time';
  }

  @override
  String get storageDetailNote =>
      'Hier speichert dieses Gerät Wettbewerbe und Punktzahlen. Wenn es nicht verfügbar ist, können Änderungen nicht gespeichert werden.';

  @override
  String storageDetailStatus(String status) {
    return 'Status: $status';
  }

  @override
  String get storageIndicatorName => 'Lokaler Speicher';

  @override
  String storageIndicatorTooltip(String name, String status) {
    return '$name: $status';
  }

  @override
  String get storageNeverObserved => 'Nie';

  @override
  String get storageRetry => 'Jetzt erneut versuchen';

  @override
  String get storageStatusAvailable => 'Verfügbar';

  @override
  String get storageStatusChecking => 'Wird geprüft';

  @override
  String get storageStatusUnavailable => 'Nicht verfügbar';

  @override
  String get submissionConflictAcknowledge => 'Bestätigen';

  @override
  String get submissionConflictAcknowledgeTooltip =>
      'Als geprüft markieren. Der Eintrag bleibt im Protokoll erhalten.';

  @override
  String submissionConflictTheirs(String name, String time, String values) {
    return 'Eingegeben von $name · $time: $values';
  }

  @override
  String submissionConflictTheirsUnknown(String time, String values) {
    return 'Eingabe von Pilot oder Helfer · $time: $values';
  }

  @override
  String submissionConflictWhere(String pilot, int round, String group) {
    return '$pilot · Runde $round, Gruppe $group';
  }

  @override
  String submissionConflictYours(String values) {
    return 'Ihre Wertung: $values';
  }

  @override
  String get submissionConflictsIntro =>
      'Ein Pilot oder Helfer hat für diese Flüge eine andere Wertung eingegeben als Sie. Ihre bleibt bestehen. Bestätigen Sie jeden Eintrag, sobald Sie ihn geprüft haben; er bleibt im Protokoll erhalten.';

  @override
  String get submissionConflictsLoadFailed =>
      'Die Eingabekonflikte konnten nicht gelesen werden.';

  @override
  String submissionConflictsTitle(int count) {
    return 'Eingabekonflikte ($count)';
  }

  @override
  String get syncBack => 'Zurück';

  @override
  String get syncChecking => 'Wird geprüft…';

  @override
  String get syncConflictsLoading => 'Wird geladen…';

  @override
  String get syncConflictsNone =>
      'Keine. Es wartet nichts auf Ihre Entscheidung.';

  @override
  String get syncConflictsToDecide => 'Zu entscheidende Konflikte';

  @override
  String get syncDecideLater => 'Später entscheiden';

  @override
  String syncDecisionFailed(String problem) {
    return 'Entscheidung gesendet. Die darauffolgende Synchronisierung ist fehlgeschlagen ($problem), daher wird dieser Bildschirm nach der nächsten erfolgreichen Synchronisierung aktualisiert.';
  }

  @override
  String get syncDecisionSaved => 'Entscheidung gespeichert.';

  @override
  String get syncEdit => 'Bearbeiten';

  @override
  String get syncKeepAccepted => 'Akzeptierten Wert beibehalten';

  @override
  String get syncKeepEdited => 'Bearbeiteten Wert beibehalten';

  @override
  String get syncLastSynced => 'Zuletzt synchronisiert';

  @override
  String get syncLocalOnlyText =>
      'Dieser Wettbewerb ist nur lokal. Er hat keine Remote-Sicherung und wird nicht synchronisiert, bis er mit einem Konto verknüpft ist.';

  @override
  String get syncNotSyncedYet => 'Noch nicht synchronisiert';

  @override
  String get syncNow => 'Jetzt synchronisieren';

  @override
  String get syncRefusedByService => 'Vom Dienst abgelehnt';

  @override
  String get syncRefusedDismiss => 'Ausblenden';

  @override
  String get syncRefusedDismissAll => 'Alle ausblenden';

  @override
  String syncRefusedDismissedAt(String time) {
    return 'Ausgeblendet $time';
  }

  @override
  String syncRefusedDismissedTitle(int count) {
    return 'Ausgeblendet ($count)';
  }

  @override
  String get syncRefusedFinalExplain =>
      'Der Dienst wird diese nie akzeptieren. Sie werden nicht als erforderliche Aufmerksamkeit gezählt.';

  @override
  String get syncRefusedFinalHeading => 'Nicht behebbar';

  @override
  String get syncRefusedFinalRow => 'Abgelehnt, nicht behebbar';

  @override
  String get syncRefusedLoading => 'Wird geladen…';

  @override
  String get syncRefusedNone =>
      'Keine. Der Dienst hat jede Änderung akzeptiert, auf die er geantwortet hat.';

  @override
  String get syncRefusedReplaced =>
      'Durch eine spätere akzeptierte Änderung ersetzt';

  @override
  String get syncRefusedScorePromotion => 'Als offiziell markieren';

  @override
  String get syncRefusedTitle => 'Vom Dienst abgelehnte Änderungen';

  @override
  String syncResolveTitle(String entityType) {
    return '$entityType-Konflikt lösen';
  }

  @override
  String get syncReview => 'Prüfen';

  @override
  String syncSemanticsLabel(String status) {
    return 'Synchronisierung: $status';
  }

  @override
  String get syncStatusChecking => 'Wird geprüft…';

  @override
  String get syncStatusConflicts => 'Synchronisationskonflikte';

  @override
  String get syncStatusFailed => 'Synchronisierung fehlgeschlagen';

  @override
  String get syncStatusLocalOnly => 'Nur lokal';

  @override
  String get syncStatusNotSynced => 'Noch nicht synchronisiert';

  @override
  String get syncStatusPending => 'Änderungen ausstehend';

  @override
  String get syncStatusRefused => 'Änderungen abgelehnt';

  @override
  String get syncStatusSuccessful => 'Synchronisierung erfolgreich';

  @override
  String get syncStatusSyncing => 'Wird synchronisiert…';

  @override
  String get syncSyncing => 'Wird synchronisiert…';

  @override
  String get syncTitle => 'Synchronisierung';

  @override
  String get syncTooltipAction => 'Klicken Sie, um jetzt zu synchronisieren';

  @override
  String syncTooltipAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungen benötigen Ihre Aufmerksamkeit',
      one: '1 Änderung benötigt Ihre Aufmerksamkeit',
    );
    return '$_temp0';
  }

  @override
  String syncTooltipLastSynced(String time) {
    return 'Zuletzt synchronisiert $time';
  }

  @override
  String get syncTooltipLocalOnly =>
      'Diese Daten befinden sich nur auf diesem Gerät und werden nicht gesichert.';

  @override
  String syncTooltipPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungen warten auf den Versand',
      one: '1 Änderung wartet auf den Versand',
    );
    return '$_temp0';
  }

  @override
  String syncTooltipRefusedFinal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abgelehnte Änderungen sind nicht behebbar',
      one: '1 abgelehnte Änderung ist nicht behebbar',
    );
    return '$_temp0';
  }

  @override
  String get syncUnrecoverableWarning =>
      'Änderungen, die nach der letzten erfolgreichen Synchronisierung vorgenommen wurden, können nicht wiederhergestellt werden, wenn diese Installation verloren geht.';

  @override
  String get syncUseCompeting => 'Widersprüchliche Änderung verwenden';

  @override
  String get syncWaitingForNewerService => 'Warten auf einen neueren Dienst';

  @override
  String get syncWaitingToSend => 'Warten auf den Versand';

  @override
  String get syncWindowsOnly =>
      'Synchronisierung wird nur in der Windows-App verwendet.';

  @override
  String get taskChange => 'Ändern';

  @override
  String taskChangeLabel(int round) {
    return 'Aufgabe für Runde $round ändern';
  }

  @override
  String get taskChoose => 'Aufgabe auswählen';

  @override
  String taskChooseLabel(int round) {
    return 'Aufgabe für Runde $round auswählen';
  }

  @override
  String taskEach(String time) {
    return 'je $time';
  }

  @override
  String get taskFixed => 'Fest: Diese Runde hat Wertungen';

  @override
  String get taskFlyOffWarning =>
      'Die F3K-Regeln sehen Aufgabe M für Fly-offs vor. Sie können sie trotzdem verwenden.';

  @override
  String get taskForFlyOffs => 'Für Fly-offs';

  @override
  String taskHideDescription(int round) {
    return 'Beschreibung der Aufgabe in Runde $round ausblenden';
  }

  @override
  String taskLaunches(String launches) {
    return '$launches Starts';
  }

  @override
  String taskListAnd(String first, String last) {
    return '$first und $last';
  }

  @override
  String taskListBefore(int round, String task) {
    return 'Davor fliegt Runde $round $task';
  }

  @override
  String get taskListComplete => 'Jede Runde hat eine Aufgabe';

  @override
  String get taskListEmptyHint =>
      'Wählen Sie für jede Runde eine Aufgabe oder lassen Sie die Runden mit „Aufgaben vorschlagen“ zufällig füllen. In beiden Fällen können Sie danach jede Runde ändern.';

  @override
  String taskListFixedCount(int count) {
    return '$count fest';
  }

  @override
  String taskListOr(String first, String last) {
    return '$first oder $last';
  }

  @override
  String taskListRange(int count, int first, int last) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aufgaben für die Runden $first bis $last',
      one: 'Aufgabe für Runde $first',
    );
    return '$_temp0';
  }

  @override
  String get taskListRangeComplete => 'Jede Runde hier hat eine Aufgabe';

  @override
  String taskListStatus(int done, int rounds, int missing) {
    return '$done von $rounds Runden haben eine Aufgabe · noch offen: $missing';
  }

  @override
  String taskListTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aufgaben · $count Runden',
      one: 'Aufgaben · 1 Runde',
    );
    return '$_temp0';
  }

  @override
  String get taskMissing => 'Noch keine Aufgabe';

  @override
  String taskMissingError(int round) {
    return 'Wählen Sie eine Aufgabe für Runde $round';
  }

  @override
  String taskPickerIntro(int round) {
    return 'Jede Gruppe in Runde $round fliegt diese Aufgabe. Die Auswahl ändert nicht, wer mit wem fliegt.';
  }

  @override
  String taskPickerTitle(int round) {
    return 'Aufgabe für Runde $round';
  }

  @override
  String taskReplaceBody(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die Runden $rounds erhalten neue Zufallsaufgaben.',
      one: 'Runde $rounds erhält eine neue Zufallsaufgabe.',
    );
    return '$_temp0';
  }

  @override
  String get taskReplaceCancel => 'Meine Aufgaben behalten';

  @override
  String get taskReplaceConfirm => 'Aufgaben ersetzen';

  @override
  String taskReplaceKeepsFixed(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die Runden $rounds haben Wertungen und behalten ihre Aufgaben.',
      one: 'Runde $rounds hat Wertungen und behält ihre Aufgabe.',
    );
    return '$_temp0';
  }

  @override
  String taskReplaceKeepsFlyOff(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die Runden $rounds behalten Aufgabe M.',
      one: 'Runde $rounds behält Aufgabe M.',
    );
    return '$_temp0';
  }

  @override
  String taskReplaceTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben ersetzen?',
      one: '1 Aufgabe ersetzen?',
    );
    return '$_temp0';
  }

  @override
  String taskRound(int round) {
    return 'Runde $round';
  }

  @override
  String taskSameAs(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gleiche Aufgabe wie in den benachbarten Runden $rounds',
      one: 'Gleiche Aufgabe wie in der benachbarten Runde $rounds',
    );
    return '$_temp0';
  }

  @override
  String taskShowDescription(int round) {
    return 'Beschreibung der Aufgabe in Runde $round anzeigen';
  }

  @override
  String get taskSuggest => 'Aufgaben vorschlagen';

  @override
  String get taskSuggestAgain => 'Erneut vorschlagen';

  @override
  String taskSuggested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben vorgeschlagen. Sie können jede Runde ändern.',
      one: '1 Aufgabe vorgeschlagen. Sie können jede Runde ändern.',
    );
    return '$_temp0';
  }

  @override
  String taskTooFewDifferent(int count, int rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nur $count verschiedene Aufgaben in $rounds Runden',
      one: 'Nur 1 Aufgabe in $rounds Runden',
    );
    return '$_temp0';
  }

  @override
  String get taskTooFewDifferentBody =>
      'Die F3K-Regeln verlangen in einem Vorrundenwettbewerb mindestens fünf verschiedene Aufgaben. Sie können trotzdem fortfahren, zum Beispiel für einen Vereinswettbewerb.';

  @override
  String get taskTooFewRounds => 'Weniger als 5 Runden';

  @override
  String get taskTooFewRoundsBody =>
      'Ein F3K-Vorrundenwettbewerb sollte mindestens 5 Runden haben. Ein Fly-off kann weniger haben. Sie können trotzdem fortfahren.';

  @override
  String taskUpTo(String time) {
    return 'bis $time';
  }

  @override
  String get taskUse => 'Diese Aufgabe verwenden';

  @override
  String taskUsedIn(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Verwendet in Runden $rounds',
      one: 'Verwendet in Runde $rounds',
    );
    return '$_temp0';
  }

  @override
  String get taskVariant => 'Variante';

  @override
  String taskWorkingTime(String time) {
    return 'Arbeitszeit $time';
  }

  @override
  String get teamCaseIgnored =>
      ' · bestehendes Team, Groß-/Kleinschreibung ignoriert';

  @override
  String get teamClearSubtitle =>
      'Namen löschen. Der Pilot bleibt nicht zugewiesen.';

  @override
  String teamCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Teilnehmer',
      one: '1 Teilnehmer',
    );
    return '$_temp0';
  }

  @override
  String teamCreate(String name) {
    return 'Team „$name“ erstellen';
  }

  @override
  String get teamNew => 'Neues Team';

  @override
  String get teamUnassigned => 'Nicht zugewiesen';

  @override
  String get textSizeDefault => 'Standard';

  @override
  String get textSizeDescription =>
      'Machen Sie den Text auf diesem Gerät größer. Dies wird für Ihr Konto gespeichert und nicht mit anderen Geräten geteilt. Die eigene Textgrößen-Einstellung Ihres Geräts wird weiterhin darüber angewendet.';

  @override
  String get textSizeExtraLarge => 'Sehr groß';

  @override
  String get textSizeHeading => 'Schriftgröße';

  @override
  String get textSizeLarge => 'Groß';

  @override
  String get textSizePreview => 'Beispiel: Runde 3, Gruppe B, Pilot 12';

  @override
  String get textSizeSaveFailed =>
      'Die Schriftgröße konnte nicht gespeichert werden. Sie gilt, bis Sie die App schließen.';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeSaveFailed =>
      'Das Thema konnte nicht gespeichert werden. Es gilt, bis Sie die App schließen.';

  @override
  String get themeSystem => 'System';

  @override
  String get timeZoneDescription =>
      'Die in der App angezeigten Zeiten, z. B. wann etwas zuletzt gespeichert oder synchronisiert wurde, verwenden diese Zeitzone. Die Zeiten, die Piloten sehen, verwenden immer die eigene Zeitzone des Wettbewerbs. Dies folgt Ihrem Konto.';

  @override
  String get timeZoneDeviceButton => 'Zeitzone dieses Geräts verwenden';

  @override
  String get timeZoneFollowsDevice => 'Folgt diesem Gerät.';

  @override
  String get timeZoneHeading => 'Zeitzone';

  @override
  String get timeZoneSaveFailed =>
      'Die Zeitzone konnte nicht gespeichert werden. Sie gilt, bis Sie die App schließen.';

  @override
  String unsyncedWarningBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungen wurden',
      one: '1 Änderung wurde',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'können sie',
      one: 'kann sie',
    );
    return '$_temp0 nicht an den Dienst gesendet. Wenn Sie fortfahren, $_temp1 nicht wiederhergestellt werden.';
  }

  @override
  String get unsyncedWarningCancel => 'Abbrechen';

  @override
  String get unsyncedWarningContinue => 'Trotzdem fortfahren';

  @override
  String get unsyncedWarningTitle => 'Änderungen wurden nicht synchronisiert';

  @override
  String get viewerBackToContests => 'Zurück zu Wettbewerben';

  @override
  String get viewerBackToReports => 'Zurück zu Berichten';

  @override
  String get viewerBuildingPages => 'Seiten werden erstellt…';

  @override
  String get viewerClearFilters => 'Filter zurücksetzen';

  @override
  String get viewerCloseReport => 'Bericht schließen';

  @override
  String get viewerCopyLink => 'Link kopieren';

  @override
  String get viewerCrowdedLead => 'Eng.';

  @override
  String get viewerDataLoadFailedLead =>
      'Die Scores für diese Runden konnten nicht geladen werden.';

  @override
  String get viewerDataLoadFailedText =>
      'Das Blatt zeigt weiterhin die letzten geladenen Runden.';

  @override
  String get viewerDataUnavailableBody =>
      'Sie konnten nicht von diesem Gerät oder dem Server geladen werden. Ihre Filter bleiben erhalten.';

  @override
  String get viewerDataUnavailableTitle =>
      'Die Scores für diesen Bericht können nicht gelesen werden';

  @override
  String get viewerDone => 'Fertig';

  @override
  String get viewerFilterOptions => 'Filter und Optionen';

  @override
  String get viewerFiltersButton => 'Filter';

  @override
  String viewerFiltersSummary(String summary) {
    return 'Filter · $summary';
  }

  @override
  String viewerGenerated(String time) {
    return 'Erstellt $time';
  }

  @override
  String get viewerHideScreenMarks =>
      'Nur-Bildschirm-Markierungen und Seitenumbruch-Labels ausblenden';

  @override
  String get viewerLoadingLabel => 'Wettbewerbsdaten werden geladen…';

  @override
  String get viewerNoPages => 'Keine Seiten';

  @override
  String get viewerNotFoundBody =>
      'Es wurde möglicherweise gelöscht, oder der Link verweist auf einen Wettbewerb, auf den Sie keinen Zugriff mehr haben. Es gibt nichts zu drucken.';

  @override
  String get viewerNotFoundTitle =>
      'Dieser Wettbewerb kann nicht gefunden werden';

  @override
  String get viewerNothingToPrint => 'Nichts zu drucken';

  @override
  String get viewerNothingToShow => 'Nichts anzuzeigen';

  @override
  String get viewerOfficialDefault =>
      'Jeder Score ist offiziell, es sind keine Bewertungen offen und die Platzierungen sind aktuell. Gedruckte Seiten tragen keinen Stempel.';

  @override
  String get viewerOfficialLead => 'Offiziell.';

  @override
  String get viewerOffline => 'Offline.';

  @override
  String get viewerOfflineLocalOnly => 'Erstellt aus Daten auf diesem Gerät.';

  @override
  String viewerOfflinePending(int count, String change) {
    return 'Erstellt aus Daten auf diesem Gerät. $count$change wurden noch nicht synchronisiert.';
  }

  @override
  String get viewerOpenSync => 'Synchronisierung öffnen';

  @override
  String get viewerOrientation => 'Ausrichtung';

  @override
  String viewerOrientationDefault(String orientation) {
    return 'Der Standard für diesen Bericht ist $orientation.';
  }

  @override
  String get viewerOutdatedLead => 'Veraltet.';

  @override
  String get viewerOutdatedText =>
      'Scores, die Matrix oder die Konfiguration haben sich seit der Erstellung dieses Berichts geändert. Das Blatt hat sich nicht geändert.';

  @override
  String get viewerOverflowTooltip => 'Seiteneinrichtung und mehr';

  @override
  String viewerPageBreak(int page) {
    return 'Seitenumbruch · Seite $page';
  }

  @override
  String get viewerPageGroup => 'Seite';

  @override
  String viewerPageIndicator(int page, int count) {
    return 'Seite $page von $count';
  }

  @override
  String viewerPageOf(int page, int count) {
    return 'Seite $page von $count';
  }

  @override
  String get viewerPageSetup => 'Seiteneinrichtung…';

  @override
  String viewerPageWindow(String title, String name) {
    return '$title — $name';
  }

  @override
  String get viewerPagesToPrint => 'Zu druckende Seiten';

  @override
  String viewerPagesToPrintAll(int count, String word) {
    return 'Alle $count$word. Geben Sie 1 oder 2-4 ein, um nur einige zu drucken.';
  }

  @override
  String viewerPagesToPrintHint(int count) {
    return 'Alle $count';
  }

  @override
  String viewerPagesToPrintSome(int count, int total, String word) {
    return '$count von $total$word werden gedruckt.';
  }

  @override
  String get viewerPanelSubtitle =>
      'Änderungen aktualisieren das Blatt sofort.';

  @override
  String get viewerPanelSummarySeparator => ' · ';

  @override
  String get viewerPaper => 'Papier';

  @override
  String get viewerPdfUnavailableLead =>
      'Dieser Browser kann nicht drucken oder PDFs speichern.';

  @override
  String get viewerPdfUnavailableText =>
      'Link kopieren und in einem Browser öffnen, der drucken kann.';

  @override
  String get viewerPreliminaryDefault => 'Einige Scores sind nicht endgültig.';

  @override
  String get viewerPreliminaryLead => 'Vorläufig:';

  @override
  String get viewerPrint => 'Drucken';

  @override
  String get viewerPrintAsShown =>
      'Die weißen Seiten werden genau wie angezeigt gedruckt. Alles drumherum ist nur für den Bildschirm.';

  @override
  String get viewerPrintAsShownCompact =>
      'Weiße Seiten werden wie angezeigt gedruckt';

  @override
  String get viewerPrintFailedLead => 'Drucken fehlgeschlagen.';

  @override
  String get viewerPrintFailedText =>
      'Das System meldete einen Druckerfehler. Ihre Filter und Optionen bleiben unverändert.';

  @override
  String get viewerPrintPreview => 'Druckvorschau';

  @override
  String get viewerPrintPreviewLegend =>
      'Druckvorschau: Die weißen Seiten sind genau das, was gedruckt wird.';

  @override
  String viewerPrintTitle(String title, String name) {
    return '$title – $name';
  }

  @override
  String get viewerPrintingUnavailableLead =>
      'Drucken ist hier nicht verfügbar.';

  @override
  String get viewerPrintingUnavailableText =>
      'Als PDF speichern, dann die Datei von einem anderen Gerät aus drucken oder per E-Mail senden.';

  @override
  String get viewerRefresh => 'Aktualisieren';

  @override
  String get viewerReportPages => 'Berichtsseiten';

  @override
  String get viewerReportWord => 'Bericht';

  @override
  String get viewerResetFilters => 'Filter und Optionen zurücksetzen';

  @override
  String viewerResultStampSemantics(String text) {
    return '$text Ergebnis';
  }

  @override
  String get viewerSaveAsPdf => 'Als PDF speichern';

  @override
  String get viewerSetupPrintingUnavailable => 'Drucken nicht verfügbar';

  @override
  String viewerSetupSummary(String setup, int count, String word) {
    return '$setup · $count$word';
  }

  @override
  String viewerSheetPageLabel(String reportName, int page, int count) {
    return '$reportName, Seite $page von $count';
  }

  @override
  String get viewerShortcutPrint => 'Strg+P';

  @override
  String get viewerStampNotFinal => 'Nicht endgültig · Scores unvollständig';

  @override
  String get viewerStatusOfficial => 'OFFIZIELL';

  @override
  String get viewerStatusPreliminary => 'VORLÄUFIG';

  @override
  String get viewerTryAgain => 'Erneut versuchen';

  @override
  String get viewerUnavailableBody =>
      'Die Scores für diesen Bericht konnten nicht von diesem Gerät oder dem Server geladen werden. Ihre Filter bleiben erhalten.';

  @override
  String get viewerUnavailableTitle =>
      'Die Wettbewerbsdaten können nicht gelesen werden';

  @override
  String get viewerUnknownReportBody =>
      'Der Link entspricht keinem der Berichte des Wettbewerbs. Es gibt nichts zu drucken.';

  @override
  String get viewerUnknownReportTitle => 'Dieser Bericht existiert nicht';

  @override
  String get viewerZoom => 'Zoom';

  @override
  String viewerZoomFitPrefix(String percent) {
    return 'Anpassen · $percent';
  }

  @override
  String get viewerZoomFitSwitchTo =>
      'Zoom: Breite anpassen. Auf 100 Prozent umschalten.';

  @override
  String viewerZoomFixedSwitchTo(String percent) {
    return 'Zoom $percent. Auf Breite anpassen umschalten.';
  }

  @override
  String get viewerZoomIn => 'Vergrößern';

  @override
  String get viewerZoomOut => 'Verkleinern';

  @override
  String get welcomeNoticeAcknowledge =>
      'Ich verstehe, dass es keine Gewährleistung gibt und die Entwickler nicht für Probleme bei Wettbewerben verantwortlich sind.';

  @override
  String get welcomeNoticeContinue => 'Los geht’s';

  @override
  String get welcomeNoticeDisclaimer =>
      'RC Soar Score wird ohne jegliche Gewährleistung „wie besehen“ bereitgestellt. Die Entwickler können nicht für Probleme bei einem Wettbewerb verantwortlich gemacht werden, einschließlich verlorener Daten oder falscher Ergebnisse.';

  @override
  String get welcomeNoticeIntro =>
      'Vielen Dank, dass Sie RC Soar Score ausprobieren. Die Anwendung ist noch sehr neu, und Ihr Feedback ist willkommen: Bitte teilen Sie uns mit, was gut funktioniert und was nicht.';

  @override
  String get welcomeNoticeTitle => 'Willkommen bei RC Soar Score';

  @override
  String windowTitleContest(String app, String contest) {
    return '$app: $contest';
  }

  @override
  String get wizardAddParticipant => 'Teilnehmer hinzufügen';

  @override
  String get wizardAddParticipantTitle => 'Teilnehmer hinzufügen';

  @override
  String get wizardAddScoringPilots =>
      'mindestens 2 bewertete Piloten hinzufügen.';

  @override
  String wizardAddedAsPilot(String name) {
    return '$name wurde als Pilot hinzugefügt.';
  }

  @override
  String wizardAddedAsPilotShort(String name) {
    return '$name als Pilot hinzugefügt.';
  }

  @override
  String get wizardAfterCreate => 'Nach der Erstellung';

  @override
  String get wizardAfterCreateDraw =>
      '„Wettbewerb erstellen und Matrix auslosen“ lost zusätzlich die Flugmatrix aus und öffnet dann den Arbeitsbereich.';

  @override
  String get wizardAfterCreatePage =>
      '„Wettbewerb erstellen“ öffnet die Konfigurationsseite des Wettbewerbs.';

  @override
  String get wizardAfterCreatePrivate =>
      'Es bleibt unveröffentlicht und privat, bis Sie es veröffentlichen.';

  @override
  String wizardAfterCreateReview(String discipline) {
    return 'Prüfen Sie dort die $discipline-Disziplinüberschreibungen und die restlichen Einstellungen.';
  }

  @override
  String get wizardAllPilots => 'Alle Piloten';

  @override
  String get wizardAllowed => 'Erlaubt';

  @override
  String wizardAlreadyInContest(String name) {
    return '$name ist bereits im Wettbewerb.';
  }

  @override
  String wizardAndMore(int count) {
    return ' und $count weitere';
  }

  @override
  String get wizardAvoided => 'Vermeidet';

  @override
  String get wizardBack => 'Zurück';

  @override
  String get wizardBackToBack => 'Aufeinanderfolgende Flüge erlauben';

  @override
  String get wizardBackToBackDesc =>
      'Ein Pilot kann die letzte Gruppe einer Runde und die erste Gruppe der nächsten fliegen.';

  @override
  String get wizardBackToBackFairness => 'Auslosungsfairness nimmt ab';

  @override
  String get wizardBackToBackFairnessBody =>
      'Piloten aus aufeinanderfolgenden Flügen herauszuhalten begrenzt, wie die Auslosung Piloten mischen kann, daher wiederholen sich einige Paarungen häufiger.';

  @override
  String get wizardBackToBackTooSmall =>
      'Dieser Wettbewerb ist zu klein für die Einschränkung';

  @override
  String wizardBackToBackTooSmallBody(int groups, String plural) {
    return 'Mit $groups Gruppe$plural würde ein Pilot in der letzten Gruppe einer Runde auch in der ersten Gruppe der nächsten fliegen. Verwenden Sie mindestens 3 Gruppen oder erlauben Sie aufeinanderfolgende Flüge.';
  }

  @override
  String get wizardBulkClear => 'Auswahl aufheben';

  @override
  String get wizardBulkEditLabel => 'Ausgewählte Teilnehmer im Bulk bearbeiten';

  @override
  String get wizardBulkRemove => 'Entfernen';

  @override
  String get wizardBulkSetClass => 'Klasse setzen';

  @override
  String wizardBulkSetClassTitle(int count) {
    return 'Klasse für $count setzen';
  }

  @override
  String get wizardBulkSetRole => 'Rolle setzen';

  @override
  String wizardBulkSetRoleTitle(int count) {
    return 'Rolle für $count setzen';
  }

  @override
  String get wizardBulkSetTeam => 'Team setzen';

  @override
  String wizardBulkSetTeamTitle(int count) {
    return 'Team für $count setzen';
  }

  @override
  String get wizardCancel => 'Abbrechen';

  @override
  String wizardCannotCreate(String reason) {
    return 'Kann noch nicht erstellt werden: $reason';
  }

  @override
  String wizardChangeDisciplineBody(String current, String target) {
    return 'Einige für $current festgelegten Werte gelten nicht für $target und werden geleert:';
  }

  @override
  String wizardChangeDisciplineCancel(String discipline) {
    return '$discipline beibehalten';
  }

  @override
  String get wizardChangeDisciplineConfirm => 'Ändern und leeren';

  @override
  String get wizardChangeDisciplineFootnote =>
      'Details, Teilnehmer und Auslosungsoptionen bleiben unverändert.';

  @override
  String get wizardChangeDisciplineFootnoteDraw =>
      'Details, Teilnehmer und die anderen Auslosungsoptionen bleiben unverändert.';

  @override
  String get wizardChangeDisciplineGroupScore =>
      'Gruppenbewertungsmodus und Präzision, zurückgesetzt auf die neuen Standardwerte';

  @override
  String wizardChangeDisciplineLanding(String discipline) {
    return '$discipline Landebonus-Tabelle';
  }

  @override
  String wizardChangeDisciplineLanes(String discipline) {
    return 'Zufällige Bahnen: $discipline wird ohne Startbahnen geflogen';
  }

  @override
  String wizardChangeDisciplineRules(String discipline, String rules) {
    return '$discipline-spezifische Regeln ($rules)';
  }

  @override
  String wizardChangeDisciplineSeeded(String discipline) {
    return 'Vorauslosung: $discipline wird immer Mann gegen Mann ausgelost';
  }

  @override
  String wizardChangeDisciplineTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die Aufgaben, die Sie für $count Runden gewählt haben',
      one: 'Die Aufgabe, die Sie für 1 Runde gewählt haben',
    );
    return '$_temp0';
  }

  @override
  String wizardChangeDisciplineTasksStep(String discipline) {
    return 'Der Schritt „Aufgaben“, den es bei $discipline nicht gibt';
  }

  @override
  String wizardChangeDisciplineTitle(String discipline) {
    return 'Disziplin auf $discipline ändern?';
  }

  @override
  String wizardChangedFrom(String value) {
    return 'Geändert von $value';
  }

  @override
  String get wizardChooseEndDate => 'Enddatum wählen';

  @override
  String get wizardChoosePilots => 'Piloten wählen';

  @override
  String wizardChoosePilotsBody(int selected, int total) {
    return 'Jeder Pilot wird mit seiner Klasse kopiert. $selected von $total ausgewählt.';
  }

  @override
  String get wizardChoosePilotsTitle => 'Piloten zum Kopieren wählen';

  @override
  String get wizardChooseStartDate => 'Startdatum wählen';

  @override
  String get wizardCityLabel => 'Stadt';

  @override
  String wizardClassSet(String value, int count) {
    return 'Klasse für $count Teilnehmer auf $value gesetzt.';
  }

  @override
  String get wizardClasses => 'Klassen';

  @override
  String get wizardColumnClass => 'Klasse';

  @override
  String get wizardColumnEmail => 'E-Mail';

  @override
  String get wizardColumnModels => 'Modelle';

  @override
  String get wizardColumnName => 'Name';

  @override
  String get wizardColumnOptional => 'optional';

  @override
  String get wizardColumnPilotNo => 'Piloten-Nr.';

  @override
  String get wizardColumnProvisional => 'vorläufig';

  @override
  String get wizardColumnRequired => 'erforderlich';

  @override
  String get wizardColumnRole => 'Rolle';

  @override
  String get wizardColumnTeam => 'Team';

  @override
  String get wizardColumnsPreview => 'Spalten im Schritt Teilnehmer';

  @override
  String get wizardConstraints => 'Einschränkungen';

  @override
  String get wizardContestDetails => 'Wettbewerbsdetails';

  @override
  String get wizardContestNameLabel => 'Wettbewerbsname *';

  @override
  String get wizardContestParticipantsLabel => 'Wettbewerbsteilnehmer';

  @override
  String get wizardContestsLoadFailed =>
      'Wettbewerbe konnten nicht geladen werden.';

  @override
  String get wizardContinueDraft => 'Entwurf fortsetzen?';

  @override
  String wizardContinueDraftBody(String when) {
    return 'Sie haben einen Wettbewerb gestartet, der noch nicht erstellt wurde$when. Fahren Sie fort oder starten Sie neu und löschen Sie ihn.';
  }

  @override
  String get wizardContinueDraftButton => 'Entwurf fortsetzen';

  @override
  String wizardCopyAllPilots(int count) {
    return 'Alle $count';
  }

  @override
  String get wizardCopyCopiesLabel => 'Kopiert';

  @override
  String get wizardCopyFromContest =>
      'Von einem bestehenden Wettbewerb kopieren';

  @override
  String get wizardCopyModeAllPilots => 'Konfiguration + alle Piloten';

  @override
  String get wizardCopyModeAllPilotsDesc =>
      'Jeder Pilot im Quellwettbewerb, mit seiner Klasse.';

  @override
  String get wizardCopyModeConfiguration => 'Nur Konfiguration';

  @override
  String get wizardCopyModeConfigurationDesc =>
      'Disziplin, Optionen, Bewertung und Auslosungseinstellungen.';

  @override
  String get wizardCopyModeLabel => 'Kopiermodus';

  @override
  String get wizardCopyModeNone => 'Nicht kopieren';

  @override
  String get wizardCopyModeNoneDesc =>
      'Starten Sie mit einer leeren Konfiguration und ohne Piloten.';

  @override
  String get wizardCopyModeSelectedPilots =>
      'Konfiguration + ausgewählte Piloten';

  @override
  String get wizardCopyModeSelectedPilotsDesc =>
      'Wählen Sie einige Piloten, mit ihrer Klasse, z. B. für ein Ausscheidungsfly.';

  @override
  String get wizardCopyNeverBrings =>
      'Kopieren bringt niemals Bewertungen, die Flugmatrix, die Veröffentlichungshistorie, Einladungen oder die Audit-Historie mit.';

  @override
  String get wizardCopyNone => 'Keine';

  @override
  String get wizardCopyNotCopied => 'Nicht kopiert';

  @override
  String get wizardCopyNotCopiedValue =>
      'Teams, Modelle, nicht fliegende Teilnehmer, Bewertungen, Matrix, Veröffentlichungshistorie, Einladungen, Audit-Historie';

  @override
  String get wizardCopyPerPilot => 'Pro Pilot';

  @override
  String get wizardCopyPerPilotValue => 'Teilnahme und Klasse';

  @override
  String get wizardCopyPilotsLabel => 'Piloten';

  @override
  String get wizardCopySourceLabel => 'Quelle';

  @override
  String get wizardCopySourceSection => 'Kopierquelle';

  @override
  String get wizardCopySummaryLabel => 'Kopierübersicht';

  @override
  String get wizardCopySummaryTitle => 'KOPIERZUSAMMENFASSUNG';

  @override
  String get wizardCountryLabel => 'Land';

  @override
  String get wizardCreateContest => 'Wettbewerb erstellen';

  @override
  String get wizardCreateContestAndDraw =>
      'Wettbewerb erstellen und Matrix auslosen';

  @override
  String get wizardCreatedAnnouncement => 'Wettbewerb erstellt.';

  @override
  String get wizardCreatedUnpublished => 'Unveröffentlicht und privat erstellt';

  @override
  String get wizardCreatedUnpublishedBody =>
      'Niemand außerhalb des Wettbewerbsteams kann es sehen. Sie veröffentlichen es später auf der Wettbewerbskonfigurationsseite.';

  @override
  String get wizardCreating => 'Wettbewerb wird erstellt …';

  @override
  String get wizardCreatingAnnouncement => 'Wettbewerb wird erstellt.';

  @override
  String get wizardCreatingContest =>
      'Der Wettbewerb wird erstellt. Warten Sie, bis er abgeschlossen ist.';

  @override
  String get wizardDateHint => 'MMM T, JJJJ';

  @override
  String get wizardDates => 'Daten';

  @override
  String get wizardDetails => 'Details';

  @override
  String get wizardDetailsFieldContestName => 'Wettbewerbsname';

  @override
  String get wizardDetailsFieldEndDate => 'Enddatum';

  @override
  String get wizardDetailsFieldStartDate => 'Startdatum';

  @override
  String get wizardDetailsFieldVenue => 'Ort / Veranstalter';

  @override
  String get wizardDiscardDraft => 'Entwurf verwerfen?';

  @override
  String wizardDiscardDraftBody(String when) {
    return 'Ein Entwurf, der $when gespeichert wurde, kann von dieser App-Version nicht geöffnet werden. Verwerfen Sie ihn, um einen neuen Wettbewerb zu starten.';
  }

  @override
  String get wizardDiscardDraftButton => 'Entwurf verwerfen';

  @override
  String wizardDisciplineChanged(String discipline) {
    return 'Disziplin auf $discipline geändert. Inkompatible Werte wurden geleert.';
  }

  @override
  String get wizardDisciplineDefault => 'Standard';

  @override
  String get wizardDisciplineNote =>
      'Dies sind Startstandards. Sie können Aufgabenzeiten, Landeboni und Regeln nach der Erstellung des Wettbewerbs auf der Wettbewerbskonfigurationsseite überschreiben.';

  @override
  String get wizardDisciplineSection => 'Disziplin';

  @override
  String get wizardDisciplineUnsupported => 'Noch nicht unterstützt';

  @override
  String get wizardDraftExplanation =>
      'Nur ein Entwurf zur gleichen Zeit. Er wird auf diesem Gerät gespeichert und ist nicht mit Wettbewerben aufgelistet.';

  @override
  String get wizardDraftKeptNote =>
      'Die Konfiguration in Bearbeitung wird gespeichert, bis die App geschlossen oder der Wettbewerb erstellt wird.';

  @override
  String get wizardDraftNotDeleted =>
      'Wettbewerb erstellt, aber der gespeicherte Entwurf konnte nicht gelöscht werden. Er wird Ihnen möglicherweise erneut angeboten; wählen Sie „Neu starten“.';

  @override
  String get wizardDraftNotSaved => 'Entwurf nicht gespeichert';

  @override
  String get wizardDraftNotSavedBody =>
      'Ihre letzten Änderungen wurden nicht gespeichert. Alles, was Sie eingegeben haben, ist weiterhin auf dem Bildschirm.';

  @override
  String get wizardDraftSaved => 'Entwurf gespeichert.';

  @override
  String wizardDraftSavedAt(String time) {
    return 'Entwurf gespeichert $time';
  }

  @override
  String wizardDraftSavedDot(String time) {
    return 'Entwurf gespeichert · $time';
  }

  @override
  String get wizardDrawMode => 'Auslosungsmodus';

  @override
  String wizardDrawModeFixed(String discipline) {
    return '$discipline wird immer Mann gegen Mann ausgelost.';
  }

  @override
  String get wizardDrawModeManOnMan => 'Mann gegen Mann';

  @override
  String get wizardDrawModeManOnManDesc =>
      'Zufällige Gruppen in jeder Runde, gemischt, damit Piloten so viele andere wie möglich treffen.';

  @override
  String get wizardDrawModeSeeded => 'Vorauslosung Mann gegen Mann';

  @override
  String get wizardDrawModeSeededDesc =>
      'Nach den Vorrunden fliegen Piloten mit ähnlichen Ergebnissen zusammen.';

  @override
  String wizardDrawModeUnavailable(String reason) {
    return 'Nicht verfügbar, während der Teamschutz aktiv ist. $reason Deaktivieren Sie den Teamschutz, um ihn zu wählen.';
  }

  @override
  String get wizardDrawModeWhyExclusive =>
      'Vorauslosungen platzieren Piloten nach dem Ranking, daher können sie Teamkollegen nicht auch in separaten Gruppen halten.';

  @override
  String get wizardDropAfterRound => 'Abwurf nach Runde';

  @override
  String get wizardDropAfterRoundDesc =>
      'Sobald diese Anzahl an Runden abgeschlossen ist, wird die schlechteste Runde jedes Piloten ausgeschlossen.';

  @override
  String get wizardDropDisabled => 'Deaktiviert';

  @override
  String get wizardDropOne => 'Einer abgeworfen';

  @override
  String get wizardDropTwo => 'Zwei abgeworfen';

  @override
  String get wizardDroppedRoundsDesc =>
      'Schlechteste Runden, die aus der Gesamtwertung jedes Piloten ausgeschlossen werden.';

  @override
  String get wizardDroppedRoundsLabel => 'Abgeworfene Runden';

  @override
  String get wizardDroppedRoundsNeedFixing =>
      'Gestrichene Runden müssen korrigiert werden';

  @override
  String get wizardEdit => 'Bearbeiten';

  @override
  String get wizardEnabledOptions => 'Aktivierte Optionen';

  @override
  String get wizardEndDateHelp => 'Enddatum';

  @override
  String get wizardEndDateLabel => 'Enddatum *';

  @override
  String get wizardF3kRuleGroups => 'Mindestens 5 Piloten in einer Gruppe';

  @override
  String get wizardF3kRuleTasks =>
      '14 Aufgaben zur Auswahl, A bis N; eine für jede Runde';

  @override
  String get wizardF3kRuleTimes =>
      'Zeiten werden auf 0,1 s erfasst und nie aufgerundet';

  @override
  String get wizardF3kTask =>
      'Handgestartete Segelflugmodelle. In jeder Runde wird eine andere Aufgabe geflogen, etwa letzter Flug oder fünf längste Flüge.';

  @override
  String get wizardF3kTime =>
      '10:00 Arbeitszeit bei den meisten Aufgaben · 1 Nachkommastelle';

  @override
  String wizardFewPilotsBanner(int count) {
    return 'Nur $count Wertungspiloten';
  }

  @override
  String get wizardFewPilotsBannerBody =>
      'Sie können fortfahren. Bei weniger als 3 Piloten verwenden Sie 1 Gruppe pro Runde.';

  @override
  String get wizardFewer => 'Weniger';

  @override
  String wizardFieldsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Felder benötigen Aufmerksamkeit, bevor Sie fortfahren',
      one: '1 Feld benötigt Aufmerksamkeit, bevor Sie fortfahren',
    );
    return '$_temp0';
  }

  @override
  String wizardFieldsNeedAttentionSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Felder benötigen Aufmerksamkeit',
      one: '1 Feld benötigt Aufmerksamkeit',
    );
    return '$_temp0';
  }

  @override
  String get wizardFirstDropLabel => 'Erster Abwurf nach Runde';

  @override
  String get wizardFromSource => 'Aus Quelle';

  @override
  String wizardGoToStep(String title) {
    return 'Zu $title gehen';
  }

  @override
  String get wizardGroupScoreLabel => 'Gruppenbewertung';

  @override
  String get wizardGroupScoreNormalized => 'Normiert';

  @override
  String get wizardGroupScoreNormalizedDesc =>
      'Normiert: Flugpunkte plus Landebonus, in jeder Gruppe auf 1000 normiert.';

  @override
  String get wizardGroupScoreRaw => 'Roh';

  @override
  String get wizardGroupScoreRawDesc =>
      'Roh: Flugpunkte plus Landebonus, nicht normiert.';

  @override
  String get wizardGroupScoreTime => 'Zeit';

  @override
  String get wizardGroupScoreTimeDesc =>
      'Zeit: Die Flugzeit wird in jeder Gruppe auf 1000 normiert, dann wird der Landebonus hinzugefügt.';

  @override
  String wizardGroupScoreTraditional(String discipline) {
    return 'Kein traditioneller $discipline-Wettbewerb mehr';
  }

  @override
  String wizardGroupScoreTraditionalBody(String discipline, String mode) {
    return '$discipline verwendet standardmäßig $mode Gruppenbewertung.';
  }

  @override
  String get wizardGroupSettingsBlocked =>
      'Gruppeneinstellungen sind blockiert';

  @override
  String get wizardGroupsAndRounds => 'Gruppen und Runden';

  @override
  String get wizardGroupsPerRound => 'Gruppen pro Runde';

  @override
  String wizardGroupsRange(int min, int max, int scoring) {
    return 'Zwischen $min und $max für $scoring bewertete Piloten.';
  }

  @override
  String get wizardIfOn => 'Wenn aktiv: ';

  @override
  String get wizardInParticipants => 'In Teilnehmern: ';

  @override
  String get wizardIntroDetailsCopySource =>
      'Benennen Sie den Wettbewerb und geben Sie an, wo er stattfindet. Sie können auch von einem früheren Wettbewerb aus starten.';

  @override
  String get wizardIntroDiscipline =>
      'Wählen Sie eine Disziplin. Sie legt die Standardaufgabe, den Landebonus und die Bewertungsregeln fest.';

  @override
  String get wizardIntroDrawOptions =>
      'Legen Sie fest, wie die Piloten gruppiert werden. Sie erstellen die Matrix nach der Erstellung des Wettbewerbs.';

  @override
  String get wizardIntroParticipantOptions =>
      'Aktivieren Sie nur das, was dieser Wettbewerb benötigt. Jede Option fügt dem Schritt „Teilnehmer“ Spalten hinzu.';

  @override
  String get wizardIntroParticipants =>
      'Fügen Sie Piloten und Helfer hinzu. Jeder bewertete Pilot benötigt die mit * markierten Spalten.';

  @override
  String get wizardIntroScoringPublication =>
      'Überprüfen Sie die Standardwerte für diese Disziplin und ändern Sie alles, was dieser Wettbewerb anders handhabt.';

  @override
  String get wizardIntroSummaryCreate =>
      'Prüfen Sie jeden Abschnitt und erstellen Sie dann den Wettbewerb.';

  @override
  String get wizardIntroTasks =>
      'Wählen Sie, welche Aufgabe in jeder Runde geflogen wird. Alle Gruppen einer Runde fliegen dieselbe Aufgabe. Die Aufgabe ändert nie, wer mit wem fliegt.';

  @override
  String get wizardKeepEditing => 'Weiter bearbeiten';

  @override
  String get wizardKeepTeams => 'Teams beibehalten';

  @override
  String get wizardKeyboardHelp =>
      'Tab wechselt zwischen Zellen · Enter bestätigt und geht nach unten · Leertaste wählt eine Zeile · Esc schließt ein Menü';

  @override
  String get wizardLanding => 'Landung';

  @override
  String get wizardLandingLabel => 'Landung';

  @override
  String get wizardLaneMode => 'Bahnmodus';

  @override
  String get wizardLaneModeDesc =>
      'Ob Piloten innerhalb ihrer Gruppe eine Startbahn erhalten.';

  @override
  String wizardLaneModeFixed(String discipline) {
    return '$discipline wird ohne Startbahnen geflogen.';
  }

  @override
  String get wizardLaneNone => 'Keine';

  @override
  String get wizardLaneRandom => 'Zufällig';

  @override
  String get wizardLanes => 'Bahnen';

  @override
  String get wizardLeave => 'Verlassen';

  @override
  String get wizardLeaveBody =>
      'Ihr Entwurf wird auf diesem Gerät gespeichert. Sie können ihn später unter „Wettbewerbe“ abschließen.';

  @override
  String get wizardLeaveErrors =>
      'Felder mit Fehlern in diesem Schritt müssen korrigiert werden, bevor der Wettbewerb erstellt werden kann.';

  @override
  String get wizardLeaveSaveFailed =>
      'Ihre letzten Änderungen konnten nicht gespeichert werden und gehen verloren.';

  @override
  String get wizardLeaveTitle => 'Neuen Wettbewerb verlassen?';

  @override
  String get wizardLeftMessage =>
      'Assistent verlassen. Ihr Entwurf wird gespeichert.';

  @override
  String get wizardLoadingSource =>
      'Konfiguration und Pilotenliste werden geladen …';

  @override
  String get wizardLocation => 'Ort';

  @override
  String get wizardMatrixNotDrawn => 'Die Matrix wird hier nicht erstellt';

  @override
  String get wizardMatrixNotDrawnBody =>
      'Erstellen Sie nach der Erstellung des Wettbewerbs die Matrix aus der Wettbewerbskonfiguration. Sie verwendet diese Einstellungen.';

  @override
  String get wizardMinPilotsBanner => 'Mindestens 2 Wertungspiloten hinzufügen';

  @override
  String get wizardMinPilotsBannerBody =>
      'Ein Wettbewerb benötigt 2 oder mehr Wertungspiloten. Nicht fliegende Rollen zählen nicht.';

  @override
  String wizardMinimumGroups(int min, int team) {
    return 'Minimum $min: Der Teamschutz hält die $team Piloten Ihres größten Teams in separaten Gruppen.';
  }

  @override
  String get wizardModels => 'Modelle';

  @override
  String wizardModelsEntered(int count) {
    return '$count eingegeben; Piloten ohne Modell sind in Ordnung';
  }

  @override
  String wizardModelsEnteredSimple(int count) {
    return '$count eingegeben';
  }

  @override
  String get wizardMore => 'Mehr';

  @override
  String get wizardName => 'Name';

  @override
  String get wizardNeedsAtLeast2 => 'Benötigt mindestens 2 Wertungspiloten';

  @override
  String wizardNeedsAttention(String title) {
    return '$title benötigt Aufmerksamkeit.';
  }

  @override
  String wizardNeedsFixing(int count) {
    return 'Muss korrigiert werden ($count)';
  }

  @override
  String wizardNeedsFixingFilter(int count) {
    return 'Muss korrigiert werden ($count)';
  }

  @override
  String get wizardNewContest => 'Neuer Wettbewerb';

  @override
  String wizardNext(String title) {
    return 'Weiter: $title';
  }

  @override
  String get wizardNoContests => 'Es gibt noch keine Wettbewerbe zum Kopieren.';

  @override
  String get wizardNoLaneAssignment => 'Keine Bahnenzuweisung';

  @override
  String wizardNoMatch(String query) {
    return 'Niemand in diesem Wettbewerb entspricht „$query“.';
  }

  @override
  String get wizardNoParticipants => 'Noch keine Teilnehmer';

  @override
  String get wizardNoParticipantsBody =>
      'Finden Sie oben Personen nach Name oder E-Mail oder fügen Sie eine neue Person hinzu. Der Wettbewerb benötigt mindestens 2 Wertungspiloten.';

  @override
  String get wizardNoParticipantsHelp =>
      'Finden Sie oben Personen nach Name oder E-Mail oder fügen Sie eine neue Person hinzu. Der Wettbewerb benötigt mindestens 2 Wertungspiloten.';

  @override
  String get wizardNoPilotsChosen => 'Noch keine Piloten ausgewählt';

  @override
  String get wizardNonFlying => 'Nicht fliegend';

  @override
  String wizardNonFlyingCount(int count) {
    return '$count nicht fliegend';
  }

  @override
  String get wizardNoneAssigned => 'Noch keine zugewiesen';

  @override
  String get wizardNotCopying => 'Wird nicht kopiert';

  @override
  String get wizardNotCreated => 'Der Wettbewerb wurde nicht erstellt';

  @override
  String wizardNotCreatedBody(String error) {
    return '$error Alles, was Sie eingegeben haben, wird im Entwurf gespeichert.';
  }

  @override
  String get wizardOff => 'Deaktiviert';

  @override
  String wizardOfflineNote(String local) {
    return 'Sie sind offline. Öffentliche Wettbewerbe können durchsucht werden, wenn Sie wieder online sind. $local sind weiterhin verfügbar.';
  }

  @override
  String get wizardOn => 'Aktiviert';

  @override
  String get wizardOnThisDevice => 'Auf diesem Gerät';

  @override
  String get wizardOptionClassesDesc =>
      'Bewerten Sie Piloten in Klassen wie Open oder Sportsman.';

  @override
  String get wizardOptionClassesEffect =>
      'Fügt eine obligatorische Klassenspalte für jeden bewerteten Piloten hinzu.';

  @override
  String get wizardOptionClassesTitle => 'Klassen';

  @override
  String get wizardOptionModelsDesc =>
      'Erfassen Sie die Modelle, die jeder Pilot fliegt.';

  @override
  String get wizardOptionModelsEffect =>
      'Fügt eine Spalte „Modelle“ für bewertete Piloten hinzu.';

  @override
  String get wizardOptionModelsNote =>
      'Fügen Sie Modelle jederzeit hinzu. Ein Pilot ohne Modell hält den Wettbewerb nie auf.';

  @override
  String get wizardOptionModelsTitle => 'Pilotenmodelle';

  @override
  String get wizardOptionPilotNumbersDesc =>
      'Weisen Sie jedem Piloten eine Nummer für diesen Wettbewerb zu.';

  @override
  String get wizardOptionPilotNumbersEffect =>
      'Fügt eine Spalte „Pilotennummer“ hinzu. Die Nummern werden bei der ersten Auslosung zugewiesen.';

  @override
  String get wizardOptionPilotNumbersNote =>
      'Jede Nummer, die vor der ersten Auslosung angezeigt wird, ist als vorläufig gekennzeichnet.';

  @override
  String get wizardOptionPilotNumbersTitle => 'Wettbewerbspilotennummern';

  @override
  String get wizardOptionRolesDesc =>
      'Nehmen Sie nicht fliegende Personen wie Zeitnehmer und CD auf.';

  @override
  String get wizardOptionRolesEffect =>
      'Fügt eine Spalte „Rolle“ hinzu. Neue Personen starten als Pilot. Nicht fliegende Rollen erhalten keine Bewertungszeilen.';

  @override
  String get wizardOptionRolesTitle => 'Wettbewerbsrollen';

  @override
  String get wizardOptionTeamsDesc =>
      'Gruppieren Sie Piloten in Teams für eine Teamwertung.';

  @override
  String get wizardOptionTeamsEffect =>
      'Fügt eine Spalte „Team“ hinzu. Geben Sie einen Namen ein, um ein Team zu erstellen. Piloten ohne Team sind nicht zugewiesen. Der Teamschutz wird in den Auslosungsoptionen verfügbar.';

  @override
  String get wizardOptionTeamsTitle => 'Teams';

  @override
  String get wizardOptional => 'Optional';

  @override
  String get wizardParticipantsLabel => 'Wettbewerbsteilnehmer';

  @override
  String wizardParticipantsNeedFixing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Teilnehmer müssen korrigiert werden.',
      one: '1 Teilnehmer muss korrigiert werden.',
    );
    return '$_temp0';
  }

  @override
  String wizardParticipantsNeedFixingBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Teilnehmer müssen vor dem Fortfahren korrigiert werden',
      one: '1 Teilnehmer muss vor dem Fortfahren korrigiert werden',
    );
    return '$_temp0';
  }

  @override
  String get wizardParticipantsPublication => 'Teilnehmer und Veröffentlichung';

  @override
  String wizardParticipantsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Teilnehmer aus diesem Wettbewerb entfernt.',
      one: '1 Teilnehmer aus diesem Wettbewerb entfernt.',
    );
    return '$_temp0';
  }

  @override
  String get wizardParticipantsSection => 'Teilnehmer';

  @override
  String get wizardParticipantsStepLabel => 'Teilnehmeroptionen';

  @override
  String get wizardPeople => 'Personen';

  @override
  String wizardPeopleCount(int count) {
    return '$count Personen';
  }

  @override
  String get wizardPilots => 'Piloten';

  @override
  String wizardPilotsCount(int count) {
    return '$count Piloten';
  }

  @override
  String wizardPilotsCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Piloten',
      one: '1 Pilot',
    );
    return '$_temp0';
  }

  @override
  String get wizardPilotsPerGroup => 'Piloten pro Gruppe';

  @override
  String wizardPilotsPerGroupBlocked(int groups, int max) {
    return 'mit $groups Gruppen hätten einige weniger als 2 bewertete Piloten. Verwenden Sie $max oder weniger.';
  }

  @override
  String wizardPilotsPerGroupCount(
    int scoring,
    int groups,
    String plural,
    int min,
    int max,
  ) {
    return '$scoring bewertete Piloten in $groups Gruppe$plural · kleinste Gruppe $min, größte $max';
  }

  @override
  String wizardPilotsPerGroupCountNoGroups(int scoring) {
    return '$scoring bewertete Piloten';
  }

  @override
  String get wizardPilotsPerGroupEnter1 => 'mindestens 1 Gruppe eingeben.';

  @override
  String get wizardPilotsPerGroupOk =>
      'jede Gruppe hat mindestens 2 bewertete Piloten.';

  @override
  String wizardPilotsPerGroupProtection(int min, int team) {
    return 'Teamschutz benötigt mindestens $min Gruppen. Ihr größtes Team hat $team bewertete Piloten.';
  }

  @override
  String get wizardPilotsPerGroupProtectionOff =>
      'Der Teamschutz ist deaktiviert, daher können Teamkollegen eine Gruppe teilen.';

  @override
  String get wizardPilotsPerGroupTitle =>
      'PILOTEN PRO GRUPPE · WIRD BEIM BEARBEITEN AKTUALISIERT';

  @override
  String wizardPilotsSelected(int chosen, int total) {
    return '$chosen von $total Piloten ausgewählt';
  }

  @override
  String get wizardPlatformDefault => 'Plattformstandard';

  @override
  String get wizardPrecisionDesc =>
      'Ziffern, die nach dem Dezimalpunkt angezeigt und gespeichert werden.';

  @override
  String wizardPrecisionExample(String result) {
    return 'Beispiel: 987.4567 → $result';
  }

  @override
  String get wizardPrecisionLabel => 'Dezimalpräzision der Gesamtwertung';

  @override
  String get wizardProtectionImpossible =>
      'Der Teamschutz ist mit diesen Teams nicht möglich';

  @override
  String wizardProtectionImpossibleBody(int team, int pilots, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max Gruppen',
      one: '1 Gruppe',
    );
    return 'Ihr größtes Team hat $team Wertungspiloten und braucht daher $team Gruppen. $pilots Wertungspiloten füllen höchstens $_temp0 mit 2 oder mehr Piloten. Schalten Sie den Teamschutz aus, ändern Sie die Teams oder fügen Sie Piloten hinzu.';
  }

  @override
  String get wizardPublic => 'Öffentlich';

  @override
  String get wizardPublicNeedsConnection => 'Öffentlich (benötigt Verbindung)';

  @override
  String wizardPublicUnavailable(String local) {
    return 'Die Suche nach öffentlichen Wettbewerben ist noch nicht verfügbar. Kopieren Sie vorerst von $local.';
  }

  @override
  String get wizardPublicUpdateAutomatic => 'Automatisch';

  @override
  String get wizardPublicUpdateAutomaticDesc =>
      'Öffentliche Ergebnisse werden aktualisiert, wenn Bewertungen eingegeben werden.';

  @override
  String get wizardPublicUpdateDesc =>
      'Wann öffentliche Ergebnisse aktualisiert werden, sobald der Wettbewerb veröffentlicht ist.';

  @override
  String get wizardPublicUpdateLabel => 'Öffentliches Aktualisierungspolicy';

  @override
  String get wizardPublicUpdateManual => 'Manuell';

  @override
  String get wizardPublicUpdateManualDesc =>
      'Öffentliche Ergebnisse werden nur aktualisiert, wenn Sie sie veröffentlichen.';

  @override
  String get wizardPublicUpdateRoundCompletion => 'Bei Rundenabschluss';

  @override
  String get wizardPublicUpdateRoundCompletionDesc =>
      'Öffentliche Ergebnisse werden aktualisiert, wenn eine Runde abgeschlossen ist.';

  @override
  String get wizardRegionLabel => 'Bundesland / Provinz';

  @override
  String get wizardRemoveSource => 'Quelle entfernen';

  @override
  String get wizardRequired => '* Erforderlich';

  @override
  String get wizardResetToDefault => 'Auf Standard zurücksetzen';

  @override
  String get wizardRetry => 'Erneut versuchen';

  @override
  String get wizardRetrySave => 'Speichern erneut versuchen';

  @override
  String get wizardReviewRequestsDesc =>
      'Erlauben Sie Piloten, den Wettbewerbsdirektor um Überprüfung einer Bewertung zu bitten.';

  @override
  String get wizardReviewRequestsLabel => 'Bewertungsüberprüfungsanfragen';

  @override
  String wizardRoleSet(String value, int count) {
    return 'Rolle für $count Teilnehmer auf $value gesetzt.';
  }

  @override
  String get wizardRoundingDesc =>
      'Was mit Ziffern jenseits der gewählten Präzision geschieht.';

  @override
  String get wizardRoundingLabel => 'Rundung';

  @override
  String get wizardRoundingRound => 'Runden';

  @override
  String get wizardRoundingTruncate => 'Trunkieren';

  @override
  String get wizardRounds => 'Runden';

  @override
  String get wizardRoundsAppendNote =>
      'Runden können nach Beginn des Wettbewerbs hinzugefügt werden.';

  @override
  String get wizardRoundsGroups => 'Runden und Gruppen';

  @override
  String get wizardRoundsTasksNote =>
      'Jede Runde erhält im nächsten Schritt eine Aufgabe.';

  @override
  String wizardRowsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ausgewählt',
      one: '1 ausgewählt',
    );
    return '$_temp0';
  }

  @override
  String get wizardScoringCard => 'Bewertung';

  @override
  String get wizardScoringPilots => 'Wertungspiloten';

  @override
  String wizardScoringPilotsCount(int count) {
    return '$count Wertungspiloten';
  }

  @override
  String get wizardSecondDropAfterRound => 'Zweiter Abwurf nach Runde';

  @override
  String get wizardSecondDropDesc =>
      'Sobald diese Anzahl an Runden abgeschlossen ist, wird auch die zweitbeste Runde ausgeschlossen. Muss später sein als die erste.';

  @override
  String get wizardSecondDropLater =>
      'Der zweite Abwurf muss später sein als der erste.';

  @override
  String get wizardSeededRounds => 'Vorrunden';

  @override
  String get wizardSeededRoundsAtLeast1 => 'Mindestens 1 Vorrunde';

  @override
  String get wizardSeededRoundsDesc =>
      'Mann-gegen-Mann-Runden, die vor Beginn der Vorauslosung geflogen werden. Minimum 1.';

  @override
  String get wizardSeededUnavailableNote => 'wizardSeededUnavailableNote';

  @override
  String get wizardSeededUnavailableNote2 =>
      'Vorauslosung Mann gegen Mann ist jetzt nicht verfügbar';

  @override
  String get wizardSeededUnavailableNote2Body =>
      'Die beiden können nicht kombiniert werden. Deaktivieren Sie dies, wenn Sie eine Vorauslosung wünschen.';

  @override
  String wizardSeededUnavailableNoteBody(String reason) {
    return '$reason Wählen Sie „Mann gegen Mann“, um den Teamschutz zu verwenden.';
  }

  @override
  String get wizardSelected => 'Ausgewählt';

  @override
  String wizardShowing(int shown, int total, String query) {
    return '$shown von $total übereinstimmend mit „$query“ angezeigt';
  }

  @override
  String wizardShowingMatching(int shown, int total, String query) {
    return '$shown von $total übereinstimmend mit „$query“ angezeigt';
  }

  @override
  String wizardSmallGroups(int count, int size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gruppen haben weniger als $size Piloten',
      one: '1 Gruppe hat weniger als $size Piloten',
    );
    return '$_temp0';
  }

  @override
  String wizardSmallGroupsPilots(String discipline, int size, int pilots) {
    return 'Die $discipline-Regeln verlangen mindestens $size Piloten in einer Gruppe, und dieser Wettbewerb hat $pilots Wertungspiloten. Sie können trotzdem fortfahren.';
  }

  @override
  String wizardSmallGroupsProtection(int minimum, String discipline, int size) {
    return 'Ursache ist der Teamschutz: Er benötigt mindestens $minimum Gruppen. Die $discipline-Regeln verlangen in einer Gruppe mindestens $size Piloten. Sie können trotzdem fortfahren oder den Teamschutz ausschalten.';
  }

  @override
  String wizardSmallGroupsTooMany(String discipline, int size, int groups) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: 'Mit $groups Gruppen',
      one: 'Mit 1 Gruppe',
    );
    return 'Die $discipline-Regeln verlangen mindestens $size Piloten in einer Gruppe. $_temp0 hat jede Gruppe genug. Sie können trotzdem fortfahren.';
  }

  @override
  String get wizardSourceContest => 'Quellwettbewerb';

  @override
  String wizardSourceFailed(String name) {
    return '„$name“ konnte nicht geladen werden';
  }

  @override
  String get wizardSourceFailedBody =>
      'Der Wettbewerb wurde nicht geladen. Erneut versuchen oder die Quelle entfernen und ohne Kopieren fortfahren.';

  @override
  String get wizardSourceRemoved =>
      'Quelle entfernt. Sie können ohne Kopieren fortfahren.';

  @override
  String get wizardStartDateHelp => 'Startdatum';

  @override
  String get wizardStartDateLabel => 'Startdatum *';

  @override
  String get wizardStartFresh => 'Neu starten';

  @override
  String get wizardStepComplete => 'Abgeschlossen';

  @override
  String get wizardStepCurrent => 'Aktueller Schritt';

  @override
  String get wizardStepCurrentNeedsAttention =>
      'Aktuell · benötigt Aufmerksamkeit';

  @override
  String get wizardStepDetailsCopySource => 'Details & Quellquelle';

  @override
  String get wizardStepDiscipline => 'Disziplin';

  @override
  String get wizardStepDrawOptions => 'Auslosungsoptionen';

  @override
  String wizardStepHeader(int step, int total) {
    return 'SCHRITT $step VON $total';
  }

  @override
  String get wizardStepListLabel => 'Assistentenschritte';

  @override
  String get wizardStepNeedsAttention => 'Benötigt Aufmerksamkeit';

  @override
  String get wizardStepNotStarted => 'Nicht gestartet';

  @override
  String wizardStepOf(int step, int total, String title) {
    return 'Schritt $step von $total, $title.';
  }

  @override
  String get wizardStepParticipantOptions => 'Teilnehmeroptionen';

  @override
  String get wizardStepParticipants => 'Teilnehmer';

  @override
  String get wizardStepScoringPublication => 'Bewertung & Veröffentlichung';

  @override
  String get wizardStepSummaryCreate => 'Zusammenfassung & erstellen';

  @override
  String get wizardStepTasks => 'Aufgaben';

  @override
  String get wizardStepVisited => 'Besucht';

  @override
  String wizardStepsComplete(int complete, int total) {
    return '$complete von $total Schritten abgeschlossen';
  }

  @override
  String get wizardTask => 'Aufgabe';

  @override
  String wizardTasksAdded(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die Runden $rounds brauchen eine Aufgabe',
      one: 'Runde $rounds braucht eine Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String get wizardTasksAddedBody =>
      'Sie haben die Anzahl der Runden unter „Auslosungsoptionen“ erhöht.';

  @override
  String get wizardTasksClear => 'Alle Aufgaben löschen';

  @override
  String get wizardTasksCleared => 'Alle Aufgaben gelöscht.';

  @override
  String wizardTasksCopied(String contest) {
    return 'Aufgaben aus „$contest“ übernommen';
  }

  @override
  String get wizardTasksCopiedBody =>
      'Prüfen Sie, ob sie für diesen Wettbewerb passen. Für einen Fly-off möchten Sie möglicherweise andere.';

  @override
  String get wizardTasksNeedRounds =>
      'Geben Sie zuerst unter „Auslosungsoptionen“ eine gültige Anzahl von Runden ein.';

  @override
  String wizardTasksRestored(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ihre Aufgaben für die Runden $rounds sind wieder da',
      one: 'Ihre Aufgabe für Runde $rounds ist wieder da',
    );
    return '$_temp0';
  }

  @override
  String get wizardTasksStepAdded =>
      'Fügt nach „Auslosungsoptionen“ einen Schritt „Aufgaben“ hinzu';

  @override
  String get wizardTasksUndo => 'Rückgängig';

  @override
  String wizardTeamCount(String count) {
    return '$count Anzahl für Teamwertung';
  }

  @override
  String get wizardTeamPilotCountHelper =>
      'Die besten N Piloten pro Team bilden die Teamwertung.';

  @override
  String get wizardTeamPilotCountLabel => 'Für Teamwertung gezählte Piloten *';

  @override
  String get wizardTeamProtection => 'Teamschutz';

  @override
  String get wizardTeamProtectionAvailable =>
      'Der Teamschutz ist jetzt in den Auslosungsoptionen verfügbar. Er hält Teamkollegen aus derselben Gruppe heraus.';

  @override
  String wizardTeamProtectionDesc(int count) {
    return 'Hält Teamkollegen aus derselben Gruppe heraus. Benötigt mindestens so viele Gruppen, wie Ihr größtes Team Piloten hat ($count).';
  }

  @override
  String get wizardTeamProtectionDescOff =>
      'Hält Teamkollegen aus derselben Gruppe heraus.';

  @override
  String wizardTeamSet(int count) {
    return 'Team für $count Teilnehmer gesetzt.';
  }

  @override
  String get wizardTeams => 'Teams';

  @override
  String get wizardTeamsClasses => 'Teams und Klassen';

  @override
  String get wizardTeamsOffNote => 'Teams sind deaktiviert';

  @override
  String get wizardTeamsOffNoteBody =>
      'Aktivieren Sie „Teams“ in den Teilnehmeroptionen, um den Teamschutz zu verwenden.';

  @override
  String get wizardTeamsTurnedOff =>
      'Teams deaktiviert. Teamzuweisungen und Nicht-Piloten wurden entfernt.';

  @override
  String get wizardTimeLabel => 'Zeit';

  @override
  String get wizardTimeZoneDefault =>
      'Standards aus dem Land, andernfalls die Zeitzone dieses Geräts.';

  @override
  String get wizardTimeZoneLabel => 'Zeitzone';

  @override
  String get wizardTurnOffAndRemove => 'Deaktivieren und entfernen';

  @override
  String get wizardTurnOffTeams => 'Teams deaktivieren?';

  @override
  String wizardTurnOffTeamsAssignments(
    int count,
    String plural,
    int teams,
    String teamPlural,
  ) {
    return 'Teamzuweisungen werden von $count Teilnehmer$plural ($teams Team$teamPlural) entfernt.';
  }

  @override
  String get wizardTurnOffTeamsGroupSize =>
      'Prüfen Sie die Gruppengröße in den Auslosungsoptionen. Der Teamschutz setzt keine Mindestgröße mehr fest.';

  @override
  String wizardTurnOffTeamsNonPilots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Teilnehmer, die keine Piloten sind, werden aus dem Wettbewerb entfernt.',
      one:
          '1 Teilnehmer, der kein Pilot ist, wird aus dem Wettbewerb entfernt.',
    );
    return '$_temp0';
  }

  @override
  String get wizardUse => 'Verwenden';

  @override
  String get wizardUseThesePilots => 'Diese Piloten verwenden';

  @override
  String get wizardValidationChooseDiscipline => 'Wählen Sie eine Disziplin.';

  @override
  String wizardValidationEndDateBeforeStart(String start) {
    return 'Das Enddatum kann nicht vor dem Startdatum ($start) liegen.';
  }

  @override
  String get wizardValidationEndDateFormat =>
      'Verwenden Sie ein Datum wie 15. Nov. 2026.';

  @override
  String get wizardValidationEnterEndDate => 'Geben Sie ein Enddatum ein.';

  @override
  String get wizardValidationEnterName =>
      'Geben Sie einen Wettbewerbsnamen ein.';

  @override
  String get wizardValidationEnterStartDate => 'Geben Sie ein Startdatum ein.';

  @override
  String get wizardValidationEnterVenue =>
      'Geben Sie den Ort oder den veranstaltenden Verein ein.';

  @override
  String wizardValidationGroupsMax(int max) {
    return 'Verwenden Sie $max oder weniger, damit jede Gruppe mindestens 2 bewertete Piloten hat.';
  }

  @override
  String wizardValidationGroupsMin(int min) {
    return 'Der Teamschutz benötigt mindestens $min Gruppen.';
  }

  @override
  String wizardValidationMustBeAfterRound(int round) {
    return 'Muss nach Runde $round sein.';
  }

  @override
  String get wizardValidationProtectionImpossible =>
      'Mit Teamschutz ist keine Gruppenzahl möglich. Schalten Sie ihn aus, ändern Sie die Teams oder fügen Sie Piloten hinzu.';

  @override
  String wizardValidationRoundsMax(int max) {
    return 'Geben Sie $max Runden oder weniger ein.';
  }

  @override
  String get wizardValidationSeededRounds => 'Geben Sie 1 oder mehr ein.';

  @override
  String get wizardValidationStartDateFormat =>
      'Verwenden Sie ein Datum wie 14. Nov. 2026.';

  @override
  String get wizardValidationWholeNumber =>
      'Geben Sie eine ganze Zahl größer als 0 ein.';

  @override
  String get wizardVenueHelper =>
      'Feldname oder veranstaltender Verein, wie er in den Ergebnissen erscheinen soll.';

  @override
  String get wizardVenueHost => 'Austragungsort / Veranstalter';

  @override
  String get wizardVenueLabel => 'Ort / Veranstalter *';

  @override
  String get wizardVisibility => 'Sichtbarkeit';

  @override
  String get wizardYourContests => 'Ihre Wettbewerbe';

  @override
  String get workspaceActionRefresh => 'Aktualisieren';

  @override
  String get workspaceActionUndo => 'Rückgängig machen';

  @override
  String get workspaceAdminLockScope =>
      'Das Sperren blockiert Änderungen an Konfiguration, Teilnehmern, Matrix und Wertungen.';

  @override
  String get workspaceAdminLocked => 'Gesperrt';

  @override
  String get workspaceAdminUnlockScope =>
      'Das Entsperren ermöglicht wieder Änderungen an Konfiguration, Teilnehmern, Matrix und Wertungen.';

  @override
  String get workspaceAdminUnlocked => 'Entsperrt';

  @override
  String get workspaceArchiveArchived => 'Archiviert';

  @override
  String get workspaceArchiveButton => 'Wettkampf archivieren';

  @override
  String get workspaceArchiveNotArchived => 'Nicht archiviert';

  @override
  String get workspaceArchiveScope =>
      'Archivierung entfernt einen Wettkampf auf dieser Installation aus der Ansicht.';

  @override
  String get workspaceArchiveUnavailable =>
      'Archivierung ist noch nicht verfügbar: Der Server bietet keine Archivierungsaktion an.';

  @override
  String get workspaceAttentionEmptySynced =>
      'Jede abgeschlossene Runde enthält alle ihre Bewertungen, es sind keine Prüfungsanfragen offen und alles wurde synchronisiert.';

  @override
  String get workspaceAttentionEmptyText =>
      'Jede abgeschlossene Runde enthält alle ihre Bewertungen und es sind keine Prüfungsanfragen offen.';

  @override
  String get workspaceAttentionIncomplete =>
      'Diese Liste kann unvollständig sein';

  @override
  String get workspaceAttentionLoading =>
      'Prüfung, was Aufmerksamkeit benötigt…';

  @override
  String get workspaceAttentionTitle => 'Benötigt Aufmerksamkeit';

  @override
  String get workspaceAttentionUnknown =>
      'Benötigte Aufmerksamkeit konnte nicht ermittelt werden';

  @override
  String get workspaceBannerOfflineLocal =>
      'Offline. Wertung und andere Steuerungen funktionieren weiterhin auf diesem Gerät und werden synchronisiert, wenn Sie wieder online sind. Veröffentlichung, Sichtbarkeit und Entfernung aus der Liste erfordern eine Verbindung.';

  @override
  String get workspaceBannerOfflineNoLocal =>
      'Offline. Änderungen können erst gespeichert werden, wenn Sie wieder online sind; die angezeigten Daten können veraltet sein.';

  @override
  String workspaceBannerStaleChange(String change) {
    return 'Ihre Änderung an $change wurde nicht übernommen. Diese Seite ist veraltet.';
  }

  @override
  String get workspaceBannerStaleRefresh => 'Aktualisieren';

  @override
  String get workspaceBannerTryAgain => 'Erneut versuchen';

  @override
  String workspaceBannerUnreachable(String copyTime) {
    return 'Der Soar Score-Server ist nicht erreichbar. Die lokale Kopie dieses Geräts vom $copyTime wird angezeigt. Die Wertung funktioniert weiterhin und wird synchronisiert; Veröffentlichung, Sichtbarkeit und Entfernung aus der Liste sind deaktiviert, bis der Server wieder erreichbar ist.';
  }

  @override
  String get workspaceChecklistLoadFailed =>
      'Die Einrichtungscheckliste konnte nicht geladen werden.';

  @override
  String get workspaceChecklistLoading =>
      'Einrichtungscheckliste wird geladen…';

  @override
  String get workspaceChecklistOptional => 'Optional';

  @override
  String get workspaceChecklistOptionalNote =>
      'Nicht erforderlich für den Wettkampf';

  @override
  String get workspaceChecklistTitle => 'Einrichtungscheckliste';

  @override
  String get workspaceCompleteAllClear =>
      'Jeder Flug hat eine Wertung und jede Runde wurde geflogen.';

  @override
  String get workspaceCompleteBody =>
      'Das Abschließen beendet die Teilnehmerwertung und hebt die Ergebnissperre auf. Ein Zurück in den Status „Laufend“ ist nicht möglich. Autorisierte Punktkorrekturen bleiben möglich.';

  @override
  String get workspaceCompleteButton => 'Wettkampf abschließen';

  @override
  String workspaceCompleteFewRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Es wurden nur $count Runden geflogen',
      one: 'Es wurde nur 1 Runde geflogen',
      zero: 'Es wurde keine Runde geflogen',
    );
    return '$_temp0';
  }

  @override
  String get workspaceCompleteLifecycle =>
      'Lebenszyklus: Laufend → Abgeschlossen';

  @override
  String workspaceCompleteMissingScores(int count, String word) {
    return '• $count$word keine Wertung';
  }

  @override
  String get workspaceCompleteScope =>
      'Das Abschließen beendet den Wettkampf: Die Wertung wird geschlossen und die Ergebnisse sind endgültig.';

  @override
  String get workspaceCompleteScoresUnknown =>
      'Die Wertungen konnten nicht geladen werden, daher werden fehlende Wertungen und nicht geflogene Runden nicht aufgelistet.';

  @override
  String get workspaceCompleteStillOpen => 'Noch offen:';

  @override
  String get workspaceCompleteTitle => 'Wettkampf abschließen?';

  @override
  String workspaceCompleteUnflownRounds(String word, String rounds) {
    return '• $word$rounds nicht geflogen';
  }

  @override
  String get workspaceControlAdministration => 'Verwaltung';

  @override
  String get workspaceControlArchive => 'Archiv';

  @override
  String workspaceControlGoesHere(String label) {
    return '$label kommt hierher';
  }

  @override
  String get workspaceControlLifecycle => 'Lebenszyklus';

  @override
  String get workspaceControlNow => 'Aktuell: ';

  @override
  String get workspaceControlPublication => 'Veröffentlichung';

  @override
  String get workspaceControlResults => 'Gesamtergebnisse';

  @override
  String get workspaceControlScoring => 'Teilnehmerwertung';

  @override
  String get workspaceFactsDates => 'Daten';

  @override
  String get workspaceFactsHost => 'Ausrichter';

  @override
  String get workspaceFactsLocation => 'Ort';

  @override
  String get workspaceFactsTimezone => 'Zeitzone';

  @override
  String get workspaceFactsTitle => 'Wettkampf';

  @override
  String workspaceLoadFailedBody(String message) {
    return '$message Es hat sich nichts geändert.';
  }

  @override
  String get workspaceLoadFailedRetry => 'Erneut versuchen';

  @override
  String get workspaceLoadFailedTitle =>
      'Dieser Wettkampf konnte nicht geladen werden';

  @override
  String get workspaceLoadingLabel => 'Wettkampf wird geladen';

  @override
  String get workspaceLockBody =>
      'Der Wettkampf kann weiterhin angezeigt und veröffentlicht werden. Das Sperren schließt ihn nicht ab und beendet die Teilnehmerwertung nicht.';

  @override
  String get workspaceLockButton => 'Verwaltung sperren';

  @override
  String get workspaceLockConfigItem => '• Wettkampfkfiguration';

  @override
  String get workspaceLockLifecycle => 'Verwaltung: Entsperrt → Gesperrt';

  @override
  String get workspaceLockMatrixItem => '• Die Matrix und ihre Zuweisungen';

  @override
  String get workspaceLockParticipantsItem => '• Teilnehmer und ihre Rollen';

  @override
  String get workspaceLockRejected =>
      'Während gesperrt werden diese Änderungen abgelehnt:';

  @override
  String get workspaceLockScoresItem => '• Wertungen';

  @override
  String get workspaceLockTitle => 'Verwaltung sperren?';

  @override
  String get workspaceNextStepFailed =>
      'Der nächste Schritt konnte nicht ermittelt werden.';

  @override
  String get workspaceNextStepLoading => 'Nächster Schritt wird ermittelt…';

  @override
  String get workspaceNextStepUnavailable =>
      'Einige Informationen konnten nicht geladen werden.';

  @override
  String get workspaceNoApiClient => 'Kein API-Client verfügbar.';

  @override
  String get workspaceNotFoundBack => 'Zurück zu Wettkämpfen';

  @override
  String get workspaceNotFoundBody =>
      'Dieser Link entspricht keinem Wettkampf auf diesem Gerät oder dem Server. Er wurde möglicherweise gelöscht oder der Link ist unvollständig.';

  @override
  String get workspaceNotFoundTitle => 'Wettkampf nicht gefunden';

  @override
  String get workspaceRetry => 'Erneut versuchen';

  @override
  String get workspaceScoringCloseScope =>
      'Das Schließen verhindert, dass Piloten und Helfer ihre eigenen Wertungen eingeben.';

  @override
  String get workspaceScoringClosed => 'Geschlossen';

  @override
  String get workspaceScoringOpen => 'Offen';

  @override
  String get workspaceScoringOpenScope =>
      'Das Öffnen ermöglicht es Piloten und Helfern, ihre eigenen Wertungen einzugeben.';

  @override
  String get workspaceSectionActivity => 'Letzte Aktivitäten';

  @override
  String get workspaceSectionAttention => 'Benötigt Aufmerksamkeit';

  @override
  String get workspaceSectionChecklist => 'Einrichtungscheckliste';

  @override
  String get workspaceSectionControls => 'Wettkampfsteuerungen';

  @override
  String get workspaceSectionFacts => 'Wettkampfdaten';

  @override
  String workspaceSectionGoesHere(String label) {
    return '$label kommt hierher';
  }

  @override
  String get workspaceSectionInvitations => 'Piloteneinladungen';

  @override
  String get workspaceSectionNextStep => 'Nächster Schritt';

  @override
  String get workspaceSectionProgress => 'Rundenfortschritt';

  @override
  String get workspaceStatusTitle => 'Status';

  @override
  String get workspaceSuggestionDismissed =>
      'Vorschlag abgelehnt. Er erscheint wieder, wenn weitere 48 Stunden ohne Wertungen vergehen.';

  @override
  String get workspaceTasksChoose => 'Aufgaben wählen';

  @override
  String get workspaceTasksLocked =>
      'Die Verwaltung ist gesperrt. Die Aufgaben können erst geändert werden, wenn Sie sie entsperren.';

  @override
  String get workspaceTasksNeeded =>
      'Jede Runde braucht eine Aufgabe, bevor die Matrix ausgelost werden kann. Wählen Sie die Aufgaben auf der Matrix-Seite.';

  @override
  String workspaceTasksReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Runden, alle mit Aufgabe.',
      one: '1 Runde, mit Aufgabe.',
    );
    return '$_temp0';
  }

  @override
  String workspaceTasksRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Runden',
      one: '1 Runde',
    );
    return '$_temp0';
  }

  @override
  String get workspaceTasksThen => 'Wählen Sie dann die Aufgaben.';
}
