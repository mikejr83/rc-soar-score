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
      'Der Link konnte nicht geöffnet werden. Prüfen Sie Ihre Netzwerkverbindung und versuchen Sie es erneut.';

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
      'you': 'Sie haben die Wettbewerbskonfiguration gespeichert',
      'other': 'Die Wettbewerbskonfiguration wurde gespeichert',
    });
    return '$_temp0';
  }

  @override
  String get activityEmpty => 'Noch nichts passiert';

  @override
  String get activityFailed =>
      'Letzte Aktivitäten konnten nicht geladen werden.';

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
  String get activityHeading => 'Letzte Aktivitäten';

  @override
  String get activityLoading => 'Letzte Aktivitäten werden geladen…';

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
      'you': 'Sie haben die Matrix gezeichnet',
      'other': 'Die Matrix wurde gezeichnet',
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
  String get activityPageEmptyFiltered => 'Keine Aktivität dieser Art';

  @override
  String get activityPageEmptyFilteredBody =>
      'Wählen Sie eine andere Art oder zeigen Sie alles an.';

  @override
  String get activityPageEnd => 'Das ist alles';

  @override
  String get activityPageFailed => 'Aktivität konnte nicht geladen werden';

  @override
  String get activityPageIncomplete =>
      'Veröffentlichte Ergebnisse konnten nicht geladen werden, daher fehlen möglicherweise Veröffentlichungen in dieser Liste.';

  @override
  String get activityPageIntro =>
      'Alles, was die Direktoren des Wettbewerbs getan haben, neueste zuerst. Zeiten sind in der Zeitzone des Wettbewerbs.';

  @override
  String get activityPageLoadMore => 'Mehr laden';

  @override
  String get activityPageLoading => 'Aktivitäten werden geladen…';

  @override
  String get activityPageMoreFailed =>
      'Weitere Aktivität konnte nicht geladen werden.';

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
      'you': 'Sie haben eine Punktzahl für $_temp0 in Runde $round korrigiert',
      'other': 'Eine Punktzahl wurde für $_temp1 in Runde $round korrigiert',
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
  String get alphaNoticeAcknowledge =>
      'Ich verstehe dies und werde die Entwickler der Anwendung nicht dafür verantwortlich machen.';

  @override
  String get alphaNoticeContinue => 'Fortfahren';

  @override
  String get alphaNoticeIntro =>
      'RC Soar Score ist eine frühe Version. Bitte lesen Sie dies, bevor Sie fortfahren.';

  @override
  String get alphaNoticeMissing =>
      'Wichtige Funktionen wie die Selbstbewertung durch Piloten und der Austausch von Wettkampfergebnissen wurden noch nicht abgeschlossen.';

  @override
  String get alphaNoticePrimary =>
      'Die Software befindet sich noch in einer frühen Version und sollte nicht Ihre primäre Methode zur Verfolgung eines Wettkampfs und zur Bewertung sein.';

  @override
  String get alphaNoticeScoring =>
      'Das Bewertungssystem sollte korrekt sein, aber manuelle Prüfungen sollten durchgeführt werden.';

  @override
  String get alphaNoticeStorage =>
      'Wettkampfleiter sollten nicht damit rechnen, dass diese Anwendung Wettkampfdaten langfristig speichert. Die nächste Version kann eine Zurücksetzung der Datenbank erfordern.';

  @override
  String get alphaNoticeTitle => 'Alpha-Version';

  @override
  String get appearanceDescription =>
      'Wählen Sie ein helles oder dunkles Design oder folgen Sie Ihrem Gerät. Dies wird für Ihr Konto auf diesem Gerät gespeichert und nicht mit anderen Geräten geteilt.';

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
    return 'Wertungskarte, $pilot';
  }

  @override
  String get cardsClearShown => 'Angezeigte abwählen';

  @override
  String get cardsFourPerPage => 'Vier pro Seite';

  @override
  String get cardsGroup => 'Karten';

  @override
  String get cardsHalfPage => 'Halbseiten-Karten';

  @override
  String get cardsIncludeRetired => 'Rückgetretene Piloten einbeziehen';

  @override
  String get cardsIncludeRetiredHelp =>
      'Rückgetretene Piloten werden auf ihren Karten als „Rückgetreten“ markiert.';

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
    return 'Keine Piloten entsprechen „$query“.';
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
  String get cardsQrLabel => 'QR-Code, scannen zum Erfassen der Punkte';

  @override
  String get cardsQuarterPage => 'Viertelseiten-Karten';

  @override
  String get cardsRetired => 'Rückgetreten';

  @override
  String cardsRetiredLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rückgetretene Piloten werden',
      one: 'rückgetretener Pilot wird',
    );
    return '$count $_temp0 ausgeschlossen.';
  }

  @override
  String cardsRoundsFitFour(int rounds, int max) {
    return '$rounds Runden passen vier pro Seite (bis zu $max bei 8 mm Zeilen).';
  }

  @override
  String cardsRoundsHalfPage(int rounds, int max) {
    return '$rounds Runden auf Halbseiten-Karten. Maximal $max passen.';
  }

  @override
  String cardsRoundsNotFour(int rounds, int max) {
    return '$rounds Runden passen nicht vier pro Seite; es werden zwei verwendet. Vier passen bis zu $max.';
  }

  @override
  String get cardsRowsUnderEight => 'Zeilen wären unter 8 mm';

  @override
  String get cardsScanToEnter => 'Scannen zum Erfassen der Punkte';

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
    return 'Dieser Wettbewerb hat zu viele Runden für eine Bewertungskarte. Eine Halbseiten-Karte fasst maximal $max Runden bei einer Mindestzeilenhöhe von 8 mm.';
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
  String get competitionImportBack => 'Zurück';

  @override
  String get competitionImportButton => 'Aus GliderScore importieren…';

  @override
  String get competitionImportCancelReading => 'Abbrechen';

  @override
  String get competitionImportChoosing => 'GliderScore-Datei auswählen…';

  @override
  String competitionImportChosenCount(int count) {
    return '$count ausgewählt';
  }

  @override
  String get competitionImportCompleted =>
      'Wettbewerb als abgeschlossen markieren';

  @override
  String get competitionImportCompletedHint =>
      'Schließt den Wettbewerb: Runden werden gesperrt und nicht geflogene Runden werden storniert. Lassen Sie es deaktiviert, um die Wertung in Soar Score fortzusetzen.';

  @override
  String get competitionImportConfirm => 'Importieren';

  @override
  String get competitionImportConfirmIntro =>
      'Prüfen Sie, was geschrieben wird, und importieren Sie dann.';

  @override
  String get competitionImportConfirmReplace =>
      'Ich verstehe, dass meine Änderungen in diesen Wettbewerben seit dem letzten Import ersetzt werden.';

  @override
  String get competitionImportContinue => 'Weiter';

  @override
  String get competitionImportDoneButton => 'Fertig';

  @override
  String competitionImportFailComparison(int count, String flights) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Flüge',
      one: '1 Flug',
    );
    return 'Soar Score konnte die GliderScore-Werte für $_temp0 nicht reproduzieren, daher wurde nichts von diesem Wettbewerb beibehalten. Erster: $flights.';
  }

  @override
  String get competitionImportFailConfigInvalid =>
      'Seine Einstellungen sind für die Wertungsregeln ungültig.';

  @override
  String competitionImportFailDrawParticipant(String pilots) {
    return 'Piloten, die geflogen sind oder ausgelost wurden, wurden im Pilotenschritt nicht ausgewählt (GliderScore-Pilotennummern $pilots). Importieren Sie erneut und fügen Sie sie hinzu.';
  }

  @override
  String get competitionImportFailNoAccount =>
      'Es gibt kein Konto, dem der Wettbewerb zugeordnet werden kann.';

  @override
  String get competitionImportFailNotImportable =>
      'Dieser Wettbewerb kann nicht importiert werden.';

  @override
  String get competitionImportFailOther =>
      'Etwas ist schiefgelaufen und nichts von diesem Wettbewerb wurde übernommen.';

  @override
  String get competitionImportFailProfileMissing =>
      'Ein von Ihnen gewählter Teilnehmer befindet sich nicht mehr in Ihrer Liste.';

  @override
  String get competitionImportFailProfileUnavailable =>
      'Für diese Klasse sind keine Wertungsregeln verfügbar.';

  @override
  String competitionImportFailed(String error) {
    return 'Der Import ist fehlgeschlagen: $error';
  }

  @override
  String get competitionImportIntro =>
      'Wählen Sie die Wettbewerbe aus, die importiert werden sollen. Jeder wird zu einem Wettbewerb mit seinen Einstellungen, Teilnehmern, Startnummern und Ergebnissen, wie sie GliderScore zuletzt gespeichert hat. Der erneute Import desselben Wettbewerbs ersetzt den zuvor importierten Inhalt.';

  @override
  String competitionImportMismatchFlight(int round, int group, int pilot) {
    return 'Runde $round, Gruppe $group, Pilot $pilot';
  }

  @override
  String get competitionImportNothingImportable =>
      'Diese Datei enthält keinen importierbaren Wettbewerb.';

  @override
  String get competitionImportOpen => 'Öffnen';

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
      'Die Einstellungen für diesen Wettbewerb sind ungültig.';

  @override
  String get competitionImportReasonConfigMissing =>
      'Die Einstellungen für diesen Wettbewerb fehlen in der Datei.';

  @override
  String get competitionImportReasonDateMissing =>
      'Dieser Wettbewerb hat kein Datum.';

  @override
  String competitionImportReasonFlights(String detail) {
    return 'Einige Werte können nicht in Soar Score-Werte umgewandelt werden: $detail';
  }

  @override
  String get competitionImportReasonMoved =>
      'Ein Flug wurde in GliderScore in eine andere Runde verschoben. Verschiebte Flüge können nicht importiert werden.';

  @override
  String get competitionImportReasonNoParticipants =>
      'Keine Teilnehmer dieses Wettbewerbs können importiert werden.';

  @override
  String get competitionImportReasonNoScores =>
      'Die Werte dieses Wettbewerbs befinden sich nicht in der Datei.';

  @override
  String get competitionImportReasonOther =>
      'Dieser Wettbewerb kann nicht importiert werden.';

  @override
  String get competitionImportReasonReflights =>
      'Dieser Wettbewerb hat einen Wiederholungsflug, der keine ganze Gruppe abdeckt. Diese können nicht importiert werden.';

  @override
  String get competitionImportReasonRounds =>
      'Die Runden oder Flüge dieses Wettbewerbs sind nicht in einer importierbaren Form.';

  @override
  String get competitionImportRefuseConfirm =>
      'Der Wettbewerb wurde in Soar Score geändert. Bestätigen Sie den Ersetzungsprozess und versuchen Sie es erneut.';

  @override
  String get competitionImportRefuseNotRestorable =>
      'Der zu ersetzende Wettbewerb wurde nicht durch einen Import erstellt.';

  @override
  String get competitionImportRefusePublished =>
      'Die Ergebnisse wurden veröffentlicht. Heben Sie die Veröffentlichung zuerst auf.';

  @override
  String get competitionImportRefuseSynced =>
      'Dieser Wettbewerb wurde an den Server gesendet und kann noch nicht ersetzt werden.';

  @override
  String competitionImportResultFailed(String name, String reason) {
    return '$name: nicht importiert. $reason';
  }

  @override
  String competitionImportResultRefused(String name, String reason) {
    return '$name: Nicht importiert. $reason';
  }

  @override
  String competitionImportResultReplaced(String name, int flights) {
    String _temp0 = intl.Intl.pluralLogic(
      flights,
      locale: localeName,
      other: '$flights bewertete Flüge.',
      one: '1 bewerteter Flug.',
      zero: 'Keine bewerteten Flüge.',
    );
    return '$name: Mit dem Dateiinhalt ersetzt. $_temp0';
  }

  @override
  String competitionImportResultRestored(String name, int flights) {
    String _temp0 = intl.Intl.pluralLogic(
      flights,
      locale: localeName,
      other: '$flights bewertete Flüge.',
      one: '1 bewerteter Flug.',
      zero: 'Keine bewerteten Flüge.',
    );
    return '$name: Importiert. $_temp0';
  }

  @override
  String competitionImportResultSkippedPilots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Teilnehmer wurden ausgelassen, da kein Pilot für sie ausgewählt wurde.',
      one: '1 Teilnehmer wurde ausgelassen, da kein Pilot für ihn ausgewählt wurde.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportResultUnchanged(String name) {
    return '$name: Bereits auf dem neuesten Stand. Es wurde nichts geändert.';
  }

  @override
  String competitionImportRowDetails(String date, String className, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Teilnehmer',
      one: '1 Teilnehmer',
    );
    return '$date · $className · $_temp0';
  }

  @override
  String competitionImportRowFlights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wertbare Flüge',
      one: '1 wertbarer Flug',
      zero: 'keine wertbaren Flüge',
    );
    return '$_temp0';
  }

  @override
  String get competitionImportSaving => 'Importiere…';

  @override
  String get competitionImportSelectAll => 'Alle auswählen';

  @override
  String get competitionImportSelectNone => 'Keine auswählen';

  @override
  String get competitionImportSummaryCheck =>
      'Soar Score berechnet jeden Flug neu und vergleicht ihn mit dem GliderScore-Wert. Wenn einer abweicht, wird nichts von diesem Wettbewerb beibehalten.';

  @override
  String competitionImportSummaryCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wettbewerbe werden als abgeschlossen markiert.',
      one: '1 Wettbewerb wird als abgeschlossen markiert.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportSummaryContests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wettbewerbe werden erstellt.',
      one: '1 Wettbewerb wird erstellt.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportSummaryFlights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bewertete Flüge werden importiert.',
      one: '1 bewerteter Flug wird importiert.',
      zero: 'Keine bewerteten Flüge werden importiert.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportSummaryPilots(int added, int updated) {
    return '$added Teilnehmer werden hinzugefügt und $updated aktualisiert.';
  }

  @override
  String competitionImportSummaryReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wettbewerbe werden ersetzt.',
      one: '1 Wettbewerb wird ersetzt.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportSummaryUnchanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wettbewerbe sind bereits auf dem neuesten Stand.',
      one: '1 Wettbewerb ist bereits auf dem neuesten Stand.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportTargetChanges(int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores Punkte eingegeben',
      one: '1 Punkt eingegeben',
      zero: 'keine Punkte eingegeben',
    );
    return 'In Soar Score geändert seit: $_temp0. Beim Import werden sie ersetzt.';
  }

  @override
  String competitionImportTargetNumberMatch(
    int number,
    String name,
    String date,
  ) {
    return 'Ein Wettbewerb mit der Nummer $number wurde importiert: \"$name\", $date. Dieser Wettbewerb hat keine ID, um festzustellen, ob es derselbe ist.';
  }

  @override
  String get competitionImportTargetPublished =>
      'Die Ergebnisse wurden veröffentlicht. Heben Sie die Veröffentlichung auf, bevor Sie erneut importieren.';

  @override
  String competitionImportTargetReplaces(String name) {
    return 'Zuvor als \"$name\" importiert. Der Import ersetzt diesen Wettbewerb und behält seinen Platz in Ihrer Liste bei.';
  }

  @override
  String competitionImportTargetSame(String name) {
    return 'Es ist derselbe Wettbewerb: Ersetzen Sie \"$name\"';
  }

  @override
  String get competitionImportTargetSynced =>
      'Dieser Wettbewerb wurde an den Server gesendet und kann noch nicht ersetzt werden. Löschen Sie ihn, um den Wettbewerb erneut zu importieren.';

  @override
  String get competitionImportTargetUnchanged =>
      'Bereits importiert, und die Datei hat sich nicht geändert. Es wird nichts geschrieben.';

  @override
  String get competitionImportTitle => 'GliderScore-Wettbewerbe importieren';

  @override
  String competitionImportWarningLanding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Landungswerte sind nicht in der Landungstabelle enthalten und werden ausgelassen.',
      one: '1 Landungswert ist nicht in der Landungstabelle enthalten und wird ausgelassen.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningOther(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere Anmerkungen: Einstellungen wurden angepasst',
      one: '1 weitere Anmerkung: Eine Einstellung wurde angepasst',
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
          '$count Flüge haben einen Motorneustart, den GliderScore nicht gezählt hat. Ihre Ergebnisse werden beibehalten.',
      one: '1 Flug hat einen Motorneustart, den GliderScore nicht gezählt hat. Sein Ergebnis wird beibehalten.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningRetirement(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Piloten sind als zurückgezogen markiert. Die Runde, aus der sie zurückgezogen wurden, wird aus ihrem letzten Ergebnis übernommen.',
      one: '1 Pilot ist als zurückgezogen markiert. Die Runde, aus der er zurückgezogen wurde, wird aus seinem letzten Ergebnis übernommen.',
    );
    return '$_temp0';
  }

  @override
  String get competitionImportWarningTeamNames =>
      'Die Teams werden als Team 1, Team 2 usw. benannt, da GliderScore keine Teamnamen enthält. Sie können sie später umbenennen.';

  @override
  String competitionImportWarningUnflown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Runden haben Flüge ohne Ergebnis.',
      one: '1 Runde hat Flüge ohne Ergebnis.',
    );
    return '$_temp0';
  }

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
  String get configActionLeaving => 'Seite wird verlassen';

  @override
  String get configAdminLockedBody =>
      'Die Konfiguration ist schreibgeschützt, solange die Verwaltung gesperrt ist. Entsperren Sie sie im Workspace.';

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
      'Nicht verfügbar, während Team-Schutz aktiv ist. Seeded-Gruppen werden nach Punktzahl gebildet, daher müssen Teamkollegen möglicherweise zusammen fliegen.';

  @override
  String get configChangeInWorkspace => 'In Workspace ändern';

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
      'Die Konfiguration ist schreibgeschützt. Es bleiben nur noch Punktekorrekturen, die auf der Bewertungsseite vorgenommen werden.';

  @override
  String get configCompletedTitle => 'Wettkampf abgeschlossen';

  @override
  String configDefaultMatches(String label) {
    return 'Jede Option entspricht dem $label';
  }

  @override
  String get configDetailsSaved => 'Wettkampfdetails gespeichert.';

  @override
  String get configDiscardAndLeave => 'Verwerfen und verlassen';

  @override
  String get configFixTurnOffTeamProtection => 'Team-Schutz deaktivieren';

  @override
  String get configFixedChip => 'Festgelegt';

  @override
  String configFixedChipSemantics(String reason) {
    return 'Festgelegt: $reason';
  }

  @override
  String get configGoToMatrix => 'Zur Matrix';

  @override
  String get configGoToWorkspace => 'Zum Workspace';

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
  String get configLandingKeyHeaderPoints => 'Landeschlüssel';

  @override
  String get configLandingNoEntries => 'Keine Einträge';

  @override
  String get configLandingNoTable =>
      'Keine Landetabelle ausgewählt. Wertende können keine Landusboni erfassen, bis eine Tabelle festgelegt ist.';

  @override
  String get configLandingNone => 'Keine';

  @override
  String configLandingNotDefault(
    String defaultLabel,
    String name,
    String unit,
  ) {
    return 'Nicht die $defaultLabel ($name). Das ist in Ordnung; jede Tabelle funktioniert für jede Disziplin. Die Einheit ist $unit.';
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
      'Dieser Wettkampf hat keine gespeicherte Konfiguration, und seine Disziplin kann auf dieser Seite nicht ausgewählt werden. Erstellen Sie den Wettkampf erneut mit dem Assistenten für neue Wettkämpfe, um eine zu festzulegen.';

  @override
  String get configNotSavedTitle => 'Konfiguration noch nicht gespeichert';

  @override
  String configNoteCleared(String label, String saved) {
    return '$label ($saved) ist ausgeblendet und wird beim Speichern gelöscht.';
  }

  @override
  String configNoteDropOne(String round1) {
    return 'Die schlechteste Runde nach Runde $round1 wird gestrichen.';
  }

  @override
  String configNoteDropTwo(String round1, String round2) {
    return 'Die schlechteste Runde nach Runde $round1 wird gestrichen, und eine zweite nach Runde $round2.';
  }

  @override
  String get configNoteDropsChecked =>
      'Gegen die auf der Matrix-Seite ausgelosten Runden geprüft.';

  @override
  String configNoteDuration(String display, int seconds) {
    return 'Eingetragen als Minuten:Sekunden. $display = $seconds s.';
  }

  @override
  String configNoteExample(String result, String mode) {
    return 'Beispiel: 987.654 → ${result}SMART_ARB_PH_1__';
  }

  @override
  String configNoteHouseRule(String label, String official, String seconds) {
    return '$label: ${official}SMART_ARB_PH_2__.';
  }

  @override
  String get configNoteMotorRestart =>
      'Eine Runde mit Motor-Neustart kann nicht gestrichen werden (Motor-Neustart-Modus: Erlaubt, nicht gestrichen).';

  @override
  String get configNoteNoDrops => 'Keine Runden werden gestrichen.';

  @override
  String get configNoteNumbersFixed =>
      'Nummern, die bei der Auslosung zugewiesen werden, ändern sich nicht.';

  @override
  String get configNoteRecalculates =>
      'Beim Speichern werden alle Ergebnisse neu berechnet.';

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
      'Nicht verfügbar bei Seeded Man on Man. Seeded-Gruppen werden nach Punktzahl gebildet, daher müssen Teamkollegen möglicherweise zusammen fliegen.';

  @override
  String get configNoteTeamProtectionSize =>
      'Gruppen pro Runde, festgelegt auf der Matrix-Seite, müssen mindestens die Größe des größten Teams haben.';

  @override
  String get configNoteTruncated => '(gekürzt)';

  @override
  String get configNoteUseManOnMan => 'Stattdessen Man on Man verwenden';

  @override
  String get configOpenLandings => 'Landungen öffnen';

  @override
  String get configOpenParticipants => 'Teilnehmer öffnen';

  @override
  String get configParticipantsEditedThere =>
      'Teilnehmer werden dort bearbeitet.';

  @override
  String configParticipantsMinPilotsNote(int count) {
    return 'Eine Matrix benötigt mindestens 2 Wertungspiloten. Dieser Wettbewerb hat $count.';
  }

  @override
  String get configParticipantsOther => 'Weitere Teilnehmer';

  @override
  String get configParticipantsScoringPilots => 'Wertungsflieger';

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
    return 'Zusätzlich wird gespeichert, ohne Auswirkungen auf die Matrix oder Ergebnisse: $names.';
  }

  @override
  String get configSaveTitle => 'Konfiguration speichern?';

  @override
  String configSavedRevision(int revision, String warning) {
    return 'Konfiguration als Revision $revision gespeichert.$warning';
  }

  @override
  String get configScoringStartedBody =>
      'Strukturelle Einstellungen, Disziplinoptionen und die Landetabelle sind festgelegt. Bewertungseinstellungen können sich noch ändern; deren Speicherung berechnet alle Ergebnisse neu.';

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
      'Teilnehmer können keine Punkte einreichen.';

  @override
  String get configStateScoringOpenDetail =>
      'Teilnehmer können Punkte einreichen.';

  @override
  String get configSummaryOnly => 'Nur Zusammenfassung';

  @override
  String configUpdatedRevision(int revision) {
    return 'Revision $revision wurde von einem anderen Gerät gespeichert. Diese Seite zeigt nun die neueste Version. Ihre ungespeicherten Änderungen werden beibehalten; prüfen Sie sie, bevor Sie erneut speichern.';
  }

  @override
  String get configUpdatedText =>
      'Dieser Wettkampf wurde von einem anderen Gerät geändert. Diese Seite zeigt nun die neueste Version. Ihre ungespeicherten Änderungen werden beibehalten.';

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
    return '$name wird zum Wettbewerb$asRole hinzugefügt.';
  }

  @override
  String contestParticipantsAddBodyLate(String name) {
    return 'Die Auslosung wurde bereits durchgeführt. $name wird zum Wettbewerb hinzugefügt. Ordnen Sie sie einer Gruppe auf der Matrix-Seite zu. Eine erneute Auslosung ist ebenfalls möglich.';
  }

  @override
  String get contestParticipantsAddConfirm => 'Teilnehmer hinzufügen';

  @override
  String contestParticipantsAddFailedRetry(String failure) {
    return '$failure Es wurde nichts hinzugefügt. Ein erneuter Versuch fügt sie nicht doppelt hinzu.';
  }

  @override
  String contestParticipantsAddFailedRoom(String failure) {
    return '$failure Es wurde nichts hinzugefügt. Fügen Sie sie erneut hinzu, wenn die Gruppen geändert wurden.';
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
      'In der Konfiguration ändern.';

  @override
  String contestParticipantsChangeRoleBody(
    String roleName,
    String name,
    String verb,
    String classCleared,
  ) {
    return '$roleName ist eine nicht fliegende Rolle, daher hat ${name}SMART_ARB_PH_2__ keine Punktreihen$classCleared.';
  }

  @override
  String get contestParticipantsChangeRoleConfirm => 'Rolle ändern';

  @override
  String get contestParticipantsChangeRoleDrawNote =>
      'Ihre Plätze in der Auslosung werden beim Speichern entfernt, und die Auslosung muss erneut durchgeführt werden.';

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
      'Jeder Teilnehmer wird separat gespeichert.';

  @override
  String get contestParticipantsFewPilots =>
      'Bei weniger als 3 Piloten verwenden Sie 1 Gruppe pro Runde.';

  @override
  String contestParticipantsFixRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen',
      one: '1 Zeile',
    );
    return '$_temp0 vor dem Speichern korrigieren.';
  }

  @override
  String get contestParticipantsLockedText =>
      'Rolle, Klasse und Team speisen die Matrix, daher sind sie während der Sperrung deaktiviert. Das Hinzufügen und Entfernen von Personen ist ebenfalls deaktiviert.';

  @override
  String get contestParticipantsLockedTitle =>
      'Verwaltung ist gesperrt. Entsperren zum Ändern.';

  @override
  String get contestParticipantsMinPilots =>
      'Fügen Sie vor der Auslosung mindestens 2 Wertungspiloten hinzu.';

  @override
  String contestParticipantsMissingClass(String name) {
    return '$name: Klasse eingeben';
  }

  @override
  String get contestParticipantsMissingClassText =>
      'Ergebnisse werden nach Klasse gruppiert. Dies verhindert nicht das Speichern, Auslosen oder Wertung.';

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
      'Keine Teilnehmeroptionen sind aktiviert.';

  @override
  String contestParticipantsOptionsOn(String options, String verb) {
    return '${options}SMART_ARB_PH_1__ aktiviert.';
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
    return '$name wurde in die letzte Gruppe aufgenommen, die sie in ${count}SMART_ARB_PH_2__ aufnehmen konnte.';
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
    return '${names}SMART_ARB_PH_1__ in der Auslosung und $hasHave keine Punkte, daher wurden ihre Plätze daraus entfernt. Die Gruppen sind für die verbleibenden Piloten nicht ausgeglichen, bis die Matrix erneut ausgelost wird.';
  }

  @override
  String get contestParticipantsRedoDrawTitle =>
      'Die Auslosung muss wiederholt werden';

  @override
  String contestParticipantsRedrawBody(String name) {
    return 'Es wurden keine Punktzahlen eingegeben, daher kann die Matrix neu ausgelost werden, um $name fair einzubeziehen. Oder behalten Sie die Matrix bei: $name wird dann in die letzte Gruppe jeder Runde innerhalb der Gruppengrößen und Team-Schutz des Wettbewerbs hinzugefügt.';
  }

  @override
  String get contestParticipantsRedrawDo => 'Neu auslosen';

  @override
  String get contestParticipantsRedrawKeep => 'Matrix beibehalten';

  @override
  String contestParticipantsRedrawTitle(String name) {
    return 'Matrix mit $name neu auslosen?';
  }

  @override
  String get contestParticipantsRefresh => 'Aktualisieren';

  @override
  String contestParticipantsRefused(String name, String reason) {
    return '$name wurde nicht entfernt: $reason';
  }

  @override
  String contestParticipantsRemoveBody(String contestName) {
    return 'Dies entfernt sie nur aus $contestName. Ihre gespeicherten Profile bleiben erhalten, und Sie können sie später erneut hinzufügen.';
  }

  @override
  String contestParticipantsRemoveButton(int count) {
    return '$count entfernen';
  }

  @override
  String contestParticipantsRemoveInDraw(String names, String verb) {
    return '${names}SMART_ARB_PH_1__ in der Auslosung. Auch ihre Plätze darin werden entfernt, und die Auslosung muss erneut durchgeführt werden.';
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
    return '${names}SMART_ARB_PH_1__ aus diesem Wettbewerb entfernt.';
  }

  @override
  String get contestParticipantsRetireNote =>
      'Um einen Piloten mit Punkten aus den Ergebnissen zu nehmen, müssen Sie ihn in der Wertung zurückziehen.';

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
  String get contestParticipantsSavingShort => 'Wird gespeichert…';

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
      'Platzieren Sie sie in der letzten Gruppe jeder Runde oder platzieren Sie sie über die Matrix-Seite. Eine erneute Auslosung ist ebenfalls möglich.';

  @override
  String contestParticipantsUnplacedTitle(String names, String isnt) {
    return '${names}SMART_ARB_PH_1__ noch nicht platziert';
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
    return '${rounds}SMART_ARB_PH_1__ haben bereits Punkte erhalten, daher haben sie eine Null $where. Korrigieren Sie die Punkte in der Wertung, falls erforderlich.';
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
  String get createContestLabel => 'Wettbewerb erstellen';

  @override
  String get delistDialogBody =>
      'Delisting entfernt die Veröffentlichung aus der öffentlichen Ansicht. Ein Systemadministrator genehmigt oder lehnt die Anfrage ab, und Sie können sie zurückziehen, solange sie ausstehend ist. Während einer ausstehenden Anfrage wird nichts im Wettbewerb schreibgeschützt.';

  @override
  String get delistDialogConfirm => 'Delisting anfordern';

  @override
  String get delistDialogReasonLabel => 'Grund (optional)';

  @override
  String get delistDialogTitle => 'Delisting anfordern?';

  @override
  String directoryCopyFailed(String name) {
    return '$name konnte nicht aus dem Verzeichnis hinzugefügt werden. Bitte erneut versuchen.';
  }

  @override
  String get discardRecoveryConfirm => 'Eintrag abbrechen und verwerfen';

  @override
  String get discardRecoveryFailed =>
      'Die Verwerfung konnte nicht angefordert werden. Aktualisieren Sie die Seite und versuchen Sie es erneut.';

  @override
  String get discardRecoveryMessage =>
      'Ein unvollständiger Punkteeintrag verhindert das Verwerfen dieses Punkts. Diesen Eintrag abbrechen und den Punkt verwerfen? Falls der Rest des Eintrags später eingeht, wird er als Konflikt aufgezeichnet.';

  @override
  String get discardRecoveryQueued =>
      'Verwerfungsanfrage in die Warteschlange gestellt.';

  @override
  String get discardRecoveryTitle => 'Unvollständiger Punkteeintrag';

  @override
  String get discardedScoreWriteExplanation =>
      'Dieser Eintrag ist nach der Verwerfung des Punkts eingegangen. Bewahren Sie den akzeptierten Zustand bei, um die Verwerfung zu erhalten. Falls ein Punkt benötigt wird, tragen Sie ihn auf der Bewertungsseite ein.';

  @override
  String get drawCancelButton => 'Zeichnen abbrechen';

  @override
  String get drawCancelFailed =>
      'Der Server konnte nicht erreicht werden, um das Zeichnen zu stoppen. Das Zeichnen läuft noch. Versuchen Sie es erneut.';

  @override
  String get drawCancelled => 'Zeichnen abgebrochen. Es wurde nichts geändert.';

  @override
  String get drawCancelling => 'Wird abgebrochen…';

  @override
  String drawProgress(int percent, int seed, int seedCount) {
    return 'Matrix wird gezeichnet: $percent% (Seed $seed von $seedCount)';
  }

  @override
  String get drawProgressStarting => 'Zeichnen wird gestartet…';

  @override
  String get drawRunningNote =>
      'Sie können das Zeichnen abbrechen. Es ändert sich nichts, bis es abgeschlossen ist.';

  @override
  String get exportContestButton => 'Exportieren…';

  @override
  String get exportDialogDescription =>
      'Speichert den gesamten Wettbewerb in einer .rcsoar-Datei, für den Support oder als Sicherung. Es wird nichts irgendwohin gesendet.';

  @override
  String exportDialogTitle(String name) {
    return '$name exportieren';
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
      'Zur Fehlerbehebung. Die Datei behält E-Mail-Adressen und alle anderen Wettbewerbsdaten bei und enthält das App-Protokoll sowie Details zu dieser Installation.';

  @override
  String get exportForSupportTitle => 'Für den Support exportieren';

  @override
  String get exportNotice =>
      'Die Datei ist nicht verschlüsselt. Jeder, der sie hat, kann den Wettbewerb lesen. Senden Sie sie nur an Personen, denen Sie vertrauen.';

  @override
  String get exportRedactionSubtitle =>
      'Deaktivieren Sie dies für eine vollständige Sicherung. Namen, Vereine und Ergebnisse werden in jedem Fall beibehalten.';

  @override
  String get exportRedactionTitle => 'E-Mail-Adressen entfernen';

  @override
  String get exportSaveButton => 'Datei speichern…';

  @override
  String exportSaved(String name) {
    return '$name gespeichert';
  }

  @override
  String get fileOperationRetryHint =>
      'Wählen Sie einen anderen Ort und versuchen Sie es erneut.';

  @override
  String get importButton => 'Wettbewerb importieren…';

  @override
  String get importConfirmButton => 'Importieren';

  @override
  String importDialogTitle(String name) {
    return '$name importieren';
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
      'Gehört zum verwendeten Konto, wie ein hier erstellter Wettbewerb. Die ursprüngliche Installation kann den Wettbewerb weiterhin ausführen, bis er hierher verschoben wird, und die Synchronisierung kann bis dahin abgelehnt werden.';

  @override
  String get importModeEditableTitle => 'Als bearbeitbare Kopie importieren';

  @override
  String get importModeInspectionNotice =>
      'Wird nur auf diesem Computer gespeichert. Was auch immer Sie damit tun, wird nicht an den Dienst gesendet, unabhängig davon, wer angemeldet ist.';

  @override
  String get importModeInspectionTitle => 'Als lokale Kopie zur Prüfung öffnen';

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
      other: '$scores Ergebnisse',
      one: '1 Ergebnis',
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
      other: '$scores Ergebnisse',
      one: '1 Ergebnis',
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
      other: '$scores Ergebnisse',
      one: '1 Ergebnis',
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
      other: '$scores Ergebnisse',
      one: '1 Ergebnis',
    );
    return 'Exportiert am $exportedAt von $source. $_temp0, $_temp1, $_temp2. E-Mail-Adressen wurden entfernt.';
  }

  @override
  String get importedChipLabel => 'Importiert aus GliderScore';

  @override
  String importedChipTooltip(String date) {
    return 'Importiert aus GliderScore am $date';
  }

  @override
  String get importedContestNoteBody =>
      'Die Startliste, Werte, Wiederholungsflüge und Rückzüge sind so, wie GliderScore sie zum Zeitpunkt der Dateierstellung hatte. Beim erneuten Import des Wettbewerbs werden sie ersetzt.';

  @override
  String get importedContestNoteNoLanes =>
      'GliderScore verwendete keine Bahnen, daher sind keine festgelegt.';

  @override
  String importedContestNoteTitle(String date) {
    return 'Importiert aus GliderScore am $date';
  }

  @override
  String get inspectionChipLabel => 'Importierte Kopie, nicht synchronisiert';

  @override
  String get inspectionNotice =>
      'Dieser Wettbewerb wurde zur Prüfung importiert. Er bleibt auf diesem Computer: Nichts davon wird an den Dienst gesendet, unabhängig davon, wer angemeldet ist.';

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
    return '$have von $_temp0 einen QR-Code. Beim Senden werden die restlichen erstellt und Piloten mit einer Adresse per E-Mail informiert.';
  }

  @override
  String invitationsCoverageAll(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Alle $total Piloten haben',
      one: 'Der Pilot hat',
    );
    return '$_temp0 einen QR-Code. Drucken Sie die Pilotenkarten, um sie auszuhändigen, oder senden Sie erneut, um den Link per E-Mail zu versenden.';
  }

  @override
  String get invitationsLinkCopied => 'Link kopiert.';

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
      'Dieser Pilot hat noch keine Einladung. Bitte zuerst eine senden.';

  @override
  String get invitationsNoPilots =>
      'Fügen Sie Piloten zum Wettbewerb hinzu, um Einladungen zu senden.';

  @override
  String get invitationsNotReady => 'Einladungen werden noch geladen.';

  @override
  String get invitationsOffline =>
      'Sie sind offline, daher können Einladungen gerade nicht gesendet werden.';

  @override
  String get invitationsOnlyPilots => 'Nur Piloten erhalten Einladungen.';

  @override
  String get invitationsOpenCards => 'Pilotenkarten öffnen';

  @override
  String get invitationsResultClose => 'Schließen';

  @override
  String get invitationsResultLead =>
      'Die Links und QR-Codes sind bereit. Kopieren Sie die Links dieser Piloten oder drucken Sie ihre Karten aus, um sie persönlich zu übergeben.';

  @override
  String get invitationsResultLimit =>
      'Stündliches E-Mail-Limit erreicht. Bitte später erneut senden';

  @override
  String get invitationsResultNoAddress => 'Keine hinterlegte E-Mail-Adresse';

  @override
  String get invitationsResultNotSent => 'E-Mail nicht gesendet';

  @override
  String get invitationsResultServiceDown =>
      'E-Mails konnten gerade nicht gesendet werden, daher wurde niemand informiert. Die Links und QR-Codes sind bereit: Kopieren Sie sie oder drucken Sie die Karten aus, oder senden Sie später erneut.';

  @override
  String get invitationsResultTitle =>
      'Einige Piloten wurden nicht per E-Mail informiert';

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
          '$count dieser Piloten wurden zuvor per E-Mail informiert und werden erneut informiert.',
      one: '1 dieser Piloten wurde zuvor per E-Mail informiert und wird erneut informiert.',
    );
    return '$_temp0';
  }

  @override
  String get invitationsSendEmailNote =>
      'Piloten mit einer hinterlegten E-Mail-Adresse erhalten ihren Link von der Benachrichtigungsadresse. Antworten an diese Adresse werden nicht gelesen. Der Link und der QR-Code funktionieren unabhängig vom E-Mail-Versand.';

  @override
  String get invitationsSendFailedSnack =>
      'Die Einladungen konnten nicht erstellt werden. Es wurde nichts gesendet. Bitte erneut versuchen.';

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
      'Die Einladungen wurden erstellt, konnten aber nicht erneut geladen werden. Laden Sie die Seite neu, um sie anzuzeigen.';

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
      other: '$emailed Piloten wurden per E-Mail informiert.',
      one: '1 Pilot wurde per E-Mail informiert.',
      zero: 'Niemand wurde per E-Mail informiert.',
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
    return '$_temp0. $emailed bestätigte E-Mails, $unknown nicht bestätigt: Es ist unklar, ob sie per E-Mail gesendet wurden. Bitte vor erneutem Senden prüfen.';
  }

  @override
  String get invitationsServerUnreachable =>
      'Der Server ist nicht erreichbar, daher können Einladungen gerade nicht gesendet werden.';

  @override
  String get landingCheckingSignIn => 'Anmeldung wird geprüft…';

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
  String get landingEditorUnitLabel => 'Bedeutung der Schlüssel';

  @override
  String get landingHelp => 'Hilfe';

  @override
  String get landingOfflineNote =>
      'Offline-Wetbewerbe bleiben auf diesem Gerät, es sei denn, Sie veröffentlichen sie oder melden sich an, um die Synchronisierung zu aktivieren.';

  @override
  String get landingOpenExternalCancel => 'Abbrechen';

  @override
  String landingOpenExternalContent(String label) {
    return 'Sie sind dabei, Soar Score zu verlassen und \"$label\" in einem neuen Browser-Tab zu öffnen. Unspeicherte lokale Arbeit wird nicht beeinflusst.';
  }

  @override
  String landingOpenExternalFailed(String label) {
    return '\"$label\" konnte nicht geöffnet werden.';
  }

  @override
  String get landingOpenExternalOpen => 'Öffnen';

  @override
  String get landingOpenExternalTitle => 'Externe Website wird geöffnet';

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
  String get landingPublicSite => 'Öffentliche Wetbewerbsseite';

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
      'Verwalten und bewerten Sie RC-Segelflug-Wetbewerbe.';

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
  String get landingsEmpty => 'Noch keine Landetabellen vorhanden.';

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
  String get landingsLabelHeading => 'Beschriftung';

  @override
  String get landingsLoadFailed =>
      'Landungstabellen konnten nicht geladen werden.';

  @override
  String get landingsLoading => 'Lade Landetabellen';

  @override
  String get landingsLockedInUse =>
      'Gesperrt: Ein Wettbewerb verwendet diese Tabelle, daher kann sie nicht entfernt werden.';

  @override
  String landingsLockedNote(String reason) {
    return '$reason Eine Tabelle ändert sich nie; erstellen Sie eine Kopie, um eine andere zu erstellen.';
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
  String get lifecycleConfiguring => 'Konfigurierung';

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
      'Legt die Sprache und die Darstellung von Daten und Zahlen für Sie fest. Dies folgt Ihrem Konto.';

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
      'Verwaltung ist gesperrt. Entsperren Sie den Wettbewerb, um Runden hinzuzufügen oder neu zu zeichnen.';

  @override
  String get matrixActionNotEditable =>
      'Runden können vom ersten Zeichnen bis zur Abschluss des Wettbewerbs hinzugefügt oder neu gezeichnet werden.';

  @override
  String get matrixActionReload =>
      'Laden Sie den Wettkampf vor dem Ziehen neu.';

  @override
  String get matrixAddAction => 'Runden hinzufügen';

  @override
  String get matrixAddActionBusy => 'Runden werden hinzugefügt…';

  @override
  String get matrixAddConfirmTitle => 'Runden hinzufügen?';

  @override
  String matrixAddIntro(int last) {
    return 'Die neuen Runden folgen auf Runde $last. Piloten, die sich bereits begegnet sind, werden wie beim ersten Zeichnen getrennt, und die Fairness-Zusammenfassung zählt jede Runde. Zurückgezogene Piloten werden nicht gezeichnet.';
  }

  @override
  String get matrixAddRoundsButton => 'Runden hinzufügen';

  @override
  String matrixAddRoundsNote(String span) {
    return 'Zeichnet $span.';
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
      'Zufallsseed, Versuche pro Runde, Anzahl der Setzliste';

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
  String get matrixClearHighlight => 'Hervorhebung aufheben (Esc)';

  @override
  String get matrixClearSearch => 'Suche löschen';

  @override
  String get matrixClearTeamFilter => 'Teamfilter zurücksetzen';

  @override
  String get matrixClub => 'Verein';

  @override
  String get matrixColumns => 'Spalten';

  @override
  String get matrixCompactHelp => 'Zwei Spalten pro Seite, 9 pt Text';

  @override
  String get matrixCompactMode => 'Kompaktmodus';

  @override
  String get matrixConfigChangedBanner =>
      'Konfiguration seit dieser Runde geändert';

  @override
  String get matrixConfigFromTitle => 'Aus der Wettkampfkonfiguration';

  @override
  String get matrixConfigReadOnlyNote =>
      'Hier nur lesbar. Ändern Sie diese in der Konfiguration.';

  @override
  String get matrixConfigRevisionLabel => 'Konfigurationsrevision';

  @override
  String get matrixConfirmAddNote =>
      'Runden können später erneut hinzugefügt werden. Die neuen Runden können neu gezeichnet werden, bis sie Punktzahlen haben.';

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
      'Die ersetzten Runden können nicht wiederhergestellt werden. Runden mit Punktzahlen werden nicht berührt.';

  @override
  String matrixConfirmReplaces(String span) {
    return 'Zeichnet $span neu';
  }

  @override
  String matrixConfirmRevision(int revision) {
    return 'Aktuelle Matrixrevision $revision';
  }

  @override
  String get matrixConflictFirstBody =>
      'Für diesen Wettkampf wurde bereits eine Matrix gezogen oder der Wettkampf kann nicht mehr gezogen werden. Laden Sie neu, um den aktuellen Status zu sehen. Ihre Werte bleiben bis zum Neuladen erhalten.';

  @override
  String get matrixConflictTitle =>
      'Dieser Wettkampf wurde auf dem Server geändert';

  @override
  String get matrixContinued => ' (Fortsetzung)';

  @override
  String get matrixCopySeedTooltip => 'Zufallsseed kopieren';

  @override
  String get matrixDetailAlgorithm => 'Algorithmus';

  @override
  String get matrixDetailConfigurationRevision => 'Konfigurationsrevision';

  @override
  String get matrixDetailDrawn => 'Ausgelost';

  @override
  String get matrixDetailMatrixRevision => 'Matrixrevision';

  @override
  String get matrixDetailRandomSeed => 'Zufallsseed';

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
      'Die Pilotennummern des Wettkampfs werden durch dieses Losverfahren zugewiesen.';

  @override
  String matrixDrawConfirmRounds(int count, String rounds) {
    return '${count}SMART_ARB_PH_1__';
  }

  @override
  String get matrixDrawConfirmRoundsWord => 'Runden';

  @override
  String get matrixDrawConfirmSeededRounds => 'vordefinierte Vorrunden';

  @override
  String get matrixDrawConfirmTitle => 'Matrix auslosen?';

  @override
  String get matrixDrawConfirmWarning =>
      'Die Matrix kann nicht rückgängig gemacht werden. Unbewertete Runden können danach neu ausgelost werden.';

  @override
  String get matrixDrawDetails => 'Ziehdetails';

  @override
  String get matrixDrawFirstTitle => 'Erste Matrix ziehen';

  @override
  String get matrixDrawn => 'Matrix erstellt.';

  @override
  String matrixDriftBanner(String differences) {
    return '$differences Die Matrix ist unverändert. Zeichnen Sie die unbewerteten Runden neu, um diese Änderungen anzuwenden; Runden mit Punktzahlen behalten ihre Zeichnung.';
  }

  @override
  String matrixDriftBannerBlocked(String differences, String reason) {
    return '$differences Die Matrix ist unverändert. $reason';
  }

  @override
  String matrixDropSemantics(int dropNumber) {
    return 'Drop $dropNumber beginnt nach dieser Runde';
  }

  @override
  String matrixDropTooltip(int dropNumber) {
    return 'Drop $dropNumber: Der niedrigste Rundenscore wird gestrichen, sobald diese Runde abgeschlossen ist';
  }

  @override
  String get matrixEdited => 'Bearbeitet';

  @override
  String get matrixErrorsKept =>
      'Ihre Werte werden beibehalten. Es wurde nichts gezogen.';

  @override
  String get matrixExactlyOnce =>
      'Jeder Bewertungspilot erscheint in dieser Runde genau einmal';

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
    return '$unmet nicht angetroffene Paare · max. $maxRepeats× · MAD $mad';
  }

  @override
  String get matrixFairnessPairsTitle =>
      'Pilotenpaare nach Anzahl der Begegnungen';

  @override
  String get matrixFairnessScale =>
      '0 % ist der Durchschnitt zufälliger Auslosungen, 100 % ist das bestmögliche Ergebnis.';

  @override
  String get matrixFairnessScore => 'FAIRNESS-SCORE';

  @override
  String get matrixFindName => 'Piloten nach Name suchen';

  @override
  String get matrixFindNameOrNumber => 'Piloten nach Name oder Nummer suchen';

  @override
  String matrixFixFields(int count, String plural) {
    return '$count Feld$plural vor dem Ziehen korrigieren';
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
    return 'Mindestens $min Gruppen. Der Team-Schutz trennt Teammitglieder, und das größte Team$team hat $min Wertungspiloten.';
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
    return 'Seeded Man on Man: Nur die $rounds Vorrunden werden jetzt ausgelost. Die Seeded-Runden werden später aus den Vorrunden-Ergebnissen ausgelost.';
  }

  @override
  String matrixGroupSize(int size, String word) {
    return '${size}SMART_ARB_PH_1__';
  }

  @override
  String get matrixGroupSizesEnter =>
      'Geben Sie die Gruppen pro Runde ein, um die Gruppengrößen zu sehen.';

  @override
  String get matrixGroupSizesMore => 'Mehr Gruppen als Wertungspiloten';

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
    return 'Ab Runde $round der aktuellen Matrix.';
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
  String get matrixLaneNoneNote => 'Piloten werden keine Bahnen zugewiesen.';

  @override
  String get matrixLaneRandom => 'Zufällig';

  @override
  String get matrixLaneRandomNote =>
      'Jeder Pilot erhält in jeder Gruppe eine Bahn.';

  @override
  String get matrixLaneUniformityLabel => 'Bahn-Uniformität';

  @override
  String get matrixLaneUniformitySub =>
      'Verteilung der Bahnnutzung, niedriger ist gleichmäßiger; Bahnen sind innerhalb jeder Gruppe zufällig';

  @override
  String matrixLiveMatches(int count) {
    return '$count Piloten gefunden.';
  }

  @override
  String get matrixLiveNoMatches => 'Keine Piloten gefunden.';

  @override
  String matrixLiveSelected(String name, int rounds) {
    return '$name in $rounds Runden hervorgehoben. Gegner-Panel geöffnet.';
  }

  @override
  String matrixLiveTeamFilter(String name, int count) {
    return 'Nur $name angezeigt: $count Piloten in jeder Runde.';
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
      'Trifft jeden anderen Piloten mindestens einmal.';

  @override
  String matrixMoveBlockAlready(int round) {
    return 'Der Pilot fliegt bereits in Runde $round in dieser Gruppe.';
  }

  @override
  String get matrixMoveBlockCurrent =>
      'Der Pilot fliegt derzeit in dieser Gruppe.';

  @override
  String get matrixMoveBlockGroupLocked =>
      'Diese Gruppe ist gesperrt. Sperre die Gruppe zuerst auf.';

  @override
  String get matrixMoveBlockRoundLocked =>
      'Diese Runde ist gesperrt. Sperre die Runde zuerst auf.';

  @override
  String get matrixMoveBlockTeam =>
      'Die Teamabsicherung ist aktiv und ein Teamkollege fliegt in dieser Gruppe.';

  @override
  String get matrixMoveCancel => 'Abbrechen';

  @override
  String get matrixMoveChanged =>
      'Die Matrix oder der Wettbewerb hat sich seit dem Laden dieser Seite geändert. Es wurde nichts umgezogen. Laden Sie neu, um die aktuelle Matrix zu sehen.';

  @override
  String get matrixMoveChecking => 'Punktzahlen werden überprüft…';

  @override
  String get matrixMoveConfirm => 'Pilot umziehen';

  @override
  String get matrixMoveConfirmDiscard => 'Punktzahl verwerfen und umziehen';

  @override
  String matrixMoveFrom(int round, String group) {
    return 'Fliegt derzeit in Runde $round, Gruppe $group.';
  }

  @override
  String matrixMoveFromLane(int round, String group, int lane) {
    return 'Fliegt derzeit in Runde $round, Gruppe $group, Bahn $lane.';
  }

  @override
  String get matrixMoveGroupHeading => 'Verschieben in Gruppe';

  @override
  String matrixMoveGroupLabel(String group) {
    return 'Gruppe $group';
  }

  @override
  String get matrixMoveGroupRequired =>
      'Wählen Sie eine Gruppe, in die der Pilot umgezogen werden soll.';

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
      'Die Verwaltung ist gesperrt. Entsperren Sie den Wettbewerb, um einen Piloten zu verschieben.';

  @override
  String get matrixMoveMenu => 'Verschieben';

  @override
  String get matrixMoveNetwork =>
      'Soar Score kann den Server nicht erreichen. Es wurde nichts umgezogen. Versuchen Sie es erneut.';

  @override
  String get matrixMoveNotEditable =>
      'Piloten können verschoben werden, sobald die Matrix gezeichnet wurde und bis der Wettbewerb abgeschlossen ist.';

  @override
  String get matrixMoveNotIdeal => 'Nicht ideal';

  @override
  String get matrixMoveReasonHasScores =>
      'Piloten in dieser Gruppe haben bereits Punktzahlen.';

  @override
  String get matrixMoveReasonHelp =>
      'Pflichtfeld. Wird mit dem Umzug im Verlauf gespeichert.';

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
      'Dieser Flug hat eine Punktzahl. Das Verschieben des Piloten verwirft sie: Die Punktzahl bleibt in der Historie als Zurücksetzung und zählt nicht mehr. Dies ist nicht der Standardweg, um einen Flug zu korrigieren, daher prüfen Sie, ob Sie dies wirklich möchten, bevor Sie fortfahren.';

  @override
  String matrixMoveScoresFailed(String error) {
    return 'Die Punktzahlen konnten nicht überprüft werden, daher wurde der Pilot nicht umgezogen. $error';
  }

  @override
  String get matrixMoveSourceGroupLocked =>
      'Die Gruppe des Piloten ist gesperrt. Entsperren Sie die Gruppe, bevor Sie den Piloten verschieben.';

  @override
  String get matrixMoveSourceRetired =>
      'Dieser Pilot ist zurückgetreten und kann nicht umgezogen werden.';

  @override
  String get matrixMoveSourceScoreLocked =>
      'Die Punktzahl des Piloten ist gesperrt. Entsperren Sie die Punktzahl, bevor Sie den Piloten verschieben.';

  @override
  String matrixMoveTitle(String name) {
    return '$name verschieben';
  }

  @override
  String get matrixMoveWorking => 'Wird umgezogen…';

  @override
  String get matrixMovedHeading => 'Umzüge';

  @override
  String get matrixMovedLabel => 'Umgezogen';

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
      'Die Matrix wurde nicht gezogen und die Seite hat sich nicht geändert. Ihre Werte werden beibehalten.';

  @override
  String get matrixNetworkTitle => 'Server nicht erreichbar';

  @override
  String matrixNeverMeets(int count) {
    return 'Trifft nie ($count)';
  }

  @override
  String matrixNoGroupWith(String name) {
    return 'Piloten in keiner Gruppe mit $name.';
  }

  @override
  String get matrixNoMatrixIntro =>
      'Für diesen Wettkampf wurde noch keine Flugmatrix gezogen. Ziehen Sie hier die erste Matrix; danach können Sie Runden hinzufügen und Runden ohne Punkte neu ziehen.';

  @override
  String get matrixNoMatrixTitle => 'Noch keine Matrix gezogen';

  @override
  String matrixNoPilotMatches(String query) {
    return 'Keine Piloten-Treffer für „$query“';
  }

  @override
  String get matrixNoTeam => 'Kein Team';

  @override
  String matrixNonFlyingExcluded(int count, String plural) {
    return '$count nicht fliegende Teilnehmer$plural ausgeschlossen.';
  }

  @override
  String matrixNoteEdited(int configured) {
    return 'Weicht vom vorgeschlagenen Wert ($configured) ab. Eine Änderung hier ändert die Wettkonfiguration nicht.';
  }

  @override
  String matrixNoteFrom(String source, String text) {
    return 'Von $source: $text';
  }

  @override
  String get matrixNoteNoValue =>
      'Die Wettkonfiguration hat keinen Wert. Geben Sie hier einen ein oder setzen Sie ihn in der Konfiguration.';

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
    return '$name wurde umgezogen.';
  }

  @override
  String matrixPilotNo(String number) {
    return 'Nr. $number';
  }

  @override
  String get matrixPilotsInDrawLabel => 'Piloten im Losverfahren';

  @override
  String matrixPilotsInDrawValue(int count, String plural) {
    return '$count Bewertungspilot$plural';
  }

  @override
  String matrixPilotsMatch(int count, String plural, String es) {
    return '$count Pilot$plural Treffer$es';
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
    return '$place · L$lane';
  }

  @override
  String get matrixReasonHint => 'Wird in der Matrixhistorie gespeichert';

  @override
  String get matrixReasonLabel => 'Grund (optional)';

  @override
  String get matrixRedrawAction => 'Runden neu zeichnen';

  @override
  String get matrixRedrawActionBusy => 'Runden werden neu gezeichnet…';

  @override
  String get matrixRedrawAllScored =>
      'Jede Runde hat Bewertungen, daher gibt es nichts zu neu zeichnen.';

  @override
  String get matrixRedrawButton => 'Unbewertete Runden neu zeichnen';

  @override
  String get matrixRedrawConfirmTitle => 'Unbewertete Runden neu zeichnen?';

  @override
  String matrixRedrawGroupLocked(int round) {
    return 'Eine Gruppe von Runde $round ist gesperrt. Entsperren Sie sie, bevor Sie neu zeichnen.';
  }

  @override
  String matrixRedrawIntro(String span) {
    return 'Ersetzt die unbewerteten $span. Frühere Runden bleiben unverändert und zählen dazu, wer sich mit wem begegnet ist. Zurückgezogene Piloten werden nicht gezeichnet. Jedes Neuzeichnen verwendet einen neuen zufälligen Seed, es sei denn, Sie setzen einen unter Erweitert.';
  }

  @override
  String matrixRedrawRoundLocked(int round) {
    return 'Runde $round ist gesperrt. Entsperren Sie sie, bevor Sie neu zeichnen.';
  }

  @override
  String matrixRedrawRoundsNote(String span) {
    return 'Zeichnet $span anstelle der unbewerteten Runden.';
  }

  @override
  String matrixRedrawRoundsRemoved(String span, String removed) {
    return 'Zeichnet $span. $removed wird entfernt.';
  }

  @override
  String get matrixRedrawTitle => 'Unbewertete Runden neu zeichnen';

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
    return 'Runde $round · nicht gezogen';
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
      'Die Matrix wurde auf dem Server geändert. Laden Sie neu, um den aktuellen Zustand zu sehen. Ihre Werte bleiben bis zum Neuladen erhalten.';

  @override
  String get matrixRoundsLabel => 'Anzahl der Runden';

  @override
  String get matrixRoundsNetworkFailure =>
      'Die Matrix wurde nicht geändert und die Seite hat sich nicht geändert. Ihre Werte werden beibehalten.';

  @override
  String get matrixRoundsRedrawn => 'Runden neu gezeichnet.';

  @override
  String get matrixRoundsRejected => 'Der Server hat die Matrix nicht geändert';

  @override
  String matrixRoundsText(int count) {
    return '$count Runden';
  }

  @override
  String get matrixRoundsToAdd => 'Runden zum Hinzufügen';

  @override
  String get matrixRoundsToDraw => 'Runden zum Zeichnen';

  @override
  String get matrixRowHighlighted => ', hervorgehoben';

  @override
  String matrixRowLane(int lane) {
    return ', Bahn $lane';
  }

  @override
  String matrixRowLaneShort(int lane) {
    return 'L$lane';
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
  String get matrixSeedCopied => 'Zufallsseed kopiert.';

  @override
  String get matrixSeedCountHelp =>
      'Unabhängige Starts, die der Server durchführt. Das fairste Ergebnis wird beibehalten.';

  @override
  String get matrixSeedCountLabel => 'Anzahl der Zufallswerte';

  @override
  String get matrixSeedHelp =>
      'Derselbe Zufallswert und dieselben Einstellungen ergeben dieselbe Matrix. Leer lassen, damit der Server einen auswählt.';

  @override
  String get matrixSeedHint => 'Wähle einen für mich';

  @override
  String get matrixSeedLabel => 'Zufallswert';

  @override
  String get matrixSeededOneRound =>
      'Geseedete Runden werden nacheinander gezeichnet.';

  @override
  String matrixSeededPrelimNote(int count) {
    return 'Nur die $count Vorrunden werden jetzt ausgelost.';
  }

  @override
  String get matrixSeededRoundsLabel => 'Vorrunden mit Seed';

  @override
  String matrixSeededRoundsText(int count) {
    return '$count vorqualifizierte Runden mit Setzliste';
  }

  @override
  String matrixSeededStatusDone(int rounds) {
    return 'Geseedetes Einzel: $rounds Vorrunden, alle bewertet. Eine geseedete Runde benötigt auch offizielle Punktzahlen und aktuelle Platzierungen; der Server prüft dies beim Zeichnen.';
  }

  @override
  String matrixSeededStatusWaiting(int rounds, int missing) {
    return 'Geseedetes Einzel: $rounds Vorrunden, $missing Flüge benötigen noch eine Punktzahl. Eine geseedete Runde kann gezeichnet werden, sobald sie offiziell ist.';
  }

  @override
  String get matrixSelectAgain =>
      'Pilot erneut auswählen oder Esc drücken, um aufzuheben.';

  @override
  String get matrixServerPrefix => 'Server: ';

  @override
  String get matrixServerRejected => 'Der Server hat das Ziehen abgelehnt';

  @override
  String get matrixShowAllDrawn => 'Alle gezogenen Runden anzeigen';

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
  String matrixTeamFilterLabel(String name) {
    return 'Team: $name';
  }

  @override
  String get matrixTeamProtectionNote =>
      'Teamkollegen fliegen nie in derselben Gruppe.';

  @override
  String get matrixTeamProtectionSeededOffNote =>
      'Aus, da die vordefinierte Reihenfolge aktiv ist.';

  @override
  String get matrixTeamsOutlinedNote =>
      'Teams ab 13 verwenden umrandete Marker. Ihre Buchstaben bleiben eindeutig.';

  @override
  String get matrixTryAgain => 'Erneut versuchen';

  @override
  String get matrixUnavailableBody =>
      'Soar Score kann den Server nicht erreichen, daher kann die Matrix nicht angezeigt werden. An diesem Wettbewerb hat sich nichts geändert.';

  @override
  String get matrixUnavailableTitle => 'Matrix nicht verfügbar';

  @override
  String get matrixUnmetLabel => 'Nicht angetroffene Gegner';

  @override
  String get matrixUnmetSub => 'Paare, die sich nie treffen';

  @override
  String get matrixValueOff => 'Aus';

  @override
  String get matrixValueOn => 'An';

  @override
  String get modelsAddButton => 'Modell hinzufügen';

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
  String get modelsFieldContestId => 'Wettkampf-Identifikator';

  @override
  String get modelsFieldContestIdHelper =>
      'Von Ihnen für diesen Wettbewerb beantragt, z. B. eine Seriennummer';

  @override
  String get modelsFieldManufacturer => 'Hersteller';

  @override
  String get modelsFieldModelId => 'Modell-ID';

  @override
  String get modelsFieldModelIdHelper =>
      'Die Kennzeichnung, die der Pilot auf das Modell angebracht hat';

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
      'Ihre gespeicherten Modelle konnten nicht geladen werden. Sie können dennoch ein Modell eingeben.';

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
      'Panels, die Sie ausblenden oder minimieren, wie die Matrixübersicht, bleiben auf diesem Gerät für Ihr Konto in jedem Wettbewerb so.';

  @override
  String get panelsHeading => 'Panels';

  @override
  String get panelsResetButton => 'Panels auf Standard zurücksetzen';

  @override
  String get panelsResetDone =>
      'Panels sind auf ihre Standardeinstellungen zurückgesetzt.';

  @override
  String get panelsResetSaveFailed =>
      'Das Zurücksetzen konnte nicht gespeichert werden. Es gilt, bis Sie die App schließen.';

  @override
  String get participantActionCopy => 'Einladungs-URL kopieren';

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
  String get participantClassNotScored => 'Nicht bewertet';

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
  String get participantEditorAddToContest => 'Zum Wettbewerb hinzufügen';

  @override
  String participantEditorAddedSnack(String name) {
    return '$name hinzugefügt';
  }

  @override
  String get participantEditorBackToWizard => 'Zurück zur Wettkampfeinrichtung';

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
      'Ihre ungespeicherten Änderungen gehen verloren.';

  @override
  String get participantEditorDiscardClosing =>
      'Wenn Sie die App schließen, gehen Ihre ungespeicherten Änderungen an diesem Teilnehmer verloren.';

  @override
  String get participantEditorDiscardTitle => 'Änderungen verwerfen?';

  @override
  String participantEditorDuplicateAdds(String name) {
    return 'Fügt $name zu diesem Wettkampf hinzu. Es wird nichts Neues erstellt und das, was Sie hier eingegeben haben, wird nicht gespeichert.';
  }

  @override
  String get participantEditorDuplicateCompare =>
      'Vergleichen Sie die beiden und wählen Sie. Die Übereinstimmung unterscheidet nicht zwischen Groß- und Kleinschreibung.';

  @override
  String get participantEditorDuplicateEntered => 'Was Sie eingegeben haben';

  @override
  String get participantEditorDuplicateExisting => 'Bestehender Teilnehmer';

  @override
  String get participantEditorDuplicateLead =>
      'Entscheidung erforderlich. Nichts wurde gespeichert.';

  @override
  String participantEditorDuplicateNote(String name) {
    return 'Zwei Teilnehmer können keine E-Mail-Adresse teilen. Gehen Sie zurück und geben Sie eine andere für $name ein.';
  }

  @override
  String participantEditorDuplicateOpens(String name) {
    return 'Öffnet $name. Es wird nichts Neues erstellt und das, was Sie hier eingegeben haben, wird nicht gespeichert.';
  }

  @override
  String get participantEditorDuplicateTitle =>
      'Es existiert bereits jemand mit dieser E-Mail-Adresse';

  @override
  String participantEditorEmailPrefix(String letter) {
    return 'E-Mail verborgen, beginnt mit $letter';
  }

  @override
  String get participantEditorKeepClubLocation =>
      'Verein und Standort für den nächsten Teilnehmer beibehalten';

  @override
  String get participantEditorKeepClubLocationSub =>
      'Wird von „Speichern und weiteren hinzufügen“ verwendet, sodass eine Reihe von Piloten aus einem Verein sie nur einmal benötigt.';

  @override
  String get participantEditorKeepEditing => 'Weiter bearbeiten';

  @override
  String participantEditorKeptTitle(String name) {
    return 'Verein und Standort aus $name beibehalten.';
  }

  @override
  String get participantEditorLoadFailedTitle =>
      'Dieser Teilnehmer konnte nicht geladen werden';

  @override
  String get participantEditorLoading => 'Teilnehmer wird geladen';

  @override
  String get participantEditorLoadingText => 'Teilnehmer wird geladen…';

  @override
  String get participantEditorNoClub => 'Kein Verein';

  @override
  String get participantEditorNoLocation => 'Kein Standort';

  @override
  String get participantEditorNoName => 'Kein Name';

  @override
  String get participantEditorReloadLatest => 'Ihre Version neu laden';

  @override
  String get participantEditorResolveConflict =>
      'Lösen Sie den Konflikt oben, um zu speichern.';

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
      'Wählen Sie den Wert, der für jedes Feld beibehalten werden soll, das sich unterscheidet. Felder, die Sie geändert haben, beginnen mit Ihrer Version; Felder, die nur sie geändert haben, beginnen mit ihrer Version.';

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
      'Nichts wurde gespeichert und Ihre Eingaben bleiben erhalten, daher ist es sicher, es erneut zu versuchen.';

  @override
  String get participantEditorSaveFailedTitle => 'Speichern fehlgeschlagen';

  @override
  String get participantEditorSaveFailedTry => 'Erneut versuchen';

  @override
  String get participantEditorSaving => 'Wird gespeichert…';

  @override
  String participantEditorStaleBody(String fields, String verb) {
    return '${fields}SMART_ARB_PH_1__ an anderer Stelle geändert. Nichts wurde gespeichert und Ihre Bearbeitungen bleiben erhalten.';
  }

  @override
  String get participantEditorStaleTitle =>
      'Dieser Teilnehmer wurde seit dem Öffnen an anderer Stelle geändert.';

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
      'Diese Person hat nicht erlaubt, dass ihre E-Mail angezeigt wird.';

  @override
  String participantLeaveBody(int count, String plural, String action) {
    return 'Sie haben ungespeicherte Änderungen an $count Teilnehmer$plural. $action verwirft sie.';
  }

  @override
  String get participantLeaveClosing => 'App schließen';

  @override
  String get participantLeaveLeaving => 'Verlassen';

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
      'Teilnehmer können in diesem Wettbewerb derzeit nicht entfernt werden.';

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
      'E-Mail (privat, nur für die Zuordnung verwendet)';

  @override
  String get participantsEmpty => 'Noch keine Teilnehmer vorhanden.';

  @override
  String get participantsEmptyText =>
      'Fügen Sie Personen hinzu, die Sie zuvor gespeichert haben, oder erstellen Sie eine neue.';

  @override
  String get participantsEmptyTitle => 'Noch keine Teilnehmer';

  @override
  String get participantsFaiNumber => 'FAI-Nummer';

  @override
  String get participantsLoadFailed =>
      'Teilnehmer konnten nicht geladen werden.';

  @override
  String get participantsLoading => 'Lade Teilnehmer';

  @override
  String get participantsNationalOrgId => 'ID der nationalen Organisation';

  @override
  String get participantsNoMatch => 'Keine passenden Teilnehmer.';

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
  String get participantsTableLabel => 'Wetbewerbs Teilnehmer';

  @override
  String get participantsTitle => 'Teilnehmer';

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
      'Die QR-Codes konnten nicht geladen werden, daher werden sie auf den Karten noch nicht angezeigt. Es ist nicht nötig, sie erneut zu erstellen: Sie existieren bereits.';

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
    return '$_temp0 Piloten ohne einen können nicht scannen, um Werte einzugeben.';
  }

  @override
  String get pilotCardsReminderOffline =>
      'Sie sind offline, daher können Einladungen derzeit nicht gesendet werden. Bereits ausgestellte QR-Codes werden weiterhin gedruckt.';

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
    return '$missing von $_temp0 $_temp1 noch keinen QR-Code. Piloten ohne Code können keine Ergebnisse scannen.';
  }

  @override
  String get pilotCardsReminderTitle =>
      'Einige Karten werden ohne QR-Codes gedruckt.';

  @override
  String get pilotCardsReminderUnsynced =>
      'Dieser Wettbewerb wurde noch nicht synchronisiert, daher können QR-Codes noch nicht erstellt werden.';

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
      'Für jeden dieser Piloten, der noch keinen hat, werden ein Link und ein QR-Code erstellt, damit die Karten diese tragen können. Piloten mit einer hinterlegten E-Mail-Adresse erhalten ihren Link auch per E-Mail.';

  @override
  String get pilotCardsSendConfirm => 'Einladungen senden';

  @override
  String get pilotCardsSendCountNote =>
      ' — einer pro Pilot, derselbe bei jedem Nachdruck.';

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
    return '$_temp0 wird erstellt. Das Drucken ist pausiert, bis die Codes bereit sind; Sie können weiterhin Optionen ändern.';
  }

  @override
  String get pilotCardsSentLead => 'QR-Codes erstellt.';

  @override
  String get pilotCardsSentText => 'Die Karten tragen sie nun.';

  @override
  String get pilotCardsUnavailableLinks =>
      'Einige Einladungen können nicht als QR-Codes angezeigt werden, da sich das Einladungsgeheimnis des Servers nach deren Ausstellung geändert hat.';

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
      'Dieser Wettbewerb wurde offline organisiert und wurde noch nicht synchronisiert. Synchronisieren Sie ihn zuerst, um QR-Codes zu erstellen. Karten werden ohne sie gedruckt.';

  @override
  String get pilotImportButton => 'Piloten aus GliderScore importieren…';

  @override
  String get pilotImportChangedDuringReview =>
      'Ihre Teilnehmer haben sich während Ihrer Überprüfung geändert. Prüfen Sie erneut, bevor Sie importieren.';

  @override
  String get pilotImportChoiceAdd => 'Als neu hinzufügen';

  @override
  String get pilotImportChoiceSkip => 'Überspringen';

  @override
  String pilotImportChoiceUpdate(String name) {
    return 'Mit $name verknüpfen';
  }

  @override
  String get pilotImportChooseAgain => 'Datei erneut auswählen';

  @override
  String get pilotImportChooseButton => 'Datei auswählen…';

  @override
  String get pilotImportChoosing =>
      'Wählen Sie eine GliderScore-Datenbank (.mdb), um die Piloten zu lesen.';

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
      other: '$count Piloten haben kein erkanntes Land.',
      one: '1 Pilot hat kein erkanntes Land.',
    );
    return '$_temp0';
  }

  @override
  String pilotImportDone(int added, int updated, int unchanged, int skipped) {
    return '$added hinzugefügt, $updated aktualisiert, $unchanged unverändert, $skipped ausgeschlossen.';
  }

  @override
  String get pilotImportDoneButton => 'Fertig';

  @override
  String pilotImportDroppedDetails(String columns) {
    return 'Nicht importiert, da Teilnehmer dafür keinen Platz haben: $columns.';
  }

  @override
  String get pilotImportDuplicateInFile =>
      'Sieht aus wie ein anderer Pilot weiter oben in dieser Datei.';

  @override
  String pilotImportFailed(String reason) {
    return 'Der Import ist fehlgeschlagen. $reason';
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
      'Warten auf Ihre Entscheidung in der Kontosynchronisierung: Zwei Geräte haben diesen Piloten mit verschiedenen Teilnehmern verknüpft.';

  @override
  String get pilotImportLinkReviewPending =>
      'Ein Pilot in diesem Import wurde auf zwei Geräten mit verschiedenen Teilnehmern verknüpft. Entscheiden Sie über die Verknüpfung in der Kontosynchronisierung und prüfen Sie dann erneut.';

  @override
  String pilotImportLinkedTo(String name) {
    return 'Verknüpft mit $name';
  }

  @override
  String get pilotImportManagedElsewhere =>
      'Ein anderer Computer verwaltet die gespeicherten GliderScore-Pilotenverknüpfungen für dieses Konto, daher kann dieser Import sie nicht wiederverwenden oder ändern. Sie können ohne gespeicherte Verknüpfungen importieren: Sie bestätigen jede Übereinstimmung selbst und die gespeicherten Verknüpfungen bleiben unverändert.';

  @override
  String get pilotImportManagedElsewhereNow =>
      'Ein anderer Computer verwaltet jetzt die gespeicherten Pilotenverknüpfungen, daher wurde nichts gespeichert. Prüfen Sie erneut und importieren Sie dann ohne gespeicherte Verknüpfungen.';

  @override
  String pilotImportMaybeHeading(int count) {
    return 'Vielleicht dieselbe Person ($count)';
  }

  @override
  String get pilotImportMaybeHint =>
      'Link fügt fehlende Details aus GliderScore zum gewählten Teilnehmer hinzu. Namen und Registrierungsnummern werden nie überschrieben.';

  @override
  String pilotImportNewHeading(int count) {
    return 'Neu ($count)';
  }

  @override
  String get pilotImportNoPilots =>
      'In dieser Datei wurden keine Piloten gefunden.';

  @override
  String get pilotImportNothingNew => 'Nichts Neues hinzuzufügen';

  @override
  String pilotImportPlan(int added, int updated, int unchanged, int skipped) {
    return '$added hinzuzufügen, $updated zu aktualisieren, $unchanged unverändert, $skipped ausgeschlossen';
  }

  @override
  String pilotImportReading(String file) {
    return 'Lese $file…';
  }

  @override
  String get pilotImportReviewAgain => 'Erneut überprüfen';

  @override
  String get pilotImportReviewIntro =>
      'Wählen Sie aus, welche Piloten zu Ihren Teilnehmern hinzugefügt werden sollen. Piloten, die bereits in Ihrer Liste sind, erhalten neue Details; ihre Namen werden nie geändert.';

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
      'Import aus GliderScore ist auf diesem Computer nicht verfügbar.';

  @override
  String pilotImportUpdateHeading(int count) {
    return 'Bereits in Ihrer Liste ($count)';
  }

  @override
  String pilotImportWillUpdate(String fields) {
    return 'Wird aktualisiert: $fields';
  }

  @override
  String get pilotImportWithoutLinks =>
      'Import ohne gespeicherte Verknüpfungen';

  @override
  String get pilotImportWithoutLinksActive =>
      'Import ohne gespeicherte Verknüpfungen: Bestätigen Sie unten jede Übereinstimmung. Die gespeicherten Verknüpfungen bleiben unverändert.';

  @override
  String get pilotLinkReviewChanged =>
      'Die Verknüpfung dieses Piloten hat sich während Ihrer Überprüfung geändert. Der Vergleich wurde aktualisiert; treffen Sie erneut eine Entscheidung.';

  @override
  String get pilotLinkReviewIntro =>
      'Zwei Geräte haben diesen Piloten mit verschiedenen Teilnehmern verknüpft. Wählen Sie den Teilnehmer aus, mit dem dieser Pilot auf jedem Gerät verknüpft ist.';

  @override
  String pilotLinkReviewKeep(String name) {
    return '$name behalten';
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
      'Die Ergebnisse werden auf der öffentlichen Website aufgelistet, wo sie jeder finden kann.';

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
  String get publicationActionRequestDelisting => 'Delisting anfordern';

  @override
  String get publicationActionRetry => 'Erneut versuchen';

  @override
  String get publicationActionUpdate => 'Update veröffentlichen';

  @override
  String get publicationActionWithdrawDelisting =>
      'Delisting-Anforderung zurückziehen';

  @override
  String get publicationCardTitle => 'Veröffentlichung';

  @override
  String get publicationChangePolicy => 'Ändern in der Konfiguration';

  @override
  String get publicationDelistRequestedDone => 'Delisting angefordert.';

  @override
  String get publicationDelistWithdrawnDone =>
      'Delisting-Anforderung zurückgezogen.';

  @override
  String get publicationDialogCancel => 'Abbrechen';

  @override
  String get publicationFailDelisted =>
      'Diese Veröffentlichung wurde delistet und kann nicht mehr geändert werden.';

  @override
  String get publicationFailNetwork =>
      'Der Server konnte nicht erreicht werden. Prüfen Sie Ihre Verbindung und versuchen Sie es erneut.';

  @override
  String get publicationFailNotDirector =>
      'Nur der Leiter des Wettbewerbs kann ihn veröffentlichen.';

  @override
  String get publicationFailNotPublic =>
      'Delisting kann nur für eine öffentliche Veröffentlichung angefordert werden.';

  @override
  String get publicationFailNotReady =>
      'Der Wettbewerb ist noch nicht bereit zur Veröffentlichung.';

  @override
  String get publicationFailNotSynced =>
      'Der Server hat diesen Wettbewerb noch nicht. Warten Sie, bis er synchronisiert ist, und veröffentlichen Sie dann erneut.';

  @override
  String get publicationFailNothingPending =>
      'Es gibt keine ausstehende Delisting-Anforderung mehr.';

  @override
  String get publicationFailOther =>
      'Die Veröffentlichung ist fehlgeschlagen. Versuchen Sie es erneut.';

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
  String get publicationNeedsConnection => 'Benötigt eine Verbindung.';

  @override
  String get publicationNotCompletedHint =>
      'Sie können jederzeit veröffentlichen. Die meisten Leiter veröffentlichen erst, wenn der Wettbewerb abgeschlossen ist.';

  @override
  String publicationPageCopyNumber(String number) {
    return 'Kopie $number';
  }

  @override
  String publicationPageDelistPending(String time) {
    return 'Delisting angefordert $time. Ein Systemadministrator wird entscheiden.';
  }

  @override
  String publicationPageFromRevision(String revision) {
    return 'Erstellt aus Wettbewerbsrevision $revision';
  }

  @override
  String get publicationPageHistoryAutomatic => 'Automatisch aktualisiert';

  @override
  String get publicationPageHistoryByDirector =>
      'Von einem Leiter veröffentlicht';

  @override
  String get publicationPageHistoryByYou => 'Von Ihnen veröffentlicht';

  @override
  String publicationPageHistoryEntry(
    String number,
    String revision,
    String time,
  ) {
    return 'Kopie $number, von Wettbewerbsrevision $revision, $time';
  }

  @override
  String get publicationPageHistoryFailed =>
      'Die Veröffentlichungshistorie konnte nicht gelesen werden.';

  @override
  String get publicationPageHistoryTitle => 'Veröffentlichungshistorie';

  @override
  String get publicationPageLatestCopy => 'Aktuell veröffentlichte Kopie';

  @override
  String get publicationPageLoadFailed =>
      'Der Wettbewerb konnte nicht geladen werden.';

  @override
  String get publicationPageNoCopy => 'Es wurde noch nichts veröffentlicht.';

  @override
  String publicationPagePublishedAt(String time) {
    return 'Veröffentlicht am $time';
  }

  @override
  String get publicationPolicyAutomatic =>
      'Öffentliche Updates: automatisch nach jeder Punktzahl.';

  @override
  String get publicationPolicyManual =>
      'Öffentliche Updates: nur wenn Sie veröffentlichen.';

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
  String publicationScopePublished(String time) {
    return 'Zuletzt veröffentlicht $time.';
  }

  @override
  String get publicationScopeUnpublished =>
      'Durch die Veröffentlichung wird eine Kopie der Ergebnisse auf der öffentlichen Website platziert. Sie beginnt als nicht gelistet: Nur Personen mit dem Link können sie sehen.';

  @override
  String get publicationSignInReason =>
      'Melden Sie sich an, um zu veröffentlichen. Die Veröffentlichung erfolgt über den gehosteten Server.';

  @override
  String publicationStatePublished(String visibility) {
    return 'Veröffentlicht, $visibility';
  }

  @override
  String publicationStatePublishedDelistPending(String visibility) {
    return 'Veröffentlicht, $visibility. Delisting angefordert.';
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
      'Die Veröffentlichung konnte nicht gelesen werden, daher wird ihr Status nicht angezeigt.';

  @override
  String get publicationVisibilityDelisted => 'Entfernt';

  @override
  String publicationVisibilityDone(String visibility) {
    return 'Die Sichtbarkeit ist jetzt $visibility.';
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
  String get reportCardNeedsScores => 'Benötigt Ergebnisse';

  @override
  String get reportCardNoScoresNeeded => 'Keine Ergebnisse erforderlich';

  @override
  String get reportCardOpen => 'Öffnen';

  @override
  String get reportCardOpenHere => 'Hier öffnen';

  @override
  String get reportCardOpened => 'In einem neuen Tab geöffnet';

  @override
  String get reportOptionsDescription =>
      'Berichtsoptionen werden jedes Mal gespeichert, wenn Sie sie ändern. Sie können sie alle auf die Standardeinstellungen zurücksetzen.';

  @override
  String get reportOptionsHeading => 'Berichtsoptionen';

  @override
  String get reportOptionsResetButton => 'Berichtsoptionen zurücksetzen';

  @override
  String get reportOptionsResetDone =>
      'Berichtsoptionen sind auf ihre Standardeinstellungen zurückgesetzt.';

  @override
  String get reportOptionsResetSaveFailed =>
      'Das Zurücksetzen konnte nicht gespeichert werden.';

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
    return 'Basierend auf lokalen Daten, ${count}SMART_ARB_PH_1__ noch nicht synchronisiert.';
  }

  @override
  String get reportsOfflineSuffix =>
      'Berichte zeigen, was auf diesem Gerät vorhanden ist.';

  @override
  String get reportsOpenSync => 'Synchronisierung öffnen';

  @override
  String reportsResultStatusLabel(String status) {
    return 'Ergebnisstatus: $status';
  }

  @override
  String get reportsResultStatusLead => 'Aktuell erstellte Ranglisten wären';

  @override
  String get reportsUnavailableBody =>
      'Die Berichtsliste benötigt die Matrix und die Ergebnisse des Wettbewerbs, die weder von diesem Gerät noch vom Server geladen werden konnten. Es hat sich nichts geändert.';

  @override
  String get reportsUnavailableRetry => 'Erneut versuchen';

  @override
  String get reportsUnavailableTitle =>
      'Daten dieses Wettbewerbs können nicht gelesen werden';

  @override
  String get resultStatusHelpButton => 'Was bedeuten diese?';

  @override
  String get resultStatusHelpFooter =>
      'Jede gedruckte Seite wiederholt den Status in ihrem Fußbereich.';

  @override
  String get resultStatusHelpTitle => 'Ergebnisstatus';

  @override
  String get resultStatusOfficial =>
      'Jede Runde bis zur letzten angezeigten Runde ist abgeschlossen: Jeder Pilot hat ein offizielles Ergebnis und es sind keine Prüfungen offen. Gedruckte Seiten tragen keinen Stempel.';

  @override
  String get resultStatusPreliminary =>
      'Eine Runde bis zur letzten angezeigten Runde hat ein fehlendes Ergebnis, ein noch nicht als offiziell markiertes Ergebnis oder eine offene Prüfung. Jede Seite ist mit VORLÄUFIG gestempelt.';

  @override
  String resultsCardHidden(int round, String time) {
    return 'Versteckt bis Runde $round, endet um $time';
  }

  @override
  String get resultsCardHiddenMessage =>
      'Ergebnisse versteckt. Sie werden nach 24 Stunden wieder angezeigt, oder wenn Sie sie anzeigen oder der Wettbewerb abgeschlossen ist.';

  @override
  String get resultsCardHide => 'Ergebnisse verstecken';

  @override
  String get resultsCardHideBusy => 'Verstecke…';

  @override
  String get resultsCardNeedsConnection => 'Verbindung erforderlich.';

  @override
  String get resultsCardNoApi => 'Kein API-Client verfügbar.';

  @override
  String get resultsCardNotRunning =>
      'Ergebnisse können nur während des laufenden Wettbewerbs versteckt werden.';

  @override
  String resultsCardRemaining(String time) {
    return 'Noch $time bis die Ergebnisse wieder sichtbar sind.';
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
      'Gesamtpunkte und Platzierungen sind auf der öffentlichen Website und in den Ansichten der Teilnehmer versteckt. Das Verstecken endet automatisch 24 Stunden nach der Aktivierung oder bei Abschluss des Wettbewerbs. Das Anzeigen der Ergebnisse beendet es sofort.';

  @override
  String get resultsCardScopeVisible =>
      'Das Verstecken entfernt Gesamtpunkte und Platzierungen von der öffentlichen Website und den Ansichten der Teilnehmer. Rundenergebnisse bleiben sichtbar.';

  @override
  String get resultsCardShow => 'Ergebnisse anzeigen';

  @override
  String get resultsCardShowBusy => 'Zeige…';

  @override
  String get resultsCardShownMessage => 'Ergebnisse sind wieder sichtbar.';

  @override
  String get resultsCardVisible => 'Sichtbar';

  @override
  String get resultsCardWhat => 'Verstecken von Ergebnissen';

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
      'Eine Rolle, die von Teilnehmern verwendet wird, kann nicht gelöscht werden. Weisen Sie diese Teilnehmer zuerst einer anderen Rolle zu.';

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
  String get rolesNoScores => 'Keine Punkte';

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
      'Die Pilotenrolle ist festgelegt. Jeder Teilnehmer beginnt als Pilot, und nur Piloten fliegen und erhalten Punkte, daher kann sie nicht umbenannt oder gelöscht werden.';

  @override
  String get rolesReceivesScores => 'Erhält Punkte';

  @override
  String get rolesRename => 'Rolle umbenennen';

  @override
  String get rolesRenameButton => 'Umbenennen';

  @override
  String get rolesScores => 'Punkte';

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
  String get rolesUsageEmpty => 'Kein Wettbewerb verwendet diese Rolle noch.';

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
    return 'Verwendung konnte nicht geladen werden. $error';
  }

  @override
  String get rolesUsageTitle => 'Wo sie verwendet wird';

  @override
  String get rolesYourRole => 'Ihre Rolle';

  @override
  String get scoreAcceptedAutomatically => 'Offiziell · automatisch';

  @override
  String get scoreAdoptionWaiting =>
      'Als offiziell markieren ist in der Warteschlange';

  @override
  String get scoreAutomaticLocked =>
      'Offiziell (automatisch). Diese Punktzahl ist gesperrt.';

  @override
  String get scoreAutomaticNote =>
      'Bestätigen, um die Überprüfung abzuschließen.';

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
  String scoreCheckFindings(int findings, int pilots, int checked) {
    return '$findings zu prüfen für $pilots von $checked Piloten.';
  }

  @override
  String get scoreConfirm => 'Bestätigen';

  @override
  String get scoreConfirmChanged =>
      'Nicht bestätigt: Die Punktzahl hat sich seit dem Öffnen dieser Zeile geändert. Prüfen Sie die angezeigten Werte und bestätigen Sie erneut.';

  @override
  String scoreConfirmQueued(String pilot) {
    return 'Bestätigung für $pilot ist in der Warteschlange und wird entschieden, wenn dieses Gerät synchronisiert wird.';
  }

  @override
  String get scoreConfirmQueuedNote =>
      'Bestätigung ist in der Warteschlange; der Dienst entscheidet, wenn dieses Gerät synchronisiert wird.';

  @override
  String scoreConfirmRefused(String message) {
    return 'Nicht bestätigt: $message';
  }

  @override
  String get scoreConfirmReloadFailed =>
      'Nicht bestätigt: Die Punktzahl hat sich geändert und die neueren Werte konnten nicht gelesen werden. Aktualisieren Sie, um sie anzuzeigen.';

  @override
  String scoreConfirmTooltip(String pilot) {
    return 'Automatisch akzeptierte Punktzahl von $pilot als Entscheidung des Leiters bestätigen.';
  }

  @override
  String get scoreConfirmTryAgain =>
      'Konnte nicht bestätigt werden. Der Server war beschäftigt oder nicht erreichbar, daher wurde die Bestätigung möglicherweise nicht aufgezeichnet. Prüfen Sie die Zeile und versuchen Sie es erneut.';

  @override
  String get scoreConfirmWaiting => 'Bestätigung ist in der Warteschlange';

  @override
  String get scoreConfirmZero => 'Null bestätigen';

  @override
  String get scoreConfirming => 'Wird bestätigt…';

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
    return 'Punkte für $pilot verworfen.';
  }

  @override
  String get scoreDiscardFailed =>
      'Die Punkte konnten nicht verworfen werden. Aktualisieren Sie und versuchen Sie es erneut.';

  @override
  String get scoreDiscardMenu => 'Punkte verwerfen';

  @override
  String scoreDiscardMessage(String pilot, int round, int group) {
    return 'Punkte für $pilot in Runde $round, Gruppe $group löschen? Der Flug wird als ungewertet angezeigt.';
  }

  @override
  String get scoreDiscardOfficial =>
      'Diese Punkte wurden als offiziell markiert.';

  @override
  String scoreDiscardQueued(String pilot) {
    return 'Verwerfung für $pilot angefordert. Die Punkte werden gelöscht, wenn der Wettkampfdienst sie akzeptiert.';
  }

  @override
  String get scoreDiscardTitle => 'Punkte verwerfen?';

  @override
  String get scoreEnterHint =>
      'Enter geht weiter. Enter bei der Strafe speichert und öffnet den nächsten Piloten.';

  @override
  String get scoreFixToSave => 'Korrektur zum Speichern';

  @override
  String get scoreFlagLateLanding => 'Verspätete Landung';

  @override
  String get scoreFlagMotorRestart => 'Motorneustart';

  @override
  String get scoreFlagNoAltitude => 'Keine Höhe';

  @override
  String get scoreFlagOutOfBounds => 'Außerhalb der Grenzen';

  @override
  String scoreFlightPenalty(int count) {
    return '$count Flug';
  }

  @override
  String get scoreFlightPenaltyTitle => 'Flugstrafe';

  @override
  String get scoreGroupLabel => 'Gruppenpunkte';

  @override
  String get scoreHeightLabel => 'Starthöhe (m)';

  @override
  String scoreHighLaunch(int height) {
    return '$height m ist ein hoher Start. Ist das korrekt? Sie können es trotzdem speichern.';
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
  String get scoreHistoryGroupTitle => 'Gruppenhistorie';

  @override
  String scoreHistoryMadeOfficialBy(String who) {
    return 'Offiziell gemacht von $who';
  }

  @override
  String get scoreHistoryMenu => 'Punkthistorie';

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
    return 'Die Zeiten sind in der Zeitzone des Wettbewerbs ($zone).';
  }

  @override
  String scoreHistoryTitle(String pilot) {
    return 'Punkthistorie · $pilot';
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
      'Folgt dem Feld „Landung“ · Punkte der Tabelle eingeben, ↑↓ zum Schalten';

  @override
  String get scoreLandingHeading => 'Landung';

  @override
  String get scoreLandingLabel => 'Landung (Pkt.)';

  @override
  String get scoreLandingLate => '0 · verspätet';

  @override
  String scoreLandingSelected(String display, int points) {
    return '$display · $points Pkt.';
  }

  @override
  String scoreLandingTypeHint(String hint) {
    return 'Tabelle-Punkte eingeben: $hint';
  }

  @override
  String get scoreLateLanding => 'Späte Landung';

  @override
  String get scoreLateLandingNote => 'Landungsbonus wird nicht vergeben.';

  @override
  String get scoreLoadFailed => 'Die Punktzahlen konnten nicht geladen werden.';

  @override
  String get scoreLoading => 'Punktzahlen werden geladen';

  @override
  String get scoreLockedLater =>
      'Gesperrte Punkte korrigieren · Spätere Freigabe';

  @override
  String scoreMarkAllChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen haben sich seit dem Öffnen geändert.',
      one: '1 Zeile hat sich seit dem Öffnen geändert.',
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
      'Keine Zeile ist bereit, als offiziell markiert zu werden. Speichern oder ändern Sie bearbeitete Zeilen, warten Sie auf ein laufendes Speichern oder öffnen Sie zuerst eine Prüfung.';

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
      other: '$count Zeilen mit einer offenen Prüfung werden ausgelassen.',
      one: '1 Zeile mit einer offenen Prüfung wird ausgelassen.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Zeilen, die bereits auf die Synchronisierung warten, werden ausgelassen.',
      one: '1 Zeile, die bereits auf die Synchronisierung wartet, wird ausgelassen.',
    );
    return '$_temp0';
  }

  @override
  String get scoreMarkOfficial => 'Als offiziell markieren';

  @override
  String get scoreMarkOfficialChanged =>
      'Nicht als offiziell markiert: Die Eingabe des Piloten oder der Punkt hat sich seit dem Öffnen dieser Zeile geändert. Prüfen Sie die angezeigten Werte und markieren Sie sie erneut als offiziell.';

  @override
  String get scoreMarkOfficialClosed =>
      'Die Eingabe ist für diese Zeile geschlossen.';

  @override
  String get scoreMarkOfficialEdited =>
      'Speichern oder Ihre Änderungen rückgängig machen.';

  @override
  String scoreMarkOfficialFailed(String message) {
    return 'Nicht als offiziell markiert. $message';
  }

  @override
  String get scoreMarkOfficialMarking => 'Wird markiert…';

  @override
  String scoreMarkOfficialQueued(String pilot) {
    return 'Als offiziell markieren für $pilot ist in der Warteschlange und wird geprüft, wenn dieses Gerät synchronisiert.';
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
      'Nicht als offiziell markiert: Die Eingabe des Piloten oder der Punkt hat sich geändert und die neueren Werte konnten nicht gelesen werden. Aktualisieren Sie, um sie zu sehen.';

  @override
  String get scoreMarkOfficialRetry => 'Erneut versuchen';

  @override
  String scoreMarkOfficialTooltip(String pilot) {
    return 'Eingabe von $pilot als offiziellen Punkt akzeptieren.';
  }

  @override
  String get scoreMarkOfficialTryAgain =>
      'Nicht als offiziell markiert. Der Server ist beschäftigt oder nicht erreichbar. Es wurde nichts geändert; versuchen Sie es erneut.';

  @override
  String get scoreMarkOfficialWaiting =>
      'In der Warteschlange; der Dienst entscheidet darüber, wenn dieses Gerät synchronisiert.';

  @override
  String scoreMoreTooltip(String pilot) {
    return 'Mehr für $pilot';
  }

  @override
  String get scoreMotorRestart => 'Motorneustart';

  @override
  String get scoreMotorRestartNonDroppable =>
      'Wird mit 0 Punkten bewertet, und die Null kann nicht gestrichen werden.';

  @override
  String get scoreMotorRestartZero => 'Wird mit 0 Punkten bewertet.';

  @override
  String get scoreNoAltitude => 'Keine Höhe aufgezeichnet';

  @override
  String get scoreNoAltitudeNote => 'Wird mit 0 Punkten bewertet.';

  @override
  String get scoreNoApiClient => 'Kein API-Client verfügbar.';

  @override
  String get scoreNoLandingTable => 'Keine Landungstabelle';

  @override
  String get scoreNoLandingTableBand =>
      'Der Wettbewerb hat keine Landungstabelle. Wählen Sie eine auf der Konfigurationsseite.';

  @override
  String get scoreNoMatrixBody =>
      'Zeichnen Sie zuerst die Matrix. Dann können hier Punktzahlen eingegeben werden.';

  @override
  String get scoreNoMatrixTitle => 'Dieser Wettbewerb hat noch keine Matrix.';

  @override
  String get scoreNoPilotsBody =>
      'Jeder hier zugewiesene Pilot ist abwesend oder zurückgezogen.';

  @override
  String get scoreNoPilotsTitle => 'Keine Piloten in dieser Gruppe.';

  @override
  String get scoreNoTeam => 'Kein Team';

  @override
  String get scoreOpenForEntry => 'Offen für Eingabe';

  @override
  String get scoreOpenMatrix => 'Matrix öffnen';

  @override
  String get scoreOutOfBounds => 'Außerhalb des Geländes';

  @override
  String get scoreOutOfBoundsNote =>
      'Landung mehr als 75 m vom Marker entfernt. Wird mit 0 Punkten bewertet.';

  @override
  String get scorePenaltiesLabel => 'Strafen';

  @override
  String scorePenaltyCumulativeApplied(String count) {
    return 'Angewendet: $count Punkte vom Wettkampftotal.';
  }

  @override
  String get scorePenaltyCumulativeContestTotal => 'Wettkampftotal';

  @override
  String get scorePenaltyCumulativeHelp1 => 'Abgezogen vom ';

  @override
  String get scorePenaltyCumulativeHelp2 => '. ';

  @override
  String get scorePenaltyCumulativeHelp3 =>
      ', und zählt weiterhin, wenn dieser Flug erneut geflogen wird.';

  @override
  String get scorePenaltyCumulativeInvalid =>
      'Eine ganze Anzahl von Punkten, 0 oder mehr.';

  @override
  String get scorePenaltyCumulativeNeverDropped => 'Nie verworfen';

  @override
  String get scorePenaltyCumulativeNone => 'Keine kumulierte Strafe.';

  @override
  String get scorePenaltyCumulativeRemoved =>
      'Entfernt. Das Entfernen wird als offizielle Korrektur protokolliert.';

  @override
  String get scorePenaltyFlightDropped => 'Verworfen';

  @override
  String get scorePenaltyFlightHelp1 => 'Abgezogen von ';

  @override
  String get scorePenaltyFlightHelp2 => ' (nie unter 0). ';

  @override
  String get scorePenaltyFlightHelp3 => ', wenn diese Runde verworfen wird.';

  @override
  String get scorePenaltyFlightThisFlight => 'diesem Flug';

  @override
  String get scorePenaltyNone => 'Keine';

  @override
  String get scorePenaltyRemoveBody =>
      'Die Entfernung ist eine offizielle Punktkorrektur. Geben Sie den Grund zur Dokumentation ein.';

  @override
  String get scorePenaltyRemoveButton => 'Strafe entfernen';

  @override
  String get scorePenaltyRemoveReason => 'Korrekturgrund';

  @override
  String scorePenaltyRemoveTitleMany(int count) {
    return '$count Strafen entfernen?';
  }

  @override
  String scorePenaltyRemoveTitleOne(String pilot) {
    return 'Strafe für $pilot entfernen?';
  }

  @override
  String get scorePenaltyRemoved => 'Entfernt';

  @override
  String get scorePickerGoTo => 'Gehe zu…';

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
    return '$points Pkt.';
  }

  @override
  String get scorePreviewTooltip =>
      'Vorschau. Wird gespeichert, wenn Sie die Zeile speichern.';

  @override
  String get scoreRawLabel => 'Rohpunkte';

  @override
  String get scoreRefresh => 'Aktualisieren';

  @override
  String scoreReinstateBody(String pilot, int round) {
    return '$pilot wird ab Runde $round wieder fliegen. Ihre nicht bewerteten Flüge zählen wieder als fehlend.';
  }

  @override
  String get scoreReinstateButton => 'Pilot wieder aufnehmen';

  @override
  String scoreReinstateMenu(int round) {
    return 'Piloten wieder aufnehmen (ab Runde $round zurückgezogen)';
  }

  @override
  String scoreReinstateTitle(String pilot) {
    return '$pilot wieder aufnehmen?';
  }

  @override
  String scoreReinstated(String pilot) {
    return '$pilot wiederhergestellt.';
  }

  @override
  String scoreRetireBody(String pilot, int round) {
    return '$pilot zieht sich ab Runde $round zurück. Ihre nicht bewerteten Flüge ab dann gelten nicht als fehlend, und die Punkteingabe ist für sie geschlossen.';
  }

  @override
  String get scoreRetireButton => 'Pilot zurückziehen';

  @override
  String scoreRetireKeptScores(int count, int round) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count bereits eingegebene Punkte ab Runde $round bleiben und zählen weiterhin.',
      one:
          '1 bereits eingegebener Punkt ab Runde $round bleibt und zählt weiterhin.',
    );
    return '$_temp0';
  }

  @override
  String get scoreRetireMenu => 'Piloten ab dieser Runde zurückziehen';

  @override
  String get scoreRetireNoChanges => 'Keine Änderungen an der Rundenzahl.';

  @override
  String scoreRetireTitle(String pilot) {
    return '$pilot zurückziehen?';
  }

  @override
  String scoreRetiredFromRound(String pilot, int round) {
    return '$pilot aus Runde $round zurückgezogen.';
  }

  @override
  String scoreRetiredNote(int round) {
    return 'Aus Runde $round zurückgezogen';
  }

  @override
  String get scoreRevert => 'Zurücksetzen';

  @override
  String get scoreReviewChip => 'Prüfen';

  @override
  String get scoreReviewTooltip =>
      'Eine Prüfungsanfrage ist ausstehend. Das Prüfungspanel wird in einer späteren Version bereitgestellt.';

  @override
  String get scoreRoundInProgress => 'Runde in Bearbeitung';

  @override
  String get scoreRoundNotFlown => 'Runde nicht geflogen';

  @override
  String get scoreRoundScored => 'Runde bewertet';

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
  String get scoreSaveKeepMine => 'Meine beibehalten';

  @override
  String get scoreSaveNeedsZeroConfirm =>
      'Bestätigen Sie die Null oben, um die Zeile Speichern zu aktivieren.';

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
  String get scoreSaveRefusedNoReason => 'der Eintrag wurde nicht akzeptiert';

  @override
  String get scoreSaveRetry => 'Erneut versuchen';

  @override
  String get scoreSaveRow => 'Zeile speichern';

  @override
  String scoreSaveStaleText(String mine, String newer) {
    return 'Diese Zeile hat sich seit dem Öffnen geändert. Ihre: $mine. Neuere: $newer.';
  }

  @override
  String get scoreSaveTakeNewer => 'Neuere übernehmen';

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
      other: 'Speichere $count Zeilen…',
      one: 'Speichere 1 Zeile…',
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
  String get scoreSemRetired => 'zurückgezogen';

  @override
  String get scoreSemSubmitted => 'von einem Teilnehmer eingereicht';

  @override
  String get scoreSemUnsaved => 'ungespeicherte Änderungen';

  @override
  String get scoreStatusLocked => 'Gesperrt';

  @override
  String get scoreStatusNotEntered => 'Nicht eingegeben';

  @override
  String get scoreStatusOfficial => 'Offiziell';

  @override
  String get scoreStatusRetired => 'Ausgeschieden';

  @override
  String get scoreStatusSubmitted => 'Eingereicht';

  @override
  String get scoreStatusUnsaved => 'Nicht gespeichert';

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
  String get scoreToolbarReflightGroup =>
      'Gruppe neu fliegen · Spätere Version';

  @override
  String get scoreToolbarReflightRound => 'Runde neu fliegen · Spätere Version';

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
  String get scoreToolbarScoreCheck => 'Punktekontrolle';

  @override
  String get scoreToolbarShowFocusOrder => 'Tastaturreihenfolge anzeigen';

  @override
  String get scoreTurnOnNoAltitude => '„Keine Höhe aufgezeichnet“ aktivieren';

  @override
  String get scoreUnsavedActionClose => 'die App schließen';

  @override
  String get scoreUnsavedActionLeave => 'diese Gruppe verlassen';

  @override
  String scoreUnsavedBody(int count, String action) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Zeilen haben nicht gespeicherte Punktzahlen. Speichern Sie sie, bevor Sie $action?',
      one:
          '1 Zeile hat nicht gespeicherte Punktzahlen. Speichern Sie sie, bevor Sie $action?',
    );
    return '$_temp0';
  }

  @override
  String get scoreUnsavedCloseTitle => 'RC Soar Punktzahl schließen?';

  @override
  String get scoreUnsavedDiscard => 'Verwerfen';

  @override
  String scoreUnsavedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nicht gespeicherte Zeilen',
      one: '1 nicht gespeicherte Zeile',
    );
    return '$_temp0';
  }

  @override
  String get scoreUnsavedStay => 'Bleiben';

  @override
  String get scoreUnsavedTitle => 'Nicht gespeicherte Punktzahlen';

  @override
  String get scoreZeroConfirmed =>
      'Null bestätigt. Speichern Sie die Zeile, um sie aufzuzeichnen.';

  @override
  String get scoreZeroHeight =>
      '0 m ist keine Starthöhe. Beim Speichern wird „Keine Höhe aufgezeichnet“ mit 0 Punkten bewertet.';

  @override
  String get scoreZeroWhy =>
      'Beim Speichern werden für diesen Piloten 0 Punkte vergeben.';

  @override
  String get scoreZeroWhyBlank =>
      'Es wurde nichts eingegeben. Beim Speichern wird „Kein Flug“ mit 0 Punkten aufgezeichnet.';

  @override
  String get scoresBecomeOfficialEndOfGroup => 'Am Ende der Fluggruppe';

  @override
  String get scoresBecomeOfficialEndOfGroupHelp =>
      'Wenn alle Punkte einer Fluggruppe eingereicht wurden, akzeptiert der Wettbewerb sie.';

  @override
  String get scoresBecomeOfficialEndOfRound => 'Am Rundenende';

  @override
  String get scoresBecomeOfficialEndOfRoundHelp =>
      'Wenn alle Punkte einer Runde eingereicht wurden, akzeptiert der Wettbewerb sie. Dies ist die Standardeinstellung für einen neuen Wettbewerb.';

  @override
  String get scoresBecomeOfficialHelp =>
      'Eingereichte Punkte sind vorläufig, bis sie offiziell werden. Dies ändert sich nicht, wenn die Ergebnisse veröffentlicht werden.';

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
  String get searchClear => 'Suche löschen';

  @override
  String get searchDirectoryFailed =>
      'Das Verzeichnis konnte nicht durchsucht werden. Bitte erneut versuchen.';

  @override
  String searchDirectoryId(String id) {
    return 'ID $id';
  }

  @override
  String get searchDirectoryLookup =>
      'Im Verzeichnis nach exakter E-Mail, FAI-Nummer oder nationaler ID suchen';

  @override
  String searchDirectoryNone(String text) {
    return 'Kein aufgeführter Eintrag entspricht „$text“ exakt.';
  }

  @override
  String get searchDirectoryOffline =>
      'Das Verzeichnis kann nur online durchsucht werden';

  @override
  String get searchDirectoryRateLimited =>
      'Zu viele Verzeichnisabfragen gerade eben. Bitte warten Sie ein paar Minuten und versuchen Sie es erneut.';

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
      'Namen oder E-Mail eingeben, um zu suchen oder zu filtern';

  @override
  String get searchLoading => 'Personen werden geladen…';

  @override
  String get searchNoClub => 'Kein Verein';

  @override
  String get searchOffline => 'Offline: Sucht nur in Ihren Profilen';

  @override
  String get searchOnline =>
      'Online: Findet auch aufgeführte Piloten über exakte E-Mail, FAI-Nummer oder nationale ID';

  @override
  String get searchProfiles => 'Sucht in Ihren Teilnehmerprofilen';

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
      other: 'Piloten werden',
      one: 'Pilot wird',
    );
    return '$count zurückgetretene $_temp0 nach ihrem Rücktritt aus den Runden ausgeschlossen.';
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
  String get shellAccountSettingsAndSignIn => 'Einstellungen und Anmelden';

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
  String get shellContestFallback => 'Wettbewerb';

  @override
  String get shellCrumbEdit => 'Bearbeiten';

  @override
  String get shellCrumbNew => 'Neu';

  @override
  String get shellCrumbNewContest => 'Neuer Wettbewerb';

  @override
  String get shellExpandNav => 'Navigation ausklappen';

  @override
  String get shellNavAccountSync => 'Kontosynchronisierung';

  @override
  String get shellNavActivity => 'Aktivität';

  @override
  String get shellNavConfiguration => 'Konfiguration';

  @override
  String get shellNavContests => 'Wettbewerbe';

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
  String get shellNavSync => 'Synchronisation';

  @override
  String get shellNavWorkspace => 'Arbeitsbereich';

  @override
  String get shellNewLanding => 'Neue Landung';

  @override
  String get shellNewRole => 'Neue Rolle';

  @override
  String get shellNotBuiltDetail =>
      'Diese Seite wurde noch nicht erstellt. Bitte später erneut prüfen.';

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
    return '$label: $value. Zur Bewertung';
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
  String get shellStatusPanelLabel => 'Wettbewerbsstatus';

  @override
  String get shellStatusScoring => 'Teilnehmerbewertung';

  @override
  String shellStatusSemantics(String label, String value, String target) {
    String _temp0 = intl.Intl.selectLogic(target, {
      'lifecycle': 'Zum Status-Steuerungselement',
      'scoring': 'Zum Teilnehmerbewertungs-Steuerungselement',
      'administration': 'Zum Verwaltungs-Steuerungselement',
      'other': 'Zum Steuerungselement',
    });
    return '$label: $value. $_temp0';
  }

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
  String get standingsColRawSemantic => 'Rohwert';

  @override
  String get standingsColTeam => 'Team';

  @override
  String get standingsColTotal => 'Gesamt';

  @override
  String standingsContinuePage(String text, int page) {
    return '$text setzen sich auf Seite $page fort';
  }

  @override
  String standingsContinuesPage(String text, int page) {
    return '$text setzt sich auf Seite $page fort';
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
    return 'Gestrichene Runde, $score';
  }

  @override
  String get standingsFilter => 'Filter';

  @override
  String get standingsFlightDetails => 'Flugdetails';

  @override
  String get standingsFlightDetailsF3J =>
      'Fügt unter jedem Rundenwert die Flugzeit und Landepunkte hinzu.';

  @override
  String get standingsFlightDetailsF5J =>
      'Fügt unter jedem Rundenwert die Flugzeit, Landepunkte und Starthöhe hinzu.';

  @override
  String get standingsFromRound => 'Von Runde';

  @override
  String standingsIndicator(int start, int end, String rounds) {
    return 'Piloten $start bis $end · $rounds';
  }

  @override
  String get standingsIndicatorPenalty => ' + Strafe';

  @override
  String get standingsKeyDropped => '* = gestrichene Runde (schraffiert)';

  @override
  String get standingsKeyFlightDetails =>
      'Flugdetails: Zeit m:ss, Landepunkte; — = nicht erfasst';

  @override
  String get standingsKeyFlightDetailsHeight =>
      'Flugdetails: Zeit m:ss, Landepunkte, Starthöhe; — = nicht erfasst';

  @override
  String get standingsKeyHeading => 'Legende';

  @override
  String get standingsKeyNoScore => '— = keine Punkte';

  @override
  String standingsKeyPartial(int round, String partial) {
    return 'R$round teilweise: $partial';
  }

  @override
  String get standingsKeyPct => 'Pct = Gesamt als % des Siegers';

  @override
  String get standingsKeyPenalty =>
      'Strafe: Vom Gesamt abgezogen, nicht gestrichen';

  @override
  String get standingsKeyRaw => 'Raw = Gesamt plus gestrichene Runden';

  @override
  String get standingsKeyRoundsNone => 'Keine Runden';

  @override
  String get standingsKeyRoundsPenalty => 'Strafe';

  @override
  String standingsKeyRoundsRange(int from, int to) {
    return 'Runden $from bis $to';
  }

  @override
  String get standingsKeyTied =>
      'Gleichgestellte Piloten teilen sich einen Rang';

  @override
  String get standingsNoRounds =>
      'Es können noch keine Runden angezeigt werden.';

  @override
  String get standingsNoScore => 'kein Wert';

  @override
  String get standingsOptions => 'Optionen';

  @override
  String get standingsPenaltySub => 'Vom Gesamt abgezogen; nicht gestrichen';

  @override
  String get standingsPercentage => 'Prozentsatz des Gesamtwerts';

  @override
  String get standingsPercentageHelp =>
      'Jeder Gesamtwert als Prozentsatz des Siegers';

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
      'Zeigt Runden bis zur letzten mit einem Wert.';

  @override
  String standingsProvHelpPartial(int partial) {
    return 'Runde $partial ist teilweise bewertet. Zeigt Runden bis zur letzten mit einem Wert.';
  }

  @override
  String get standingsProvisional => 'Vorläufig';

  @override
  String standingsRangeText(int to) {
    return 'Rang und Gesamtwert sind die Platzierungen nach Runde $to. Nur Runden mit Punktzahlen werden aufgelistet.';
  }

  @override
  String standingsRankCell(int place) {
    return 'Rang $place';
  }

  @override
  String get standingsRaw => 'Rohpunktzahl';

  @override
  String get standingsRawHelp =>
      'Gesamtwert plus die verworfenen Runden. Nicht die Punktzahl jeder Runde.';

  @override
  String get standingsReviewChip => 'Prüfung';

  @override
  String get standingsReviewChipSemantic => 'Nur Bildschirm. Prüfung offen.';

  @override
  String standingsRoundColumn(int round) {
    return 'R$round';
  }

  @override
  String standingsRoundColumnPartial(int round) {
    return 'R$round teilweise';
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
  String get standingsScoreCell => 'Wert';

  @override
  String standingsStatusMoreRounds(int count) {
    return '$count weitere Runden haben fehlende Punkte';
  }

  @override
  String get standingsStatusNotFinal =>
      'Einige Punkte sind noch nicht endgültig.';

  @override
  String get standingsStatusOpenScoring => 'Bewertung öffnen';

  @override
  String standingsStatusProvisionalHint(int round) {
    return 'Deaktivieren Sie Vorläufig, um Runden 1 bis $round als Offiziell auszudrucken.';
  }

  @override
  String standingsStatusReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Piloten haben',
      one: 'Pilot hat',
    );
    return '$count $_temp0 einen Punkt in Prüfung';
  }

  @override
  String standingsStatusRoundMissing(int round, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Punkte',
      one: 'Punkte',
    );
    return 'Runde $round hat $count fehlende $_temp0';
  }

  @override
  String get standingsStatusStale =>
      'Diese Ergebnisse wurden vor der letzten Änderung der Punkte, der Konfiguration oder der Matrix berechnet.';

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
      'Die Einstellung konnte nicht gespeichert werden. Sie bleibt wie zuvor.';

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
      'Hier speichert dieses Gerät Wettkämpfe und Bewertungen. Wenn es nicht verfügbar ist, können Änderungen nicht gespeichert werden.';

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
  String get syncBack => 'Zurück';

  @override
  String get syncChecking => 'Prüfe…';

  @override
  String get syncConflictsLoading => 'Lade…';

  @override
  String get syncConflictsNone =>
      'Keine. Es wartet nichts auf Ihre Entscheidung.';

  @override
  String get syncConflictsToDecide => 'Zu lösende Konflikte';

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
  String get syncRefusedLoading => 'Lade…';

  @override
  String get syncRefusedNone =>
      'Keine. Der Dienst hat jede Änderung akzeptiert, auf die er geantwortet hat.';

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
    return 'Synchronisieren: $status';
  }

  @override
  String get syncStatusChecking => 'Wird geprüft…';

  @override
  String get syncStatusConflicts => 'Synchronisierungskonflikte';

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
  String get syncStatusSyncing => 'Synchronisierung…';

  @override
  String get syncSyncing => 'Synchronisiere…';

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
  String get syncUnrecoverableWarning =>
      'Änderungen, die nach der letzten erfolgreichen Synchronisierung vorgenommen wurden, können nicht wiederhergestellt werden, wenn diese Installation verloren geht.';

  @override
  String get syncUseCompeting => 'Widersprüchliche Änderung verwenden';

  @override
  String get syncWaitingForNewerService => 'Warten auf einen neueren Dienst';

  @override
  String get syncWaitingToSend => 'Warten auf Sendung';

  @override
  String get syncWindowsOnly =>
      'Die Synchronisierung wird nur in der Windows-App verwendet.';

  @override
  String get teamCaseIgnored =>
      ' · bestehendes Team, Groß-/Kleinschreibung ignoriert';

  @override
  String get teamClearSubtitle =>
      'Namen löschen. Der Pilot bleibt unzugeteilt.';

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
      'Machen Sie den Text auf diesem Gerät größer. Dies wird für Ihr Konto gespeichert und nicht mit anderen Geräten geteilt. Die eigene Textgrößen-Einstellung Ihres Geräts wird weiterhin zusätzlich angewendet.';

  @override
  String get textSizeExtraLarge => 'Sehr groß';

  @override
  String get textSizeHeading => 'Textgröße';

  @override
  String get textSizeLarge => 'Groß';

  @override
  String get textSizePreview => 'Beispiel: Runde 3, Gruppe B, Pilot 12';

  @override
  String get textSizeSaveFailed =>
      'Die Textgröße konnte nicht gespeichert werden. Sie gilt, bis Sie die App schließen.';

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
      'Die Ihnen in der App angezeigten Zeiten, z. B. wann etwas zuletzt gespeichert oder synchronisiert wurde, verwenden diese Zeitzone. Die Zeiten, die Piloten sehen, verwenden immer die eigene Zeitzone des Wettbewerbs. Dies folgt Ihrem Konto.';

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
  String get viewerBackToContests => 'Zurück zu Wettkämpfen';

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
  String get viewerCrowdedLead => 'Eng beieinander.';

  @override
  String get viewerDataLoadFailedLead =>
      'Die Punktzahlen für diese Runden konnten nicht geladen werden.';

  @override
  String get viewerDataLoadFailedText =>
      'Das Blatt zeigt weiterhin die letzten geladenen Runden.';

  @override
  String get viewerDataUnavailableBody =>
      'Sie konnten nicht von diesem Gerät oder dem Server geladen werden. Ihre Filter bleiben erhalten.';

  @override
  String get viewerDataUnavailableTitle =>
      'Ergebnisse für diesen Bericht können nicht gelesen werden';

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
    return 'Erstellt am $time';
  }

  @override
  String get viewerHideScreenMarks =>
      'Nur auf dem Bildschirm sichtbare Markierungen und Seitenwechsel-Labels ausblenden';

  @override
  String get viewerLoadingLabel => 'Wettkampfdaten werden geladen…';

  @override
  String get viewerNoPages => 'Keine Seiten';

  @override
  String get viewerNotFoundBody =>
      'Er wurde möglicherweise gelöscht oder der Link verweist auf einen Wettkampf, auf den Sie keinen Zugriff mehr haben. Es gibt nichts zu drucken.';

  @override
  String get viewerNotFoundTitle =>
      'Dieser Wettkampf kann nicht gefunden werden';

  @override
  String get viewerNothingToPrint => 'Nichts zu drucken';

  @override
  String get viewerNothingToShow => 'Nichts anzuzeigen';

  @override
  String get viewerOfficialDefault =>
      'Alle Ergebnisse sind offiziell, keine Prüfungen sind offen und die Ranglisten sind aktuell. Gedruckte Seiten tragen keinen Stempel.';

  @override
  String get viewerOfficialLead => 'Offiziell.';

  @override
  String get viewerOffline => 'Offline.';

  @override
  String get viewerOfflineLocalOnly => 'Erstellt aus Daten auf diesem Gerät.';

  @override
  String viewerOfflinePending(int count, String change) {
    return 'Erstellt aus Daten auf diesem Gerät. ${count}SMART_ARB_PH_1__ noch nicht synchronisiert.';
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
      'Punktzahlen, die Matrix oder die Konfiguration wurden nach der Erstellung dieses Berichts geändert. Das Blatt wurde nicht geändert.';

  @override
  String get viewerOverflowTooltip => 'Seiteneinrichtung und mehr';

  @override
  String viewerPageBreak(int page) {
    return 'Seitenwechsel · Seite $page';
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
    return 'Alle ${count}SMART_ARB_PH_1__. Geben Sie 1 oder 2-4 ein, um nur einige zu drucken.';
  }

  @override
  String viewerPagesToPrintHint(int count) {
    return 'Alle $count';
  }

  @override
  String viewerPagesToPrintSome(int count, int total, String word) {
    return '$count von ${total}SMART_ARB_PH_2__ werden gedruckt.';
  }

  @override
  String get viewerPanelSubtitle =>
      'Änderungen werden sofort im Blatt aktualisiert.';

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
  String get viewerPreliminaryDefault =>
      'Einige Punktzahlen sind noch nicht endgültig.';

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
      'Das System meldete einen Druckerfehler. Ihre Filter und Optionen wurden nicht geändert.';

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
      'Als PDF speichern und die Datei von einem anderen Gerät aus drucken oder per E-Mail senden.';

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
    return '$text-Ergebnis';
  }

  @override
  String get viewerSaveAsPdf => 'Als PDF speichern';

  @override
  String get viewerSetupPrintingUnavailable => 'Drucken nicht verfügbar';

  @override
  String viewerSetupSummary(String setup, int count, String word) {
    return '$setup · ${count}SMART_ARB_PH_2__';
  }

  @override
  String viewerSheetPageLabel(String reportName, int page, int count) {
    return '$reportName, Seite $page von $count';
  }

  @override
  String get viewerShortcutPrint => 'Strg+P';

  @override
  String get viewerStampNotFinal =>
      'Nicht endgültig · Ergebnisse unvollständig';

  @override
  String get viewerStatusOfficial => 'OFFIZIELL';

  @override
  String get viewerStatusPreliminary => 'VORLÄUFIG';

  @override
  String get viewerTryAgain => 'Erneut versuchen';

  @override
  String get viewerUnavailableBody =>
      'Die Ergebnisse für diesen Bericht konnten nicht von diesem Gerät oder dem Server geladen werden. Ihre Filter bleiben erhalten.';

  @override
  String get viewerUnavailableTitle =>
      'Wettkampfdaten können nicht gelesen werden';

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
      'Zoom: Breite anpassen. Wechseln zu 100 Prozent.';

  @override
  String viewerZoomFixedSwitchTo(String percent) {
    return 'Zoom $percent. Wechseln zu Breite anpassen.';
  }

  @override
  String get viewerZoomIn => 'Vergrößern';

  @override
  String get viewerZoomOut => 'Verkleinern';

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
      'mindestens 2 Wertungspiloten hinzufügen.';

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
  String get wizardAfterCreateConfig =>
      'Die Konfigurationsseite des Wettbewerbs wird geöffnet.';

  @override
  String get wizardAfterCreateMatrix =>
      'Eine Flugmatrix wurde noch nicht erstellt. Die Ziehung kann auf dem nächsten Bildschirm erstellt werden.';

  @override
  String get wizardAfterCreatePrivate =>
      'Sie bleibt unveröffentlicht und privat, bis Sie sie veröffentlichen.';

  @override
  String wizardAfterCreateReview(String discipline) {
    return 'Prüfen Sie dort die Disziplinspezifischen Anpassungen für $discipline und die restlichen Einstellungen.';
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
  String get wizardBackToBack => 'Zulassen von aufeinanderfolgenden Flügen';

  @override
  String get wizardBackToBackDesc =>
      'Ein Pilot darf die letzte Gruppe einer Runde und die erste Gruppe der nächsten fliegen.';

  @override
  String get wizardBackToBackFairness => 'Fairness der Ziehung nimmt ab';

  @override
  String get wizardBackToBackFairnessBody =>
      'Wenn Piloten von aufeinanderfolgenden Flügen ausgeschlossen werden, wird eingeschränkt, wie die Ziehung Piloten mischen kann, sodass sich manche Paarungen häufiger wiederholen.';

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
  String get wizardBulkEditLabel => 'Ausgewählte Teilnehmer bearbeiten';

  @override
  String get wizardBulkRemove => 'Entfernen';

  @override
  String get wizardBulkSetClass => 'Klasse festlegen';

  @override
  String wizardBulkSetClassTitle(int count) {
    return 'Klasse für $count festlegen';
  }

  @override
  String get wizardBulkSetRole => 'Rolle festlegen';

  @override
  String wizardBulkSetRoleTitle(int count) {
    return 'Rolle für $count festlegen';
  }

  @override
  String get wizardBulkSetTeam => 'Team festlegen';

  @override
  String wizardBulkSetTeamTitle(int count) {
    return 'Team für $count festlegen';
  }

  @override
  String get wizardCancel => 'Abbrechen';

  @override
  String wizardCannotCreate(String reason) {
    return 'Kann noch nicht erstellt werden: $reason';
  }

  @override
  String wizardChangeDisciplineBody(String current, String target) {
    return 'Einige für $current festgelegten Werte gelten nicht für $target und werden gelöscht:';
  }

  @override
  String wizardChangeDisciplineCancel(String discipline) {
    return '$discipline beibehalten';
  }

  @override
  String get wizardChangeDisciplineConfirm => 'Ändern und löschen';

  @override
  String get wizardChangeDisciplineFootnote =>
      'Details, Teilnehmer und Auslosungsoptionen bleiben unverändert.';

  @override
  String get wizardChangeDisciplineGroupScore =>
      'Gruppenbewertungsmodus und Präzision, zurückgesetzt auf die neuen Standardwerte';

  @override
  String wizardChangeDisciplineLanding(String discipline) {
    return '$discipline Landebonus-Tabelle';
  }

  @override
  String wizardChangeDisciplineRules(String discipline, String rules) {
    return '$discipline-spezifische Regeln ($rules)';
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
  String get wizardChooseEndDate => 'Enddatum auswählen';

  @override
  String get wizardChoosePilots => 'Piloten auswählen';

  @override
  String wizardChoosePilotsBody(int selected, int total) {
    return 'Jeder Pilot wird mit seiner Klasse kopiert. $selected von $total ausgewählt.';
  }

  @override
  String get wizardChoosePilotsTitle => 'Piloten zum Kopieren auswählen';

  @override
  String get wizardChooseStartDate => 'Startdatum auswählen';

  @override
  String get wizardCityLabel => 'Stadt';

  @override
  String wizardClassSet(String value, int count) {
    return 'Klasse auf $value für $count Teilnehmer festgelegt.';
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
  String get wizardColumnOptional => 'Optional';

  @override
  String get wizardColumnPilotNo => 'Piloten-Nr.';

  @override
  String get wizardColumnProvisional => 'Vorläufig';

  @override
  String get wizardColumnRequired => 'Pflichtfeld';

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
    return 'Sie haben einen Wettbewerb gestartet, der noch nicht erstellt wurde$when. Setzen Sie ihn fort oder beginnen Sie neu und löschen Sie ihn.';
  }

  @override
  String get wizardContinueDraftButton => 'Entwurf fortsetzen';

  @override
  String wizardCopyAllPilots(int count) {
    return 'Alle $count';
  }

  @override
  String get wizardCopyCopiesLabel => 'Kopien';

  @override
  String get wizardCopyFromContest =>
      'Von einem bestehenden Wettbewerb kopieren';

  @override
  String get wizardCopyModeAllPilots => 'Konfiguration + alle Piloten';

  @override
  String get wizardCopyModeAllPilotsDesc =>
      'Jeder Pilot aus dem Quellwettbewerb, mit seiner Klasse.';

  @override
  String get wizardCopyModeConfiguration => 'Nur Konfiguration';

  @override
  String get wizardCopyModeConfigurationDesc =>
      'Disziplin, Optionen, Bewertung und Losverfahren-Einstellungen.';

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
      'Beim Kopieren werden niemals Punkte, die Flugmatrix, die Veröffentlichungshistorie, Einladungen oder die Audit-Historie übernommen.';

  @override
  String get wizardCopyNone => 'Keine';

  @override
  String get wizardCopyNotCopied => 'Nicht kopiert';

  @override
  String get wizardCopyNotCopiedValue =>
      'Teams, Modelle, nicht fliegende Teilnehmer, Punktzahlen, Matrix, Veröffentlichungshistorie, Einladungen, Audit-Historie';

  @override
  String get wizardCopyPerPilot => 'Pro Pilot';

  @override
  String get wizardCopyPerPilotValue => 'Teilnahme und Klasse';

  @override
  String get wizardCopyPilotsLabel => 'Piloten';

  @override
  String get wizardCopySourceLabel => 'Quelle';

  @override
  String get wizardCopySourceSection => 'Kopie von';

  @override
  String get wizardCopySummaryLabel => 'Kopierzusammenfassung';

  @override
  String get wizardCopySummaryTitle => 'KOPIERZUSAMMENFASSUNG';

  @override
  String get wizardCountryLabel => 'Land';

  @override
  String get wizardCreateContest => 'Wettbewerb erstellen';

  @override
  String get wizardCreatedAnnouncement => 'Wettbewerb erstellt.';

  @override
  String get wizardCreatedUnpublished => 'Unveröffentlicht und privat erstellt';

  @override
  String get wizardCreatedUnpublishedBody =>
      'Niemand außerhalb des Teamwettbewerbs kann es sehen. Sie veröffentlichen es später von der Wettbewerbskonfigurationsseite aus.';

  @override
  String get wizardCreating => 'Wettbewerb wird erstellt…';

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
  String get wizardDetailsFieldVenue => 'Ort / Gastgeber';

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
    return 'Disziplin auf $discipline geändert. Inkompatible Werte wurden gelöscht.';
  }

  @override
  String get wizardDisciplineDefault => 'Standard';

  @override
  String get wizardDisciplineNote =>
      'Dies sind die Starteinstellungen. Sie können die Aufgabenzeiten, Landungsboni und Regeln nach der Erstellung des Wettbewerbs auf der Konfigurationsseite des Wettbewerbs überschreiben.';

  @override
  String get wizardDisciplineSection => 'Disziplin';

  @override
  String get wizardDisciplineUnsupported => 'Noch nicht unterstützt';

  @override
  String get wizardDraftExplanation =>
      'Nur ein Entwurf gleichzeitig. Er wird auf diesem Gerät gespeichert und ist nicht in der Wettbewerbsliste aufgeführt.';

  @override
  String get wizardDraftKeptNote =>
      'Die laufende Konfiguration wird bis zum Schließen der App oder der Erstellung des Wettbewerbs beibehalten.';

  @override
  String get wizardDraftNotDeleted =>
      'Wettbewerb erstellt, aber der gespeicherte Entwurf konnte nicht gelöscht werden. Er wird Ihnen möglicherweise erneut angeboten; wählen Sie \'Neu starten\'.';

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
  String get wizardDrawMode => 'Ziehungmodus';

  @override
  String get wizardDrawModeManOnMan => 'Mann gegen Mann';

  @override
  String get wizardDrawModeManOnManDesc =>
      'Zufällige Gruppen in jeder Runde, gemischt, damit Piloten so viele andere wie möglich treffen.';

  @override
  String get wizardDrawModeSeeded => 'Mann gegen Mann mit Setzliste';

  @override
  String get wizardDrawModeSeededDesc =>
      'Nach den Runden mit Setzliste fliegen Piloten mit ähnlichen Punkten zusammen.';

  @override
  String wizardDrawModeUnavailable(String reason) {
    return 'Nicht verfügbar, wenn Team-Schutz aktiviert ist. $reason Schalten Sie den Team-Schutz aus, um ihn zu wählen.';
  }

  @override
  String get wizardDrawModeWhyExclusive =>
      'Ziehungen mit Setzliste ordnen Piloten nach Rangfolge, daher können Teamkollegen nicht auch in separaten Gruppen gehalten werden.';

  @override
  String get wizardDropAfterRound => 'Ausstiegsrunde';

  @override
  String get wizardDropAfterRoundDesc =>
      'Sobald diese Anzahl an Runden abgeschlossen ist, wird die schlechteste Runde jedes Piloten ausgeschlossen.';

  @override
  String get wizardDropDisabled => 'Deaktiviert';

  @override
  String get wizardDropOne => 'Eine Runde gestrichen';

  @override
  String get wizardDropTwo => 'Zwei Runden gestrichen';

  @override
  String get wizardDroppedRoundsDesc =>
      'Schlechteste Runden, die aus der Gesamtpunktzahl jedes Piloten ausgeschlossen werden.';

  @override
  String get wizardDroppedRoundsLabel => 'Ausgefallene Runden';

  @override
  String get wizardDroppedRoundsNeedFixing =>
      'Ausgefallene Runden müssen korrigiert werden';

  @override
  String get wizardEdit => 'Bearbeiten';

  @override
  String get wizardEnabledOptions => 'Aktivierte Optionen';

  @override
  String get wizardEndDateHelp => 'Enddatum';

  @override
  String get wizardEndDateLabel => 'Enddatum *';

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
  String get wizardFirstDropLabel => 'Erster Ausfall nach Runde';

  @override
  String get wizardFromSource => 'Aus Quelle';

  @override
  String wizardGoToStep(String title) {
    return 'Zu $title gehen';
  }

  @override
  String get wizardGroupScoreLabel => 'Gruppenwert';

  @override
  String get wizardGroupScoreNormalized => 'Normiert';

  @override
  String get wizardGroupScoreNormalizedDesc =>
      'Normalisiert: Flugpunkte plus Landungsbonus, in jeder Gruppe auf 1000 normalisiert.';

  @override
  String get wizardGroupScoreRaw => 'Roh';

  @override
  String get wizardGroupScoreRawDesc =>
      'Roh: Flugpunkte plus Landungsbonus, nicht normalisiert.';

  @override
  String get wizardGroupScoreTime => 'Zeit';

  @override
  String get wizardGroupScoreTimeDesc =>
      'Zeit: Die Flugzeit wird in jeder Gruppe auf 1000 normalisiert, dann wird der Landungsbonus hinzugefügt.';

  @override
  String wizardGroupScoreTraditional(String discipline) {
    return 'Kein traditioneller $discipline-Wettbewerb mehr';
  }

  @override
  String wizardGroupScoreTraditionalBody(String discipline, String mode) {
    return '$discipline verwendet standardmäßig $mode-Gruppenbewertung.';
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
      'Wählen Sie eine Disziplin. Sie legt die Standardaufgabe, den Landebonus und die Bewertungsvorschriften fest.';

  @override
  String get wizardIntroDrawOptions =>
      'Legen Sie fest, wie Piloten gruppiert werden. Sie erstellen die Matrix nach der Erstellung des Wettbewerbs.';

  @override
  String get wizardIntroParticipantOptions =>
      'Aktivieren Sie nur das, was dieser Wettbewerb benötigt. Jede Option fügt der Teilnehmerstufe Spalten hinzu.';

  @override
  String get wizardIntroParticipants =>
      'Fügen Sie Piloten und Helfer hinzu. Jeder bewertende Pilot benötigt die mit * markierten Spalten.';

  @override
  String get wizardIntroScoringPublication =>
      'Prüfen Sie die Standardwerte für diese Disziplin und ändern Sie alles, was dieser Wettbewerb anders handhabt.';

  @override
  String get wizardIntroSummaryCreate =>
      'Prüfen Sie jeden Abschnitt und erstellen Sie dann den Wettbewerb.';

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
  String get wizardLaneNone => 'Keine';

  @override
  String get wizardLaneRandom => 'Zufällig';

  @override
  String get wizardLanes => 'Bahnen';

  @override
  String get wizardLeave => 'Verlassen';

  @override
  String get wizardLeaveBody =>
      'Ihr Entwurf wird auf diesem Gerät aufbewahrt. Sie können ihn später unter \'Wettbewerbe\' abschließen.';

  @override
  String get wizardLeaveErrors =>
      'Felder mit Fehlern in diesem Schritt müssen korrigiert werden, bevor der Wettbewerb erstellt werden kann.';

  @override
  String get wizardLeaveSaveFailed =>
      'Ihre neuesten Änderungen konnten nicht gespeichert werden und gehen verloren.';

  @override
  String get wizardLeaveTitle => 'Neuen Wettbewerb verlassen?';

  @override
  String get wizardLeftMessage =>
      'Assistent verlassen. Ihr Entwurf wird aufbewahrt.';

  @override
  String get wizardLoadingSource =>
      'Konfiguration und Pilotenliste werden geladen…';

  @override
  String get wizardLocation => 'Standort';

  @override
  String get wizardMatrixNotDrawn => 'Die Matrix wird hier nicht gezeichnet';

  @override
  String get wizardMatrixNotDrawnBody =>
      'Nach der Erstellung des Wettbewerbs zeichnen Sie die Matrix aus der Wettbewerbskonfiguration. Sie wird diese Einstellungen verwenden.';

  @override
  String get wizardMinPilotsBanner =>
      'Fügen Sie mindestens 2 Wertungspiloten hinzu';

  @override
  String get wizardMinPilotsBannerBody =>
      'Ein Wettbewerb benötigt 2 oder mehr Wertungspiloten. Nicht fliegende Rollen zählen nicht.';

  @override
  String wizardMinimumGroups(int min, int team) {
    return 'Minimum $min: Der Team-Schutz hält die $team Piloten Ihres größten Teams in separaten Gruppen.';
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
  String get wizardNeedsAtLeast2 => 'Benötigt mindestens 2 Wertungsrichter';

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
      'Finden Sie oben Personen nach Name oder E-Mail oder fügen Sie jemanden Neues hinzu. Der Wettbewerb benötigt mindestens 2 Wertungspiloten.';

  @override
  String get wizardNoParticipantsHelp =>
      'Suche oben nach Personen über Namen oder E-Mail oder füge eine neue Person hinzu. Der Wettbewerb benötigt mindestens 2 bewertende Piloten.';

  @override
  String get wizardNoPilotsChosen => 'Noch keine Piloten ausgewählt';

  @override
  String get wizardNonFlying => 'Nicht fliegend';

  @override
  String wizardNonFlyingCount(int count) {
    return '$count Nicht fliegend';
  }

  @override
  String get wizardNoneAssigned => 'Noch keine zugewiesen';

  @override
  String get wizardNotCopying => 'Keine Kopie';

  @override
  String get wizardNotCreated => 'Der Wettbewerb wurde nicht erstellt';

  @override
  String wizardNotCreatedBody(String error) {
    return '$error Alles, was Sie eingegeben haben, wird im Entwurf gespeichert.';
  }

  @override
  String get wizardOff => 'Aus';

  @override
  String wizardOfflineNote(String local) {
    return 'Sie sind offline. Öffentliche Wettbewerbe können durchsucht werden, wenn Sie wieder online sind. $local sind weiterhin verfügbar.';
  }

  @override
  String get wizardOn => 'An';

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
      'Fügt eine Spalte für Modelle hinzu, um Piloten zu bewerten.';

  @override
  String get wizardOptionModelsNote =>
      'Modelle können jederzeit hinzugefügt werden. Ein Pilot ohne Modell blockiert nie den Wettbewerb.';

  @override
  String get wizardOptionModelsTitle => 'Pilotenmodelle';

  @override
  String get wizardOptionPilotNumbersDesc =>
      'Weisen Sie jedem Piloten eine Nummer für diesen Wettbewerb zu.';

  @override
  String get wizardOptionPilotNumbersEffect =>
      'Fügt eine Spalte „Piloten-Nr.“ hinzu. Die Nummern werden beim ersten Losverfahren zugewiesen.';

  @override
  String get wizardOptionPilotNumbersNote =>
      'Jede Nummer, die vor dem ersten Losverfahren angezeigt wird, ist als vorläufig gekennzeichnet.';

  @override
  String get wizardOptionPilotNumbersTitle => 'Pilotennummern des Wettbewerbs';

  @override
  String get wizardOptionRolesDesc =>
      'Nehmen Sie nicht fliegende Personen wie Zeitnehmer und CD auf.';

  @override
  String get wizardOptionRolesEffect =>
      'Fügt eine Rollenspalte hinzu. Neue Personen starten als Pilot. Nicht fliegende Rollen erhalten keine Wertungszeilen.';

  @override
  String get wizardOptionRolesTitle => 'Wettbewerbsrollen';

  @override
  String get wizardOptionTeamsDesc =>
      'Gruppieren Sie Piloten in Teams für eine Teamwertung.';

  @override
  String get wizardOptionTeamsEffect =>
      'Fügt eine Team-Spalte hinzu. Geben Sie einen Namen ein, um ein Team zu erstellen. Piloten ohne Team sind nicht zugewiesen. Der Team-Schutz wird in den Losverfahren-Optionen verfügbar.';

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
      other: '$count Teilnehmer müssen korrigiert werden, bevor Sie fortfahren',
      one: '1 Teilnehmer muss korrigiert werden, bevor Sie fortfahren',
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
      other: '$count Teilnehmer wurden aus diesem Wettbewerb entfernt.',
      one: '1 Teilnehmer wurde aus diesem Wettbewerb entfernt.',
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
  String get wizardPilotsPerGroupEnter1 => 'geben Sie mindestens 1 Gruppe ein.';

  @override
  String get wizardPilotsPerGroupOk =>
      'jede Gruppe hat mindestens 2 bewertete Piloten.';

  @override
  String wizardPilotsPerGroupProtection(int min, int team) {
    return 'Team-Schutz benötigt mindestens $min Gruppen. Ihr größtes Team hat $team bewertete Piloten.';
  }

  @override
  String get wizardPilotsPerGroupProtectionOff =>
      'Team-Schutz ist deaktiviert, daher können Teammitglieder eine Gruppe teilen.';

  @override
  String get wizardPilotsPerGroupTitle =>
      'PILOTEN PRO GRUPPE · WIRD BEIM EDITIEREN AKTUALISIERT';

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
  String get wizardPrecisionLabel => 'Dezimalgenauigkeit der Gesamtpunktzahl';

  @override
  String get wizardPreliminaryRounds => 'Vorrunden';

  @override
  String get wizardPublic => 'Öffentlich';

  @override
  String get wizardPublicNeedsConnection =>
      'Öffentlich (Verbindung erforderlich)';

  @override
  String wizardPublicUnavailable(String local) {
    return 'Die Suche nach öffentlichen Wettbewerben ist noch nicht verfügbar. Kopieren Sie vorerst aus $local.';
  }

  @override
  String get wizardPublicUpdateAutomatic => 'Automatisch';

  @override
  String get wizardPublicUpdateAutomaticDesc =>
      'Öffentliche Ergebnisse werden aktualisiert, sobald Punkte eingegeben werden.';

  @override
  String get wizardPublicUpdateDesc =>
      'Wann öffentliche Ergebnisse aktualisiert werden, sobald der Wettbewerb veröffentlicht ist.';

  @override
  String get wizardPublicUpdateLabel =>
      'Richtlinie für öffentliche Aktualisierungen';

  @override
  String get wizardPublicUpdateManual => 'Manuell';

  @override
  String get wizardPublicUpdateManualDesc =>
      'Öffentliche Ergebnisse werden nur aktualisiert, wenn Sie veröffentlichen.';

  @override
  String get wizardPublicUpdateRoundCompletion => 'Beim Rundenabschluss';

  @override
  String get wizardPublicUpdateRoundCompletionDesc =>
      'Öffentliche Ergebnisse werden aktualisiert, wenn eine Runde abgeschlossen ist.';

  @override
  String get wizardRegionLabel => 'Bundesland / Provinz';

  @override
  String get wizardRemoveSource => 'Quelle entfernen';

  @override
  String get wizardRequired => '* Pflichtfeld';

  @override
  String get wizardResetToDefault => 'Auf Standard zurücksetzen';

  @override
  String get wizardRetry => 'Erneut versuchen';

  @override
  String get wizardRetrySave => 'Speichern erneut versuchen';

  @override
  String get wizardReviewRequestsDesc =>
      'Piloten können den Wettbewerbsdirektor bitten, einen Wert zu überprüfen.';

  @override
  String get wizardReviewRequestsLabel => 'Anträge auf Punktnachprüfung';

  @override
  String wizardRoleSet(String value, int count) {
    return 'Rolle auf $value für $count Teilnehmer festgelegt.';
  }

  @override
  String get wizardRoundingDesc =>
      'Was mit den Ziffern jenseits der gewählten Genauigkeit geschieht.';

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
  String get wizardScoringPilots => 'Wertungsrichter';

  @override
  String wizardScoringPilotsCount(int count) {
    return '$count Wertungspiloten';
  }

  @override
  String get wizardSecondDropAfterRound => 'Zweite Ausstiegsrunde';

  @override
  String get wizardSecondDropDesc =>
      'Sobald diese Anzahl an Runden abgeschlossen ist, wird auch die zweit-schlechteste Runde ausgeschlossen. Muss später liegen als der erste.';

  @override
  String get wizardSecondDropLater =>
      'Der zweite Ausfall muss später liegen als der erste.';

  @override
  String get wizardSeededRounds => 'Setzrunden';

  @override
  String get wizardSeededRoundsAtLeast1 => 'Mindestens 1 Runde mit Setzliste';

  @override
  String get wizardSeededRoundsDesc =>
      'Mann-gegen-Mann-Runden, die vor Beginn der Setzliste geflogen werden. Minimum 1.';

  @override
  String get wizardSeededUnavailableNote =>
      'Nicht verfügbar mit Mann gegen Mann mit Setzliste';

  @override
  String get wizardSeededUnavailableNote2 =>
      'Mann gegen Mann mit Setzliste ist jetzt nicht verfügbar';

  @override
  String get wizardSeededUnavailableNote2Body =>
      'Die beiden können nicht kombiniert werden. Schalten Sie dies aus, wenn Sie eine Ziehung mit Setzliste wünschen.';

  @override
  String wizardSeededUnavailableNoteBody(String reason) {
    return '$reason Wählen Sie Mann gegen Mann, um den Team-Schutz zu verwenden.';
  }

  @override
  String get wizardSelected => 'Ausgewählt';

  @override
  String wizardShowing(int shown, int total, String query) {
    return 'Zeige $shown von $total passenden „$query“';
  }

  @override
  String wizardShowingMatching(int shown, int total, String query) {
    return '$shown von $total übereinstimmend mit „$query“ angezeigt';
  }

  @override
  String get wizardSourceContest => 'Quellwettbewerb';

  @override
  String wizardSourceFailed(String name) {
    return '„$name“ konnte nicht geladen werden';
  }

  @override
  String get wizardSourceFailedBody =>
      'Der Wettbewerb konnte nicht geladen werden. Versuchen Sie es erneut oder entfernen Sie die Quelle und fahren Sie ohne Kopieren fort.';

  @override
  String get wizardSourceRemoved =>
      'Quelle entfernt. Sie können ohne Kopieren fortfahren.';

  @override
  String get wizardStartDateHelp => 'Startdatum';

  @override
  String get wizardStartDateLabel => 'Startdatum *';

  @override
  String get wizardStartFresh => 'Neu beginnen';

  @override
  String get wizardStepComplete => 'Abgeschlossen';

  @override
  String get wizardStepCurrent => 'Aktueller Schritt';

  @override
  String get wizardStepCurrentNeedsAttention =>
      'Aktuell · Aufmerksamkeit erforderlich';

  @override
  String get wizardStepDetailsCopySource => 'Details & Quellcode kopieren';

  @override
  String get wizardStepDiscipline => 'Disziplin';

  @override
  String get wizardStepDrawOptions => 'Auslosungsoptionen';

  @override
  String wizardStepHeader(int step, int total) {
    return 'SCHRITT $step VON $total';
  }

  @override
  String get wizardStepListLabel => 'Assistent-Schritte';

  @override
  String get wizardStepNeedsAttention => 'Aufmerksamkeit erforderlich';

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
  String get wizardStepScoringPublication => 'Punktwertung & Veröffentlichung';

  @override
  String get wizardStepSummaryCreate => 'Zusammenfassung & erstellen';

  @override
  String get wizardStepVisited => 'Besucht';

  @override
  String wizardStepsComplete(int complete, int total) {
    return '$complete von $total Schritten abgeschlossen';
  }

  @override
  String get wizardTask => 'Aufgabe';

  @override
  String wizardTeamCount(String count) {
    return '$count Anzahl für Teamwertung';
  }

  @override
  String get wizardTeamPilotCountHelper =>
      'Die besten N Piloten pro Team bilden die Teamwertung.';

  @override
  String get wizardTeamPilotCountLabel =>
      'Piloten, die für die Teamwertung gezählt werden *';

  @override
  String get wizardTeamProtection => 'Team-Schutz';

  @override
  String get wizardTeamProtectionAvailable =>
      'Team-Schutz ist jetzt in den Ziehungsoptionen verfügbar. Er hält Teammitglieder aus derselben Gruppe heraus.';

  @override
  String wizardTeamProtectionDesc(int count) {
    return 'Hält Teamkollegen aus derselben Gruppe heraus. Benötigt mindestens so viele Gruppen, wie Ihr größtes Team Piloten hat ($count).';
  }

  @override
  String get wizardTeamProtectionDescOff =>
      'Hält Teamkollegen aus derselben Gruppe heraus.';

  @override
  String wizardTeamSet(int count) {
    return 'Team für $count Teilnehmer festgelegt.';
  }

  @override
  String get wizardTeams => 'Teams';

  @override
  String get wizardTeamsClasses => 'Teams und Klassen';

  @override
  String get wizardTeamsOffNote => 'Teams sind deaktiviert';

  @override
  String get wizardTeamsOffNoteBody =>
      'Aktivieren Sie Teams in den Teilnehmeroptionen, um den Team-Schutz zu verwenden.';

  @override
  String get wizardTeamsTurnedOff =>
      'Teams deaktiviert. Teamzuweisungen und Nicht-Piloten wurden entfernt.';

  @override
  String get wizardTimeLabel => 'Zeit';

  @override
  String get wizardTimeZoneDefault =>
      'Standardwerte aus dem Land, andernfalls die Zeitzone dieses Geräts.';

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
      'Prüfen Sie die Gruppengröße in den Ziehungsoptionen. Der Teamschutz setzt keine Mindestgröße mehr fest.';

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
      'Geben Sie den Veranstaltungsort oder den gastgebenden Club ein.';

  @override
  String wizardValidationGroupsMax(int max) {
    return 'Verwenden Sie $max oder weniger, damit jede Gruppe mindestens 2 bewertete Piloten hat.';
  }

  @override
  String wizardValidationGroupsMin(int min) {
    return 'Für den Team-Schutz werden mindestens $min Gruppen benötigt.';
  }

  @override
  String wizardValidationMustBeAfterRound(int round) {
    return 'Muss nach Runde $round sein.';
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
      'Feldname oder Gastclub, wie er in den Ergebnissen erscheinen soll.';

  @override
  String get wizardVenueHost => 'Austragungsort / Veranstalter';

  @override
  String get wizardVenueLabel => 'Austragungsort / Veranstalter *';

  @override
  String get wizardVisibility => 'Sichtbarkeit';

  @override
  String get wizardYourContests => 'Ihre Wettbewerbe';

  @override
  String get workspaceActionRefresh => 'Aktualisieren';

  @override
  String get workspaceActionUndo => 'Rückgängig';

  @override
  String get workspaceAdminLockScope =>
      'Das Sperren blockiert Änderungen an Konfiguration, Teilnehmern, Matrix und Punktzahlen.';

  @override
  String get workspaceAdminLocked => 'Gesperrt';

  @override
  String get workspaceAdminUnlockScope =>
      'Das Entsperren ermöglicht wieder Änderungen an Konfiguration, Teilnehmern, Matrix und Punktzahlen.';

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
      'Archivieren verschiebt einen Wettkampf auf dieser Installation aus dem Weg.';

  @override
  String get workspaceArchiveUnavailable =>
      'Archivieren ist noch nicht verfügbar: Der Server hat keine Archivierungsaktion.';

  @override
  String get workspaceAttentionIncomplete =>
      'Diese Liste kann unvollständig sein';

  @override
  String get workspaceAttentionLoading => 'Prüfe, was Aufmerksamkeit benötigt…';

  @override
  String get workspaceAttentionTitle => 'Benötigt Aufmerksamkeit';

  @override
  String get workspaceAttentionUnknown =>
      'Benötigte Aufmerksamkeit konnte nicht ermittelt werden';

  @override
  String get workspaceBannerOfflineLocal =>
      'Offline. Die Bewertung und die anderen Steuerelemente funktionieren auf diesem Gerät weiterhin und werden synchronisiert, wenn Sie wieder online sind. Veröffentlichen, Sichtbarkeit und Delisting erfordern eine Verbindung.';

  @override
  String get workspaceBannerOfflineNoLocal =>
      'Offline. Änderungen können nicht gespeichert werden, bis Sie wieder online sind; die angezeigten Inhalte sind möglicherweise veraltet.';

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
    return 'Der Soar Score-Server ist nicht erreichbar. Die lokale Kopie dieses Geräts vom $copyTime wird angezeigt. Die Bewertung funktioniert hier weiterhin und wird synchronisiert; Veröffentlichen, Sichtbarkeit und Delisting sind deaktiviert, bis der Server wieder erreichbar ist.';
  }

  @override
  String get workspaceChecklistLoadFailed =>
      'Die Einrichtungs-Checkliste konnte nicht geladen werden.';

  @override
  String get workspaceChecklistLoading => 'Lade die Einrichtungs-Checkliste…';

  @override
  String get workspaceChecklistOptional => 'Optional';

  @override
  String get workspaceChecklistOptionalNote =>
      'Nicht erforderlich für den Wettkampf';

  @override
  String get workspaceChecklistTitle => 'Einrichtungs-Checkliste';

  @override
  String get workspaceCompleteAllClear =>
      'Jeder Flug hat eine Punktzahl und jede Runde wurde geflogen.';

  @override
  String get workspaceCompleteBody =>
      'Das Abschließen beendet die Teilnehmerbewertung und hebt die Ergebnissperre auf. Es gibt keine Möglichkeit, wieder in den Status „Läuft“ zurückzukehren. Autorisierte Punktkorrekturen bleiben möglich.';

  @override
  String get workspaceCompleteButton => 'Wettkampf abschließen';

  @override
  String get workspaceCompleteLifecycle =>
      'Lebenszyklus: Läuft → Abgeschlossen';

  @override
  String workspaceCompleteMissingScores(int count, String word) {
    return '• ${count}SMART_ARB_PH_1__ ohne Punktzahl';
  }

  @override
  String get workspaceCompleteScope =>
      'Das Abschließen beendet den Wettbewerb: Die Bewertung wird geschlossen und die Ergebnisse sind endgültig.';

  @override
  String get workspaceCompleteScoresUnknown =>
      'Die Punktzahlen konnten nicht geladen werden, daher werden fehlende Punktzahlen und nicht geflogene Runden nicht aufgelistet.';

  @override
  String get workspaceCompleteStillOpen => 'Noch offen:';

  @override
  String get workspaceCompleteTitle => 'Wettkampf abschließen?';

  @override
  String workspaceCompleteUnflownRounds(String word, String rounds) {
    return '• ${word}SMART_ARB_PH_1__ nicht geflogen';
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
  String get workspaceFactsDates => 'Termine';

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
      'Diesen Wettbewerb konnte nicht geladen werden';

  @override
  String get workspaceLoadingLabel => 'Wettbewerb wird geladen';

  @override
  String get workspaceLockBody =>
      'Der Wettbewerb kann weiterhin angezeigt und veröffentlicht werden. Das Sperren schließt ihn nicht ab oder beendet die Bewertung der Teilnehmer.';

  @override
  String get workspaceLockButton => 'Verwaltung sperren';

  @override
  String get workspaceLockConfigItem => '• Wettbewerbskonfiguration';

  @override
  String get workspaceLockLifecycle => 'Verwaltung: Entsperrt → Gesperrt';

  @override
  String get workspaceLockMatrixItem => '• Die Matrix und ihre Zuweisungen';

  @override
  String get workspaceLockParticipantsItem => '• Teilnehmer und ihre Rollen';

  @override
  String get workspaceLockRejected =>
      'Während der Sperre werden diese Änderungen abgelehnt:';

  @override
  String get workspaceLockScoresItem => '• Punktzahlen';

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
  String get workspaceNotFoundBack => 'Zurück zu Wettbewerben';

  @override
  String get workspaceNotFoundBody =>
      'Dieser Link entspricht keinem Wettbewerb auf diesem Gerät oder dem Server. Er wurde möglicherweise gelöscht oder der Link ist unvollständig.';

  @override
  String get workspaceNotFoundTitle => 'Wettbewerb nicht gefunden';

  @override
  String get workspaceRetry => 'Erneut versuchen';

  @override
  String get workspaceScoringCloseScope =>
      'Das Schließen verhindert, dass Piloten und Helfer ihre eigenen Punktzahlen eingeben.';

  @override
  String get workspaceScoringClosed => 'Geschlossen';

  @override
  String get workspaceScoringOpen => 'Offen';

  @override
  String get workspaceScoringOpenScope =>
      'Das Öffnen ermöglicht es Piloten und Helfern, ihre eigenen Punktzahlen einzugeben.';

  @override
  String get workspaceSectionActivity => 'Letzte Aktivitäten';

  @override
  String get workspaceSectionAttention => 'Benötigt Aufmerksamkeit';

  @override
  String get workspaceSectionChecklist => 'Einrichtungs-Checkliste';

  @override
  String get workspaceSectionControls => 'Wettkampfsteuerung';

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
      'Vorschlag abgelehnt. Er erscheint wieder, wenn weitere 48 Stunden ohne Punktzahlen vergehen.';
}
