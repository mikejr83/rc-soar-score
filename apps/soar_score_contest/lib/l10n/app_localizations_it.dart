// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get aboutHeading => 'Informazioni';

  @override
  String get aboutLicencesOnThisDevice => 'Licenze su questo dispositivo';

  @override
  String get aboutLicencesOnThisDeviceHint =>
      'Funziona senza connessione di rete';

  @override
  String get aboutLinkFailed =>
      'Impossibile aprire il link. Controlla la connessione di rete e riprova.';

  @override
  String get aboutOpenSourceLicences => 'Licenze open source';

  @override
  String get aboutOpenSourceLicencesHint =>
      'Apre l\'elenco sul sito web RC Soar Score';

  @override
  String get aboutPrivacyPolicy => 'Informativa sulla privacy';

  @override
  String get aboutSourceCode => 'Codice sorgente (AGPL-3.0)';

  @override
  String get aboutSupport => 'Ottieni supporto';

  @override
  String get aboutTermsOfService => 'Termini di servizio';

  @override
  String get accountSyncIntro =>
      'Le decisioni che i tuoi dispositivi non hanno potuto prendere autonomamente sono in attesa qui.';

  @override
  String activityActorAccount(String id) {
    return 'Account $id';
  }

  @override
  String get activityActorSystem => 'Sistema';

  @override
  String get activityActorYou => 'Tu';

  @override
  String activityCloseScoring(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Hai chiuso la valutazione dei partecipanti',
      'other': 'La valutazione dei partecipanti è stata chiusa',
    });
    return '$_temp0';
  }

  @override
  String activityComplete(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Hai completato il concorso. La valutazione dei partecipanti è stata chiusa.',
      'other': 'Il concorso è stato completato. La valutazione dei partecipanti è stata chiusa.',
    });
    return '$_temp0';
  }

  @override
  String activityConfigurationSaved(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Hai salvato la configurazione del concorso',
      'other': 'La configurazione del concorso è stata salvata',
    });
    return '$_temp0';
  }

  @override
  String get activityEmpty => 'Non è ancora successo nulla';

  @override
  String get activityFailed => 'Impossibile caricare l\'attività recente.';

  @override
  String get activityFilterAll => 'Tutto';

  @override
  String get activityFilterConfiguration => 'Configurazione';

  @override
  String get activityFilterContest => 'Concorso e piloti';

  @override
  String get activityFilterLabel => 'Mostra';

  @override
  String get activityFilterMatrix => 'Matrice';

  @override
  String get activityFilterPublication => 'Pubblicazione';

  @override
  String get activityFilterScores => 'Correzioni dei punteggi';

  @override
  String get activityHeading => 'Attività recente';

  @override
  String get activityLoading => 'Caricamento attività recente…';

  @override
  String activityLock(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Hai bloccato l\'amministrazione',
      'other': 'L\'amministrazione è stata bloccata',
    });
    return '$_temp0';
  }

  @override
  String activityMatrixDrawn(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Hai estratto la matrice',
      'other': 'La matrice è stata estratta',
    });
    return '$_temp0';
  }

  @override
  String activityOpenScoring(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Hai aperto la valutazione dei partecipanti',
      'other': 'La valutazione dei partecipanti è stata aperta',
    });
    return '$_temp0';
  }

  @override
  String get activityPageEmpty => 'Non è ancora successo nulla';

  @override
  String get activityPageEmptyFiltered => 'Nessuna attività di questo tipo';

  @override
  String get activityPageEmptyFilteredBody =>
      'Scegli un altro tipo o mostra tutto.';

  @override
  String get activityPageEnd => 'Questo è tutto';

  @override
  String get activityPageFailed => 'Impossibile caricare l\'attività';

  @override
  String get activityPageIncomplete =>
      'Impossibile caricare i risultati pubblicati, quindi le pubblicazioni potrebbero mancare in questo elenco.';

  @override
  String get activityPageIntro =>
      'Tutto ciò che i direttori del concorso hanno fatto, dal più recente al più vecchio. Gli orari sono nel fuso orario del concorso.';

  @override
  String get activityPageLoadMore => 'Carica altro';

  @override
  String get activityPageLoading => 'Caricamento attività…';

  @override
  String get activityPageMoreFailed =>
      'Impossibile caricare ulteriore attività.';

  @override
  String get activityPageNotFound => 'Questo concorso non è stato trovato';

  @override
  String get activityPageOffline =>
      'Sei offline. Vengono mostrati i dati caricati; Riprova funzionerà una volta che sarai di nuovo online.';

  @override
  String get activityPageShowEverything => 'Mostra tutto';

  @override
  String activityPilotReinstated(String actor, String pilot) {
    String _temp0 = intl.Intl.selectLogic(pilot, {
      'none': 'un pilota',
      'other': 'il pilota $pilot',
    });
    String _temp1 = intl.Intl.selectLogic(pilot, {
      'none': 'Un pilota',
      'other': 'Il pilota $pilot',
    });
    String _temp2 = intl.Intl.selectLogic(actor, {
      'you': 'Hai riammesso $_temp0',
      'other': '$_temp1 è stato riammesso',
    });
    return '$_temp2';
  }

  @override
  String activityPilotRetired(String actor, String pilot, int round) {
    String _temp0 = intl.Intl.selectLogic(pilot, {
      'none': 'un pilota',
      'other': 'il pilota $pilot',
    });
    String _temp1 = intl.Intl.selectLogic(pilot, {
      'none': 'Un pilota',
      'other': 'Il pilota $pilot',
    });
    String _temp2 = intl.Intl.selectLogic(actor, {
      'you': 'Hai ritirato $_temp0 dalla manche $round',
      'other': '$_temp1 è stato ritirato dalla manche $round',
    });
    return '$_temp2';
  }

  @override
  String activityPublication(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Hai aggiornato i risultati pubblicati',
      'other': 'I risultati pubblicati sono stati aggiornati',
    });
    return '$_temp0';
  }

  @override
  String get activityRetry => 'Riprova';

  @override
  String activityScoreCorrected(String actor, String pilot, int round) {
    String _temp0 = intl.Intl.selectLogic(pilot, {
      'none': 'un pilota',
      'other': 'il pilota $pilot',
    });
    String _temp1 = intl.Intl.selectLogic(pilot, {
      'none': 'un pilota',
      'other': 'il pilota $pilot',
    });
    String _temp2 = intl.Intl.selectLogic(actor, {
      'you': 'Hai corretto un punteggio per $_temp0 nella manche $round',
      'other': 'Un punteggio è stato corretto per $_temp1 nella manche $round',
    });
    return '$_temp2';
  }

  @override
  String activityUnlock(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Hai sbloccato l\'amministrazione',
      'other': 'L\'amministrazione è stata sbloccata',
    });
    return '$_temp0';
  }

  @override
  String get activityViewAll => 'Visualizza tutto';

  @override
  String get appearanceDescription =>
      'Scegli un aspetto chiaro o scuro, oppure segui il tuo dispositivo. Questo viene salvato su questo dispositivo per il tuo account e non viene condiviso con altri dispositivi.';

  @override
  String get appearanceHeading => 'Aspetto';

  @override
  String get cancelButton => 'Annulla';

  @override
  String get cardsAddTeam => 'Aggiungi una squadra';

  @override
  String get cardsAddTeamHint =>
      'Aggiungi i piloti di una squadra alla selezione';

  @override
  String get cardsAutomatic => 'Automatico';

  @override
  String cardsCardSemantics(String pilot) {
    return 'Scheda di punteggio, $pilot';
  }

  @override
  String get cardsClearShown => 'Deseleziona visualizzati';

  @override
  String get cardsFourPerPage => 'Quattro per pagina';

  @override
  String get cardsGroup => 'Schede';

  @override
  String get cardsHalfPage => 'Schede di mezza pagina';

  @override
  String get cardsIncludeRetired => 'Includi piloti ritirati';

  @override
  String get cardsIncludeRetiredHelp =>
      'I piloti ritirati sono contrassegnati come “Ritirati” sulle loro schede.';

  @override
  String cardsMarginLabel(String label) {
    return 'Margine $label';
  }

  @override
  String get cardsMarginStandard => 'Standard';

  @override
  String get cardsMarginStandardHelp => '6,35 mm (¼ in) dal bordo del foglio.';

  @override
  String get cardsMarginWide => 'Largo';

  @override
  String get cardsMarginWideHelp =>
      '10 mm dal bordo del foglio, per una stampante che ritaglia le schede.';

  @override
  String get cardsNoCards => 'Nessuna scheda';

  @override
  String cardsNoPilotMatches(String query) {
    return 'Nessun pilota corrisponde a “$query”.';
  }

  @override
  String get cardsNoPilotsYet => 'Nessun pilota in questo concorso al momento.';

  @override
  String get cardsNoRoundsInRange => 'Nessun giro nell\'intervallo.';

  @override
  String get cardsOptions => 'Opzioni';

  @override
  String cardsPageLabel(int page, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'schede',
      one: 'scheda',
    );
    return 'Pagina $page, $count $_temp0';
  }

  @override
  String cardsPilotCount(int count, int total) {
    return '$count di $total selezionati';
  }

  @override
  String get cardsPilotList => 'Elenco piloti';

  @override
  String get cardsPilotsHeading => 'Piloti';

  @override
  String get cardsPrefill => 'Precompilazione';

  @override
  String get cardsPrefillHelp =>
      'Stampa i punteggi già inseriti, in modo che i piloti possano verificarli.';

  @override
  String get cardsPrefillUnavailable =>
      'Non sono ancora stati inseriti punteggi.';

  @override
  String get cardsQrLabel => 'Codice QR, scansiona per inserire i punteggi';

  @override
  String get cardsQuarterPage => 'Schede di quarto di pagina';

  @override
  String get cardsRetired => 'Ritirato';

  @override
  String cardsRetiredLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'piloti sono',
      one: 'pilota è',
    );
    return '$count $_temp0 esclusi.';
  }

  @override
  String cardsRoundsFitFour(int rounds, int max) {
    return '$rounds giri rientrano in quattro per pagina (fino a $max con righe da 8 mm).';
  }

  @override
  String cardsRoundsHalfPage(int rounds, int max) {
    return '$rounds giri su schede di mezza pagina. Al massimo $max rientrano.';
  }

  @override
  String cardsRoundsNotFour(int rounds, int max) {
    return '$rounds giri non rientrano in quattro per pagina; in uso due. Quattro contiene al massimo $max.';
  }

  @override
  String get cardsRowsUnderEight => 'Le righe sarebbero inferiori a 8 mm';

  @override
  String get cardsScanToEnter => 'Scansiona per inserire i punteggi';

  @override
  String cardsScoresNotPrintedLead(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Punteggi non stampati per i turni $rounds.',
      one: 'Punteggi non stampati per il turno $rounds.',
    );
    return '$_temp0';
  }

  @override
  String get cardsScoresNotPrintedText =>
      'Lì conta un re-volo e non è stato possibile confermare quale volo conta (i risultati sono in corso di ricalcolo o non è stato possibile leggerli). Riapri il report tra poco; le schede vuote non sono interessate.';

  @override
  String get cardsSearchPilots => 'Cerca piloti';

  @override
  String get cardsSelectAll => 'Seleziona tutti';

  @override
  String get cardsSelectNone => 'Deseleziona tutti';

  @override
  String cardsSelectShown(int count) {
    return 'Seleziona $count visualizzati';
  }

  @override
  String cardsSummary(int cards, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: 'cards',
      one: 'scheda',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'pages',
      one: 'pagina',
    );
    return '$cards $_temp0 · $pages $_temp1';
  }

  @override
  String get cardsTooManyRounds => 'Troppi giri';

  @override
  String cardsTooManyRoundsMessage(int max) {
    return 'Questo concorso ha troppi giri per una scheda di punteggio. Una scheda di mezza pagina contiene al massimo $max giri con un\'altezza minima di riga di 8 mm.';
  }

  @override
  String get cardsTwoPerPage => 'Due per pagina';

  @override
  String get cardsUsingFourPerPage => 'In uso quattro per pagina';

  @override
  String get cardsUsingTwoPerPage => 'In uso due per pagina';

  @override
  String get commonClose => 'Chiudi';

  @override
  String get commonKeepOpen => 'Mantieni aperto';

  @override
  String get commonOk => 'OK';

  @override
  String get commonSave => 'Salva';

  @override
  String get commonUndo => 'Annulla';

  @override
  String get competitionImportCancelReading => 'Annulla';

  @override
  String competitionImportChosenCount(int count) {
    return '$count scelte';
  }

  @override
  String get competitionImportCompleted => 'Segna la gara come Completata';

  @override
  String get competitionImportConfirm => 'Importa';

  @override
  String get competitionImportContinue => 'Continua';

  @override
  String get competitionImportFailConfigInvalid =>
      'Le sue impostazioni non sono valide per le regole di punteggio.';

  @override
  String competitionImportFailDrawParticipant(String pilots) {
    return 'I piloti che hanno volato o sono stati sorteggiati non sono stati scelti nel passaggio dei piloti (numeri pilota GliderScore $pilots). Importa di nuovo e aggiungili.';
  }

  @override
  String get competitionImportFailNoAccount =>
      'Non c\'è un account per possedere la gara.';

  @override
  String get competitionImportFailNotImportable =>
      'Questa competizione non può essere importata.';

  @override
  String get competitionImportFailOther =>
      'Qualcosa è andato storto e nulla di questa competizione è stato conservato.';

  @override
  String get competitionImportFailProfileMissing =>
      'Un partecipante che hai scelto non è più nella tua lista.';

  @override
  String get competitionImportFailProfileUnavailable =>
      'Non sono disponibili regole di punteggio per questa classe.';

  @override
  String get competitionImportNothingImportable =>
      'Questo file non contiene competizioni che possono essere importate.';

  @override
  String competitionImportReading(String file) {
    return 'Lettura di $file…';
  }

  @override
  String get competitionImportReasonClassNotSupportedYet =>
      'Questa classe non viene ancora importata.';

  @override
  String get competitionImportReasonClassOutOfScope =>
      'Soar Score non supporta questa classe.';

  @override
  String get competitionImportReasonClassUnknown => 'Questa classe non è nota.';

  @override
  String get competitionImportReasonConfigInvalid =>
      'Le impostazioni di questa competizione non sono valide.';

  @override
  String get competitionImportReasonConfigMissing =>
      'Le impostazioni di questa competizione mancano nel file.';

  @override
  String get competitionImportReasonDateMissing =>
      'Questa competizione non ha una data.';

  @override
  String competitionImportReasonFlights(String detail) {
    return 'Alcuni punteggi non possono essere convertiti in punteggi Soar Score: $detail';
  }

  @override
  String get competitionImportReasonMoved =>
      'Un volo è stato spostato in un\'altra manche in GliderScore. I voli spostati non possono essere importati.';

  @override
  String get competitionImportReasonNoParticipants =>
      'Nessuno in questa competizione può essere importato.';

  @override
  String get competitionImportReasonNoScores =>
      'I punteggi di questa competizione non sono nel file.';

  @override
  String get competitionImportReasonOther =>
      'Questa competizione non può essere importata.';

  @override
  String get competitionImportReasonReflights =>
      'Questa competizione ha un rivolo che non copre un intero gruppo. Quelli non possono essere importati.';

  @override
  String get competitionImportReasonRounds =>
      'Le manche o i voli di questa competizione non sono in una forma che può essere importata.';

  @override
  String get competitionImportRefuseConfirm =>
      'La gara è stata modificata in Soar Score. Conferma la sostituzione e riprova.';

  @override
  String get competitionImportRefuseNotRestorable =>
      'La gara da sostituire non è stata creata da un\'importazione.';

  @override
  String competitionImportRowFlights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voli punteggiati',
      one: '1 volo punteggiato',
      zero: 'nessun volo punteggiato',
    );
    return '$_temp0';
  }

  @override
  String get competitionImportSelectNone => 'Deseleziona tutto';

  @override
  String get competitionImportSummaryCheck =>
      'Soar Score ricalcola ogni volo e lo confronta con il punteggio di GliderScore. Se uno differisce, nulla di quella competizione viene conservato.';

  @override
  String get competitionImportWarningDrops =>
      'Le manche scartate di questa competizione differiscono dalla regola FAI per la classe. La gara mantiene l\'impostazione di GliderScore.';

  @override
  String competitionImportWarningLanding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count valori di atterraggio non sono nella tabella degli atterraggi e sono stati esclusi.',
      one: '1 valore di atterraggio non è nella tabella degli atterraggi ed è stato escluso.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningReflights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count rivoli vengono importati come gruppi aggiuntivi dopo i gruppi regolari delle loro manche.',
      one: '1 rivolo viene importato come gruppo aggiuntivo dopo i gruppi regolari della sua manche.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningRestart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count voli hanno una riaccensione del motore che GliderScore non ha conteggiato. I loro punteggi sono conservati.',
      one: '1 volo ha una riaccensione del motore che GliderScore non ha conteggiato. Il suo punteggio è conservato.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningRetirement(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count piloti sono segnati come ritirati. La manche da cui si sono ritirati viene presa dal loro ultimo punteggio.',
      one: '1 pilota è segnato come ritirato. La manche da cui si è ritirato viene presa dal suo ultimo punteggio.',
    );
    return '$_temp0';
  }

  @override
  String get competitionImportWarningTeamNames =>
      'Le squadre sono nominate Squadra 1, Squadra 2 e così via, perché GliderScore non ha nomi di squadra. Puoi rinominarle in seguito.';

  @override
  String competitionImportWarningUnflown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count manche hanno voli senza punteggio.',
      one: '1 manche ha voli senza punteggio.',
    );
    return '$_temp0';
  }

  @override
  String get competitionImportWarningWorkingTime =>
      'GliderScore non registra un tempo di lavoro per questa classe. La gara usa il tempo di lavoro FAI di 9:00.';

  @override
  String competitionImportWarningZero(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count voli non hanno tempo, atterraggio o penalità e vengono importati come zeri.',
      one: '1 volo non ha tempo, atterraggio o penalità e viene importato come zero.',
    );
    return '$_temp0';
  }

  @override
  String get configActionClosing => 'Chiusura dell\'app';

  @override
  String get configActionLeaving => 'Uscita';

  @override
  String get configAdminLockedBody =>
      'La configurazione è in sola lettura mentre l\'amministrazione è bloccata. Sbloccala dal Workspace.';

  @override
  String get configAdminLockedTitle => 'Amministrazione bloccata';

  @override
  String configBarErrorItem(String label, String value) {
    return '$label: $value';
  }

  @override
  String configBarFixErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errori',
      one: '1 errore',
    );
    return 'Correggi $_temp0 per salvare';
  }

  @override
  String get configBarMatrixChip => 'Rende la matrice generata non aggiornata';

  @override
  String get configBarNoEffectChip =>
      'Nessun effetto sulla matrice o sui risultati';

  @override
  String get configBarRecalcChip => 'Ricalcola tutti i risultati';

  @override
  String get configBarRetry => 'Riprova';

  @override
  String get configBarSaveFailed => 'Impossibile salvare la configurazione';

  @override
  String configBarSaveFailedSub(String error) {
    return '$error Tutti i valori inseriti vengono mantenuti.';
  }

  @override
  String get configBarSaveShort => 'Salvataggio…';

  @override
  String get configBarSaving => 'Salvataggio configurazione…';

  @override
  String get configBarSavingLocked =>
      'La pagina è bloccata fino al completamento del salvataggio.';

  @override
  String get configBarSavingProgress => 'Salvataggio configurazione';

  @override
  String configBarSettingsNeedFixing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count impostazioni richiedono',
      one: '1 impostazione richiede',
    );
    return '$_temp0 correzione prima di poter salvare';
  }

  @override
  String configBarUnsaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifiche non salvate',
      one: '1 modifica non salvata',
    );
    return '$_temp0';
  }

  @override
  String get configBarUnsavedLabel => 'Modifiche non salvate';

  @override
  String get configBlockedTeamProtection =>
      'Non disponibile quando la protezione squadra è attiva. I gruppi seed sono formati in base al punteggio, quindi i compagni di squadra potrebbero dover volare insieme.';

  @override
  String get configChangeInWorkspace => 'Modifica in Workspace';

  @override
  String get configChangesDiscarded => 'Modifiche scartate.';

  @override
  String get configChipError => 'Errore';

  @override
  String get configChipHouseRule => 'Regola interna';

  @override
  String get configChipUnsaved => 'Non salvato';

  @override
  String get configCloseAndDiscard => 'Chiudi e scarta';

  @override
  String get configCompletedBody =>
      'La configurazione è in sola lettura. Restano solo le correzioni di punteggio, da effettuare nella pagina Punteggio.';

  @override
  String get configCompletedTitle => 'Gara completata';

  @override
  String configDefaultMatches(String label) {
    return 'Ogni opzione corrisponde al $label';
  }

  @override
  String get configDetailsSaved => 'Dettagli gara salvati.';

  @override
  String get configDiscardAndLeave => 'Scarta e vai';

  @override
  String get configDrawPurposeTasks =>
      'Come la pagina Matrice divide i piloti in gruppi, e il compito di ogni round.';

  @override
  String get configFixTurnOffTeamProtection => 'Disattiva protezione squadra';

  @override
  String get configFixedChip => 'Fisso';

  @override
  String configFixedChipSemantics(String reason) {
    return 'Fisso: $reason';
  }

  @override
  String get configGoToMatrix => 'Vai alla matrice';

  @override
  String get configGoToWorkspace => 'Vai a Workspace';

  @override
  String configHouseRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regole interne',
      one: '1 regola interna',
    );
    return '$_temp0';
  }

  @override
  String get configKeepEditing => 'Continua a modificare';

  @override
  String get configLandingChange => 'Modifica tabella';

  @override
  String get configLandingChoose => 'Scegli tabella';

  @override
  String get configLandingEntries => 'Voci';

  @override
  String configLandingEntriesCount(int count) {
    return '$count voci';
  }

  @override
  String configLandingEntriesLabel(String name) {
    return '$name voci';
  }

  @override
  String get configLandingHideEntries => 'Nascondi voci';

  @override
  String get configLandingKeyHeaderFeet => 'Distanza (ft)';

  @override
  String get configLandingKeyHeaderMeters => 'Distanza (m)';

  @override
  String get configLandingKeyHeaderPoints => 'Chiave atterraggio';

  @override
  String get configLandingNoEntries => 'Nessuna voce';

  @override
  String get configLandingNoTable =>
      'Nessuna tabella di atterraggio selezionata. I giudici non possono registrare i bonus di atterraggio finché non ne viene impostata una.';

  @override
  String get configLandingNone => 'Nessuna';

  @override
  String configLandingNotDefault(
    String defaultLabel,
    String name,
    String unit,
  ) {
    return 'Non è il $defaultLabel ($name). Nessun problema; qualsiasi tabella funziona per qualsiasi disciplina. L\'unità è $unit.';
  }

  @override
  String get configLandingOutdatesMatrix =>
      'Il salvataggio rende la matrice generata non aggiornata.';

  @override
  String get configLandingPointsRange => 'Intervallo punteggi';

  @override
  String configLandingPointsRangeValue(int low, int high) {
    return '$low–$high punti';
  }

  @override
  String configLandingSaved(String name) {
    return 'Salvato: $name';
  }

  @override
  String get configLandingShowEntries => 'Mostra voci';

  @override
  String get configLandingUnit => 'Unità';

  @override
  String configLeaveBody(
    int count,
    String changes,
    String sections,
    String action,
  ) {
    return 'Hai $count$changes non salvati in $sections. $action li scarta.';
  }

  @override
  String get configLeaveTitle => 'Vai senza salvare?';

  @override
  String get configLoadFailed => 'Impossibile caricare la configurazione.';

  @override
  String get configLoading => 'Caricamento configurazione';

  @override
  String get configMatrixReadiness => 'Prontezza matrice';

  @override
  String get configNotSavedBody =>
      'Questa gara non ha una configurazione salvata e la sua disciplina non può essere scelta in questa pagina. Ricrea la gara con la procedura guidata Nuova gara per impostarla.';

  @override
  String get configNotSavedTitle => 'Configurazione non ancora salvata';

  @override
  String configNoteCleared(String label, String saved) {
    return '$label ($saved) è nascosto e verrà cancellato al salvataggio.';
  }

  @override
  String configNoteDropOne(String round1) {
    return 'Scarta la manche peggiore dopo la manche $round1.';
  }

  @override
  String configNoteDropTwo(String round1, String round2) {
    return 'Scarta la manche peggiore dopo la manche $round1 e una seconda dopo la manche $round2.';
  }

  @override
  String get configNoteDropsChecked =>
      'Verificato rispetto alle manche generate nella pagina Matrice.';

  @override
  String configNoteDuration(String display, int seconds) {
    return 'Inserito come minuti:secondi. $display = $seconds s.';
  }

  @override
  String configNoteExample(String result, String mode) {
    return 'Esempio: 987.654 → $result$mode';
  }

  @override
  String configNoteHouseRule(String label, String official, String seconds) {
    return '$label: $official$seconds.';
  }

  @override
  String get configNoteMotorRestart =>
      'Una manche con riavvio motore non può essere scartata (Modalità riavvio motore: Consentito, non scartato).';

  @override
  String get configNoteNoDrops => 'Nessuna manche viene scartata.';

  @override
  String get configNoteNumbersFixed =>
      'I numeri assegnati al sorteggio non cambiano.';

  @override
  String get configNoteRecalculates =>
      'Il salvataggio ricalcola tutti i risultati.';

  @override
  String configNoteResetTo(String label) {
    return 'Ripristina a $label';
  }

  @override
  String get configNoteRounded => '(arrotondato)';

  @override
  String configNoteSaved(String value) {
    return 'Salvato: $value';
  }

  @override
  String get configNoteTeamProtectionSeeded =>
      'Non disponibile con Seeded Man on Man. I gruppi seed sono formati in base al punteggio, quindi i compagni di squadra potrebbero dover volare insieme.';

  @override
  String get configNoteTeamProtectionSize =>
      'I gruppi per manche, impostati nella pagina Matrice, devono essere almeno della dimensione della squadra più grande.';

  @override
  String get configNoteTruncated => '(troncato)';

  @override
  String get configNoteUseManOnMan => 'Usa Man on Man invece';

  @override
  String get configOpenLandings => 'Apri Atterraggi';

  @override
  String get configOpenParticipants => 'Apri Partecipanti';

  @override
  String get configParticipantsEditedThere =>
      'I partecipanti vengono modificati lì.';

  @override
  String configParticipantsMinPilotsNote(int count) {
    return 'Una matrice richiede almeno 2 piloti di punteggio. Questa gara ne ha $count.';
  }

  @override
  String get configParticipantsOther => 'Altri partecipanti';

  @override
  String get configParticipantsScoringPilots => 'Piloti di punteggio';

  @override
  String get configParticipantsTeams => 'Squadre';

  @override
  String get configSaveConfirm => 'Salva configurazione';

  @override
  String get configSaveMatrixHead =>
      'La matrice generata diventa non aggiornata';

  @override
  String configSaveMatrixRevision(int revision) {
    return ' (revisione $revision)';
  }

  @override
  String configSaveMatrixText(String names, String revision) {
    return '$names modificato. La matrice generata$revision non corrisponde più; rigenera le manche non punteggiate nella pagina Matrice.';
  }

  @override
  String configSaveOtherText(String names) {
    return 'Salvataggio anche di: $names. Nessun effetto sulla matrice o sui risultati.';
  }

  @override
  String get configSaveTitle => 'Salvare la configurazione?';

  @override
  String configSavedRevision(int revision, String warning) {
    return 'Configurazione salvata come revisione $revision.$warning';
  }

  @override
  String get configScoringStartedBody =>
      'Le impostazioni strutturali, le opzioni di disciplina e la tabella di atterraggio sono fisse. Le impostazioni di punteggio possono ancora cambiare; il loro salvataggio ricalcola tutti i risultati.';

  @override
  String get configScoringStartedTitle => 'Il punteggio è iniziato';

  @override
  String get configStateAdminLockedDetail =>
      'La configurazione, i partecipanti e la matrice sono in sola lettura.';

  @override
  String get configStateAdminUnlockedDetail =>
      'La gara può essere amministrata.';

  @override
  String get configStateScoringClosedDetail =>
      'I partecipanti non possono inviare i punteggi.';

  @override
  String get configStateScoringOpenDetail =>
      'I partecipanti possono inviare i punteggi.';

  @override
  String get configSummaryOnly => 'Solo riepilogo';

  @override
  String get configTasksChange => 'Modifica nella pagina Matrice';

  @override
  String get configTasksHelp =>
      'Ogni round si vola con un compito. I compiti si scelgono nella pagina Matrice.';

  @override
  String get configTasksNone => 'Nessun compito ancora scelto';

  @override
  String get configTasksTitle => 'Compiti dei round';

  @override
  String configUpdatedRevision(int revision) {
    return 'La revisione $revision è stata salvata da un altro dispositivo. Questa pagina mostra ora l\'ultima versione. Le tue modifiche non salvate vengono mantenute; controllale prima di salvare di nuovo.';
  }

  @override
  String get configUpdatedText =>
      'Questa gara è stata modificata da un altro dispositivo. Questa pagina mostra ora l\'ultima versione. Le tue modifiche non salvate vengono mantenute.';

  @override
  String get configUpdatedTitle => 'Configurazione aggiornata';

  @override
  String contestDateRange(String start, String end) {
    return 'da $start a $end';
  }

  @override
  String contestListCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count concorsi',
      one: '1 concorso',
    );
    return '$_temp0';
  }

  @override
  String get contestListHeading => 'Concorsi';

  @override
  String get contestParticipantsAddAfterDrawTitle =>
      'Aggiungere dopo il sorteggio?';

  @override
  String contestParticipantsAddBody(String name, String asRole) {
    return '$name verrà aggiunto alla gara$asRole.';
  }

  @override
  String contestParticipantsAddBodyLate(String name) {
    return 'Il sorteggio è già stato effettuato. $name verrà aggiunto alla gara. Posizionalo in un gruppo dalla pagina Matrice. È anche possibile un ricalcolo.';
  }

  @override
  String get contestParticipantsAddConfirm => 'Aggiungi partecipante';

  @override
  String contestParticipantsAddFailedRetry(String failure) {
    return '$failure Nulla è stato aggiunto. Riprovare non li aggiungerà due volte.';
  }

  @override
  String contestParticipantsAddFailedRoom(String failure) {
    return '$failure Nulla è stato aggiunto. Aggiungili di nuovo una volta modificati i gruppi.';
  }

  @override
  String contestParticipantsAddFailedTitle(String name) {
    return 'Impossibile aggiungere $name';
  }

  @override
  String get contestParticipantsAddRoleLabel => 'Ruolo';

  @override
  String contestParticipantsAddTitle(String name) {
    return 'Aggiungere $name?';
  }

  @override
  String get contestParticipantsChangeInConfiguration =>
      'Modifica in Configurazione.';

  @override
  String contestParticipantsChangeRoleBody(
    String roleName,
    String name,
    String verb,
    String classCleared,
  ) {
    return '$roleName è un ruolo non volante, quindi $name$verb righe di punteggio$classCleared.';
  }

  @override
  String get contestParticipantsChangeRoleConfirm => 'Cambia ruolo';

  @override
  String get contestParticipantsChangeRoleDrawNote =>
      'Le loro posizioni nel sorteggio verranno rimosse al salvataggio e il sorteggio dovrà essere rifatto.';

  @override
  String contestParticipantsChangeRoleTitle(String name, String roleName) {
    return 'Cambiare $name in $roleName?';
  }

  @override
  String get contestParticipantsChangeRoleUndoNote =>
      'Puoi ancora annullare questa operazione prima di salvare.';

  @override
  String contestParticipantsCountNonFlying(int count) {
    return ', $count non volanti';
  }

  @override
  String get contestParticipantsCountNone => 'Nessun partecipante';

  @override
  String contestParticipantsCountPilots(int count, String nonFlying) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piloti',
      one: '1 pilota',
    );
    return '$_temp0$nonFlying';
  }

  @override
  String get contestParticipantsDismiss => 'Ignora';

  @override
  String get contestParticipantsEachSaves =>
      'Ogni partecipante salva in modo indipendente.';

  @override
  String get contestParticipantsFewPilots =>
      'Con meno di 3 piloti, usa 1 gruppo per round.';

  @override
  String contestParticipantsFixRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe',
      one: '1 riga',
    );
    return 'Correggi $_temp0 prima di salvare.';
  }

  @override
  String get contestParticipantsLockedText =>
      'Ruolo, classe e team alimentano la matrice, quindi sono disattivati mentre bloccato. L\'aggiunta e la rimozione di persone sono anch\'esse disattivate.';

  @override
  String get contestParticipantsLockedTitle =>
      'L\'amministrazione è bloccata. Sblocca per modificare.';

  @override
  String get contestParticipantsMinPilots =>
      'Aggiungi almeno 2 piloti con punteggio prima del sorteggio.';

  @override
  String contestParticipantsMissingClass(String name) {
    return '$name: inserisci una classe';
  }

  @override
  String get contestParticipantsMissingClassText =>
      'I risultati sono raggruppati per classe. Questo non impedisce di salvare, sorteggiare o punteggiare.';

  @override
  String contestParticipantsMissingClassTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partecipanti hanno',
      one: '1 partecipante ha',
    );
    return '$_temp0 nessuna classe';
  }

  @override
  String get contestParticipantsNoChanges => 'Nessuna modifica da salvare.';

  @override
  String contestParticipantsNotPlacedEverywhere(String name) {
    return '$name non è in ogni round';
  }

  @override
  String get contestParticipantsNotRemoved => 'Non rimosso';

  @override
  String get contestParticipantsOpenMatrix => 'Apri Matrice';

  @override
  String get contestParticipantsOpenScoring => 'Apri Punteggi';

  @override
  String get contestParticipantsOptionClasses => 'classi';

  @override
  String get contestParticipantsOptionPilotModels => 'modelli pilota';

  @override
  String get contestParticipantsOptionPilotNumbers => 'numeri pilota';

  @override
  String get contestParticipantsOptionRoles => 'ruoli';

  @override
  String get contestParticipantsOptionTeams => 'team';

  @override
  String get contestParticipantsOptionsNone =>
      'Nessuna opzione partecipante è attiva.';

  @override
  String contestParticipantsOptionsOn(String options, String verb) {
    return '$options$verb attivi.';
  }

  @override
  String contestParticipantsPartialRemoved(int removed, int total) {
    return '$removed di $total rimossi';
  }

  @override
  String get contestParticipantsPlaceAllRounds => 'Posiziona in tutti i round';

  @override
  String get contestParticipantsPlaceFromMatrix =>
      'Posizionalo in quei round dalla pagina Matrice.';

  @override
  String contestParticipantsPlacedEverywhere(String name) {
    return '$name è in ogni round';
  }

  @override
  String contestParticipantsPlacedInRounds(
    String name,
    int count,
    String roundWord,
  ) {
    return '$name è stato aggiunto all\'ultimo gruppo che poteva accoglierlo $count$roundWord.';
  }

  @override
  String get contestParticipantsReadOnlyText =>
      'Questa gara è completata. I partecipanti non possono essere modificati.';

  @override
  String contestParticipantsRecalculatedText(String names) {
    return '$names modificato. Tutti i risultati verranno ricalcolati.';
  }

  @override
  String get contestParticipantsRecalculatedTitle =>
      'I risultati vengono ricalcolati';

  @override
  String get contestParticipantsRedoDraw => 'Rifai il sorteggio';

  @override
  String contestParticipantsRedoDrawText(
    String names,
    String wasWere,
    String hasHave,
  ) {
    return '$names$wasWere nel sorteggio e $hasHave punteggi, quindi i loro posti sono stati rimossi. I gruppi non sono bilanciati per i piloti rimasti finché la matrice non viene di nuovo estratta.';
  }

  @override
  String get contestParticipantsRedoDrawTitle =>
      'Il sorteggio deve essere rifatto';

  @override
  String contestParticipantsRedrawBody(String name) {
    return 'Non sono stati inseriti punteggi, quindi la matrice può essere ricalcolata per includere $name in modo equo. Oppure mantieni la matrice così com\'è: $name verrà quindi aggiunto all\'ultimo gruppo di ogni round, nel rispetto delle dimensioni dei gruppi e della protezione dei team della gara.';
  }

  @override
  String get contestParticipantsRedrawDo => 'Ricalcola';

  @override
  String get contestParticipantsRedrawKeep => 'Mantieni la matrice';

  @override
  String contestParticipantsRedrawTitle(String name) {
    return 'Ricalcolare la matrice con $name?';
  }

  @override
  String get contestParticipantsRefresh => 'Aggiorna';

  @override
  String contestParticipantsRefused(String name, String reason) {
    return '$name non è stato: $reason';
  }

  @override
  String contestParticipantsRemoveBody(String contestName) {
    return 'Questo li rimuove solo da $contestName. I loro profili salvati rimarranno e potrai aggiungerli di nuovo in seguito.';
  }

  @override
  String contestParticipantsRemoveButton(int count) {
    return 'Rimuovi $count';
  }

  @override
  String contestParticipantsRemoveInDraw(String names, String verb) {
    return '$names$verb nel sorteggio. Anche i loro posti vengono rimossi e il sorteggio dovrà essere rifatto.';
  }

  @override
  String contestParticipantsRemoveTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persone',
      one: '1 persona',
    );
    return 'Rimuovere $_temp0 da questa gara?';
  }

  @override
  String contestParticipantsRemovedFrom(String names, String verb) {
    return '$names$verb rimossi da questa gara.';
  }

  @override
  String get contestParticipantsRetireNote =>
      'Per rimuovere un pilota con punteggi dai risultati, ritiralo in Punteggi.';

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
    return 'Round $numbers';
  }

  @override
  String get contestParticipantsRowsLocked =>
      'Le righe sono bloccate fino al completamento.';

  @override
  String get contestParticipantsSaveChanges => 'Salva modifiche';

  @override
  String get contestParticipantsSaveDiscard => 'Scarta modifiche';

  @override
  String contestParticipantsSavedSummary(int saved, int failed) {
    return '$saved salvati. $failed non salvati. I loro valori digitati vengono mantenuti.';
  }

  @override
  String get contestParticipantsSavingProgress => 'Salvataggio partecipanti';

  @override
  String contestParticipantsSavingRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partecipanti',
      one: '1 partecipante',
    );
    return 'Salvataggio di $_temp0…';
  }

  @override
  String get contestParticipantsSavingShort => 'Salvataggio…';

  @override
  String get contestParticipantsShowRow => 'Mostra riga';

  @override
  String get contestParticipantsStaleTitle =>
      'Qualcuno ha modificato questo partecipante. Aggiorna per continuare.';

  @override
  String get contestParticipantsTryAgain => 'Riprova';

  @override
  String get contestParticipantsUnlock => 'Sblocca';

  @override
  String get contestParticipantsUnplacedText =>
      'Posizionalo nell\'ultimo gruppo di ogni round o posizionalo dalla pagina Matrice. È anche possibile un ricalcolo.';

  @override
  String contestParticipantsUnplacedTitle(String names, String isnt) {
    return '$names$isnt ancora posizionati';
  }

  @override
  String contestParticipantsUnsavedChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partecipanti',
      one: '1 partecipante',
    );
    return 'Modifiche non salvate a $_temp0';
  }

  @override
  String contestParticipantsZeroedRounds(
    String rounds,
    String wasWere,
    String where,
  ) {
    return '$rounds$wasWere già punteggiati, quindi hanno ricevuto uno zero $where. Correggi i punteggi in Punteggio se necessario.';
  }

  @override
  String get contestsEmpty => 'Nessun concorso al momento.';

  @override
  String get contestsLoadFailed => 'Impossibile caricare i concorsi.';

  @override
  String get contestsLoading => 'Caricamento dei concorsi';

  @override
  String get continueConfigurationLabel => 'Continua configurazione';

  @override
  String get createContestLabel => 'Crea gara';

  @override
  String get delistDialogBody =>
      'La rimozione dall\'elenco rimuove la pubblicazione dalla vista pubblica. Un amministratore di sistema approva o rifiuta la richiesta e puoi ritirarla mentre è in sospeso. Nulla nella gara diventa di sola lettura mentre una richiesta è in sospeso.';

  @override
  String get delistDialogConfirm => 'Richiedi rimozione dall\'elenco';

  @override
  String get delistDialogReasonLabel => 'Motivo (facoltativo)';

  @override
  String get delistDialogTitle => 'Richiedere rimozione dall\'elenco?';

  @override
  String directoryCopyFailed(String name) {
    return 'Impossibile aggiungere $name dall\'elenco. Riprova.';
  }

  @override
  String get directoryKeepMyDetails => 'Mantieni i miei dettagli';

  @override
  String directoryListedNotice(String name) {
    return '$name è elencato nell\'elenco dei piloti';
  }

  @override
  String get directoryUpdateBannerTitle =>
      'Dettagli più recenti nell\'elenco dei piloti';

  @override
  String directoryUpdateNotice(String name) {
    return '$name ha dettagli più recenti nell\'elenco dei piloti';
  }

  @override
  String get directoryUsePilotDetails => 'Usa i dettagli del pilota';

  @override
  String directoryUsePilotDetailsOf(String name) {
    return 'Usa i dettagli di $name';
  }

  @override
  String get discardRecoveryConfirm => 'Annulla inserimento e annulla';

  @override
  String get discardRecoveryFailed =>
      'Non è stato possibile richiedere l\'annullamento. Aggiorna e riprova.';

  @override
  String get discardRecoveryMessage =>
      'Un inserimento di punteggio incompleto sta impedendo l\'annullamento di questo punteggio. Annullare quell\'inserimento e annullare il punteggio? Se il resto dell\'inserimento arriva più tardi, verrà registrato come un conflitto.';

  @override
  String get discardRecoveryQueued => 'Richiesta di annullamento in coda.';

  @override
  String get discardRecoveryTitle => 'Inserimento di punteggio incompleto';

  @override
  String get discardedScoreWriteExplanation =>
      'Questa voce è arrivata dopo che il punteggio era stato annullato. Mantieni lo stato accettato per preservare l\'annullamento. Se è necessario un punteggio, inseriscilo nella pagina di valutazione.';

  @override
  String get drawCancelButton => 'Annulla estrazione';

  @override
  String get drawCancelFailed =>
      'L\'annullamento non ha potuto raggiungere il server. L\'estrazione è ancora in corso. Riprova con Annulla.';

  @override
  String get drawCancelled => 'Estrazione annullata. Nulla è stato modificato.';

  @override
  String get drawCancelling => 'Annullamento…';

  @override
  String drawProgress(int percent, int seed, int seedCount) {
    return 'Estrazione della matrice: $percent% (seme $seed di $seedCount)';
  }

  @override
  String get drawProgressStarting => 'Avvio dell\'estrazione…';

  @override
  String get drawRunningNote =>
      'Puoi annullare l\'estrazione. Nulla cambia finché non termina.';

  @override
  String get editorDirectoryRetry => 'Riprova';

  @override
  String get editorDirectoryUnavailable =>
      'Il matching remoto non è attualmente disponibile';

  @override
  String get editorDirectoryUnavailableBody =>
      'Sono stati verificati solo i tuoi profili locali. Il salvataggio non è influenzato.';

  @override
  String get exportContestButton => 'Esporta…';

  @override
  String get exportDialogDescription =>
      'Salva l\'intera gara in un file .rcsoar, per il supporto o come backup. Nulla viene inviato da nessuna parte.';

  @override
  String exportDialogTitle(String name) {
    return 'Esporta $name';
  }

  @override
  String get exportFailed => 'La gara non può essere esportata.';

  @override
  String exportFailedWithReason(String reason) {
    return 'La gara non può essere esportata. $reason';
  }

  @override
  String exportFileSaveFailed(String reason) {
    return 'La gara non può essere salvata in un file. $reason';
  }

  @override
  String get exportForSupportSubtitle =>
      'Per trovare un problema. Il file conserva gli indirizzi email e tutti gli altri dati della gara e include il registro dell\'app e i dettagli di questa installazione.';

  @override
  String get exportForSupportTitle => 'Esporta per il supporto';

  @override
  String get exportNotice =>
      'Il file non è crittografato. Chiunque lo possiede può leggere la gara. Inviarlo solo a persone di cui ti fidi.';

  @override
  String get exportRedactionSubtitle =>
      'Disattiva questa opzione per un backup completo. Nomi, club e punteggi vengono comunque conservati.';

  @override
  String get exportRedactionTitle => 'Rimuovi gli indirizzi email';

  @override
  String get exportSaveButton => 'Salva file…';

  @override
  String exportSaved(String name) {
    return 'Salvato $name';
  }

  @override
  String f3kTaskDescriptionA(String time) {
    return 'Numero di lanci libero in $time. Conta solo l’ultimo tentativo, fino a 5:00. Ogni nuovo lancio annulla il tempo precedente.';
  }

  @override
  String f3kTaskDescriptionB(String time, String max) {
    return 'Numero di lanci libero in $time. Contano solo gli ultimi due tentativi, fino a $max ciascuno.';
  }

  @override
  String f3kTaskDescriptionC(String launches) {
    return 'Tutto il gruppo lancia insieme, $launches volte. Ogni lancio deve avvenire entro 3 secondi dall’inizio del segnale; un lancio anticipato o in ritardo vale zero. Contano tutti i tentativi, fino a 3:00.';
  }

  @override
  String get f3kTaskDescriptionD =>
      'Due lanci in 10:00. Contano entrambi i tentativi, fino a 5:00 ciascuno.';

  @override
  String f3kTaskDescriptionE(String time) {
    return 'Prima del lancio si dichiara un tempo obiettivo. Se viene raggiunto, vale il tempo obiettivo e si può dichiarare il successivo; un obiettivo mancato va ritentato e non si può cambiare. Contano fino a tre obiettivi in $time. L’ultima dichiarazione può essere «fine del tempo di lavoro»: un solo lancio, che vale il tempo volato se il modello è ancora in volo alla fine.';
  }

  @override
  String get f3kTaskDescriptionF =>
      'Fino a sei lanci in 10:00. Contano i tre tentativi più lunghi, fino a 3:00 ciascuno.';

  @override
  String get f3kTaskDescriptionG =>
      'Numero di lanci libero in 10:00. Contano i cinque tentativi più lunghi, fino a 2:00 ciascuno.';

  @override
  String get f3kTaskDescriptionH =>
      'Numero di lanci libero in 10:00, in qualsiasi ordine. Contano i quattro tentativi più lunghi: il più lungo fino a 4:00, il successivo fino a 3:00, poi 2:00 e 1:00.';

  @override
  String get f3kTaskDescriptionI =>
      'Numero di lanci libero in 10:00. Contano i tre tentativi più lunghi, fino a 3:20 ciascuno.';

  @override
  String get f3kTaskDescriptionJ =>
      'Numero di lanci libero in 10:00. Contano solo gli ultimi tre tentativi, fino a 3:00 ciascuno.';

  @override
  String get f3kTaskDescriptionK =>
      'Cinque lanci in 10:00, con obiettivi di 1:00, 1:30, 2:00, 2:30 e 3:00 in quest’ordine. Ogni tentativo vale il tempo volato, fino al suo obiettivo. Non è necessario raggiungere l’obiettivo.';

  @override
  String f3kTaskDescriptionL(String time, String max) {
    return 'Un lancio in $time. Conta fino a $max.';
  }

  @override
  String get f3kTaskDescriptionM =>
      'Tre lanci in 15:00, con obiettivi di 3:00, 5:00 e 7:00 in quest’ordine. Ogni tentativo vale il tempo volato, fino al suo obiettivo. Non è necessario raggiungere l’obiettivo.';

  @override
  String get f3kTaskDescriptionN =>
      'Numero di lanci libero in 10:00. Conta solo il tentativo più lungo, fino a 9:59.';

  @override
  String get f3kTaskNameA => 'Ultimo volo';

  @override
  String get f3kTaskNameB => 'Ultimi due voli';

  @override
  String get f3kTaskNameC => 'All up, last down';

  @override
  String get f3kTaskNameD => 'Due voli';

  @override
  String get f3kTaskNameE => 'Poker';

  @override
  String get f3kTaskNameF => 'I tre più lunghi su sei';

  @override
  String get f3kTaskNameG => 'I cinque voli più lunghi';

  @override
  String get f3kTaskNameH => 'Uno, due, tre, quattro';

  @override
  String get f3kTaskNameI => 'I tre voli più lunghi';

  @override
  String get f3kTaskNameJ => 'Ultimi tre voli';

  @override
  String get f3kTaskNameK => 'Scala grande';

  @override
  String get f3kTaskNameL => 'Un volo';

  @override
  String get f3kTaskNameM => 'Scala enorme';

  @override
  String get f3kTaskNameN => 'Miglior volo';

  @override
  String get fileOperationRetryHint => 'Scegli un\'altra posizione e riprova.';

  @override
  String get importButton => 'Importa gara…';

  @override
  String get importConfirmButton => 'Importa';

  @override
  String importDialogTitle(String name) {
    return 'Importa $name';
  }

  @override
  String get importDoneEditable => 'Importata come copia modificabile.';

  @override
  String get importDoneInspection =>
      'Importata come copia locale. Non è sincronizzata.';

  @override
  String importFailed(String reason) {
    return 'La gara non è stata importata. $reason';
  }

  @override
  String importFileRefused(String name, String reason) {
    return '$name non può essere importato. $reason';
  }

  @override
  String get importModeEditableNotice =>
      'Di proprietà dell\'account in uso, come una gara creata qui. L\'installazione originale potrebbe ancora eseguire la gara finché non viene spostata qui, e la sincronizzazione può essere rifiutata fino ad allora.';

  @override
  String get importModeEditableTitle => 'Importa come copia modificabile';

  @override
  String get importModeInspectionNotice =>
      'Conservato solo su questo computer. Nulla di ciò che fai con esso viene inviato al servizio, indipendentemente da chi è effettuato l\'accesso.';

  @override
  String get importModeInspectionTitle =>
      'Apri come copia locale per ispezione';

  @override
  String importOpenFailed(String reason) {
    return 'Il file non può essere aperto. $reason';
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
      other: '$participants partecipanti',
      one: '1 partecipante',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds manche',
      one: '1 manche',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores punteggi',
      one: '1 punteggio',
    );
    return 'Esportato $exportedAt. $_temp0, $_temp1, $_temp2. Gli indirizzi email sono inclusi.';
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
      other: '$participants partecipanti',
      one: '1 partecipante',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds manche',
      one: '1 manche',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores punteggi',
      one: '1 punteggio',
    );
    return 'Esportato $exportedAt da $source. $_temp0, $_temp1, $_temp2. Gli indirizzi email sono inclusi.';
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
      other: '$participants partecipanti',
      one: '1 partecipante',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds manche',
      one: '1 manche',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores punteggi',
      one: '1 punteggio',
    );
    return 'Esportato $exportedAt. $_temp0, $_temp1, $_temp2. Gli indirizzi email sono stati rimossi.';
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
      other: '$participants partecipanti',
      one: '1 partecipante',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds manche',
      one: '1 manche',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores punteggi',
      one: '1 punteggio',
    );
    return 'Esportato $exportedAt da $source. $_temp0, $_temp1, $_temp2. Gli indirizzi email sono stati rimossi.';
  }

  @override
  String get importWizardAdjustClasses =>
      'Le classi dei piloti non vengono importate, perché le classi sono disattivate nella competizione.';

  @override
  String get importWizardAdjustDropInvalid =>
      'Un\'impostazione per le manche eliminate non corrisponde a un numero di manche valido ed è ignorata.';

  @override
  String get importWizardAdjustDrops =>
      'Vengono conservate solo le prime due impostazioni per le manche eliminate.';

  @override
  String get importWizardAdjustLanes =>
      'Le corsie vengono assegnate in modo casuale, perché Soar Score non ha un numero di corsie.';

  @override
  String get importWizardAdjustLock =>
      'Il blocco punteggio di GliderScore non viene importato.';

  @override
  String get importWizardAdjustModels =>
      'I nomi dei modelli non vengono importati, perché i modelli sono disattivati nella competizione.';

  @override
  String get importWizardAdjustMotorRestart =>
      'La regola per il riavvio del motore non è impostata nel file, quindi viene usata quella predefinita.';

  @override
  String get importWizardAdjustName =>
      'La competizione non ha un nome, quindi viene usato un segnaposto.';

  @override
  String get importWizardAdjustOmitTeam =>
      'Escludere i piloti singoli dal punteggio di squadra non è supportato e non viene importato.';

  @override
  String importWizardAdjustOther(String setting) {
    return 'Un\'altra impostazione è stata regolata ($setting).';
  }

  @override
  String importWizardAdjustOutOfRange(String setting) {
    return 'Un\'impostazione è fuori dai limiti consentiti da Soar Score, quindi viene usata quella predefinita ($setting).';
  }

  @override
  String get importWizardAdjustPrelim =>
      'Il suo collegamento a una competizione preliminare non viene importato.';

  @override
  String get importWizardAdjustRoleComposite =>
      'I partecipanti con un ruolo combinato vengono importati come piloti.';

  @override
  String get importWizardAdjustRoleConflict =>
      'Un ruolo e l\'impostazione del pilota non coincidevano, quindi viene usata l\'impostazione del pilota.';

  @override
  String get importWizardAdjustRoleUnknown =>
      'Un ruolo sconosciuto è stato sostituito.';

  @override
  String get importWizardAdjustRolesOff =>
      'I ruoli sono impostati anche se la competizione li ha disattivati.';

  @override
  String importWizardAdjustRounded(String setting) {
    return 'Un\'impostazione è stata arrotondata a un numero intero ($setting).';
  }

  @override
  String get importWizardAdjustStartNumber =>
      'Un numero di partenza è stato usato due volte, quindi il partecipante successivo ne riceve uno nuovo.';

  @override
  String get importWizardAdjustTeamCount =>
      'Il numero di piloti conteggiati per una squadra non era impostato, quindi viene usato 1.';

  @override
  String get importWizardAdjustTeamIgnored =>
      'I numeri di squadra vengono ignorati, perché le squadre sono disattivate nella competizione.';

  @override
  String get importWizardAdjustments => 'Adattamenti applicati';

  @override
  String get importWizardAllDropped =>
      'Ogni competizione che hai scelto richiede un pilota escluso.';

  @override
  String get importWizardAllScored =>
      'Ogni manche volata ha un punteggio in GliderScore.';

  @override
  String get importWizardBusy =>
      'Importazione in corso. Puoi uscire al termine.';

  @override
  String get importWizardChangeDraw => 'sorteggio modificato';

  @override
  String get importWizardChangeParticipants => 'partecipanti modificati';

  @override
  String importWizardChangeScores(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count punteggi inseriti',
      one: '1 punteggio inserito',
    );
    return '$_temp0';
  }

  @override
  String get importWizardChangeSettings => 'impostazioni modificate';

  @override
  String get importWizardChangedBody =>
      'Rivedi di nuovo i piloti, così l\'importazione usa il tuo elenco attuale. Non è stato scritto nulla.';

  @override
  String get importWizardChangedReason => 'Prima rivedi di nuovo i piloti.';

  @override
  String importWizardChangedSince(String changes) {
    return 'Modificato in Soar Score da allora: $changes. L\'importazione le sostituisce.';
  }

  @override
  String get importWizardChangedTitle =>
      'Il tuo elenco partecipanti è cambiato durante la revisione';

  @override
  String importWizardChoiceLabel(String name) {
    return 'Cosa fare con $name';
  }

  @override
  String get importWizardChoiceOther => 'Un\'altra persona…';

  @override
  String importWizardChooseCompetition(String name) {
    return 'Importa $name';
  }

  @override
  String get importWizardChooseDifferent => 'Scegli un file diverso…';

  @override
  String get importWizardChooseOne => 'Scegli almeno una competizione.';

  @override
  String get importWizardClose => 'Chiudi';

  @override
  String get importWizardColumnCompetition => 'Competizione';

  @override
  String get importWizardColumnFlights => 'Voli punteggiati';

  @override
  String get importWizardColumnPilots => 'Piloti';

  @override
  String get importWizardColumnResult => 'Risultato';

  @override
  String importWizardCompared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Verificato rispetto a GliderScore: tutti i $count voli punteggiati corrispondono.',
      one: 'Verificato rispetto a GliderScore: il suo 1 volo punteggiato corrisponde.',
      zero: 'Niente da confrontare: non ha voli punteggiati.',
    );
    return '$_temp0';
  }

  @override
  String importWizardComparedDiffer(int count, int total) {
    return 'Confrontato con GliderScore: $count voli punteggiati su $total sono diversi.';
  }

  @override
  String importWizardCompetitionTotal(int count, String file) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count competizioni in $file',
      one: '1 competizione in $file',
    );
    return '$_temp0';
  }

  @override
  String get importWizardCompletedOff =>
      'Se lasci deselezionato, resta In corso così puoi continuare ad assegnare punteggi.';

  @override
  String get importWizardCompletedOn =>
      'Completata blocca le manche e annulla quelle che non sono state volate.';

  @override
  String get importWizardConfirmReason =>
      'Seleziona la conferma per importare.';

  @override
  String importWizardConfirmText(String contests, String changes) {
    return 'Capisco che questo sostituisce $contests e scarta le modifiche apportate da allora: $changes.';
  }

  @override
  String get importWizardConfirmTitle =>
      'Le modifiche apportate in Soar Score andranno perdute';

  @override
  String get importWizardCountryBlank =>
      'Il paese non è riconosciuto, quindi viene lasciato vuoto. Puoi impostarlo in seguito.';

  @override
  String importWizardDiscards(String changes) {
    return 'Scarta le modifiche apportate in Soar Score dall\'ultima importazione: $changes.';
  }

  @override
  String get importWizardDoneAll =>
      'Tutto ciò che hai scelto è stato importato e salvato in questo computer. Viene sincronizzato con il tuo account quando hai effettuato l\'accesso.';

  @override
  String importWizardDoneFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importazione completata con $count errori',
      one: 'Importazione completata con 1 errore',
    );
    return '$_temp0';
  }

  @override
  String importWizardDoneFailedBody(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Non sono state importate e nulla di esse è stato conservato: $names.',
      one: '$names non è stata importata e nulla di essa è stato conservato.',
    );
    return '$_temp0';
  }

  @override
  String importWizardDoneOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Le altre $count competizioni sono state importate e restano importate.',
      one: 'L\'altra competizione è stata importata e resta importata.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardDonePilots => 'Piloti importati';

  @override
  String importWizardDonePilotsBody(int added, int updated) {
    return '$added aggiunti e $updated aggiornati nel tuo elenco partecipanti. L\'elenco viene sincronizzato con il tuo account quando hai effettuato l\'accesso.';
  }

  @override
  String get importWizardDoneSome =>
      'Ciò che è stato importato è salvato in questo computer e viene sincronizzato con il tuo account quando hai effettuato l\'accesso. Il resto è spiegato di seguito.';

  @override
  String get importWizardDoneTitle => 'Importazione completata';

  @override
  String importWizardDotCaption(
    int step,
    int total,
    String title,
    String status,
  ) {
    return 'Passo $step di $total · $title · $status';
  }

  @override
  String importWizardDrawnIn(String competitions) {
    return 'Sorteggiato in $competitions';
  }

  @override
  String importWizardDroppedLine(String competition, String pilots) {
    return '$competition: $pilots esclusi.';
  }

  @override
  String importWizardDroppedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count competizioni non verranno importate',
      one: '1 competizione non verrà importata',
    );
    return '$_temp0';
  }

  @override
  String get importWizardEach => 'Competizione per competizione';

  @override
  String get importWizardEmptyBody =>
      'Crea una gara, o importa le competizioni concluse da GliderScore per confrontare Soar Score con i risultati che conosci già.';

  @override
  String get importWizardEmptyHint =>
      'Legge un file .mdb di GliderScore in questo computer. Il file non viene mai modificato.';

  @override
  String importWizardErrorDetail(String error) {
    return 'Dettagli: $error';
  }

  @override
  String get importWizardFactAdded => 'Piloti aggiunti';

  @override
  String get importWizardFactClass => 'Classe';

  @override
  String get importWizardFactContest => 'Gara';

  @override
  String get importWizardFactDate => 'Data';

  @override
  String get importWizardFactInFile => 'Nel file';

  @override
  String get importWizardFactLocalBody =>
      'Il file viene letto su questo computer e non viene mai inviato da nessuna parte. Ciò che importi viene sincronizzato con il tuo account quando hai effettuato l\'accesso.';

  @override
  String get importWizardFactLocalTitle => 'Il file resta qui';

  @override
  String get importWizardFactParticipants => 'Partecipanti';

  @override
  String get importWizardFactPilotsBody =>
      'Controlli ogni pilota prima che il tuo elenco venga modificato. I nomi non vengono mai modificati.';

  @override
  String get importWizardFactPilotsTitle => 'Decidi tu';

  @override
  String get importWizardFactReadBody =>
      'Soar Score non modifica mai il tuo file GliderScore.';

  @override
  String get importWizardFactReadTitle => 'Sola lettura';

  @override
  String get importWizardFactStatus => 'Stato';

  @override
  String get importWizardFactUpdated => 'Piloti aggiornati';

  @override
  String get importWizardFactWholeBody =>
      'Ogni competizione viene importata completamente, oppure non viene importata affatto.';

  @override
  String get importWizardFactWholeTitle => 'Tutto o niente';

  @override
  String get importWizardFactsTitle => 'Cosa succede al tuo file';

  @override
  String importWizardFileCompetitions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count competizioni',
      one: '1 competizione',
    );
    return '$_temp0';
  }

  @override
  String get importWizardFileErrorBody =>
      'Potrebbe non essere un database GliderScore, oppure potrebbe essere danneggiato o aperto in GliderScore. GliderScore conserva le competizioni in un file con estensione .mdb. Chiudi GliderScore e riprova. Non è stato scritto nulla.';

  @override
  String importWizardFileErrorCard(String file) {
    return 'Impossibile leggere $file';
  }

  @override
  String get importWizardFileErrorNoName => 'Impossibile aprire un file';

  @override
  String importWizardFileErrorTitle(String file) {
    return 'Impossibile leggere «$file»';
  }

  @override
  String importWizardFilePilots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piloti',
      one: '1 pilota',
    );
    return '$_temp0';
  }

  @override
  String importWizardFileReadAt(String time) {
    return 'letto alle $time';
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
    return 'Tutte ($count)';
  }

  @override
  String importWizardFilterBefore(int count) {
    return 'Già importate ($count)';
  }

  @override
  String importWizardFilterCant(int count) {
    return 'Non importabili ($count)';
  }

  @override
  String get importWizardFilterLabel => 'Mostra competizioni';

  @override
  String importWizardFilterReady(int count) {
    return 'Pronte ($count)';
  }

  @override
  String get importWizardFinish => 'Termina';

  @override
  String get importWizardFinished =>
      'Importazione completata. Le tue gare sono elencate qui.';

  @override
  String get importWizardFinishedPilots =>
      'Importazione completata. I tuoi partecipanti sono elencati qui.';

  @override
  String importWizardFlewIn(String competitions) {
    return 'Ha volato in $competitions';
  }

  @override
  String importWizardFooterNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuove gare',
      one: '1 nuova gara',
    );
    return '$_temp0';
  }

  @override
  String importWizardFooterReplace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sostituiscono gare',
      one: '1 sostituisce una gara',
    );
    return '$_temp0';
  }

  @override
  String importWizardFooterUnchanged(int count) {
    return '$count invariata';
  }

  @override
  String importWizardGlossary(String competition, String contest) {
    return '$competition indica ciò che si trova in GliderScore. $contest indica ciò che Soar Score ne crea. Ogni competizione che scegli diventa una gara.';
  }

  @override
  String get importWizardGroupBefore => 'Già importate';

  @override
  String get importWizardGroupBeforeHint =>
      'Importare di nuovo sostituisce quella gara al suo posto. Mantiene la sua posizione nel tuo elenco.';

  @override
  String get importWizardGroupCant => 'Non importabili';

  @override
  String get importWizardGroupCantHint =>
      'Queste restano in GliderScore. Il motivo è indicato per ciascuna.';

  @override
  String get importWizardGroupReady => 'Pronte per l\'importazione';

  @override
  String get importWizardGroupReadyHint =>
      'Ciascuna che selezioni diventa una nuova gara nel tuo elenco.';

  @override
  String get importWizardIntroCompetitions =>
      'Scegli quali competizioni importare. Ciascuna che scegli diventa una gara in Soar Score. Non è selezionato nulla finché non lo selezioni.';

  @override
  String get importWizardIntroFile =>
      'Scegli il database GliderScore che contiene le tue competizioni. Soar Score lo legge e ti mostra tutto prima che venga scritto qualsiasi cosa.';

  @override
  String get importWizardIntroFilePilots =>
      'Scegli il database GliderScore che contiene i tuoi piloti. Soar Score lo legge e ti mostra tutto prima che venga scritto qualsiasi cosa.';

  @override
  String get importWizardIntroPilots =>
      'Questi sono i piloti usati dalle competizioni scelte. Controlla chi è nuovo, chi è già nel tuo elenco, e rispondi per chiunque potrebbe essere la stessa persona.';

  @override
  String get importWizardIntroPilotsOnly =>
      'Questi sono i piloti presenti nel file. Controlla chi è nuovo, chi è già nel tuo elenco, e rispondi per chiunque potrebbe essere la stessa persona.';

  @override
  String get importWizardIntroReview =>
      'Questo è tutto ciò che l\'importazione farà. Non è stato ancora scritto nulla.';

  @override
  String get importWizardIntroSummary =>
      'Ciò che l\'importazione ha fatto, competizione per competizione.';

  @override
  String get importWizardIntroSummaryPilots =>
      'Ciò che l\'importazione ha modificato nel tuo elenco partecipanti.';

  @override
  String get importWizardKeepReviewing => 'Continua la revisione';

  @override
  String get importWizardKnownHint =>
      'Aggiornati con i nuovi dati dal file. I nomi non cambiano mai.';

  @override
  String get importWizardKnownTitle => 'Già nel tuo elenco';

  @override
  String importWizardLeadComparison(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'I punteggi non corrispondevano a GliderScore per $count voli, quindi nulla di questa competizione è stato conservato. Controlla questi voli in GliderScore, poi importa di nuovo la competizione.',
      one: 'I punteggi non corrispondevano a GliderScore per 1 volo, quindi nulla di questa competizione è stato conservato. Controllala in GliderScore, poi importa di nuovo la competizione.',
    );
    return '$_temp0';
  }

  @override
  String importWizardLeadDiscarded(String changes) {
    return 'Scartate le modifiche apportate dall\'ultima importazione: $changes.';
  }

  @override
  String importWizardLeadImported(String name) {
    return 'Importata come nuova gara, “$name”.';
  }

  @override
  String importWizardLeadReplaced(String name) {
    return '“$name” sostituita sul posto. Mantiene la sua posizione nel tuo elenco.';
  }

  @override
  String importWizardLeadUnchanged(String name) {
    return 'Già aggiornata come “$name”. Non è stato scritto nulla.';
  }

  @override
  String get importWizardLeaveAnswers =>
      'Le tue risposte relative ai piloti andranno perdute.';

  @override
  String get importWizardLeaveBody =>
      'Non è stato scritto nulla e il tuo file GliderScore non viene modificato.';

  @override
  String importWizardLeaveCompetitions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La tua scelta di $count competizioni andrà perduta.',
      one: 'La tua scelta di 1 competizione andrà perduta.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardLeaveTitle => 'Uscire dall\'importazione?';

  @override
  String get importWizardLinked => 'Collegato a';

  @override
  String get importWizardLinksOnly =>
      'Nessun dato dei partecipanti cambia. L\'importazione salva a quale partecipante corrisponde ogni pilota GliderScore, così la prossima importazione li riconosce.';

  @override
  String get importWizardLinksReason =>
      'Scegli prima come importare senza i collegamenti memorizzati.';

  @override
  String get importWizardLinksTitle =>
      'Un altro computer gestisce i collegamenti memorizzati';

  @override
  String importWizardMarkCompleted(String name) {
    return 'Segna $name come completata';
  }

  @override
  String get importWizardMatchesDifferent => 'Corrisponde a persone diverse';

  @override
  String get importWizardMaybeHint =>
      'Questi sembrano persone già presenti nel tuo elenco. Per ciascuno, escludilo, aggiungilo come persona nuova, oppure aggiorna la persona che hai già. L\'aggiornamento aggiunge i dati mancanti; i nomi e i numeri di registrazione non vengono mai sovrascritti.';

  @override
  String get importWizardMaybeSame => 'Forse la stessa persona di';

  @override
  String get importWizardMaybeTitle => 'Forse la stessa persona';

  @override
  String get importWizardMismatchGroup => 'Gruppo';

  @override
  String get importWizardMismatchNone => 'Nessun punteggio';

  @override
  String get importWizardMismatchPilot => 'Pilota (n. GliderScore)';

  @override
  String importWizardMismatchReflight(String group, int reflight) {
    return '$group (re-volo $reflight)';
  }

  @override
  String get importWizardMismatchRound => 'Manche';

  @override
  String get importWizardMismatchTitle =>
      'Voli che non corrispondevano a GliderScore';

  @override
  String importWizardNamesMore(String names, int count) {
    return '$names e altri $count';
  }

  @override
  String get importWizardNeedPilotsBody =>
      'Se ne escludi uno, la competizione in cui ha volato non può essere importata. Ogni riga indica quale competizione riguarda.';

  @override
  String get importWizardNeedPilotsTitle =>
      'I piloti che hanno volato o sono stati sorteggiati devono essere aggiunti o abbinati';

  @override
  String get importWizardNewHint =>
      'Aggiunti al tuo elenco partecipanti. Deseleziona chiunque vuoi escludere.';

  @override
  String get importWizardNewTitle => 'Nuovi';

  @override
  String get importWizardNoDate => 'Nessuna data';

  @override
  String get importWizardNoFile => 'Nessun file ancora scelto';

  @override
  String get importWizardNoFileCard => 'Nessun file scelto';

  @override
  String get importWizardNoFileHint =>
      'GliderScore conserva tutte le tue competizioni in un unico file database con estensione .mdb.';

  @override
  String get importWizardNoNewDetails => 'Nessun nuovo dato';

  @override
  String get importWizardNoPilotChosen => 'Scegli almeno un pilota.';

  @override
  String get importWizardNone => 'Nessuno';

  @override
  String get importWizardNoneChosen => 'Nessuna selezionata';

  @override
  String get importWizardNotAllScored =>
      'Alcune manche volate hanno voli senza punteggio in GliderScore.';

  @override
  String get importWizardNotComparedNothing =>
      'Non confrontato: non è stato scritto nulla.';

  @override
  String get importWizardNotComparedStopped =>
      'Non confrontata: l\'importazione della competizione si è interrotta prima della verifica dei punteggi.';

  @override
  String get importWizardNotImportedTitle => 'Ciò che non è stato importato';

  @override
  String get importWizardNotWritten => 'Non importato';

  @override
  String get importWizardNoteDrops =>
      'Le manche eliminate non corrispondono alle regole';

  @override
  String get importWizardNoteLanding =>
      'Valori di atterraggio non presenti nella tabella';

  @override
  String get importWizardNoteOther => 'Altre impostazioni regolate';

  @override
  String importWizardNoteOtherBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count impostazioni sono state regolate per adattarle a Soar Score. Il riepilogo elenca ogni modifica.',
      one: '1 impostazione è stata regolata per adattarla a Soar Score. Il riepilogo la indica.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardNotePartly => 'Manche parzialmente volate';

  @override
  String get importWizardNoteReflights =>
      'I re-voli diventano gruppi aggiuntivi';

  @override
  String get importWizardNoteRestarts => 'Riavvii del motore conservati';

  @override
  String get importWizardNoteRetired => 'Piloti ritirati';

  @override
  String get importWizardNoteTeams => 'Nomi di squadra generati';

  @override
  String get importWizardNoteWorkingTime => 'Tempo di lavoro ipotizzato';

  @override
  String get importWizardNoteZeros => 'Voli importati come zero';

  @override
  String importWizardNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count note su questa importazione',
      one: '1 nota su questa importazione',
    );
    return '$_temp0';
  }

  @override
  String importWizardNotesHide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nascondi $count note su questa importazione',
      one: 'Nascondi 1 nota su questa importazione',
    );
    return '$_temp0';
  }

  @override
  String importWizardNothingBody(int count, String file) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Tutte le $count competizioni in $file sono escluse o rifiutate. Il motivo per ciascuna è elencato di seguito. Non è stato scritto nulla.',
      one:
          'L\'unica competizione in $file è esclusa o rifiutata. Il motivo è indicato di seguito. Non è stato scritto nulla.',
      zero: 'Non ci sono competizioni in $file. Non è stato scritto nulla.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardNothingKept =>
      'Nulla di questa competizione è stato conservato.';

  @override
  String get importWizardNothingNewBody =>
      'Il tuo elenco partecipanti contiene già tutti, con gli stessi dati.';

  @override
  String get importWizardNothingSince =>
      'Non è stato modificato nulla dall\'ultima importazione.';

  @override
  String get importWizardNothingTitle =>
      'Nessun contenuto di questo file può essere importato';

  @override
  String get importWizardNothingToDoBody =>
      'Ogni competizione che hai scelto è rimasta invariata dall\'ultima importazione e non ci sono nuovi dettagli dei piloti, quindi non verrebbe scritto nulla. Torna indietro per scegliere altre competizioni oppure chiudi l\'importazione.';

  @override
  String get importWizardNothingToDoPilots =>
      'Nessun pilota è nuovo e nessun dettaglio è cambiato, quindi non verrebbe scritto nulla. Torna indietro per modificare le tue scelte oppure chiudi l\'importazione.';

  @override
  String get importWizardNothingToDoTitle => 'Niente da importare';

  @override
  String importWizardNumberMatch(int number, String name, String date) {
    return 'Esiste già una gara importata dalla competizione numero $number: «$name», $date. È la stessa competizione?';
  }

  @override
  String importWizardOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count altre competizioni nel file. Restano in GliderScore.',
      one: '1 altra competizione nel file. Rimane in GliderScore.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardOthersFine =>
      'Le altre competizioni non sono interessate.';

  @override
  String get importWizardOthersTitle => 'Non scelti o non importabili';

  @override
  String get importWizardOutcome => 'Esito';

  @override
  String get importWizardOutcomeImported => 'Importata';

  @override
  String importWizardParticipants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partecipanti',
      one: '1 partecipante',
    );
    return '$_temp0';
  }

  @override
  String get importWizardPickerNone => 'Nessuno nel tuo elenco corrisponde.';

  @override
  String get importWizardPickerSearch => 'Cerca nei tuoi partecipanti';

  @override
  String importWizardPickerTitle(String name) {
    return 'Chi è $name?';
  }

  @override
  String get importWizardPilotAdded => 'Aggiunto';

  @override
  String get importWizardPilotNotes => 'Note dall\'elenco piloti';

  @override
  String importWizardPilotNumber(int number) {
    return 'Pilota GliderScore $number';
  }

  @override
  String get importWizardPilotResult => 'Risultato';

  @override
  String importWizardPilotRow(int row) {
    return 'Riga $row';
  }

  @override
  String get importWizardPilotSame => 'Nessuna modifica';

  @override
  String get importWizardPilotTotals => 'Totali piloti';

  @override
  String get importWizardPilotUpdated => 'Aggiornato';

  @override
  String importWizardPilotUpdates(String name) {
    return 'Aggiorna $name';
  }

  @override
  String get importWizardPilotsFailedBody =>
      'Impossibile leggere il tuo elenco partecipanti. Riprova con Continua. Non è stato scritto nulla.';

  @override
  String get importWizardPilotsFailedTitle => 'Impossibile verificare i piloti';

  @override
  String get importWizardPilotsTitle => 'Importa piloti';

  @override
  String importWizardProgress(int index, int total) {
    return 'Importazione di $index di $total';
  }

  @override
  String get importWizardProgressNote =>
      'Una volta avviata, l\'operazione non può essere annullata. Ogni competizione viene scritta per intero o per niente, quindi se una fallisce le altre restano importate.';

  @override
  String get importWizardProgressNotePilots =>
      'Una volta avviata, l\'operazione non può essere annullata. I piloti vengono salvati tutti insieme o per niente.';

  @override
  String get importWizardRailNote =>
      'Non viene scritto nulla finché non scegli Importa. Il tuo file GliderScore viene solo letto.';

  @override
  String get importWizardRailNoteDone =>
      'Questa importazione è conclusa. Per importare di nuovo, avvia una nuova importazione da Gare.';

  @override
  String get importWizardRailNoteDonePilots =>
      'Questa importazione è conclusa. Per importare di nuovo, avvia una nuova importazione da Partecipanti.';

  @override
  String get importWizardReadChecking =>
      'Verifica di ciò che hai importato in precedenza…';

  @override
  String get importWizardReadMapping => 'Individuazione delle competizioni…';

  @override
  String get importWizardReadNote =>
      'I file di grandi dimensioni possono richiedere un minuto. Non viene scritto nulla durante la lettura. Annullando si scarta ciò che è stato letto finora.';

  @override
  String get importWizardReadOpening => 'Apertura del database…';

  @override
  String get importWizardReadPilots => 'Lettura dei piloti…';

  @override
  String get importWizardReadStopped =>
      'Lettura interrotta. Non è stato scritto nulla.';

  @override
  String get importWizardReadWait => 'Lettura del file…';

  @override
  String get importWizardReaderMissingBody =>
      'Soar Score legge i database GliderScore con un programma ausiliario che qui non è disponibile. Reinstalla Soar Score per Windows per aggiungerlo, poi riprova. Non è stato letto né modificato nulla.';

  @override
  String get importWizardReaderMissingCard =>
      'Nessun lettore GliderScore su questo computer';

  @override
  String get importWizardReaderMissingHint =>
      'La scelta di un file è disattivata finché il lettore non è disponibile.';

  @override
  String get importWizardReaderMissingReason =>
      'I file GliderScore non possono essere letti qui.';

  @override
  String get importWizardReaderMissingTitle =>
      'I file GliderScore non possono essere letti su questo computer';

  @override
  String importWizardRefusedPublished(String name) {
    return 'Impossibile sostituire «$name»: i suoi risultati sono pubblicati. Annulla la pubblicazione nella pagina Pubblicazione della gara, poi scegli di nuovo questo file.';
  }

  @override
  String importWizardRefusedSynced(String name) {
    return 'Impossibile sostituire «$name»: è già stata sincronizzata con il server, e una gara sincronizzata non può ancora essere sostituita. Una versione futura permetterà di eliminare la gara, così potrà essere importata di nuovo.';
  }

  @override
  String get importWizardRepeat => 'Presente più di una volta';

  @override
  String importWizardReplacesLine(String name, String state) {
    return 'Sostituisce “$name” sul posto, mantenendone la posizione nel tuo elenco · $state';
  }

  @override
  String get importWizardRequired => '(obbligatorio)';

  @override
  String get importWizardRestoreNote =>
      'Un\'importazione è un ripristino in un dato momento. Ogni competizione viene importata esattamente come è contenuta nel file in questo momento, per intero o per niente. Quando hai effettuato l\'accesso, le competizioni vengono sincronizzate con il tuo account e una competizione sincronizzata non può essere sostituita importandola di nuovo.';

  @override
  String get importWizardResultNew => 'Nuova gara';

  @override
  String get importWizardResultRefused => 'Rifiutata';

  @override
  String get importWizardResultReplaces => 'Sostituisce una gara';

  @override
  String get importWizardResultSkipped => 'Esclusa';

  @override
  String get importWizardResultUnchanged => 'Invariata';

  @override
  String importWizardRowDrops(String name, String competitions, int number) {
    return 'Poiché $name è escluso, questo non può essere importato: $competitions. Il pilota GliderScore $number ha volato o è stato sorteggiato lì. Aggiungi o aggiorna questo pilota per conservarlo.';
  }

  @override
  String importWizardSame(String name) {
    return 'È la stessa competizione: sostituisci «$name»';
  }

  @override
  String importWizardSameAs(String name) {
    return 'Uguale a “$name”. Non viene scritto nulla.';
  }

  @override
  String get importWizardSameOff =>
      'Disattivato: importata come nuova gara accanto a quella esistente.';

  @override
  String get importWizardSameOn =>
      'Viene sostituita al suo posto e mantiene la sua posizione nel tuo elenco.';

  @override
  String get importWizardSaveFailedAfter =>
      'I tuoi partecipanti sono stati salvati, ma nessuna competizione è stata importata. Puoi riprovare.';

  @override
  String get importWizardSaveFailedBody =>
      'Impossibile salvare i tuoi partecipanti, quindi non è stato scritto nulla. Puoi riprovare.';

  @override
  String get importWizardSaveFailedTitle =>
      'L\'importazione non è andata a buon fine';

  @override
  String importWizardSelectAll(int count) {
    return 'Seleziona tutto ($count)';
  }

  @override
  String get importWizardShow => 'Mostra';

  @override
  String importWizardShowName(String name) {
    return 'Mostra $name';
  }

  @override
  String get importWizardStatusApplied => 'Applicato';

  @override
  String get importWizardStatusFinished => 'Concluso';

  @override
  String get importWizardStatusImporting => 'Importazione…';

  @override
  String get importWizardStatusReading => 'Lettura…';

  @override
  String importWizardStaysColumns(String columns) {
    return 'Dettagli dei piloti per cui Soar Score non prevede uno spazio: $columns';
  }

  @override
  String get importWizardStaysHint =>
      'Soar Score non conserva questi dati, quindi non vengono importati:';

  @override
  String get importWizardStaysSeeds => 'Semi del sorteggio';

  @override
  String get importWizardStaysTeams =>
      'Nomi delle squadre (le squadre si chiamano Squadra 1, Squadra 2 e così via)';

  @override
  String get importWizardStaysTest =>
      'Piloti di prova (cognome che inizia con ZZ)';

  @override
  String get importWizardStaysTitle => 'Rimane in GliderScore';

  @override
  String get importWizardStepCompetitions => 'Competizioni';

  @override
  String get importWizardStepFile => 'Scegli il file';

  @override
  String get importWizardStepPilots => 'Piloti';

  @override
  String get importWizardStepReview => 'Controlla e importa';

  @override
  String get importWizardStepSummary => 'Riepilogo dell\'importazione';

  @override
  String importWizardSummaryDropped(String competition, String pilots) {
    return '$competition, a causa dei piloti saltati nella revisione: $pilots';
  }

  @override
  String importWizardSummarySkipped(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count competizioni che non possono essere importate: $names',
      one: '1 competizione che non può essere importata: $names',
    );
    return '$_temp0';
  }

  @override
  String get importWizardTileAdded => 'Partecipanti aggiunti';

  @override
  String get importWizardTileAddedSub => 'Nuovi nel tuo elenco';

  @override
  String get importWizardTileCompleted => 'Segnate come completate';

  @override
  String get importWizardTileCompletedSub => 'Manche bloccate';

  @override
  String get importWizardTileCreated => 'Gare create';

  @override
  String get importWizardTileCreatedShort => 'Creata';

  @override
  String get importWizardTileCreatedSub => 'Nuove nel tuo elenco';

  @override
  String get importWizardTileFailed => 'Non riuscita';

  @override
  String get importWizardTileFlightsLong => 'Voli punteggiati ripristinati';

  @override
  String get importWizardTileFlightsSub => 'Ripristinati da GliderScore';

  @override
  String get importWizardTileLeftOut => 'Omessi';

  @override
  String get importWizardTileLeftOutLong => 'Partecipanti esclusi';

  @override
  String get importWizardTileLeftOutSub =>
      'Esclusi, piloti di prova e righe non valide';

  @override
  String get importWizardTileReplaced => 'Gare sostituite';

  @override
  String get importWizardTileReplacedShort => 'Sostituita';

  @override
  String get importWizardTileReplacedSub => 'Mantenute al loro posto';

  @override
  String get importWizardTileUnchangedSub => 'Nulla scritto';

  @override
  String get importWizardTileUpdated => 'Partecipanti aggiornati';

  @override
  String get importWizardTileUpdatedSub => 'I nomi non cambiano mai';

  @override
  String get importWizardTilesContests => 'Gare';

  @override
  String get importWizardTilesPeople => 'Partecipanti e punteggi';

  @override
  String get importWizardTilesPilots => 'Partecipanti';

  @override
  String get importWizardTitle => 'Importa da GliderScore';

  @override
  String importWizardTotalLeftOut(int count) {
    return '$count omessi';
  }

  @override
  String importWizardTotalNew(int count) {
    return '$count nuovi';
  }

  @override
  String importWizardTotalSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count senza modifiche',
      one: '1 senza modifiche',
    );
    return '$_temp0';
  }

  @override
  String importWizardTotalSkipped(int count) {
    return '$count esclusi';
  }

  @override
  String importWizardTotalUpdated(int count) {
    return '$count aggiornati';
  }

  @override
  String get importWizardTruncatedTitle =>
      'È stata letta solo una parte della tabella dei piloti';

  @override
  String get importWizardTrust =>
      'Il file è in sola lettura · non è stato ancora scritto nulla';

  @override
  String importWizardTrustDone(String time) {
    return 'Importazione conclusa · $time';
  }

  @override
  String get importWizardTrustShort => 'Non è stato ancora scritto nulla';

  @override
  String get importWizardTrustWriting => 'Scrittura su questo computer…';

  @override
  String importWizardUnchangedReason(String name) {
    return 'Invariata da quando l\'hai importata come «$name». Non verrà scritto nulla.';
  }

  @override
  String importWizardUnusable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piloti di prova o righe non utilizzabili',
      one: '1 pilota di prova o riga non utilizzabile',
    );
    return '$_temp0';
  }

  @override
  String get importWizardWaiting => 'In attesa';

  @override
  String get importWizardWillCreate => 'Verranno create';

  @override
  String importWizardWillReplace(String name) {
    return 'Sostituirà «$name», mantenendone la posizione nel tuo elenco.';
  }

  @override
  String get importWizardWillReplaceTitle => 'Verranno sostituite';

  @override
  String get importWizardWithoutLinksTitle =>
      'Importazione senza collegamenti memorizzati';

  @override
  String get importWizardWontImport => 'Non verranno importate';

  @override
  String importWizardWontPilot(String pilots) {
    return 'Non importato, a causa dei piloti saltati nella fase Piloti: $pilots.';
  }

  @override
  String get importWizardWordCompetition => 'Competizione';

  @override
  String get importWizardWordContest => 'Gara';

  @override
  String importWizardWriting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Scrittura di $count voli…',
      one: 'Scrittura di 1 volo…',
      zero: 'Scrittura…',
    );
    return '$_temp0';
  }

  @override
  String get importWizardWritten => 'Scritto';

  @override
  String get importedChipLabel => 'Importata da GliderScore';

  @override
  String importedChipTooltip(String date) {
    return 'Importata da GliderScore il $date';
  }

  @override
  String get importedContestNoteBody =>
      'Il sorteggio, i punteggi, i rivoli e i ritiri sono come li ha tenuti GliderScore quando il file è stato creato. Importare di nuovo la competizione li sostituisce.';

  @override
  String get importedContestNoteNoLanes =>
      'GliderScore non ha usato corsie, quindi nessuna è impostata.';

  @override
  String importedContestNoteTitle(String date) {
    return 'Importata da GliderScore il $date';
  }

  @override
  String get inspectionChipLabel => 'Copia importata, non sincronizzata';

  @override
  String get inspectionNotice =>
      'Questa gara è stata importata per ispezione. Rimane su questo computer: nulla al suo interno viene inviato al servizio, indipendentemente da chi è effettuato l\'accesso.';

  @override
  String get invitationsCopyFailed =>
      'Il collegamento non ha potuto essere copiato.';

  @override
  String invitationsCoverage(int have, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total piloti hanno',
      one: '1 pilota ha',
    );
    return '$have di $_temp0 un codice QR. L\'invio crea il resto e invia via email il collegamento ai piloti che hanno un indirizzo.';
  }

  @override
  String invitationsCoverageAll(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Tutti i $total piloti hanno',
      one: 'Il pilota ha',
    );
    return '$_temp0 un codice QR. Stampa le carte dei piloti per distribuirle, oppure invia di nuovo per inviare di nuovo il collegamento via email.';
  }

  @override
  String get invitationsHelperNeedsTeam =>
      'Aggiungi questo assistente a una squadra per inviargli un invito.';

  @override
  String get invitationsHelperTeamsOff =>
      'Attiva le squadre per invitare gli assistenti.';

  @override
  String get invitationsLinkCopied => 'Collegamento copiato.';

  @override
  String get invitationsLinkStale =>
      'Il collegamento di questo pilota è stato cambiato da qualcun altro. Ricarica la pagina per vedere quello attuale.';

  @override
  String get invitationsLinkUnavailable =>
      'Il collegamento di questo pilota non può essere mostrato ora. Rigeneralo per ottenerne uno nuovo.';

  @override
  String get invitationsLinkUncertain =>
      'Il collegamento di questo pilota potrebbe essere stato appena sostituito. Rigeneralo per ottenere quello attuale.';

  @override
  String get invitationsLoadFailed =>
      'Gli inviti non hanno potuto essere caricati. Controlla la connessione e riprova.';

  @override
  String get invitationsLoading => 'Caricamento degli inviti…';

  @override
  String get invitationsMenu => 'Inviti';

  @override
  String get invitationsMenuSend => 'Invia inviti';

  @override
  String invitationsMenuSendCount(int count) {
    return 'Invia inviti ($count)';
  }

  @override
  String get invitationsNoLinkYet =>
      'Questo pilota non ha ancora un invito. Inviane uno prima.';

  @override
  String get invitationsNoPilots =>
      'Aggiungi piloti alla gara per inviare inviti.';

  @override
  String get invitationsNotReady => 'Gli inviti sono ancora in caricamento.';

  @override
  String get invitationsOffline =>
      'Sei offline, quindi gli inviti non possono essere inviati ora.';

  @override
  String get invitationsOnlyPilots =>
      'Solo i piloti e gli assistenti ricevono inviti.';

  @override
  String get invitationsOpenCards => 'Apri carte dei piloti';

  @override
  String get invitationsRegenerateBody =>
      'Il vecchio collegamento smette di funzionare subito, come ogni codice QR o e-mail che lo contiene, e chi lo usa viene disconnesso dall’autopunteggio. Viene creato un nuovo collegamento, ma non viene inviato per e-mail. Usa «Invia inviti» per inviarlo e ristampa la scheda del pilota se l’avevi stampata.';

  @override
  String get invitationsRegenerateConfirm => 'Rigenera';

  @override
  String invitationsRegenerateConflictNotLoadedSnack(String name) {
    return 'Il collegamento di $name è stato appena cambiato da qualcun altro, quindi qui non è stato sostituito nulla. Non è stato possibile ricaricare l’elenco; ricarica la pagina per vedere quello attuale.';
  }

  @override
  String invitationsRegenerateConflictSnack(String name) {
    return 'Il collegamento di $name è stato appena cambiato da qualcun altro, quindi qui non è stato sostituito nulla. L’elenco mostra ora quello attuale.';
  }

  @override
  String get invitationsRegenerateFailedSnack =>
      'Non è stato possibile rigenerare il collegamento. Il vecchio funziona ancora. Riprova.';

  @override
  String invitationsRegenerateTitle(String name) {
    return 'Rigenerare il collegamento di $name?';
  }

  @override
  String invitationsRegenerateUncertainSnack(String name) {
    return 'Nessuna risposta per $name. Il collegamento potrebbe essere già stato sostituito, quindi il vecchio potrebbe non funzionare. Scegli di nuovo Rigenera per ottenere quello attuale.';
  }

  @override
  String invitationsRegeneratedNotLoadedSnack(String name) {
    return 'Nuovo collegamento creato per $name, ma non è stato possibile ricaricare l’elenco. Ricarica la pagina per vederlo. Il vecchio non funziona più.';
  }

  @override
  String invitationsRegeneratedSnack(String name) {
    return 'Nuovo collegamento creato per $name. Il vecchio non funziona più. Usa «Invia inviti» per inviare quello nuovo.';
  }

  @override
  String get invitationsResultClose => 'Chiudi';

  @override
  String get invitationsResultLead =>
      'I collegamenti e i codici QR sono pronti. Copia i collegamenti di questi piloti o stampa le loro carte per consegnarli.';

  @override
  String get invitationsResultLimit =>
      'Limite orario di email raggiunto. Invia di nuovo più tardi';

  @override
  String get invitationsResultNoAddress =>
      'Nessun indirizzo e-mail in archivio';

  @override
  String get invitationsResultNotSent => 'Email non inviata';

  @override
  String get invitationsResultServiceDown =>
      'L\'email non ha potuto essere inviata ora, quindi nessuno è stato emailato. I collegamenti e i codici QR sono pronti: copiali o stampa le carte, oppure invia di nuovo più tardi.';

  @override
  String get invitationsResultTitle => 'Alcuni piloti non sono stati emailati';

  @override
  String get invitationsResultUnknown =>
      'Potrebbe o non potrebbe essere stato inviato';

  @override
  String invitationsResultUnnamed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piloti i cui nomi non hanno potuto essere caricati',
      one: '1 pilota il cui nome non ha potuto essere caricato',
    );
    return '$_temp0';
  }

  @override
  String get invitationsSectionTitle => 'Inviti dei piloti';

  @override
  String get invitationsSelectOne =>
      'Seleziona un pilota per copiare un collegamento.';

  @override
  String get invitationsSelectPilots => 'Seleziona piloti per inviare inviti.';

  @override
  String invitationsSendAgainNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count di questi piloti sono stati emailati prima e verranno emailati di nuovo.',
      one: '1 di questi piloti è stato emailato prima e verrà emailato di nuovo.',
    );
    return '$_temp0';
  }

  @override
  String get invitationsSendEmailNote =>
      'I piloti con un indirizzo email in archivio ricevono il loro collegamento via email dall\'indirizzo di notifica. Le risposte a quell\'indirizzo non vengono lette. Il collegamento e il codice QR funzionano indipendentemente da ciò che accade all\'email.';

  @override
  String get invitationsSendFailedSnack =>
      'Gli inviti non hanno potuto essere creati. Nulla è stato inviato. Riprova.';

  @override
  String invitationsSendMissing(int count) {
    return 'Invia inviti ($count)';
  }

  @override
  String get invitationsSendNamesTitle => 'Invio a';

  @override
  String invitationsSentNoAddressNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piloti non hanno un indirizzo email in archivio.',
      one: '1 pilota non ha un indirizzo email in archivio.',
    );
    return ' $_temp0';
  }

  @override
  String get invitationsSentNotLoadedSnack =>
      'Gli inviti sono stati creati, ma non hanno potuto essere caricati di nuovo. Ricarica la pagina per vederli.';

  @override
  String invitationsSentSnack(int count, int emailed) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inviti inviati',
      one: '1 invito inviato',
    );
    String _temp1 = intl.Intl.pluralLogic(
      emailed,
      locale: localeName,
      other: '$emailed piloti emailati.',
      one: '1 pilota emailato.',
      zero: 'Nessuno è stato emailato.',
    );
    return '$_temp0. $_temp1';
  }

  @override
  String invitationsSentUnconfirmedSnack(int count, int emailed, int unknown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inviti inviati',
      one: '1 invito inviato',
    );
    return '$_temp0. $emailed email confermate, $unknown non confermate: potrebbero o non potrebbero essere state emailate, quindi controlla prima di inviare di nuovo.';
  }

  @override
  String get invitationsServerUnreachable =>
      'Il server non è raggiungibile, quindi le invitazioni non possono essere inviate ora.';

  @override
  String get landingCheckingSignIn => 'Verifica accesso…';

  @override
  String get landingContinue => 'Continua';

  @override
  String get landingContinueOffline => 'Continua offline';

  @override
  String get landingCreateAccount => 'Crea account';

  @override
  String get landingEditorAddEntry => 'Aggiungi voce';

  @override
  String get landingEditorCancel => 'Annulla';

  @override
  String get landingEditorEntries => 'Voci';

  @override
  String get landingEditorEntryLabel => 'Etichetta';

  @override
  String get landingEditorEntryPoints => 'Punti';

  @override
  String get landingEditorName => 'Nome';

  @override
  String landingEditorRemoveEntry(int n) {
    return 'Rimuovi voce $n';
  }

  @override
  String get landingEditorSave => 'Salva';

  @override
  String get landingEditorUnitLabel => 'Cosa significano le chiavi';

  @override
  String get landingHelp => 'Guida';

  @override
  String get landingOfflineNote =>
      'Le gare offline rimangono su questo dispositivo a meno che non le pubblichi o non accedi per abilitare la sincronizzazione.';

  @override
  String get landingOpenExternalCancel => 'Annulla';

  @override
  String landingOpenExternalContent(String label) {
    return 'Stai per lasciare Soar Score e aprire \"$label\" in una nuova scheda del browser. Il lavoro locale non salvato non sarà interessato.';
  }

  @override
  String landingOpenExternalFailed(String label) {
    return 'Impossibile aprire \"$label\".';
  }

  @override
  String get landingOpenExternalOpen => 'Apri';

  @override
  String get landingOpenExternalTitle => 'Apertura di un sito esterno';

  @override
  String get landingPickerCreateTable => 'Crea una tabella in Atterraggi';

  @override
  String get landingPickerCurrent => 'Corrente';

  @override
  String get landingPickerNote =>
      'Qualsiasi tabella funziona per qualsiasi disciplina. Verifica che l\'unità corrisponda al modo in cui i tuoi giudici misurano.';

  @override
  String get landingPickerPreview => 'Anteprima';

  @override
  String get landingPickerProfileDefault => 'Predefinito del profilo';

  @override
  String get landingPickerTitle => 'Scegli una tabella di atterraggio';

  @override
  String get landingPickerUse => 'Usa questa tabella';

  @override
  String get landingPublicSite => 'Sito pubblico della gara';

  @override
  String get landingRetry => 'Riprova';

  @override
  String get landingSignIn => 'Accedi';

  @override
  String get landingSignInUnavailable => 'Accesso non disponibile';

  @override
  String landingSignInUnavailableDetail(String error) {
    return 'Il provider di identità è attualmente irraggiungibile: $error.';
  }

  @override
  String get landingSignOut => 'Esci';

  @override
  String landingSignedInAs(String name) {
    return 'Accesso effettuato come $name';
  }

  @override
  String get landingTagline =>
      'Gestisci e valuta le gare di planata a radiocontrollo.';

  @override
  String get landingsBackToLandings => 'Torna agli atterraggi';

  @override
  String landingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tabelle',
      one: '1 tabella',
    );
    return '$_temp0';
  }

  @override
  String get landingsCreateCopy => 'Crea copia';

  @override
  String get landingsDeleteCancel => 'Annulla';

  @override
  String get landingsDeleteConfirm => 'Elimina';

  @override
  String landingsDeleteConfirmContent(String name) {
    return '$name verrà rimosso.';
  }

  @override
  String get landingsDeleteConfirmTitle =>
      'Eliminare la tabella di atterraggio?';

  @override
  String landingsDeleteTooltip(String name) {
    return 'Elimina $name';
  }

  @override
  String get landingsEmpty => 'Nessuna tabella di atterraggio presente.';

  @override
  String landingsEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voci',
      one: '1 voce',
    );
    return '$_temp0';
  }

  @override
  String get landingsLabelHeading => 'Etichetta';

  @override
  String get landingsLoadFailed =>
      'Impossibile caricare le tabelle di atterraggio.';

  @override
  String get landingsLoading => 'Caricamento tabelle di atterraggio';

  @override
  String get landingsLockedInUse =>
      'Bloccato: una gara utilizza questa tabella, quindi non può essere rimossa.';

  @override
  String landingsLockedNote(String reason) {
    return '$reason Una tabella non viene mai modificata; crea una copia per crearne una diversa.';
  }

  @override
  String get landingsLockedSystem =>
      'Le tabelle di sistema sono in sola lettura e non possono essere rimosse.';

  @override
  String get landingsPointsHeading => 'Punti';

  @override
  String get landingsSystem => 'Sistema';

  @override
  String get landingsTitle => 'Atterraggi';

  @override
  String get landingsUnitFeet => 'Piedi';

  @override
  String get landingsUnitMeters => 'Metri';

  @override
  String get landingsUnitPoints => 'Punti';

  @override
  String get landingsYours => 'Tua';

  @override
  String get lifecycleCompleted => 'Completata';

  @override
  String get lifecycleConfiguring => 'In configurazione';

  @override
  String get lifecycleCreated => 'Creata';

  @override
  String get lifecycleReady => 'Pronta';

  @override
  String get lifecycleRunning => 'In corso';

  @override
  String get localeDe => 'Tedesco';

  @override
  String get localeDescription =>
      'Imposta la lingua e il modo in cui date e numeri vengono scritti per te. Questo segue il tuo account.';

  @override
  String get localeDevice => 'Usa la lingua di questo dispositivo';

  @override
  String get localeEnUs => 'Inglese (Stati Uniti)';

  @override
  String get localeEs => 'Spagnolo';

  @override
  String get localeFr => 'Francese';

  @override
  String get localeHeading => 'Lingua e formati';

  @override
  String get localeIt => 'Italiano';

  @override
  String get localeLabel => 'Lingua e formato';

  @override
  String get localeSaveFailed =>
      'La lingua non può essere salvata. Si applica fino alla chiusura dell\'app.';

  @override
  String get matrixActionLocked =>
      'L\'amministrazione è bloccata. Sblocca la gara per aggiungere o riestrarre i giri.';

  @override
  String get matrixActionNotEditable =>
      'I giri possono essere aggiunti o riestratti dalla prima estrazione fino al completamento della gara.';

  @override
  String get matrixActionReload => 'Ricarica la gara prima di estrarre.';

  @override
  String get matrixAddAction => 'Aggiungi giri';

  @override
  String get matrixAddActionBusy => 'Aggiunta di giri…';

  @override
  String get matrixAddConfirmTitle => 'Aggiungere i giri?';

  @override
  String matrixAddIntro(int last) {
    return 'I nuovi giri continuano dopo il giro $last. I piloti che si sono già incontrati vengono tenuti separati come nella prima estrazione e il riepilogo di equità conta ogni giro. I piloti ritirati non vengono estratti.';
  }

  @override
  String get matrixAddRoundsButton => 'Aggiungi giri';

  @override
  String matrixAddRoundsNote(String span) {
    return 'Estrae $span.';
  }

  @override
  String get matrixAddTitle => 'Aggiungi giri';

  @override
  String get matrixAdditionalChosenHelp =>
      'Aggiunge una colonna per ogni elemento selezionato';

  @override
  String get matrixAdditionalDefaultHelp =>
      'Colonne Club, ID FAI e ID Nazionale';

  @override
  String get matrixAdditionalInfo => 'Informazioni aggiuntive sul pilota';

  @override
  String get matrixAdditionalKept =>
      'Mantenute come impostate. Verranno applicate di nuovo quando la modalità compatta è disattivata.';

  @override
  String get matrixAdditionalUnavailable =>
      'Non disponibile in modalità compatta';

  @override
  String get matrixAdvancedSaveFailed =>
      'La scelta della sezione non ha potuto essere salvata. Si applica finché non chiudi l\'app.';

  @override
  String get matrixAdvancedSubtitle =>
      'Seme casuale, tentativi per giro, numero di semi';

  @override
  String get matrixAdvancedTitle => 'Avanzate';

  @override
  String get matrixAllTeams => 'Tutte le squadre';

  @override
  String get matrixAttemptsHelp =>
      'Raggruppamenti che il server prova per ogni giro. Più tentativi possono migliorare l\'equità.';

  @override
  String get matrixAttemptsLabel => 'Tentativi per giro';

  @override
  String get matrixBackToBackLabel => 'Voli consecutivi';

  @override
  String get matrixBackToBackOffNote =>
      'Nessun pilota vola l\'ultimo gruppo di un giro e il primo gruppo del successivo.';

  @override
  String get matrixBackToMatrix => 'Torna alla matrice';

  @override
  String get matrixChange => 'Modifica';

  @override
  String matrixChangeInConfig(String label) {
    return 'Modifica $label in Configurazione';
  }

  @override
  String get matrixClearHighlight => 'Cancella evidenziazione (Esc)';

  @override
  String get matrixClearSearch => 'Cancella ricerca';

  @override
  String get matrixClearTeamFilter => 'Cancella filtro squadra';

  @override
  String get matrixClub => 'Club';

  @override
  String get matrixColumns => 'Colonne';

  @override
  String get matrixCompactHelp => 'Due colonne per pagina, testo di 9 pt';

  @override
  String get matrixCompactMode => 'Modalità compatta';

  @override
  String get matrixConfigChangedBanner =>
      'Configurazione cambiata da questa estrazione';

  @override
  String get matrixConfigFromTitle => 'Dalla configurazione della gara';

  @override
  String get matrixConfigReadOnlyNote =>
      'Sola lettura qui. Modificali in Configurazione.';

  @override
  String get matrixConfigRevisionLabel => 'Revisione della configurazione';

  @override
  String get matrixConfirmAddNote =>
      'I giri possono essere aggiunti di nuovo in seguito. I nuovi giri possono essere riestratti finché non hanno un punteggio.';

  @override
  String matrixConfirmAdds(String span) {
    return 'Aggiunge $span';
  }

  @override
  String get matrixConfirmCancel => 'Annulla';

  @override
  String matrixConfirmConfiguration(String revision) {
    return 'Revisione della configurazione $revision';
  }

  @override
  String matrixConfirmGroups(int groups, String sizes) {
    return '$groups gruppi per giro ($sizes piloti)';
  }

  @override
  String matrixConfirmPilots(int count) {
    return '$count piloti in gara';
  }

  @override
  String get matrixConfirmRedrawNote =>
      'I giri sostituiti non possono essere ripristinati. I giri con punteggio non vengono toccati.';

  @override
  String matrixConfirmReplaces(String span) {
    return 'Riestrarre $span';
  }

  @override
  String matrixConfirmRevision(int revision) {
    return 'Revisione corrente della matrice $revision';
  }

  @override
  String get matrixConflictFirstBody =>
      'Una matrice è già stata estratta per questa gara, o la gara non può più essere estratta. Ricarica per vedere lo stato corrente. I tuoi valori restano finché non ricarichi.';

  @override
  String get matrixConflictTitle => 'Questa gara è cambiata sul server';

  @override
  String get matrixContestSavedBody =>
      'La matrice non è ancora sorteggiata. Controlla i valori qui sotto e sorteggiala qui.';

  @override
  String get matrixContestSavedTitle => 'La gara è salvata';

  @override
  String get matrixContinued => ' (continuato)';

  @override
  String get matrixCopySeedTooltip => 'Copia seme casuale';

  @override
  String get matrixDetailAlgorithm => 'Algoritmo';

  @override
  String get matrixDetailConfigurationRevision =>
      'Revisione della configurazione';

  @override
  String get matrixDetailDrawn => 'Estratto';

  @override
  String get matrixDetailMatrixRevision => 'Revisione della matrice';

  @override
  String get matrixDetailRandomSeed => 'Seme casuale';

  @override
  String matrixDistinctOf(int distinct, int total) {
    return '$distinct di $total';
  }

  @override
  String get matrixDrawAction => 'Estrai matrice';

  @override
  String get matrixDrawActionBusy => 'Estrazione matrice…';

  @override
  String get matrixDrawConfirmAction => 'Estrai matrice';

  @override
  String matrixDrawConfirmGroups(int groups, String sizes) {
    return '$groups gruppi per giro ($sizes piloti)';
  }

  @override
  String get matrixDrawConfirmNumbers =>
      'I numeri dei piloti della gara vengono assegnati da questa estrazione.';

  @override
  String matrixDrawConfirmRounds(int count, String rounds) {
    return '$count$rounds';
  }

  @override
  String get matrixDrawConfirmRoundsWord => 'giri';

  @override
  String get matrixDrawConfirmSeededRounds => 'giri preliminari con seme';

  @override
  String get matrixDrawConfirmTitle => 'Estrarre la matrice?';

  @override
  String get matrixDrawConfirmWarning =>
      'La matrice non può essere annullata. I giri senza punteggio possono essere riestratti in seguito.';

  @override
  String get matrixDrawDetails => 'Dettagli estrazione';

  @override
  String get matrixDrawFirstTitle => 'Estrai la prima matrice';

  @override
  String get matrixDrawn => 'Matrice estratta.';

  @override
  String matrixDriftBanner(String differences) {
    return '$differences La matrice non è cambiata. Riestrarre i giri senza punteggio per applicare queste modifiche; i giri con punteggio mantengono la loro estrazione.';
  }

  @override
  String matrixDriftBannerBlocked(String differences, String reason) {
    return '$differences La matrice non è cambiata. $reason';
  }

  @override
  String matrixDropSemantics(int dropNumber) {
    return 'Scarto $dropNumber inizia dopo questo giro';
  }

  @override
  String matrixDropTooltip(int dropNumber) {
    return 'Scarta $dropNumber: il punteggio più basso del giro viene scartato una volta completato questo giro';
  }

  @override
  String get matrixEdited => 'Modificato';

  @override
  String get matrixErrorsKept =>
      'I tuoi valori sono conservati. Nulla è stato estratto.';

  @override
  String get matrixExactlyOnce =>
      'Ogni pilota in gara appare esattamente una volta in questo giro';

  @override
  String get matrixFaiId => 'ID FAI';

  @override
  String matrixFairnessCompact(String score) {
    return 'Equità $score';
  }

  @override
  String matrixFairnessCompactStats(
    String unmet,
    String maxRepeats,
    String mad,
  ) {
    return '$unmet coppie non incontrate · max $maxRepeats× · MAD $mad';
  }

  @override
  String get matrixFairnessPairsTitle =>
      'Coppie di piloti per numero di incontri';

  @override
  String get matrixFairnessScale =>
      '0% è la media delle estrazioni casuali, 100% è il migliore possibile.';

  @override
  String get matrixFairnessScore => 'PUNTEGGIO DI EQUITÀ';

  @override
  String get matrixFindName => 'Trova pilota per nome';

  @override
  String get matrixFindNameOrNumber => 'Trova pilota per nome o numero';

  @override
  String matrixFixFields(int count, String plural) {
    return 'Correggi $count campo$plural prima di estrarre';
  }

  @override
  String matrixGridCellSemantics(int round, String group, int count) {
    return 'Giro $round, gruppo $group, $count piloti';
  }

  @override
  String get matrixGridGroups => 'Gruppi';

  @override
  String get matrixGridLabel =>
      'Griglia matrice, scorrevole in entrambe le direzioni';

  @override
  String matrixGridPilots(int count) {
    return '$count piloti';
  }

  @override
  String matrixGridUpToPilots(int count) {
    return 'fino a $count piloti';
  }

  @override
  String matrixGroupLabel(String letter) {
    return 'Gruppo $letter';
  }

  @override
  String matrixGroupMinimum(int min, String team) {
    return 'Minimo $min gruppi. La protezione di squadra tiene separati i compagni, e la squadra più grande$team ha $min piloti in gara.';
  }

  @override
  String matrixGroupPilots(int count, String plural) {
    return '$count pilota$plural';
  }

  @override
  String matrixGroupRow(String label) {
    return 'Gruppo $label';
  }

  @override
  String matrixGroupSeeded(int rounds) {
    return 'Uomini contro uomini con seeding: vengono estratte solo le $rounds fasi preliminari. Le fasi con seeding verranno estratte in seguito dai risultati preliminari.';
  }

  @override
  String matrixGroupSize(int size, String word) {
    return '$size$word';
  }

  @override
  String get matrixGroupSizesEnter =>
      'Inserisci i gruppi per giro per vedere le dimensioni dei gruppi.';

  @override
  String get matrixGroupSizesMore => 'Più gruppi che piloti in gara';

  @override
  String matrixGroupSizesTitle(
    int groups,
    String groupsPlural,
    String sizes,
    String pilotsPlural,
  ) {
    return '$groups gruppo$groupsPlural: $sizes pilota$pilotsPlural';
  }

  @override
  String matrixGroupsErrorLabel(String error) {
    return 'Gruppi per giro: $error';
  }

  @override
  String matrixGroupsFromRound(int round) {
    return 'Dal giro $round della matrice corrente.';
  }

  @override
  String get matrixGroupsLabel => 'Gruppi per giro';

  @override
  String matrixGroupsText(int count) {
    return '$count gruppi per giro';
  }

  @override
  String get matrixHideSummary => 'Nascondi riepilogo';

  @override
  String get matrixJumpFirst => 'Vai al primo';

  @override
  String get matrixLaneModeLabel => 'Modalità corsia';

  @override
  String get matrixLaneNone => 'Nessuna';

  @override
  String get matrixLaneNoneNote => 'I piloti non vengono assegnati a corsie.';

  @override
  String get matrixLaneRandom => 'Casuale';

  @override
  String get matrixLaneRandomNote =>
      'Ogni pilota ottiene una corsia in ogni gruppo.';

  @override
  String get matrixLaneUniformityLabel => 'Uniformità corsie';

  @override
  String get matrixLaneUniformitySub =>
      'distribuzione dell\'uso delle corsie, più basso è più uniforme; le corsie sono casuali all\'interno di ogni gruppo';

  @override
  String matrixLiveMatches(int count) {
    return '$count piloti corrispondono.';
  }

  @override
  String get matrixLiveNoMatches => 'Nessun pilota corrisponde.';

  @override
  String matrixLiveSelected(String name, int rounds) {
    return '$name evidenziato in $rounds giri. Pannello avversari aperto.';
  }

  @override
  String matrixLiveTeamFilter(String name, int count) {
    return 'Mostrando solo $name: $count piloti in ogni giro.';
  }

  @override
  String get matrixLoadFailed => 'La matrice non ha potuto essere caricata.';

  @override
  String get matrixLoading => 'Caricamento matrice…';

  @override
  String get matrixLoadingLabel => 'Caricamento matrice';

  @override
  String get matrixMaxRepeatsLabel => 'Ripetizioni massime';

  @override
  String get matrixMaxRepeatsSub => 'incontri massimi di una coppia';

  @override
  String matrixMeanAbsDeviation(String value) {
    return 'Deviazione assoluta media $value';
  }

  @override
  String get matrixMeetsAll => 'Incontra ogni altro pilota almeno una volta.';

  @override
  String matrixMoveBlockAlready(int round) {
    return 'Il pilota vola già in questo gruppo nel giro $round.';
  }

  @override
  String get matrixMoveBlockCurrent => 'Il pilota vola ora in questo gruppo.';

  @override
  String get matrixMoveBlockGroupLocked =>
      'Questo gruppo è bloccato. Sblocca prima il gruppo.';

  @override
  String get matrixMoveBlockRoundLocked =>
      'Questo giro è bloccato. Sblocca prima il giro.';

  @override
  String get matrixMoveBlockTeam =>
      'La protezione di squadra è attiva e un compagno di squadra vola in questo gruppo.';

  @override
  String get matrixMoveCancel => 'Annulla';

  @override
  String get matrixMoveChanged =>
      'La matrice o la gara è cambiata da quando questa pagina è stata caricata. Nulla è stato spostato. Ricarica per vedere la matrice corrente.';

  @override
  String get matrixMoveChecking => 'Verifica punteggi…';

  @override
  String get matrixMoveConfirm => 'Sposta pilota';

  @override
  String get matrixMoveConfirmDiscard => 'Scarta punteggio e sposta';

  @override
  String matrixMoveFrom(int round, String group) {
    return 'Ora vola nel giro $round, gruppo $group.';
  }

  @override
  String matrixMoveFromLane(int round, String group, int lane) {
    return 'Ora vola nel giro $round, gruppo $group, corsia $lane.';
  }

  @override
  String get matrixMoveGroupHeading => 'Sposta nel gruppo';

  @override
  String matrixMoveGroupLabel(String group) {
    return 'Gruppo $group';
  }

  @override
  String get matrixMoveGroupRequired =>
      'Scegli un gruppo in cui spostare il pilota.';

  @override
  String get matrixMoveLane => 'Corsia';

  @override
  String matrixMoveLaneFree(int lane) {
    return 'Corsia $lane';
  }

  @override
  String get matrixMoveLaneRequired => 'Scegli una corsia.';

  @override
  String matrixMoveLaneTaken(int lane, String name) {
    return 'Corsia $lane, occupata da $name';
  }

  @override
  String get matrixMoveLocked =>
      'L\'amministrazione è bloccata. Sblocca la gara per spostare un pilota.';

  @override
  String get matrixMoveMenu => 'Sposta';

  @override
  String get matrixMoveNetwork =>
      'Soar Score non può raggiungere il server. Nulla è stato spostato. Riprova.';

  @override
  String get matrixMoveNotEditable =>
      'I piloti possono essere spostati una volta estratta la matrice e fino al completamento della gara.';

  @override
  String get matrixMoveNotIdeal => 'Non ideale';

  @override
  String get matrixMoveReasonHasScores =>
      'I piloti in questo gruppo hanno già punteggi.';

  @override
  String get matrixMoveReasonHelp =>
      'Obbligatorio. Conservato con lo spostamento nella cronologia.';

  @override
  String get matrixMoveReasonLabel => 'Motivo';

  @override
  String get matrixMoveReasonRequired => 'Inserisci un motivo.';

  @override
  String get matrixMoveReasonRoundCompleted =>
      'Questo giro sembra essere completato.';

  @override
  String get matrixMoveReasonTeammate =>
      'Un compagno di squadra vola in questo gruppo.';

  @override
  String get matrixMoveRecommended => 'Consigliato';

  @override
  String get matrixMoveReload => 'Ricarica';

  @override
  String get matrixMoveRound => 'Giro';

  @override
  String matrixMoveRoundOption(int round) {
    return 'Giro $round';
  }

  @override
  String get matrixMoveScoredWarning =>
      'Questo volo ha un punteggio. Spostare il pilota lo scarta: il punteggio resta nella cronologia come reset e non conta più. Questo non è il modo standard per correggere un volo, quindi verifica di volerlo prima di continuare.';

  @override
  String matrixMoveScoresFailed(String error) {
    return 'I punteggi non hanno potuto essere verificati, quindi il pilota non è stato spostato. $error';
  }

  @override
  String get matrixMoveSourceGroupLocked =>
      'Il gruppo del pilota è bloccato. Sblocca il gruppo prima di spostare il pilota.';

  @override
  String get matrixMoveSourceRetired =>
      'Questo pilota si è ritirato e non può essere spostato.';

  @override
  String get matrixMoveSourceScoreLocked =>
      'Il punteggio del pilota è bloccato. Sblocca il punteggio prima di spostare il pilota.';

  @override
  String matrixMoveTitle(String name) {
    return 'Sposta $name';
  }

  @override
  String get matrixMoveWorking => 'Spostamento…';

  @override
  String get matrixMovedHeading => 'Spostamenti';

  @override
  String get matrixMovedLabel => 'Spostato';

  @override
  String matrixMovedLine(int round, String reason) {
    return 'Giro $round: $reason';
  }

  @override
  String get matrixNationalId => 'ID Nazionale';

  @override
  String get matrixNeedsAttention => 'Richiede attenzione';

  @override
  String get matrixNetworkFirstBody =>
      'La matrice non è stata estratta e la pagina non è cambiata. I tuoi valori sono conservati.';

  @override
  String get matrixNetworkTitle => 'Impossibile raggiungere il server';

  @override
  String matrixNeverMeets(int count) {
    return 'Non incontra mai ($count)';
  }

  @override
  String matrixNoGroupWith(String name) {
    return 'Piloti in nessun gruppo con $name.';
  }

  @override
  String get matrixNoMatrixIntro =>
      'Nessuna matrice di volo è stata estratta per questa gara. Estrai la prima matrice qui; in seguito puoi aggiungere giri e riestrarre i giri senza punteggio.';

  @override
  String get matrixNoMatrixTitle => 'Nessuna matrice estratta';

  @override
  String matrixNoPilotMatches(String query) {
    return 'Nessun pilota corrisponde a “$query”';
  }

  @override
  String get matrixNoTeam => 'Nessuna squadra';

  @override
  String matrixNonFlyingExcluded(int count, String plural) {
    return '$count partecipante$plural non in volo esclusi.';
  }

  @override
  String matrixNoteEdited(int configured) {
    return 'Differisce dal valore suggerito ($configured). Modificarlo qui non cambia la configurazione della gara.';
  }

  @override
  String matrixNoteFrom(String source, String text) {
    return 'Da $source: $text';
  }

  @override
  String get matrixNoteNoValue =>
      'La configurazione della gara non ha un valore. Inseriscilo qui, o impostalo in Configurazione.';

  @override
  String get matrixOpen => 'Apri';

  @override
  String get matrixOpenConfiguration => 'Apri Configurazione';

  @override
  String get matrixOpponentOnce => 'una volta';

  @override
  String matrixOpponentTimes(int count) {
    return '$count volte';
  }

  @override
  String matrixOpponentsCount(int met, int total) {
    return 'Avversari ($met di $total)';
  }

  @override
  String matrixOpponentsOf(String name) {
    return 'Avversari di $name';
  }

  @override
  String get matrixOpponentsSub =>
      'Incontri più frequenti prima. Le ripetizioni sono marcate.';

  @override
  String get matrixPilotActions => 'Azioni pilota';

  @override
  String matrixPilotMoved(String name) {
    return '$name spostato.';
  }

  @override
  String matrixPilotNo(String number) {
    return 'N. $number';
  }

  @override
  String get matrixPilotsInDrawLabel => 'Piloti nell\'estrazione';

  @override
  String matrixPilotsInDrawValue(int count, String plural) {
    return '$count pilota$plural in gara';
  }

  @override
  String matrixPilotsMatch(int count, String plural, String es) {
    return '$count pilota$plural corrispondono$es';
  }

  @override
  String matrixPilotsOnce(int count) {
    return '$count piloti, ciascuno una volta';
  }

  @override
  String matrixPlace(int round, String group) {
    return 'G$round · $group';
  }

  @override
  String matrixPlaceLane(String place, int lane) {
    return '$place · C$lane';
  }

  @override
  String matrixReFlightGroupLabel(String letter, int number) {
    return 'Gruppo $letter, rivolo $number';
  }

  @override
  String matrixReFlightGroupName(String letter, int number) {
    return '$letter, rivolo $number';
  }

  @override
  String get matrixReasonHint => 'Conservato nella cronologia della matrice';

  @override
  String get matrixReasonLabel => 'Motivo (facoltativo)';

  @override
  String get matrixRedrawAction => 'Riestrarre i giri';

  @override
  String get matrixRedrawActionBusy => 'Riestrazione dei giri…';

  @override
  String get matrixRedrawAllScored =>
      'Ogni giro ha un punteggio, quindi non c\'è nulla da riestrarre.';

  @override
  String get matrixRedrawButton => 'Riestrarre i giri senza punteggio';

  @override
  String get matrixRedrawConfirmTitle => 'Riestrarre i giri senza punteggio?';

  @override
  String matrixRedrawGroupLocked(int round) {
    return 'Un gruppo del giro $round è bloccato. Sbloccalo prima di riestrarlo.';
  }

  @override
  String matrixRedrawIntro(String span) {
    return 'Sostituisce i $span senza punteggio. I giri precedenti restano come sono e contano per chi ha incontrato chi. I piloti ritirati non vengono estratti. Ogni riestrazione usa un nuovo seme casuale a meno che tu non ne imposti uno in Avanzate.';
  }

  @override
  String matrixRedrawRoundLocked(int round) {
    return 'Il giro $round è bloccato. Sbloccalo prima di riestrarlo.';
  }

  @override
  String matrixRedrawRoundsNote(String span) {
    return 'Estrae $span al posto dei giri senza punteggio.';
  }

  @override
  String matrixRedrawRoundsRemoved(String span, String removed) {
    return 'Estrae $span. $removed verranno rimossi.';
  }

  @override
  String get matrixRedrawTitle => 'Riestrarre i giri senza punteggio';

  @override
  String get matrixReload => 'Ricarica';

  @override
  String get matrixReset => 'Reimposta';

  @override
  String matrixResetTo(String value) {
    return 'Reimposta a $value';
  }

  @override
  String matrixRoundLabel(int round) {
    return 'Fase $round';
  }

  @override
  String matrixRoundLabelNotDrawn(int round) {
    return 'Fase $round · non estratta';
  }

  @override
  String get matrixRoundLocked => 'Giro bloccato';

  @override
  String matrixRoundRow(int ordinal) {
    return 'Fase $ordinal';
  }

  @override
  String matrixRoundSpan(int count, int first, int last) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'giri $first a $last',
      one: 'giro $first',
    );
    return '$_temp0';
  }

  @override
  String matrixRoundTitle(int round) {
    return 'Giro $round';
  }

  @override
  String get matrixRoundsAdded => 'Giri aggiunti.';

  @override
  String get matrixRoundsConflict =>
      'La matrice è cambiata sul server. Ricarica per vedere lo stato corrente. I tuoi valori restano finché non ricarichi.';

  @override
  String get matrixRoundsLabel => 'Numero di giri';

  @override
  String get matrixRoundsNetworkFailure =>
      'La matrice non è stata modificata e la pagina non è cambiata. I tuoi valori sono conservati.';

  @override
  String get matrixRoundsRedrawn => 'Giri riestratti.';

  @override
  String get matrixRoundsRejected => 'Il server non ha modificato la matrice';

  @override
  String matrixRoundsText(int count) {
    return '$count giri';
  }

  @override
  String get matrixRoundsToAdd => 'Giri da aggiungere';

  @override
  String get matrixRoundsToDraw => 'Giri da estrarre';

  @override
  String get matrixRowHighlighted => ', evidenziato';

  @override
  String matrixRowLane(int lane) {
    return ', corsia $lane';
  }

  @override
  String matrixRowLaneShort(int lane) {
    return 'C$lane';
  }

  @override
  String get matrixRowMatched => ', corrispondenza di ricerca';

  @override
  String get matrixRowNoTeam => 'nessuna squadra';

  @override
  String matrixRowPilot(String number, String name) {
    return 'Pilota $number, $name';
  }

  @override
  String matrixRowRoundGroup(int round, String group) {
    return ', giro $round, gruppo $group';
  }

  @override
  String get matrixSeedCopied => 'Seme casuale copiato.';

  @override
  String get matrixSeedCountHelp =>
      'Avvii indipendenti eseguiti dal server. Il risultato più equo viene conservato.';

  @override
  String get matrixSeedCountLabel => 'Numero di semi';

  @override
  String get matrixSeedHelp =>
      'Stesso seme e impostazioni danno la stessa matrice. Lascia vuoto e il server ne sceglie uno.';

  @override
  String get matrixSeedHint => 'Scegline uno per me';

  @override
  String get matrixSeedLabel => 'Seme casuale';

  @override
  String get matrixSeededOneRound =>
      'I giri con seme vengono estratti uno alla volta.';

  @override
  String matrixSeededPrelimNote(int count) {
    return 'Ora vengono estratti solo i $count giri preliminari.';
  }

  @override
  String get matrixSeededRoundsLabel => 'Giri preliminari con seme';

  @override
  String matrixSeededRoundsText(int count) {
    return '$count giri preliminari con seme';
  }

  @override
  String matrixSeededStatusDone(int rounds) {
    return 'Man on Man con seme: $rounds giri preliminari, tutti con punteggio. Un giro con seme richiede anche punteggi ufficiali e classifiche correnti; il server lo verifica quando estrai.';
  }

  @override
  String matrixSeededStatusWaiting(int rounds, int missing) {
    return 'Man on Man con seme: $rounds giri preliminari, $missing voli ancora senza punteggio. Un giro con seme può essere estratto una volta che sono ufficiali.';
  }

  @override
  String get matrixSelectAgain =>
      'Seleziona di nuovo il pilota o premi Esc per cancellare.';

  @override
  String get matrixServerPrefix => 'Server: ';

  @override
  String get matrixServerRejected => 'Il server ha rifiutato l\'estrazione';

  @override
  String get matrixShowAllDrawn => 'Mostra tutte le fasi estratte';

  @override
  String get matrixShowAllRounds => 'Mostra tutte le fasi';

  @override
  String get matrixShowSummary => 'Mostra riepilogo';

  @override
  String get matrixSourceConfiguration => 'configurazione della gara';

  @override
  String get matrixSourceWizard => 'la procedura guidata Nuova gara';

  @override
  String get matrixSummarySaveFailed =>
      'La scelta del riepilogo non ha potuto essere salvata. Si applica finché non chiudi l\'app.';

  @override
  String matrixTableLabel(int page) {
    return 'Pagina $page';
  }

  @override
  String matrixTableLabelColumn(int page, int column) {
    return 'Pagina $page, colonna $column';
  }

  @override
  String get matrixTasksConfirmList =>
      'Compiti, salvati prima dell\'estrazione';

  @override
  String get matrixTasksConfirmStay => 'Questi compiti restano';

  @override
  String get matrixTasksContestSaved =>
      'La tua gara e i suoi compiti sono salvati';

  @override
  String matrixTasksGoToRound(int round) {
    return 'Vai al round $round';
  }

  @override
  String get matrixTasksIntroAdd =>
      'I suggerimenti e gli avvisi tengono anche conto dei round già presenti nella matrice.';

  @override
  String get matrixTasksIntroDraw =>
      'L’estrazione decide chi vola con chi. I compiti decidono cosa si vola in ogni round. Quando estrai, i tuoi compiti vengono salvati prima.';

  @override
  String get matrixTasksIntroRedraw =>
      'I gruppi vengono estratti di nuovo. I compiti restano e puoi ancora modificarli qui.';

  @override
  String get matrixTasksKeptAdd =>
      'I tuoi compiti sono salvati. I round non sono stati aggiunti.';

  @override
  String get matrixTasksKeptCancelled =>
      'Hai annullato l\'estrazione. Tutto qui sotto è come lo avevi lasciato.';

  @override
  String get matrixTasksKeptDraw =>
      'I tuoi compiti sono salvati. La matrice non è stata estratta.';

  @override
  String get matrixTasksKeptFailed =>
      'Tutto qui sotto è come lo avevi lasciato, quindi puoi riprovare.';

  @override
  String get matrixTasksKeptNoAnswer =>
      'Il server non ha risposto. Tutto qui sotto è come lo avevi lasciato, quindi puoi riprovare.';

  @override
  String get matrixTasksKeptRedraw =>
      'I tuoi compiti sono salvati. I round non sono stati estratti di nuovo.';

  @override
  String get matrixTasksLeaveBody =>
      'I compiti che hai modificato non sono salvati e andranno perduti.';

  @override
  String get matrixTasksLeaveDiscard => 'Esci senza salvare';

  @override
  String get matrixTasksLeaveKeep => 'Continua a modificare';

  @override
  String get matrixTasksLeaveTitle => 'Vuoi uscire senza salvare i compiti?';

  @override
  String get matrixTasksNeedRounds =>
      'Inserisci un numero valido di round per scegliere i loro compiti.';

  @override
  String matrixTasksNeeded(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I round $rounds hanno bisogno di un compito.',
      one: 'Il round $rounds ha bisogno di un compito.',
    );
    return '$_temp0';
  }

  @override
  String get matrixTasksNotSaved => 'I tuoi compiti non sono stati salvati';

  @override
  String matrixTasksNotSavedBody(String reason) {
    return '$reason I compiti che hai scelto restano qui.';
  }

  @override
  String get matrixTasksNotSavedChanged =>
      'La gara è stata modificata sul server. Ricarica per ottenere la versione più recente. I compiti che hai scelto restano qui.';

  @override
  String get matrixTasksNotSavedDraw =>
      'I tuoi compiti non sono stati salvati, quindi non è stato estratto nulla';

  @override
  String get matrixTasksRemovalFailed =>
      'I round sono stati estratti di nuovo, ma i compiti dei round eliminati non hanno potuto essere rimossi. Verranno suggeriti quando aggiungerai round.';

  @override
  String matrixTasksRemovedDraw(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Salvando o estraendo si eliminano questi compiti:',
      one: 'Salvando o estraendo si elimina questo compito:',
    );
    return '$_temp0';
  }

  @override
  String get matrixTasksRemovedHint =>
      'Aumenta di nuovo il numero di round per annullare questa azione.';

  @override
  String matrixTasksRemovedRedraw(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La nuova estrazione elimina questi round e i loro compiti:',
      one: 'La nuova estrazione elimina questo round e il suo compito:',
    );
    return '$_temp0';
  }

  @override
  String matrixTasksRoundsEdited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I compiti salvati riguardano $count round.',
      one: 'I compiti salvati riguardano 1 round.',
    );
    return '$_temp0';
  }

  @override
  String get matrixTasksRoundsEmpty =>
      'Ogni round riceve un compito qui sotto.';

  @override
  String matrixTasksRoundsFromTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count round',
      one: '1 round',
    );
    return 'Dai compiti salvati: $_temp0';
  }

  @override
  String matrixTasksRoundsFull(int max) {
    return 'Questa gara ha già $max round, il massimo possibile.';
  }

  @override
  String get matrixTasksSave => 'Salva compiti';

  @override
  String get matrixTasksSavedOnly =>
      'Compiti salvati. La matrice non è ancora estratta.';

  @override
  String get matrixTasksSaving => 'Salvataggio dei compiti…';

  @override
  String get matrixTasksStored => 'I compiti sono salvati';

  @override
  String get matrixTasksUnsaved =>
      'Le modifiche ai compiti non sono ancora salvate';

  @override
  String matrixTeamFilterLabel(String name) {
    return 'Squadra: $name';
  }

  @override
  String get matrixTeamProtectionNote =>
      'I compagni di squadra non volano mai nello stesso gruppo.';

  @override
  String get matrixTeamProtectionSeededOffNote =>
      'Disattivato perché l\'ordine con seme è attivo.';

  @override
  String get matrixTeamsOutlinedNote =>
      'Le squadre 13 e oltre usano marcatori tratteggiati. Le loro lettere restano uniche.';

  @override
  String get matrixTryAgain => 'Riprova';

  @override
  String get matrixUnavailableBody =>
      'Soar Score non può raggiungere il server, quindi la matrice non può essere mostrata. Nulla in questa gara è cambiato.';

  @override
  String get matrixUnavailableTitle => 'Matrice non disponibile';

  @override
  String get matrixUnmetLabel => 'Avversari non incontrati';

  @override
  String get matrixUnmetSub => 'coppie che non si incontrano mai';

  @override
  String get matrixValueOff => 'Disattivato';

  @override
  String get matrixValueOn => 'Attivato';

  @override
  String get modelsAddButton => 'Aggiungi un modello';

  @override
  String modelsCellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelli',
      one: '1 modello',
    );
    return '$_temp0';
  }

  @override
  String get modelsCellNone => 'Nessun modello inserito';

  @override
  String get modelsCellNoneTooltip =>
      'Un pilota senza modello va bene. Puoi aggiungere modelli in qualsiasi momento.';

  @override
  String modelsDetailContestId(String value) {
    return 'Concorso $value';
  }

  @override
  String modelsDetailModelId(String value) {
    return 'ID $value';
  }

  @override
  String get modelsDialogEmpty =>
      'Nessun modello al momento. Il concorso può procedere senza di essi.';

  @override
  String modelsDialogTitle(String name) {
    return 'Modelli per $name';
  }

  @override
  String get modelsDone => 'Fatto';

  @override
  String get modelsDuplicate =>
      'Questo pilota ha già un modello con lo stesso nome, produttore e ID.';

  @override
  String modelsEditEntry(String model) {
    return 'Modifica $model';
  }

  @override
  String modelsEditTooltip(String name) {
    return 'Modifica i modelli di $name';
  }

  @override
  String get modelsFieldContestId => 'Identificativo del concorso';

  @override
  String get modelsFieldContestIdHelper =>
      'Applicato da te per questo concorso, come un numero di serie';

  @override
  String get modelsFieldManufacturer => 'Produttore';

  @override
  String get modelsFieldModelId => 'ID modello';

  @override
  String get modelsFieldModelIdHelper =>
      'La marcatura che il pilota ha messo sul modello';

  @override
  String get modelsFieldName => 'Nome modello *';

  @override
  String get modelsFormCancel => 'Annulla';

  @override
  String get modelsNameRequired => 'Inserisci un nome per il modello.';

  @override
  String get modelsPickHint => 'Oppure inseriscine uno nuovo qui sotto';

  @override
  String get modelsPickLabel => 'Scegli uno dei loro modelli';

  @override
  String get modelsProfileRetry => 'Riprova';

  @override
  String get modelsProfileUnavailable =>
      'Impossibile caricare i modelli salvati. Puoi comunque inserire un modello.';

  @override
  String modelsRemoveEntry(String model) {
    return 'Rimuovi $model';
  }

  @override
  String get modelsSaveAdd => 'Aggiungi modello';

  @override
  String get modelsSaveEdit => 'Salva modello';

  @override
  String modelsSaveFailed(String error) {
    return 'Impossibile salvare il modello. $error';
  }

  @override
  String get modelsStale =>
      'I modelli di questo pilota sono stati modificati altrove. Chiudi questa finestra per aggiornarli, poi riprova.';

  @override
  String get panelsDescription =>
      'I pannelli che nascondi o minimizzi, come il riepilogo della matrice, rimarranno così su questo dispositivo per il tuo account, in ogni gara.';

  @override
  String get panelsHeading => 'Pannelli';

  @override
  String get panelsResetButton => 'Reimposta i pannelli sui valori predefiniti';

  @override
  String get panelsResetDone =>
      'I pannelli sono tornati ai valori predefiniti.';

  @override
  String get panelsResetSaveFailed =>
      'La reimpostazione non può essere salvata. Si applica fino alla chiusura dell\'app.';

  @override
  String get participantActionCopy => 'Copia URL di invito';

  @override
  String get participantActionRegenerate => 'Rigenera URL di invito';

  @override
  String get participantActionRemove => 'Rimuovi';

  @override
  String get participantActionSend => 'Invia invito';

  @override
  String get participantActions => 'Azioni partecipante';

  @override
  String get participantBulkNothing => 'Nessuna voce inserita';

  @override
  String get participantBulkSelectionHasFlights =>
      'La selezione contiene un pilota con voli.';

  @override
  String get participantClassNone => 'Nessuna classe';

  @override
  String get participantClassNotScored => 'Non classificato';

  @override
  String get participantClassRequired => 'Obbligatoria';

  @override
  String participantClassSemantics(String name) {
    return 'Classe per $name';
  }

  @override
  String get participantColumnClass => 'Classe *';

  @override
  String get participantColumnEmail => 'Email';

  @override
  String get participantColumnModels => 'Modelli';

  @override
  String get participantColumnName => 'Nome';

  @override
  String get participantColumnPilotNo => 'N. pilota';

  @override
  String get participantColumnRole => 'Ruolo';

  @override
  String get participantColumnStatus => 'Stato';

  @override
  String get participantColumnTeam => 'Squadra';

  @override
  String get participantDiscardAndLeave => 'Scarta e parti';

  @override
  String get participantEditorAddTitle => 'Aggiungi partecipante';

  @override
  String get participantEditorAddToContest => 'Aggiungi alla gara';

  @override
  String participantEditorAddedSnack(String name) {
    return '$name aggiunto';
  }

  @override
  String get participantEditorBackToWizard =>
      'Torna alla configurazione della gara';

  @override
  String get participantEditorCancel => 'Annulla';

  @override
  String get participantEditorChangeEmail => 'Cambia l\'email';

  @override
  String get participantEditorChooseOption =>
      'Scegli un\'opzione sopra per continuare.';

  @override
  String get participantEditorClearKept => 'Svuotali';

  @override
  String get participantEditorCountry => 'Paese';

  @override
  String get participantEditorDiscard => 'Scarta';

  @override
  String get participantEditorDiscardAndClose => 'Chiudi e scarta';

  @override
  String get participantEditorDiscardBody =>
      'Le tue modifiche non salvate andranno perse.';

  @override
  String get participantEditorDiscardClosing =>
      'Chiudendo l\'app, le tue modifiche non salvate a questo partecipante andranno perse.';

  @override
  String get participantEditorDiscardTitle => 'Scartare le modifiche?';

  @override
  String participantEditorDuplicateAdds(String name) {
    return 'Aggiunge $name a questa gara. Nulla di nuovo viene creato e ciò che hai digitato qui non viene salvato.';
  }

  @override
  String get participantEditorDuplicateCompare =>
      'Confronta i due e scegli. Il confronto ignora maiuscole e minuscole.';

  @override
  String get participantEditorDuplicateEntered => 'Quello che hai inserito';

  @override
  String get participantEditorDuplicateExisting => 'Partecipante esistente';

  @override
  String get participantEditorDuplicateLead =>
      'Decisione necessaria. Nulla è stato salvato.';

  @override
  String participantEditorDuplicateNote(String name) {
    return 'Due partecipanti non possono condividere un\'email. Torna indietro e inseriscine una diversa per $name.';
  }

  @override
  String participantEditorDuplicateOpens(String name) {
    return 'Apre $name. Nulla di nuovo viene creato e ciò che hai digitato qui non viene salvato.';
  }

  @override
  String get participantEditorDuplicateTitle =>
      'Qualcuno con questa email esiste già';

  @override
  String participantEditorEmailPrefix(String letter) {
    return 'Email nascosta, inizia con $letter';
  }

  @override
  String get participantEditorKeepClubLocation =>
      'Mantieni club e posizione per il prossimo partecipante';

  @override
  String get participantEditorKeepClubLocationSub =>
      'Usato da Salva e aggiungi un altro, quindi una riga di piloti di un club ne ha bisogno una sola volta.';

  @override
  String get participantEditorKeepEditing => 'Continua a modificare';

  @override
  String participantEditorKeptTitle(String name) {
    return 'Club e posizione mantenuti da $name.';
  }

  @override
  String get participantEditorLoadFailedTitle =>
      'Impossibile caricare questo partecipante';

  @override
  String get participantEditorLoading => 'Caricamento partecipante';

  @override
  String get participantEditorLoadingText => 'Caricamento partecipante…';

  @override
  String get participantEditorNoClub => 'Nessun club';

  @override
  String get participantEditorNoLocation => 'Nessuna posizione';

  @override
  String get participantEditorNoName => 'Nessun nome';

  @override
  String get participantEditorReloadLatest => 'Ricarica la loro versione';

  @override
  String get participantEditorResolveConflict =>
      'Risolvi il conflitto sopra per salvare.';

  @override
  String get participantEditorReuseDetails =>
      'I dettagli vengono riutilizzati in ogni gara a cui li aggiungi.';

  @override
  String get participantEditorReviewApply => 'Salva con queste scelte';

  @override
  String get participantEditorReviewBlank => '(vuoto)';

  @override
  String get participantEditorReviewBody =>
      'Scegli il valore da mantenere per ogni campo che differisce. I campi che hai modificato partono dalla tua versione; i campi modificati solo da loro partono dalla loro versione.';

  @override
  String get participantEditorReviewReload => 'Ricarica la loro versione';

  @override
  String get participantEditorReviewStart => 'Rivedi le differenze';

  @override
  String get participantEditorReviewTheirVersion => 'La loro versione';

  @override
  String get participantEditorReviewTitle => 'Rivedi le differenze';

  @override
  String get participantEditorReviewYourVersion => 'La tua versione';

  @override
  String get participantEditorSaveAnother => 'Salva e aggiungi un altro';

  @override
  String get participantEditorSaveChanges => 'Salva modifiche';

  @override
  String get participantEditorSaveFailedKept =>
      'Nulla è stato salvato e le tue inserzioni sono mantenute, quindi è sicuro riprovare.';

  @override
  String get participantEditorSaveFailedTitle => 'Impossibile salvare';

  @override
  String get participantEditorSaveFailedTry => 'Riprova';

  @override
  String get participantEditorSaving => 'Salvataggio…';

  @override
  String participantEditorStaleBody(String fields, String verb) {
    return '$fields$verb modificati altrove. Niente è stato salvato e le tue modifiche sono state conservate.';
  }

  @override
  String get participantEditorStaleTitle =>
      'Questo partecipante è stato modificato altrove da quando l\'hai aperto.';

  @override
  String participantEditorStorage(String storage) {
    return 'Archiviazione: $storage';
  }

  @override
  String get participantEditorThisPerson => 'questa persona';

  @override
  String get participantEditorUnsaved => 'Modifiche non salvate';

  @override
  String get participantEditorUseExisting => 'Usa partecipante esistente';

  @override
  String get participantEditorWas => 'era';

  @override
  String get participantEditorWere => 'erano';

  @override
  String get participantEmailHas => 'Ha email';

  @override
  String get participantEmailHasExplanation => 'Email presente nel profilo';

  @override
  String get participantEmailNone => 'Nessuna';

  @override
  String get participantEmailNoneExplanation => 'Nessuna email nel profilo';

  @override
  String get participantEmailPrivate => 'Privato';

  @override
  String get participantEmailPrivateExplanation =>
      'Questa persona non ha autorizzato la visualizzazione della propria email.';

  @override
  String participantLeaveBody(int count, String plural, String action) {
    return 'Hai modifiche non salvate per $count partecipante$plural. $action le scarta.';
  }

  @override
  String get participantLeaveClosing => 'Chiusura dell\'app';

  @override
  String get participantLeaveLeaving => 'Partenza';

  @override
  String get participantLeaveTitle => 'Partire con modifiche non salvate?';

  @override
  String get participantLoadFailed => 'Impossibile caricare i partecipanti.';

  @override
  String get participantLoading => 'Caricamento dei partecipanti';

  @override
  String get participantNameFlights => 'Ha voli';

  @override
  String participantNeeds(String issues) {
    return 'Richiede $issues';
  }

  @override
  String get participantNoApi => 'Nessun client API disponibile.';

  @override
  String get participantReady => 'Pronto';

  @override
  String get participantRemoveHasFlights =>
      'I piloti con voli non possono essere rimossi.';

  @override
  String get participantRemoveUnavailable =>
      'I partecipanti non possono essere rimossi da questa gara in questo momento.';

  @override
  String participantRoleNotAvailable(String role) {
    return '$role (non disponibile: ha voli)';
  }

  @override
  String participantRoleSemantics(String name) {
    return 'Ruolo per $name';
  }

  @override
  String participantSelect(String name) {
    return 'Seleziona $name';
  }

  @override
  String get participantSelectAll => 'Seleziona tutto';

  @override
  String get participantStatusNonFlying => 'Non in volo';

  @override
  String get participantStay => 'Rimani';

  @override
  String get participantTeamNone => 'Nessuna squadra';

  @override
  String participantTeamSemantics(String name) {
    return 'Squadra per $name';
  }

  @override
  String get participantThisContest => 'questa gara';

  @override
  String get participantsBackToParticipants => 'Torna ai partecipanti';

  @override
  String get participantsCity => 'Città';

  @override
  String get participantsClub => 'Club';

  @override
  String participantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partecipanti',
      one: '1 partecipante',
    );
    return '$_temp0';
  }

  @override
  String participantsCountOf(int shown, int total) {
    return '$shown di $total';
  }

  @override
  String get participantsCountry => 'Paese';

  @override
  String get participantsDeleteCancel => 'Annulla';

  @override
  String get participantsDeleteConfirm => 'Elimina';

  @override
  String participantsDeleteContent(String name) {
    return '$name verrà rimosso dalla tua lista dei partecipanti.';
  }

  @override
  String get participantsDeleteTitle => 'Eliminare il partecipante?';

  @override
  String participantsDeleteTooltip(String name) {
    return 'Elimina $name';
  }

  @override
  String get participantsEdit => 'Modifica';

  @override
  String get participantsEmailPrivate =>
      'Email (privata, usata solo per il matching)';

  @override
  String get participantsEmpty => 'Nessun partecipante al momento.';

  @override
  String get participantsEmptyImportHint =>
      'Hai un elenco di piloti? Importalo da un file CSV.';

  @override
  String get participantsEmptyText =>
      'Aggiungi persone salvate in precedenza o creane una nuova.';

  @override
  String get participantsEmptyTitle => 'Nessun partecipante al momento';

  @override
  String get participantsFaiNumber => 'Numero FAI';

  @override
  String get participantsLabelLocal => 'Locale';

  @override
  String get participantsLabelRemote => 'Remoto';

  @override
  String get participantsLoadFailed => 'Impossibile caricare i partecipanti.';

  @override
  String get participantsLoading => 'Caricamento dei partecipanti';

  @override
  String get participantsNationalOrgId => 'ID organizzazione nazionale';

  @override
  String get participantsNoMatch => 'Nessun partecipante corrisponde.';

  @override
  String get participantsRefreshDetails => 'Aggiorna';

  @override
  String participantsRefreshDetailsTooltip(String name) {
    return 'Verifica i dettagli di $name nel catalogo dei piloti';
  }

  @override
  String get participantsSearchHint =>
      'Cerca per nome, email, numero FAI o documento d\'identità nazionale';

  @override
  String get participantsSectionContact => 'Contatto';

  @override
  String get participantsSectionIdentification => 'Identificazione';

  @override
  String get participantsSectionLocation => 'Posizione';

  @override
  String get participantsState => 'Stato/provincia';

  @override
  String get participantsTableLabel => 'Partecipanti alla gara';

  @override
  String get participantsTitle => 'Partecipanti';

  @override
  String get pilotAccountsCheckRest => 'Controlla il resto';

  @override
  String get pilotAccountsFindButton => 'Cerca account dei piloti';

  @override
  String pilotAccountsFoundHeading(int count) {
    return 'Account di piloti trovati: $count';
  }

  @override
  String get pilotAccountsFoundHint =>
      'Il collegamento unisce l’account del pilota alla tua scheda pilota. I dati del tuo pilota non cambiano.';

  @override
  String pilotAccountsLinkButton(int count) {
    return 'Collega $count selezionati';
  }

  @override
  String pilotAccountsLinkFailed(int count) {
    return 'Impossibile collegare: $count. Potrebbero non essere più elencati. Puoi riprovare.';
  }

  @override
  String pilotAccountsLinked(int count) {
    return 'Collegati: $count.';
  }

  @override
  String get pilotAccountsLinking => 'Collegamento degli account dei piloti…';

  @override
  String get pilotAccountsNoneFound =>
      'Nessun account di pilota elencato corrisponde.';

  @override
  String pilotAccountsNotChecked(int count) {
    return 'Non ancora controllati: $count.';
  }

  @override
  String get pilotAccountsOffer =>
      'Alcuni di questi piloti potrebbero già avere un account RC Soar Score. Puoi cercarli nell’elenco dei piloti e collegarli. Vengono trovati solo i piloti che hanno scelto di essere elencati.';

  @override
  String pilotAccountsRateLimited(int count) {
    return 'Troppe richieste per ora. Ancora da fare: $count. Riprova tra qualche minuto.';
  }

  @override
  String get pilotAccountsSearching => 'Ricerca nell’elenco dei piloti…';

  @override
  String pilotAccountsSkipped(int count) {
    return 'Non cercati: $count (senza email, numero FAI o ID nazionale, oppure già collegati).';
  }

  @override
  String get pilotAccountsUnavailable =>
      'Impossibile raggiungere l’elenco dei piloti. Riprova più tardi.';

  @override
  String get pilotCardsCancel => 'Annulla';

  @override
  String get pilotCardsDismiss => 'Ignora';

  @override
  String get pilotCardsFailedLead =>
      'I codici QR non hanno potuto essere creati.';

  @override
  String get pilotCardsFailedText =>
      'Nessun codice QR è stato aggiunto. Controlla la connessione e riprova, oppure stampa senza codici QR.';

  @override
  String get pilotCardsLoadCodes => 'Carica codici QR';

  @override
  String get pilotCardsLoadFailedLead =>
      'I codici QR non hanno potuto essere caricati.';

  @override
  String get pilotCardsLoadFailedText =>
      'Le carte vengono stampate senza codici QR finché non vengono caricate. Controlla la connessione e riprova.';

  @override
  String get pilotCardsMissingAll =>
      'Alcune carte non hanno un codice QR. Invia inviti per aggiungerli.';

  @override
  String pilotCardsMissingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte hanno',
      one: '1 carta ha',
    );
    return '$_temp0 nessun codice QR. Invia inviti per aggiungerli.';
  }

  @override
  String get pilotCardsMissingLead => 'Nessun codice QR.';

  @override
  String pilotCardsMissingReason(String reason) {
    return '$reason Puoi comunque stampare senza codici QR.';
  }

  @override
  String get pilotCardsNotLoadedLead => 'I codici QR sono stati creati.';

  @override
  String get pilotCardsNotLoadedText =>
      'I codici QR non hanno potuto essere caricati, quindi le carte non li mostrano ancora. Non c\'è bisogno di crearli di nuovo: esistono già.';

  @override
  String get pilotCardsOfflineLead => 'Offline.';

  @override
  String get pilotCardsOfflineText =>
      'Connettiti per inviare inviti. I codici QR già emessi vengono comunque stampati.';

  @override
  String pilotCardsQrCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count codici QR',
      one: '1 codice QR',
    );
    return '$_temp0';
  }

  @override
  String pilotCardsReminderNone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nessuna di queste $count carte ha ancora un codice QR.',
      one: 'Questa carta non ha ancora un codice QR.',
    );
    return '$_temp0 I piloti senza uno non possono scansionare per inserire i punteggi.';
  }

  @override
  String get pilotCardsReminderOffline =>
      'Sei offline, quindi gli inviti non possono essere inviati ora. I codici QR già emessi vengono comunque stampati.';

  @override
  String get pilotCardsReminderSend => 'Invia inviti e stampa';

  @override
  String pilotCardsReminderSome(int missing, int selected) {
    String _temp0 = intl.Intl.pluralLogic(
      selected,
      locale: localeName,
      other: '$selected carte',
      one: '1 carta',
    );
    String _temp1 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: 'non hanno',
      one: 'non ha',
    );
    return '$missing di $_temp0 $_temp1 ancora un codice QR. I piloti senza uno non possono scansionare per inserire i punteggi.';
  }

  @override
  String get pilotCardsReminderTitle =>
      'Alcune carte verranno stampate senza codici QR.';

  @override
  String get pilotCardsReminderUnsynced =>
      'Questa gara non è stata sincronizzata, quindi i codici QR non possono ancora essere creati.';

  @override
  String get pilotCardsReminderWithout => 'Stampa senza codici QR';

  @override
  String get pilotCardsResendLead => 'Ogni carta ha un codice QR.';

  @override
  String get pilotCardsResendText =>
      'Per inviare di nuovo via email il loro collegamento a questi piloti, invia inviti. Nulla di nuovo viene creato.';

  @override
  String get pilotCardsRetry => 'Riprova';

  @override
  String get pilotCardsSendAction => 'Invia inviti';

  @override
  String get pilotCardsSendBody =>
      'Verrà creato un collegamento e un codice QR per ciascuno di questi piloti che non ne ha, in modo che le carte possano portarli. I piloti con un indirizzo email in archivio riceveranno anche il loro collegamento via email.';

  @override
  String get pilotCardsSendConfirm => 'Invia inviti';

  @override
  String get pilotCardsSendCountNote =>
      ' — uno per pilota, lo stesso in ogni ristampa.';

  @override
  String get pilotCardsSendTitle => 'Invia inviti?';

  @override
  String get pilotCardsSendingLead => 'Creazione dei codici QR.';

  @override
  String pilotCardsSendingText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count codici QR',
      one: '1 codice QR',
    );
    return 'Creazione di $_temp0. La stampa è in pausa finché i codici non sono pronti; puoi continuare a modificare le opzioni.';
  }

  @override
  String get pilotCardsSentLead => 'Codici QR creati.';

  @override
  String get pilotCardsSentText => 'Le carte li portano ora.';

  @override
  String get pilotCardsUnavailableLinks =>
      'Alcuni inviti non possono essere mostrati come codici QR perché il segreto degli inviti del server è cambiato dopo che sono stati emessi.';

  @override
  String get pilotCardsUnavailableServer =>
      'Questo server non emette inviti, quindi i codici QR non possono essere creati.';

  @override
  String get pilotCardsUnavailableSignIn =>
      'Effettua l\'accesso per inviare inviti.';

  @override
  String get pilotCardsUnavailableVersion =>
      'L\'invio degli inviti non è ancora disponibile in questa versione dell\'app.';

  @override
  String get pilotCardsUnsyncedLead => 'Nessun codice QR ancora.';

  @override
  String get pilotCardsUnsyncedText =>
      'Questa gara è stata organizzata offline e non è stata sincronizzata. Sincronizzala prima per creare i codici QR. Le carte vengono stampate senza di essi.';

  @override
  String get pilotImportButton => 'Importa piloti da GliderScore…';

  @override
  String get pilotImportChangedDuringReview =>
      'I tuoi partecipanti sono cambiati mentre stavi rivedendo. Rivedi di nuovo prima di importare.';

  @override
  String get pilotImportChoiceAdd => 'Aggiungi come nuovo';

  @override
  String get pilotImportChoiceSkip => 'Salta';

  @override
  String pilotImportChoiceUpdate(String name) {
    return 'Aggiorna $name';
  }

  @override
  String get pilotImportChooseAgain => 'Scegli un file di nuovo';

  @override
  String get pilotImportChooseButton => 'Scegli file…';

  @override
  String get pilotImportConfirm => 'Importa';

  @override
  String get pilotImportConflict =>
      'I loro indirizzi email e numeri di registrazione corrispondono a persone diverse nella tua lista.';

  @override
  String pilotImportCountryNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piloti non hanno un paese riconosciuto.',
      one: '1 pilota non ha un paese riconosciuto.',
    );
    return '$_temp0';
  }

  @override
  String pilotImportCsvBadEmails(int count, String rows) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Gli indirizzi email delle righe $rows non sono validi e sono stati lasciati vuoti.',
      one:
          'L’indirizzo email della riga $rows non è valido ed è stato lasciato vuoto.',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportCsvButton => 'Importa piloti da CSV…';

  @override
  String pilotImportCsvDuplicateOfRow(int row) {
    return 'Sembra il pilota della riga $row.';
  }

  @override
  String get pilotImportCsvEmpty =>
      'Il file è vuoto. Aggiungi una riga di intestazione e un pilota per riga.';

  @override
  String get pilotImportCsvIntro =>
      'Scegli un file CSV con un pilota per riga. Il file viene letto qui e controlli i piloti prima che venga salvato qualcosa.';

  @override
  String get pilotImportCsvLinkFailed => 'Impossibile aprire il link.';

  @override
  String pilotImportCsvMissingColumn(String columns) {
    return 'Nella riga di intestazione manca: $columns.';
  }

  @override
  String get pilotImportCsvSchemaLink => 'Come formattare il file';

  @override
  String pilotImportCsvSkippedRows(int count, String rows) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Le righe $rows non hanno nome o cognome e sono state escluse.',
      one: 'La riga $rows non ha nome o cognome ed è stata esclusa.',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportCsvTemplateLink => 'Scarica il modello';

  @override
  String get pilotImportCsvTitle => 'Importa piloti da CSV';

  @override
  String pilotImportCsvTooLarge(int kb) {
    return 'Il file supera $kb KB. Dividi il file e importa le parti.';
  }

  @override
  String pilotImportCsvTooManyRows(int count, int max) {
    return 'Il file contiene $count piloti, ma un’importazione ne accetta al massimo $max. Dividi il file e importa le parti.';
  }

  @override
  String get pilotImportCsvUnreadable =>
      'Impossibile leggere il file come testo UTF-8. Salvalo come CSV (UTF-8) e riprova.';

  @override
  String pilotImportCsvUnusedColumns(String columns) {
    return 'Colonne non utilizzate: $columns.';
  }

  @override
  String pilotImportDone(int added, int updated, int unchanged, int skipped) {
    return 'Aggiunti $added, aggiornati $updated, invariati $unchanged, esclusi $skipped.';
  }

  @override
  String get pilotImportDoneButton => 'Fatto';

  @override
  String pilotImportDroppedDetails(String columns) {
    return 'Non importati, perché i partecipanti non hanno spazio per loro: $columns.';
  }

  @override
  String get pilotImportDuplicateInFile =>
      'Sembra un altro pilota precedente in questo file.';

  @override
  String pilotImportFailed(String reason) {
    return 'L\'importazione non ha funzionato. $reason';
  }

  @override
  String get pilotImportFieldCity => 'città';

  @override
  String get pilotImportFieldClub => 'club';

  @override
  String get pilotImportFieldCountry => 'paese';

  @override
  String get pilotImportFieldEmail => 'email';

  @override
  String get pilotImportFieldFai => 'numero FAI';

  @override
  String get pilotImportFieldFirstName => 'nome';

  @override
  String get pilotImportFieldLastName => 'cognome';

  @override
  String get pilotImportFieldNationalId => 'ID nazionale';

  @override
  String get pilotImportFieldState => 'stato';

  @override
  String get pilotImportLinkReview =>
      'In attesa della tua decisione nella sincronizzazione dell\'account: due dispositivi hanno collegato questo pilota a partecipanti diversi.';

  @override
  String get pilotImportLinkReviewPending =>
      'Un pilota in questa importazione è stato collegato a partecipanti diversi su due dispositivi. Decidi il collegamento nella sincronizzazione dell\'account, poi rivedi di nuovo.';

  @override
  String get pilotImportManagedElsewhere =>
      'Un altro computer gestisce i collegamenti dei piloti GliderScore memorizzati per questo account, quindi questa importazione non può riutilizzarli o modificarli. Puoi importare senza collegamenti memorizzati: confermi tu stesso ogni corrispondenza e i collegamenti salvati restano invariati.';

  @override
  String get pilotImportManagedElsewhereNow =>
      'Un altro computer gestisce ora i collegamenti dei piloti memorizzati, quindi nulla è stato salvato. Rivedi di nuovo, poi importa senza collegamenti memorizzati.';

  @override
  String get pilotImportNoPilots =>
      'Nessun pilota è stato trovato in questo file.';

  @override
  String pilotImportReading(String file) {
    return 'Lettura di $file…';
  }

  @override
  String get pilotImportReviewAgain => 'Rivedi di nuovo';

  @override
  String get pilotImportSaving => 'Salvataggio dei piloti…';

  @override
  String pilotImportSkippedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count righe non potevano essere utilizzate (nessun nome o numero pilota).',
      one: '1 riga non poteva essere utilizzata (nessun nome o numero pilota).',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportSourceChanged =>
      'I dettagli di GliderScore sono cambiati. Seleziona per approvare questa importazione.';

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
          '$count piloti di test GliderScore (cognome che inizia con ZZ) sono stati esclusi.',
      one: '1 pilota di test GliderScore (cognome che inizia con ZZ) è stato escluso.',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportTitle => 'Importa piloti da GliderScore';

  @override
  String get pilotImportTruncated =>
      'Il file contiene più piloti di quanti ne possano essere letti. Alcuni mancano.';

  @override
  String get pilotImportUnavailable =>
      'L\'importazione da GliderScore non è disponibile su questo computer.';

  @override
  String pilotImportWillUpdate(String fields) {
    return 'Aggiornato: $fields';
  }

  @override
  String get pilotImportWithoutLinks =>
      'Importa senza collegamenti memorizzati';

  @override
  String get pilotImportWithoutLinksActive =>
      'Importazione senza collegamenti memorizzati: conferma ogni corrispondenza qui sotto. I collegamenti salvati restano invariati.';

  @override
  String get pilotLinkReviewChanged =>
      'Il collegamento di questo pilota è cambiato mentre stavi rivedendo. Il confronto è stato aggiornato; decidi di nuovo.';

  @override
  String get pilotLinkReviewIntro =>
      'Due dispositivi hanno collegato questo pilota a partecipanti diversi. Scegli il partecipante a cui questo pilota è collegato su ogni dispositivo.';

  @override
  String pilotLinkReviewKeep(String name) {
    return 'Mantieni $name';
  }

  @override
  String pilotLinkReviewKept(String name) {
    return 'Collegamento che l\'account ha ora: $name';
  }

  @override
  String get pilotLinkReviewNoParticipant =>
      'un partecipante che non è nella tua lista';

  @override
  String pilotLinkReviewOther(String name) {
    return 'Collegamento dall\'altro dispositivo: $name';
  }

  @override
  String get pilotLinkReviewPick => 'Oppure scegli un altro partecipante';

  @override
  String get pilotLinkReviewPickRefused =>
      'Quel partecipante non è più disponibile. Scegli un altro partecipante.';

  @override
  String pilotLinkReviewTitle(int number) {
    return 'Pilota GliderScore $number';
  }

  @override
  String pilotLinkReviewUse(String name) {
    return 'Usa $name';
  }

  @override
  String get pilotLinkReviewUsePicked => 'Usa questo partecipante';

  @override
  String get preferencesNeedSignIn =>
      'Accedi per mantenerlo sul tuo account. Si applica fino alla chiusura dell\'app.';

  @override
  String get publicDialogBody =>
      'I risultati verranno elencati sul sito pubblico, dove chiunque può trovarli.';

  @override
  String get publicDialogConfirm => 'Rendi pubblico';

  @override
  String get publicDialogTitle => 'Rendere pubblici i risultati?';

  @override
  String get publicationActionMakePublic => 'Rendi pubblico';

  @override
  String get publicationActionMakeUnlisted => 'Rendi non elencato';

  @override
  String get publicationActionOpenPage => 'Apri pagina di pubblicazione';

  @override
  String get publicationActionPublish => 'Pubblica risultati';

  @override
  String get publicationActionRequestDelisting =>
      'Richiedi rimozione dall\'elenco';

  @override
  String get publicationActionRetry => 'Riprova';

  @override
  String get publicationActionUpdate => 'Pubblica aggiornamento';

  @override
  String get publicationActionWithdrawDelisting =>
      'Ritira richiesta di rimozione dall\'elenco';

  @override
  String get publicationCardTitle => 'Pubblicazione';

  @override
  String get publicationChangePolicy => 'Modifica della configurazione';

  @override
  String get publicationDelistRequestedDone =>
      'Rimozione dall\'elenco richiesta.';

  @override
  String get publicationDelistWithdrawnDone =>
      'Richiesta di rimozione dall\'elenco ritirata.';

  @override
  String get publicationDialogCancel => 'Annulla';

  @override
  String get publicationFailDelisted =>
      'Questa pubblicazione è stata rimossa dall\'elenco e non può più essere modificata.';

  @override
  String get publicationFailNetwork =>
      'Non è stato possibile raggiungere il server. Controlla la connessione e riprova.';

  @override
  String get publicationFailNotDirector =>
      'Solo il direttore della gara può pubblicarla.';

  @override
  String get publicationFailNotPublic =>
      'La rimozione dall\'elenco può essere richiesta solo per una pubblicazione Pubblica.';

  @override
  String get publicationFailNotReady =>
      'La gara non è ancora pronta per la pubblicazione.';

  @override
  String get publicationFailNotSynced =>
      'Il server non ha ancora questa gara. Aspetta che venga sincronizzata, poi ripubblica.';

  @override
  String get publicationFailNothingPending =>
      'Non c\'è più alcuna richiesta di rimozione dall\'elenco in sospeso.';

  @override
  String get publicationFailOther =>
      'La pubblicazione non è riuscita. Riprova.';

  @override
  String get publicationFailSignIn => 'Accedi per pubblicare questa gara.';

  @override
  String get publicationFailSignInExpired =>
      'Il tuo accesso è scaduto. Accedi di nuovo per pubblicare questa gara.';

  @override
  String get publicationFailStaleContest =>
      'La gara è cambiata da quando hai aperto questa pagina. Rivedila e ripubblica.';

  @override
  String get publicationFailStaleResults =>
      'I risultati sono obsoleti. Ricalcolali e ripubblica.';

  @override
  String get publicationFailUnavailable => 'Questo server non pubblica gare.';

  @override
  String get publicationNeedsConnection => 'Richiede una connessione.';

  @override
  String get publicationNotCompletedHint =>
      'Puoi pubblicare in qualsiasi momento. La maggior parte dei direttori pubblica una volta completata la gara.';

  @override
  String publicationPageCopyNumber(String number) {
    return 'Copia $number';
  }

  @override
  String publicationPageDelistPending(String time) {
    return 'Rimozione dall\'elenco richiesta $time. Un amministratore di sistema deciderà.';
  }

  @override
  String publicationPageFromRevision(String revision) {
    return 'Creato dalla revisione della gara $revision';
  }

  @override
  String get publicationPageHistoryAutomatic => 'Aggiornato automaticamente';

  @override
  String get publicationPageHistoryByDirector => 'Pubblicato da un direttore';

  @override
  String get publicationPageHistoryByYou => 'Pubblicato da te';

  @override
  String publicationPageHistoryEntry(
    String number,
    String revision,
    String time,
  ) {
    return 'Copia $number, dalla revisione della gara $revision, $time';
  }

  @override
  String get publicationPageHistoryFailed =>
      'Non è stato possibile leggere la cronologia delle pubblicazioni.';

  @override
  String get publicationPageHistoryTitle => 'Cronologia delle pubblicazioni';

  @override
  String get publicationPageLatestCopy => 'Ultima copia pubblicata';

  @override
  String get publicationPageLoadFailed =>
      'Non è stato possibile caricare la gara.';

  @override
  String get publicationPageNoCopy => 'Non è stato ancora pubblicato nulla.';

  @override
  String publicationPagePublishedAt(String time) {
    return 'Pubblicato $time';
  }

  @override
  String get publicationPolicyAutomatic =>
      'Aggiornamenti pubblici: automatici dopo ogni punteggio.';

  @override
  String get publicationPolicyManual =>
      'Aggiornamenti pubblici: solo quando pubblichi.';

  @override
  String get publicationPolicyRoundCompletion =>
      'Aggiornamenti pubblici: dopo ogni round completato.';

  @override
  String get publicationPolicyUnknown =>
      'Aggiornamenti pubblici: non ancora impostati.';

  @override
  String get publicationPolicyUnreadable =>
      'Aggiornamenti pubblici: la politica non è stata letta.';

  @override
  String get publicationPublishedDone => 'Risultati pubblicati.';

  @override
  String get publicationPublishedListingUnconfirmed =>
      'Risultati pubblicati, ma non è stato possibile confermare l’elenco pubblico. Controlla la visibilità e usa «Rendi pubblico» se è ancora Non elencato.';

  @override
  String get publicationPublishedPublicDone =>
      'Risultati pubblicati ed elencati pubblicamente.';

  @override
  String publicationScopePublished(String time) {
    return 'Ultima pubblicazione $time.';
  }

  @override
  String get publicationScopeUnpublished =>
      'La pubblicazione mette una copia dei risultati sul sito pubblico. Puoi scegliere se elencarla pubblicamente o condividerla solo tramite link.';

  @override
  String get publicationSignInReason =>
      'Accedi per pubblicare. La pubblicazione avviene tramite il server ospitato.';

  @override
  String publicationStatePublished(String visibility) {
    return 'Pubblicato, $visibility';
  }

  @override
  String publicationStatePublishedDelistPending(String visibility) {
    return 'Pubblicato, $visibility. Rimozione dall\'elenco richiesta.';
  }

  @override
  String get publicationStateSignIn => 'Accesso richiesto';

  @override
  String get publicationStateUnavailable => 'Non disponibile';

  @override
  String get publicationStateUnknown => 'Sconosciuto';

  @override
  String get publicationStateUnpublished => 'Non pubblicato';

  @override
  String get publicationUnavailableReason => 'Questo server non pubblica gare.';

  @override
  String get publicationUnknownReason =>
      'Non è stato possibile leggere la pubblicazione, quindi il suo stato non viene mostrato.';

  @override
  String get publicationVisibilityDelisted => 'Non più elencato';

  @override
  String publicationVisibilityDone(String visibility) {
    return 'La visibilità è ora $visibility.';
  }

  @override
  String get publicationVisibilityPublic => 'Pubblico';

  @override
  String get publicationVisibilityUnlisted => 'Non elencato';

  @override
  String get publishDialogBody =>
      'Questo copia la gara così com\'è ora sul sito pubblico.';

  @override
  String get publishDialogConfirm => 'Pubblica';

  @override
  String get publishDialogListPublicly => 'Elenca sul sito pubblico';

  @override
  String get publishDialogListPubliclyHint =>
      'Chiunque può trovare i risultati.';

  @override
  String publishDialogRevision(String revision) {
    return 'Revisione della gara: $revision';
  }

  @override
  String get publishDialogTitle => 'Pubblicare i risultati?';

  @override
  String publishDialogVisibility(String visibility) {
    return 'Visibilità: $visibility';
  }

  @override
  String get reFlightDetailClaimed => 'Re-volo richiesto';

  @override
  String get reFlightDetailCounts => 'Conta per la manche';

  @override
  String get reFlightDetailFlightsHeading => 'Voli di questa manche';

  @override
  String reFlightDetailLine(String source, int number) {
    return 'Gruppo $source, Re-volo $number';
  }

  @override
  String get reFlightDetailNoFlights =>
      'Nessun volo di questo pilota ha ancora un risultato.';

  @override
  String get reFlightDetailNotClaimed => 'Non ha richiesto il re-volo';

  @override
  String get reFlightDetailNotCounted => 'Non conta';

  @override
  String reFlightDetailOriginalFlight(String group) {
    return 'Gruppo $group, volo originale';
  }

  @override
  String get reFlightDetailPilotClaimed => 'A questo pilota è stato concesso';

  @override
  String reFlightDetailReFlight(String group) {
    return 'Gruppo $group, re-volo';
  }

  @override
  String get reFlightDetailReFlightsHeading => 'Re-voli di questa manche';

  @override
  String reFlightDetailScore(String score) {
    return '$score nel proprio gruppo';
  }

  @override
  String reFlightDetailTitle(int round, String pilot) {
    return 'Risultato della manche $round, $pilot';
  }

  @override
  String reFlightGroupName(String source, int number) {
    return '$source, Re-Flight $number';
  }

  @override
  String get reFlightStatusCancelled => 'annullato';

  @override
  String get reFlightStatusFinalized => 'volato';

  @override
  String get reFlightStatusPending => 'in fase di organizzazione';

  @override
  String get reFlightStatusReady => 'pronto per il volo';

  @override
  String reFlightTypeMoveToGroup(String group) {
    return 'spostato nel Gruppo $group';
  }

  @override
  String reFlightTypeRandomDraw(String group) {
    return 'sorteggio casuale, volato come Gruppo $group';
  }

  @override
  String reFlightTypeReflyGroup(String group) {
    return 'intero gruppo rivolato come Gruppo $group';
  }

  @override
  String get reFlyAlreadyNote => 'Già ripetuto da questo gruppo';

  @override
  String get reFlyBack => 'Torna al punteggio';

  @override
  String reFlyBandBetterText(String pilot, String name, int round) {
    return '$pilot vola anche in $name. Il migliore dei due punteggi è il punteggio della manche $round.';
  }

  @override
  String get reFlyBandBetterTitle => 'Il migliore di due voli';

  @override
  String get reFlyBandCounts => 'Conta';

  @override
  String reFlyBandFlightText(String pilot, int round, String other) {
    return 'Questo volo è il punteggio di $pilot per la manche $round. Il volo di $other non conta.';
  }

  @override
  String reFlyBandGo(String name) {
    return 'Vai a $name';
  }

  @override
  String get reFlyBandGrantedTitle => 'Ripetizione concessa';

  @override
  String get reFlyBandNotCounted => 'Non conta';

  @override
  String get reFlyBandNotFlown => 'Non ancora volato';

  @override
  String reFlyBandOriginalText(
    String pilot,
    String where,
    int round,
    String here,
  ) {
    return '$pilot vola di nuovo in $where. Quel volo è il punteggio della manche $round; questo volo di $here non conta.';
  }

  @override
  String get reFlyBandWaiting => 'In attesa';

  @override
  String get reFlyBlockedNoGrant =>
      'Attiva \'Ripetizione concessa\' per almeno un pilota.';

  @override
  String get reFlyBlockedNoReason => 'Inserisci un motivo.';

  @override
  String get reFlyCancelConfirm => 'Annulla ripetizione';

  @override
  String reFlyCancelDone(String name) {
    return '$name annullata. Contano i punteggi originali.';
  }

  @override
  String get reFlyCancelFailedTitle => 'La ripetizione non è stata annullata';

  @override
  String reFlyCancelGroupBody(String name) {
    return '$name viene annullata e il gruppo scompare. Torna a contare il punteggio originale di ogni pilota. L’annullamento resta nella cronologia.';
  }

  @override
  String get reFlyCancelKeep => 'Mantieni ripetizione';

  @override
  String get reFlyCancelMenu => 'Annulla ripetizione…';

  @override
  String reFlyCancelMoveBody(String pilot, String group) {
    return 'Lo spostamento di $pilot nel gruppo $group viene annullato e quel volo scompare. Torna a contare il volo originale. L’annullamento resta nella cronologia.';
  }

  @override
  String get reFlyCancelNoteFinalized =>
      'Le ripetizioni concluse non si possono annullare qui';

  @override
  String get reFlyCancelNoteFollowUp =>
      'Segue una ripetizione successiva. Annulla prima quella';

  @override
  String get reFlyCancelNoteScores =>
      'In questa ripetizione ci sono punteggi inseriti';

  @override
  String get reFlyCancelPending => 'Annullamento della ripetizione in corso.';

  @override
  String get reFlyCancelReason => 'Ripetizione annullata';

  @override
  String get reFlyCancelTitle => 'Annullare questa ripetizione?';

  @override
  String get reFlyChipFinalized => 'Conclusa';

  @override
  String get reFlyChipPending => 'In preparazione';

  @override
  String get reFlyChipReady => 'Pronta al volo';

  @override
  String get reFlyCountsSemantic => 'Conta come punteggio della manche';

  @override
  String get reFlyCreate => 'Crea gruppo';

  @override
  String reFlyCreated(String group) {
    return '$group creato. È pronto per volare.';
  }

  @override
  String get reFlyDialogBody =>
      'È possibile eseguire una ripetizione di questo gruppo con la partecipazione attuale. I punteggi originali vengono mantenuti e il punteggio finale della manche per il pilota sarà il migliore dei due. I punteggi non inseriti verranno conteggiati come zero. Selezionare \'No\' se si deve eseguire una ripetizione con sorteggio casuale. Selezionare il pulsante \'Annulla\' e usare il menu azioni sulla riga di un pilota per spostare singoli piloti in un gruppo successivo.';

  @override
  String get reFlyDialogNo => 'No';

  @override
  String get reFlyDialogTitle => 'Ripetere l\'intero gruppo?';

  @override
  String get reFlyDialogYes => 'Sì';

  @override
  String get reFlyDrawAccepts => 'Accetta';

  @override
  String reFlyDrawAddedRandom(String name) {
    return '$name aggiunto a caso. Scegli Accetta o Rifiuta.';
  }

  @override
  String reFlyDrawAddedSearch(String name) {
    return '$name aggiunto, Ripetizione concessa.';
  }

  @override
  String reFlyDrawBlockedChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piloti devono fare una scelta.',
      one: '1 pilota deve fare una scelta.',
    );
    return '$_temp0';
  }

  @override
  String get reFlyDrawBlockedDeviation => 'Spunta prima “Lo capisco”.';

  @override
  String get reFlyDrawBlockedGrant =>
      'Segna almeno un pilota come Ripetizione concessa.';

  @override
  String reFlyDrawBlockedPilot(String name, String reason) {
    return '$name: $reason';
  }

  @override
  String get reFlyDrawBlockedSmall => 'Conferma il gruppo più piccolo.';

  @override
  String get reFlyDrawBlockedTwo => 'Aggiungi almeno 2 piloti.';

  @override
  String get reFlyDrawCannotGrant => 'Non può essere concessa una ripetizione';

  @override
  String reFlyDrawChoiceFor(String name) {
    return 'Scelta per $name';
  }

  @override
  String reFlyDrawCount(int count, int size) {
    return '$count di $size posti occupati';
  }

  @override
  String reFlyDrawDeclinedCount(int count) {
    return '$count rifiutati, non conteggiati';
  }

  @override
  String get reFlyDrawDeclines => 'Rifiuta';

  @override
  String reFlyDrawDevBody(String name, String group) {
    return 'Anche spostare $name nel Gruppo $group concederebbe una ripetizione in questa manche, senza estrarre altri piloti.';
  }

  @override
  String get reFlyDrawDevConfirm =>
      'Lo capisco, crea un gruppo di ripetizione invece';

  @override
  String get reFlyDrawDevTitle => 'Spostare il pilota era l\'opzione preferita';

  @override
  String get reFlyDrawEmptyBody =>
      'Trova ciascuno di loro sopra. Quindi usa Aggiungi casuale per completare il gruppo con piloti estratti a caso.';

  @override
  String get reFlyDrawEmptyTitle =>
      'Aggiungi i piloti a cui è stata concessa una ripetizione';

  @override
  String reFlyDrawEyebrow(int round) {
    return 'Manche $round · Ripetizione per sorteggio';
  }

  @override
  String reFlyDrawFailedBody(String reason) {
    return '$reason Niente è stato salvato e il tuo gruppo è stato mantenuto qui. Verificalo e riprova.';
  }

  @override
  String get reFlyDrawFull => 'Il gruppo è pieno';

  @override
  String get reFlyDrawHowRandom => 'Aggiunto a caso';

  @override
  String get reFlyDrawHowRow => 'Dal menu della riga';

  @override
  String get reFlyDrawHowSearch => 'Aggiunto tramite ricerca';

  @override
  String reFlyDrawIntro(int round) {
    return 'Aggiungi i piloti a cui è stata concessa una ripetizione, quindi completa il gruppo con piloti estratti a sorte. Chi ha la ripetizione concessa ottiene il risultato della ripetizione; gli altri mantengono il migliore dei due punteggi. Il gruppo viene aggiunto alla fine della manche $round.';
  }

  @override
  String get reFlyDrawLarger => 'Gruppo più grande';

  @override
  String get reFlyDrawListTitle => 'Piloti in questa ripetizione';

  @override
  String get reFlyDrawListed => 'Già elencato';

  @override
  String get reFlyDrawMinNone =>
      'Un gruppo di ripetizione richiede almeno 2 piloti.';

  @override
  String get reFlyDrawMinOne =>
      'Un gruppo di ripetizione richiede almeno 2 piloti. Aggiungine uno in più o usa Aggiungi casuale.';

  @override
  String get reFlyDrawMixed =>
      'Vola in una ripetizione diversa da quella dei piloti già scelti';

  @override
  String reFlyDrawNoMatch(String query) {
    return 'Nessun pilota corrisponde a “$query”.';
  }

  @override
  String get reFlyDrawNotFlying => 'Non vola in questa manche';

  @override
  String get reFlyDrawNoteChoose =>
      'Scegli Accetta o Rifiuta per questo pilota.';

  @override
  String get reFlyDrawNoteDeclined =>
      'Rifiutato. Resta elencato, non conta per la dimensione del gruppo e Aggiungi casuale non selezionerà più questo pilota.';

  @override
  String get reFlyDrawOfflineBody =>
      'Puoi comunque creare il gruppo. Viene salvato su questo dispositivo e sincronizzato quando sei di nuovo online.';

  @override
  String get reFlyDrawOfflineTitle => 'Sei offline';

  @override
  String reFlyDrawOriginal(String group) {
    return 'Gruppo originale: Gruppo $group';
  }

  @override
  String get reFlyDrawOtherDraw =>
      'Un altro sorteggio per questo pilota è in corso';

  @override
  String get reFlyDrawOverBody =>
      'Gli altri piloti sono ritirati, già elencati o compagni di squadra di piloti già elencati.';

  @override
  String reFlyDrawOverTitle(int count) {
    return 'Solo $count piloti possono volare in questo gruppo.';
  }

  @override
  String get reFlyDrawRandom => 'Aggiungi casuale';

  @override
  String get reFlyDrawRandomFull =>
      'Il gruppo è pieno. Rimuovi un pilota o ingrandisci il gruppo per aggiungerne altri.';

  @override
  String get reFlyDrawRandomHelp =>
      'Aggiunge un pilota alla volta, estratto tra i piloti non presenti in questo gruppo. Non seleziona mai piloti ritirati, compagni di squadra di piloti già elencati o chi ha rifiutato.';

  @override
  String get reFlyDrawRandomNone => 'Non ci sono più piloti da estrarre.';

  @override
  String get reFlyDrawRedrawBody =>
      'I piloti estraibili sono cambiati. Quelli aggiunti a caso sono stati rimossi, tranne chi ha la ripetizione concessa o ha rifiutato. Usa di nuovo Aggiungi casuale.';

  @override
  String get reFlyDrawRedrawTitle =>
      'I piloti estratti a caso sono stati rimossi';

  @override
  String reFlyDrawRemove(String name) {
    return 'Rimuovi $name';
  }

  @override
  String reFlyDrawRemoved(String name) {
    return '$name rimosso.';
  }

  @override
  String get reFlyDrawRetired => 'Ritirato';

  @override
  String get reFlyDrawSearchHint => 'Trova un pilota per nome o numero';

  @override
  String get reFlyDrawSearchLabel =>
      'Trova un pilota a cui concedere una ripetizione';

  @override
  String reFlyDrawShortTitle(int count, int size) {
    return '$count posti su $size sono occupati.';
  }

  @override
  String get reFlyDrawShow => 'Mostra';

  @override
  String reFlyDrawSizeHelp(int round, int median, int max) {
    return 'Mediana della manche $round: $median · la competizione consente fino a $max';
  }

  @override
  String get reFlyDrawSizeLabel => 'Dimensione del gruppo';

  @override
  String reFlyDrawSizeNote(int recommended, int size) {
    return 'La dimensione del gruppo della disciplina è $recommended. Questo gruppo di ripetizione avrà $size posti.';
  }

  @override
  String reFlyDrawSmallConfirm(int count, int size) {
    return 'Crea un gruppo di $count invece di $size';
  }

  @override
  String reFlyDrawSmallTitle(int count, int recommended) {
    return 'Questo gruppo avrà $count piloti, meno della dimensione del gruppo di $recommended.';
  }

  @override
  String get reFlyDrawSmaller => 'Gruppo più piccolo';

  @override
  String reFlyDrawTeammate(String names) {
    return 'Compagno di squadra di $names';
  }

  @override
  String get reFlyEarlierBody =>
      'Un tentativo precedente ha raggiunto il server. Le modifiche successive non sono state salvate. Controlla il gruppo nella pagina dei punteggi.';

  @override
  String get reFlyEarlierOpen => 'Apri il gruppo';

  @override
  String get reFlyEarlierTitle => 'Il gruppo è già stato creato';

  @override
  String get reFlyEarlierUnreadBody =>
      'Un tentativo precedente ha raggiunto il server e le modifiche successive non sono state salvate. Non è ancora stato possibile leggere il gruppo. Riprova.';

  @override
  String get reFlyExistingBody =>
      'Questo pilota deve ricevere una ripetizione in un gruppo imminente? Seleziona \'No\' se il pilota deve ricevere una ripetizione in un gruppo formato tramite sorteggio casuale.';

  @override
  String get reFlyExistingTitle => 'Ripetere in un gruppo esistente?';

  @override
  String reFlyFailedBody(String reason) {
    return '$reason Niente è stato salvato. Ricarica la pagina di punteggio per vedere gli ultimi punteggi, poi riprova.';
  }

  @override
  String get reFlyFailedTitle => 'Il gruppo di ripetizione non è stato creato';

  @override
  String reFlyGrantedCount(int granted, int total) {
    return '$granted di $total Ripetizione concessa';
  }

  @override
  String get reFlyGrantedLabel => 'Ripetizione concessa';

  @override
  String reFlyGrantedSemantic(String pilot) {
    return 'Ripetizione concessa a $pilot';
  }

  @override
  String get reFlyGroupMenu => 'Ripeti gruppo…';

  @override
  String get reFlyKeepEditing => 'Continua a modificare';

  @override
  String get reFlyLeave => 'Lascia';

  @override
  String get reFlyLeaveBody => 'Le tue scelte su questa pagina andranno perse.';

  @override
  String get reFlyLeaveTitle => 'Lasciare senza creare il gruppo?';

  @override
  String get reFlyLoadFailed => 'Impossibile caricare il gruppo';

  @override
  String get reFlyLoading => 'Caricamento del gruppo…';

  @override
  String get reFlyMarkAccepted => 'Accettato · il migliore di 2';

  @override
  String get reFlyMarkGranted => 'Ripetizione concessa';

  @override
  String reFlyMoveBody(String name, int round) {
    return '$name volerà di nuovo nel gruppo che scegli, all\'interno della manche $round. Vengono elencati solo i gruppi che non hanno ancora volato.';
  }

  @override
  String get reFlyMoveConfirm => 'Sposta il pilota';

  @override
  String reFlyMoveDone(String name, String group) {
    return '$name spostato nel Gruppo $group per una ripetizione.';
  }

  @override
  String get reFlyMoveEarlierTitle => 'Il pilota è già stato spostato';

  @override
  String get reFlyMoveFailedTitle => 'Il pilota non è stato spostato';

  @override
  String reFlyMoveFull(int count, int max) {
    return 'Completo: $count di $max posti occupati';
  }

  @override
  String get reFlyMoveGroupLabel => 'Gruppo';

  @override
  String reFlyMoveGroupOption(String group) {
    return 'Gruppo $group';
  }

  @override
  String get reFlyMoveHelp =>
      'I gruppi contrassegnati come Non ideale possono comunque essere selezionati.';

  @override
  String get reFlyMoveLaneLabel => 'Corsia';

  @override
  String get reFlyMoveLoadFailed => 'Impossibile caricare i gruppi';

  @override
  String get reFlyMoveLoading => 'Ricerca dei gruppi';

  @override
  String reFlyMoveNone(String name) {
    return 'Nessun gruppo in questa manche può accogliere $name per una ripetizione.';
  }

  @override
  String get reFlyMoveNotIdeal => 'Non ideale';

  @override
  String reFlyMovePlaces(int count, int max) {
    return '$count di $max posti occupati · non ha ancora volato';
  }

  @override
  String get reFlyMoveReason => 'Ripetizione concessa';

  @override
  String reFlyMoveTeammate(String names) {
    return 'Compagno di squadra in questo gruppo: $names';
  }

  @override
  String get reFlyMoveTitle => 'Seleziona il gruppo';

  @override
  String reFlyMoveWhy(String reason) {
    return 'Non ideale: $reason';
  }

  @override
  String reFlyMovedMark(String group) {
    return 'Ripetizione dal Gruppo $group';
  }

  @override
  String get reFlyNoteAdminLocked => 'Sblocca prima l\'amministrazione';

  @override
  String get reFlyNoteAllReFlown =>
      'Ogni pilota di questo gruppo ha già ripetuto il volo';

  @override
  String get reFlyNoteCompleted => 'Questa gara è completata';

  @override
  String get reFlyNoteLocked => 'Sblocca prima il gruppo o la manche';

  @override
  String get reFlyNoteNotFlown => 'Questo gruppo non ha ancora volato';

  @override
  String get reFlyNoteScoresLocked => 'Sblocca prima i punteggi dei piloti';

  @override
  String reFlyPilotNumberSub(int number, String group) {
    return '#$number · Gruppo originale: Gruppo $group';
  }

  @override
  String reFlyPilotSub(String group) {
    return 'Gruppo originale: Gruppo $group';
  }

  @override
  String reFlyPilotsHeading(String group) {
    return 'Piloti del Gruppo $group';
  }

  @override
  String get reFlyReasonHelp =>
      'Conservato con la ripetizione nella cronologia dei punteggi. Puoi lasciarlo così com\'è.';

  @override
  String get reFlyReasonLabel => 'Motivo';

  @override
  String get reFlyReload => 'Ricarica pagina di punteggio';

  @override
  String get reFlyRetiredNote =>
      'Ritirato, quindi non può essere concessa la ripetizione';

  @override
  String reFlyRowFliesIn(String name) {
    return 'Vola in $name';
  }

  @override
  String reFlyRowFliesInRound(String group) {
    return 'Vola nel gruppo $group in questa manche';
  }

  @override
  String get reFlyRowMenu => 'Seleziona per la ripetizione…';

  @override
  String get reFlyRowNotEditable => 'Non modificabile qui';

  @override
  String get reFlyRowNoteGranted => 'Ripetizione già concessa';

  @override
  String get reFlyRowNoteScoreLocked => 'Sblocca prima il punteggio del pilota';

  @override
  String get reFlyScoreLockedNote =>
      'Punteggio bloccato. Sbloccalo per concedere una ripetizione';

  @override
  String get reFlySelectionTitle => 'Selezione gruppo ripetizione';

  @override
  String get reFlyStillCreating =>
      'Il gruppo è ancora in fase di creazione. Attendi il completamento.';

  @override
  String get reFlyStillMoving =>
      'Il pilota è ancora in fase di spostamento. Attendi che l\'operazione si completi.';

  @override
  String reFlyStripDraw(String group) {
    return 'Ripetizione sorteggiata per il gruppo $group';
  }

  @override
  String reFlyStripIncludes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Include $count ripetizioni',
      one: 'Include 1 ripetizione',
    );
    return '$_temp0';
  }

  @override
  String reFlyStripReason(String reason) {
    return 'Motivo: $reason';
  }

  @override
  String reFlyStripWhole(String group) {
    return 'Ripetizione dell’intero gruppo $group';
  }

  @override
  String get reFlyTryAgain => 'Riprova';

  @override
  String get reFlyUnavailableTitle => 'Questo gruppo non può essere ripetuto';

  @override
  String reFlyUnreachableBody(String reason) {
    return '$reason Le tue scelte sono conservate. Riprova.';
  }

  @override
  String reFlyWholeEyebrow(int round, String group) {
    return 'Manche $round · Ripetizione intero gruppo di Gruppo $group';
  }

  @override
  String reFlyWholeIntro(String group) {
    return 'Tutti i piloti del Gruppo $group volano di nuovo in un nuovo gruppo subito dopo. Attiva \'Ripetizione concessa\' per ogni pilota che l\'ha ricevuta: otterranno il risultato della ripetizione. Tutti gli altri mantengono il migliore dei loro due punteggi.';
  }

  @override
  String get reFlyWholeReason => 'Ripeti intero gruppo';

  @override
  String refreshSemanticsLabel(String status) {
    return 'Aggiorna: $status';
  }

  @override
  String get refreshStatusFailed => 'Aggiornamento non riuscito';

  @override
  String get refreshStatusReady => 'Aggiorna';

  @override
  String get refreshStatusRefreshing => 'Aggiornamento in corso';

  @override
  String get refreshTooltipAction =>
      'Fai clic per aggiornare ora. La pagina si aggiorna anche da sola ogni pochi minuti quando qualcosa è cambiato.';

  @override
  String refreshTooltipLast(String time) {
    return 'Ultimo aggiornamento $time';
  }

  @override
  String get reportCardBlocked =>
      'Il browser ha bloccato la nuova scheda. Consenti i popup per Soar Score, oppure apri il report qui e usa Torna per tornare indietro.';

  @override
  String get reportCardNeedsMatrix => 'Richiede una matrice';

  @override
  String get reportCardNeedsScores => 'Richiede punteggi';

  @override
  String get reportCardNoScoresNeeded => 'Nessun punteggio necessario';

  @override
  String get reportCardOpen => 'Apri';

  @override
  String get reportCardOpenHere => 'Apri qui';

  @override
  String get reportCardOpened => 'Aperto in una nuova scheda';

  @override
  String get reportOptionsDescription =>
      'Le opzioni di report vengono memorizzate ogni volta che le modifichi. Puoi reimpostarle tutte sui valori predefiniti.';

  @override
  String get reportOptionsHeading => 'Opzioni di report';

  @override
  String get reportOptionsResetButton => 'Reimposta opzioni di report';

  @override
  String get reportOptionsResetDone =>
      'Le opzioni di report sono tornate ai valori predefiniti.';

  @override
  String get reportOptionsResetSaveFailed =>
      'La reimpostazione non può essere salvata.';

  @override
  String get reportsBuiltFrom => 'I report vengono generati da';

  @override
  String get reportsFactCompleted => 'Completato · I risultati sono definitivi';

  @override
  String get reportsFactConfiguration => 'Configurazione';

  @override
  String get reportsFactLifecycle => 'Ciclo di vita';

  @override
  String get reportsFactMatrix => 'Matrice';

  @override
  String get reportsFactNoMatrix => 'Nessuna matrice disegnata';

  @override
  String get reportsFactNoneSaved => 'Nessuno salvato';

  @override
  String get reportsFactScoringProgress => 'Avanzamento del punteggio';

  @override
  String get reportsLoadingLabel => 'Caricamento report';

  @override
  String get reportsLoadingText => 'Caricamento report…';

  @override
  String get reportsOfflineLocalOnly => 'Basato su dati locali.';

  @override
  String reportsOfflinePending(int count, String change) {
    return 'Basato sui dati locali, $count$change non ancora sincronizzati.';
  }

  @override
  String get reportsOfflineSuffix =>
      'I report mostrano ciò che questo dispositivo ha.';

  @override
  String get reportsOpenSync => 'Apri Sincronizzazione';

  @override
  String reportsResultStatusLabel(String status) {
    return 'Stato del risultato: $status';
  }

  @override
  String get reportsResultStatusLead => 'Le classifiche generate ora sarebbero';

  @override
  String get reportsUnavailableBody =>
      'L\'elenco dei report richiede la matrice e i punteggi della gara, e non è stato possibile caricarli da questo dispositivo o dal server. Nulla è stato modificato.';

  @override
  String get reportsUnavailableRetry => 'Riprova';

  @override
  String get reportsUnavailableTitle =>
      'Impossibile leggere i dati di questa gara';

  @override
  String get resultStatusHelpButton => 'Cosa significano?';

  @override
  String get resultStatusHelpFooter =>
      'Ogni pagina stampata ripete lo stato nel piè di pagina.';

  @override
  String get resultStatusHelpTitle => 'Stato del risultato';

  @override
  String get resultStatusOfficial =>
      'Ogni round fino all\'ultimo round mostrato è completo: ogni pilota ha un punteggio ufficiale e non ci sono revisioni aperte. Le pagine stampate non riportano timbri.';

  @override
  String get resultStatusPreliminary =>
      'Un round fino all\'ultimo round mostrato ha un punteggio mancante, un punteggio non ancora marcato come ufficiale o una revisione aperta. Ogni pagina è timbrata PRELIMINARE.';

  @override
  String resultsCardHidden(int round, String time) {
    return 'Nascosto fino alla manche $round, termina alle $time';
  }

  @override
  String get resultsCardHiddenMessage =>
      'Risultati nascosti. Verranno mostrati di nuovo dopo 24 ore, o quando li mostri tu o quando la gara si completa.';

  @override
  String get resultsCardHide => 'Nascondi risultati';

  @override
  String get resultsCardHideBusy => 'Nascosto…';

  @override
  String get resultsCardNeedsConnection => 'Richiede una connessione.';

  @override
  String get resultsCardNoApi => 'Nessun client API disponibile.';

  @override
  String get resultsCardNotRunning =>
      'I risultati possono essere nascosti solo mentre la gara è in corso.';

  @override
  String resultsCardRemaining(String time) {
    return '$time prima che i risultati vengano di nuovo mostrati.';
  }

  @override
  String resultsCardRemainingHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours ore',
      one: '1 ora',
    );
    return '$_temp0';
  }

  @override
  String resultsCardRemainingMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuti',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get resultsCardScopeHidden =>
      'I punteggi complessivi e le classifiche sono nascosti dal sito pubblico e dalle viste dei partecipanti. Il nascondimento termina automaticamente 24 ore dopo essere stato attivato, o quando la gara si completa. Mostrare i risultati lo termina subito.';

  @override
  String get resultsCardScopeVisible =>
      'Nascondendo, i punteggi complessivi e le classifiche vengono rimossi dal sito pubblico e dalle viste dei partecipanti. I punteggi delle manche restano visibili.';

  @override
  String get resultsCardShow => 'Mostra risultati';

  @override
  String get resultsCardShowBusy => 'Visualizzazione…';

  @override
  String get resultsCardShownMessage => 'I risultati sono di nuovo visibili.';

  @override
  String get resultsCardVisible => 'Visibile';

  @override
  String get resultsCardWhat => 'nascosto risultati';

  @override
  String get reviewAlreadyDecided =>
      'Questa richiesta è già stata decisa in un altro modo. L\'elenco è aggiornato.';

  @override
  String get reviewApprove => 'Approva';

  @override
  String get reviewApproveTooltip => 'Rendere ufficiale il punteggio proposto.';

  @override
  String get reviewApproved =>
      'Revisione approvata. Il punteggio proposto è ufficiale.';

  @override
  String reviewBaseRevision(int base, int current) {
    return 'Basata sulla versione $base del punteggio; ora il punteggio è alla versione $current.';
  }

  @override
  String get reviewChipTooltip =>
      'C\'è una richiesta di revisione in sospeso. Seleziona per deciderla.';

  @override
  String get reviewChipTooltipLocked =>
      'Questo punteggio è bloccato. Seleziona per aprire la richiesta di revisione.';

  @override
  String get reviewClose => 'Chiudi la richiesta';

  @override
  String get reviewCloseTooltip =>
      'Chiudere la richiesta senza cambiare il punteggio.';

  @override
  String get reviewClosedSnack => 'Richiesta di revisione chiusa.';

  @override
  String get reviewCurrentLabel => 'Punteggio attuale';

  @override
  String get reviewDecisionMessageHelper =>
      'Il pilota lo legge se respingi la richiesta.';

  @override
  String get reviewDecisionMessageLabel =>
      'Il tuo messaggio al pilota (facoltativo)';

  @override
  String reviewDialogTitle(String pilot) {
    return 'Richiesta di revisione · $pilot';
  }

  @override
  String reviewDialogWhere(int round, String group) {
    return 'Manche $round, $group';
  }

  @override
  String get reviewLoadFailed =>
      'Non è stato possibile leggere le richieste di revisione.';

  @override
  String get reviewLockedNote =>
      'Questo punteggio è bloccato. Per approvare la richiesta, scegli «Sblocca punteggio» nel menu della sua riga, approva e poi bloccalo di nuovo. Puoi comunque respingere la richiesta.';

  @override
  String get reviewLockedNoteBoth =>
      'Questo punteggio e il suo gruppo o la manche sono bloccati. Per approvare la richiesta, rimuovi ogni blocco applicabile: «Sblocca punteggio» nel menu della sua riga, e «Sblocca gruppo» e «Sblocca manche» nel menu «Altre azioni gruppo». Approva e ripristina ogni blocco. Puoi comunque respingere la richiesta.';

  @override
  String get reviewLockedNoteGroup =>
      'Questo punteggio si trova in un gruppo o in una manche bloccati. Per approvare la richiesta, rimuovi ogni blocco applicabile con «Sblocca gruppo» e «Sblocca manche» nel menu «Altre azioni gruppo», approva e ripristina ogni blocco. Puoi comunque respingere la richiesta.';

  @override
  String get reviewLockedNoteStale =>
      'Questo punteggio è bloccato. Puoi comunque chiudere la richiesta.';

  @override
  String get reviewMessageHeading => 'Messaggio del richiedente';

  @override
  String get reviewNeedsHostedService =>
      'Le richieste di revisione si decidono sul servizio ospitato. Collegati e riprova.';

  @override
  String get reviewNoCurrentScore => 'Non c\'è ancora nulla di ufficiale.';

  @override
  String get reviewNoLongerOpen =>
      'Quella richiesta di revisione non è più aperta. L\'elenco è aggiornato.';

  @override
  String get reviewNowStale =>
      'Nel frattempo il punteggio è cambiato. Chiudi la richiesta per mantenere il punteggio attuale.';

  @override
  String get reviewProposedLabel => 'Punteggio proposto';

  @override
  String get reviewPublicUpdatePending =>
      'L\'aggiornamento pubblico non è riuscito e verrà ritentato; i risultati pubblici potrebbero restare indietro per un po\'.';

  @override
  String get reviewReject => 'Respingi';

  @override
  String get reviewRejectTooltip =>
      'Mantenere il punteggio attuale e informare il pilota.';

  @override
  String get reviewRejected => 'Revisione respinta. Il punteggio resta valido.';

  @override
  String reviewRequestedByHelper(String time) {
    return 'Richiesta dall\'aiutante del pilota · $time';
  }

  @override
  String reviewRequestedByPilot(String time) {
    return 'Richiesta dal pilota · $time';
  }

  @override
  String get reviewRetiredNote =>
      'Questo pilota si è ritirato. La decisione vale ancora per questo volo.';

  @override
  String get reviewStaleNote =>
      'Il punteggio è cambiato dopo questa richiesta, quindi non può più essere approvata o respinta. Chiudi la richiesta per mantenere il punteggio attuale.';

  @override
  String get rolesBackToRoles => 'Torna ai ruoli';

  @override
  String rolesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ruoli',
      one: '1 ruolo',
    );
    return '$_temp0';
  }

  @override
  String get rolesCreate => 'Crea';

  @override
  String get rolesDelete => 'Elimina';

  @override
  String rolesDeleteBody(String name) {
    return '$name verrà rimosso dai tuoi ruoli. Le competizioni non sono interessate.';
  }

  @override
  String get rolesDeleteTitle => 'Eliminare il ruolo?';

  @override
  String rolesDeleteTooltip(String name) {
    return 'Elimina $name';
  }

  @override
  String get rolesInUseExplanation =>
      'Un ruolo assegnato ai partecipanti non può essere eliminato. Modifica prima quei partecipanti in un altro ruolo.';

  @override
  String get rolesInUseTooltip => 'In uso, non eliminabile';

  @override
  String get rolesLoadFailed => 'Impossibile caricare i ruoli.';

  @override
  String get rolesLoading => 'Caricamento ruoli';

  @override
  String get rolesNameError => 'Inserisci un nome per il ruolo.';

  @override
  String get rolesNameLabel => 'Nome ruolo';

  @override
  String get rolesNew => 'Nuovo ruolo';

  @override
  String get rolesNoScores => 'Nessun punteggio';

  @override
  String get rolesNonFlier => 'Non pilota';

  @override
  String get rolesOwner => 'Proprietario';

  @override
  String get rolesOwnerSystem => 'Sistema';

  @override
  String get rolesOwnerYou => 'Tu';

  @override
  String get rolesPilot => 'Pilota';

  @override
  String get rolesPilotExplanation =>
      'Il ruolo Pilota è fisso. Ogni partecipante inizia come pilota e solo i piloti volano e ricevono punteggi, quindi non può essere rinominato o eliminato.';

  @override
  String get rolesReceivesScores => 'Riceve punteggi';

  @override
  String get rolesRename => 'Rinomina ruolo';

  @override
  String get rolesRenameButton => 'Rinomina';

  @override
  String get rolesScores => 'Punteggi';

  @override
  String get rolesSystemExplanation =>
      'Questo è un ruolo di sistema condiviso da tutti i direttori, quindi non può essere rinominato o eliminato.';

  @override
  String get rolesSystemRole => 'Ruolo di sistema';

  @override
  String get rolesTitle => 'Ruoli';

  @override
  String get rolesType => 'Tipo';

  @override
  String get rolesUsageEmpty =>
      'Nessuna competizione utilizza ancora questo ruolo.';

  @override
  String rolesUsageItem(String contest, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partecipanti',
      one: '1 partecipante',
    );
    return '$contest: $_temp0';
  }

  @override
  String rolesUsageLoadFailed(String error) {
    return 'Impossibile caricare l\'utilizzo. $error';
  }

  @override
  String get rolesUsageTitle => 'Dove viene utilizzato';

  @override
  String get rolesYourRole => 'Il tuo ruolo';

  @override
  String get roundTaskChangeButton => 'Cambia compito';

  @override
  String get roundTaskChangeNote =>
      'Una modifica viene salvata subito. I gruppi restano come sono.';

  @override
  String roundTaskChanged(int round, String task) {
    return 'Il round $round ora vola $task';
  }

  @override
  String roundTaskChangedBody(String task) {
    return 'I gruppi restano invariati. Le cartelle di punteggio e i fogli stampati in precedenza mostrano ancora $task per questo round.';
  }

  @override
  String roundTaskChangedMeanwhile(String task) {
    return 'Questo round è stato cambiato in $task mentre sceglievi. Scegli di nuovo se vuoi ancora un altro compito.';
  }

  @override
  String get roundTaskChosenBody =>
      'I gruppi restano invariati. Le cartelle di punteggio e i fogli stampati in precedenza non mostrano alcun compito per questo round.';

  @override
  String get roundTaskClose => 'Chiudi';

  @override
  String get roundTaskCompleted =>
      'La gara è completata, quindi i suoi compiti non possono cambiare.';

  @override
  String get roundTaskDismiss => 'Chiudi';

  @override
  String roundTaskFixedBody(int round) {
    return 'Il compito può cambiare di nuovo quando verrà rimosso ogni punteggio del round $round.';
  }

  @override
  String get roundTaskLocked =>
      'La gara è bloccata, quindi i suoi compiti non possono cambiare. Sbloccala in Configurazione.';

  @override
  String get roundTaskMissingBody =>
      'Un round senza compito non può ricevere punteggi. Sceglierne uno lascia i gruppi come sono.';

  @override
  String roundTaskMissingTitle(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I round $rounds hanno bisogno di un compito',
      one: 'Il round $rounds ha bisogno di un compito',
    );
    return '$_temp0';
  }

  @override
  String get roundTaskNeeded => 'Ha bisogno di un compito';

  @override
  String roundTaskNotChanged(int round) {
    return 'Il compito del round $round non è stato modificato';
  }

  @override
  String roundTaskOpen(int round, String task, String time) {
    return 'Compito del round $round: $task, $time. Mostra dettagli';
  }

  @override
  String roundTaskOpenFixed(int round, String task, String time) {
    return 'Compito del round $round: $task, $time. Non può essere modificato. Mostra dettagli';
  }

  @override
  String roundTaskOpenMissing(int round) {
    return 'Il round $round ha bisogno di un compito. Scegli un compito';
  }

  @override
  String get roundTaskRefused =>
      'La gara è cambiata da quando questa pagina è stata aperta, ad esempio perché è arrivato un punteggio. La pagina ora mostra la versione più recente.';

  @override
  String get scoreAcceptedAutomatically => 'Ufficiale · auto';

  @override
  String get scoreAdoptionWaiting => 'Marcatura ufficiale in coda';

  @override
  String get scoreAttemptAnyOrder => 'in qualsiasi ordine';

  @override
  String scoreAttemptCounts(String time) {
    return 'conta $time';
  }

  @override
  String scoreAttemptCredited(int number) {
    return 'Tempo attribuito $number';
  }

  @override
  String get scoreAttemptFormat => 'm:ss.d';

  @override
  String get scoreAttemptFormatWhole => 'm:ss';

  @override
  String get scoreAttemptGap =>
      'Vuoto prima di un tentativo successivo. Sposta i tempi a sinistra.';

  @override
  String scoreAttemptLabel(int number) {
    return 'Tentativo $number';
  }

  @override
  String scoreAttemptMatched(String target) {
    return 'Associato a $target';
  }

  @override
  String scoreAttemptMatchedCounts(String target, String counted) {
    return 'Associato a $target · conta $counted';
  }

  @override
  String scoreAttemptNotFlownAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tentativi',
      one: '$count tentativo',
    );
    return 'Non volato? Premi Invio di nuovo per salvare $_temp0.';
  }

  @override
  String scoreAttemptReads(String time) {
    return 'Letto come $time';
  }

  @override
  String scoreAttemptReadsCounts(String time, String counted) {
    return 'Letto come $time, conta $counted';
  }

  @override
  String get scoreAttemptScoredZero => 'Punteggio zero';

  @override
  String get scoreAttemptSecondsTooHigh => 'I secondi non possono superare 59.';

  @override
  String get scoreAttemptSemEmpty => 'non volato';

  @override
  String get scoreAttemptSemZero => 'punteggio zero';

  @override
  String scoreAttemptSemantics(String attempt, String pilot, String state) {
    return '$attempt, $pilot, $state';
  }

  @override
  String scoreAttemptTarget(String time) {
    return 'obiettivo $time';
  }

  @override
  String scoreAttemptTooLong(String time) {
    return 'Più del tempo operativo di $time.';
  }

  @override
  String scoreAttemptTooLongWindow(String time) {
    return 'Più di $time, dal segnale di lancio alla fine della finestra di atterraggio.';
  }

  @override
  String scoreAttemptTooPrecise(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count decimali',
      one: '$count decimale',
    );
    return 'Al massimo $_temp0.';
  }

  @override
  String get scoreAttemptUnreadable =>
      'Digita minuti e secondi, ad esempio 158.2 per 1:58.2.';

  @override
  String get scoreAttemptWholeSeconds => 'Questa gara usa i secondi interi.';

  @override
  String get scoreAttemptZeroRefused =>
      'Il poker non ammette 0. Lascia vuoto un obiettivo non raggiunto.';

  @override
  String get scoreAttemptsEnterHint =>
      'Invio passa al tentativo successivo e salva dopo l\'ultimo. Su un tentativo vuoto, Invio due volte salva i tentativi finora inseriti.';

  @override
  String get scoreAttemptsEnterHintOne =>
      'Invio salva e apre il pilota successivo.';

  @override
  String scoreAttemptsEntered(int count, int total) {
    return '$count di $total tentativi';
  }

  @override
  String get scoreAttemptsHeading => 'Tentativi';

  @override
  String get scoreAttemptsHeadingNoTask => 'definiti dalla prova';

  @override
  String scoreAttemptsTotalTooLong(String total, String limit) {
    return 'I tentativi totalizzano $total, più del tempo operativo di $limit. Controlla la scheda.';
  }

  @override
  String scoreAttemptsZeroAll(String pilot) {
    return 'Salvare un punteggio di 0 per $pilot? Tutti i tentativi sono zero. Invio conferma.';
  }

  @override
  String scoreAttemptsZeroCredited(String pilot) {
    return 'Salvare un punteggio di 0 per $pilot? Non è stato inserito nessun tempo attribuito. Invio conferma.';
  }

  @override
  String scoreAttemptsZeroNone(String pilot) {
    return 'Salvare un punteggio di 0 per $pilot? Non è stato inserito nessun tentativo. Invio conferma.';
  }

  @override
  String get scoreAutomaticLocked =>
      'Ufficiale (auto). Questo punteggio è bloccato.';

  @override
  String get scoreAutomaticNote => 'Confermalo per chiuderlo alla revisione.';

  @override
  String scoreCheckClean(int count) {
    return 'Tutti i $count piloti inseriti, nulla fuori intervallo.';
  }

  @override
  String get scoreCheckClose => 'Chiudi';

  @override
  String scoreCheckCount(int count) {
    return 'Controllo: $count';
  }

  @override
  String scoreCheckFewerAttempts(int count, int total) {
    return '$count di $total tentativi inseriti';
  }

  @override
  String scoreCheckFindings(int findings, int pilots, int checked) {
    return '$findings da esaminare per $pilots di $checked piloti.';
  }

  @override
  String get scoreCheckInformation => 'Informazione';

  @override
  String get scoreCheckInformationNote =>
      'Le informazioni non bloccano mai il salvataggio, la convalida ufficiale o il blocco.';

  @override
  String get scoreCheckNoCredited => 'Nessun tempo attribuito';

  @override
  String scoreCheckSummary(int resolve, int information) {
    return 'Controllo punteggio · $resolve da risolvere, $information a solo scopo informativo';
  }

  @override
  String get scoreCheckZeroNoAttempts =>
      'Punteggio zero, nessun tentativo inserito';

  @override
  String get scoreClearAttempts => 'Cancella tentativi';

  @override
  String get scoreConfirm => 'Conferma';

  @override
  String get scoreConfirmChanged =>
      'Non confermato: il punteggio è cambiato da quando hai aperto questa riga. Controlla i valori visualizzati e conferma di nuovo.';

  @override
  String scoreConfirmQueued(String pilot) {
    return 'La conferma per $pilot è in coda e verrà decisa quando questo dispositivo sincronizza.';
  }

  @override
  String get scoreConfirmQueuedNote =>
      'Conferma in coda; il servizio la deciderà quando questo dispositivo sincronizza.';

  @override
  String scoreConfirmRefused(String message) {
    return 'Non confermato: $message';
  }

  @override
  String get scoreConfirmReloadFailed =>
      'Non confermato: il punteggio è cambiato e i valori più recenti non sono stati letti. Aggiorna per visualizzarli.';

  @override
  String scoreConfirmTooltip(String pilot) {
    return 'Conferma il punteggio accettato automaticamente di $pilot come decisione del direttore.';
  }

  @override
  String get scoreConfirmTryAgain =>
      'Impossibile confermare. Il server era occupato o non raggiungibile, quindi la conferma potrebbe o meno essere stata registrata. Controlla la riga, poi riprova.';

  @override
  String get scoreConfirmWaiting => 'Conferma in coda';

  @override
  String get scoreConfirmZero => 'Conferma zero';

  @override
  String get scoreConfirming => 'Conferma in corso…';

  @override
  String get scoreConflictChip => 'Conflitto';

  @override
  String get scoreConflictTooltip =>
      'Un pilota o un aiutante ha inserito un punteggio diverso per questo volo. Il suo prevale. Controllalo in Conflitti di inserimento.';

  @override
  String scoreCrumbRound(int round) {
    return 'Turno $round';
  }

  @override
  String scoreCumulativePenalty(int count) {
    return '$count totale';
  }

  @override
  String get scoreCumulativePenaltyTitle => 'Penalità cumulativa';

  @override
  String get scoreDiscardAuditReason => 'Scartato dal direttore di gara.';

  @override
  String scoreDiscardDone(String pilot) {
    return 'Punteggio scartato per $pilot.';
  }

  @override
  String get scoreDiscardFailed =>
      'Il punteggio non è stato scartato. Aggiorna e riprova.';

  @override
  String get scoreDiscardMenu => 'Scarta punteggio';

  @override
  String scoreDiscardMessage(String pilot, int round, int group) {
    return 'Cancellare il punteggio di $pilot nella manche $round, gruppo $group? Il volo verrà mostrato come non punteggiato.';
  }

  @override
  String get scoreDiscardOfficial =>
      'Questo punteggio è stato marcato come ufficiale.';

  @override
  String scoreDiscardQueued(String pilot) {
    return 'Scarto richiesto per $pilot. Il punteggio verrà cancellato quando il servizio di gara lo accetta.';
  }

  @override
  String get scoreDiscardTitle => 'Scartare il punteggio?';

  @override
  String get scoreEnterHint =>
      'Invio passa avanti. Invio sulla penalità salva e apre il pilota successivo.';

  @override
  String scoreEnteredAt(String time) {
    return 'Inserito $time';
  }

  @override
  String scoreEnteredBy(String name, String time) {
    return 'Inserito da $name · $time';
  }

  @override
  String get scoreFixToSave => 'Correggi per salvare';

  @override
  String get scoreFlagLateLanding => 'Atterraggio tardivo';

  @override
  String get scoreFlagLimiterInvalid => 'Limitatore non valido';

  @override
  String get scoreFlagMotorRestart => 'Riavvio motore';

  @override
  String get scoreFlagNoAltitude => 'Nessuna altitudine';

  @override
  String get scoreFlagNoLandingBonus => 'Nessun bonus di atterraggio';

  @override
  String get scoreFlagOutOfBounds => 'Fuori dai limiti';

  @override
  String get scoreFlagOverThirty => 'Oltre 30 s di ritardo';

  @override
  String get scoreFlagOverflight => 'Overshoot';

  @override
  String scoreFlightPenalty(int count) {
    return '$count volo';
  }

  @override
  String get scoreFlightPenaltyTitle => 'Penalità di volo';

  @override
  String get scoreGroupLabel => 'Punteggio gruppo';

  @override
  String get scoreHeightLabel => 'Altezza di lancio (m)';

  @override
  String scoreHighLaunch(int height) {
    return '$height m è un lancio alto. È corretto? Puoi comunque salvare.';
  }

  @override
  String get scoreHistoryAuthorityAdmin => 'Amministratore';

  @override
  String get scoreHistoryAuthorityDirector => 'Direttore';

  @override
  String get scoreHistoryAuthorityHelper => 'Assistente';

  @override
  String get scoreHistoryAuthorityParticipant => 'Partecipante';

  @override
  String get scoreHistoryAuthoritySystem => 'Sistema';

  @override
  String get scoreHistoryAutomatic => 'Sistema (automatico)';

  @override
  String get scoreHistoryConfirmed => 'Confermato dal direttore';

  @override
  String get scoreHistoryCurrent => 'Corrente';

  @override
  String get scoreHistoryDirector => 'Direttore';

  @override
  String get scoreHistoryDiscarded => 'Scartato';

  @override
  String scoreHistoryDiscardedBy(String actor, String time) {
    return 'Scartato da $actor · $time';
  }

  @override
  String get scoreHistoryEmpty => 'Nessun punteggio è stato ancora inserito.';

  @override
  String get scoreHistoryGroupTitle => 'Cronologia gruppo';

  @override
  String scoreHistoryMadeOfficialBy(String who) {
    return 'Reso ufficiale da $who';
  }

  @override
  String get scoreHistoryMenu => 'Cronologia punteggi';

  @override
  String get scoreHistoryNotAdopted => 'Non adottato';

  @override
  String get scoreHistoryPending => 'In attesa di decisione';

  @override
  String scoreHistoryReason(String reason) {
    return 'Motivo: $reason';
  }

  @override
  String get scoreHistoryReplaced => 'Sostituito';

  @override
  String scoreHistoryRevision(int revision) {
    return 'Revisione $revision';
  }

  @override
  String get scoreHistorySubmission => 'Invio';

  @override
  String scoreHistorySubmittedBy(String who) {
    return 'Inviato da $who';
  }

  @override
  String scoreHistoryTimesZone(String zone) {
    return 'Gli orari sono nel fuso orario della gara ($zone).';
  }

  @override
  String scoreHistoryTitle(String pilot) {
    return 'Cronologia punteggi · $pilot';
  }

  @override
  String get scoreIncomplete => 'Incompleto';

  @override
  String get scoreIndicatorsLabel => 'Indicatori';

  @override
  String scoreLandingBad(String value, String hint) {
    return '$value non è nella tabella di atterraggio. Usa $hint';
  }

  @override
  String scoreLandingBand(String display, int points) {
    return '$display · $points';
  }

  @override
  String get scoreLandingFollows =>
      'Segue il campo Atterraggio · digita i punti della tabella, ↑↓ per scorrere';

  @override
  String get scoreLandingHeading => 'Atterraggio';

  @override
  String get scoreLandingLabel => 'Atterraggio (pt)';

  @override
  String get scoreLandingLate => '0 · tardivo';

  @override
  String get scoreLandingNoBonus => '0 · nessun bonus';

  @override
  String get scoreLandingOffNoBonus =>
      'Nessun bonus di atterraggio: non si inserisce alcun atterraggio';

  @override
  String scoreLandingSelected(String display, int points) {
    return '$display · $points pt';
  }

  @override
  String scoreLandingTypeHint(String hint) {
    return 'Digita i punti della tabella: $hint';
  }

  @override
  String get scoreLateLanding => 'Atterraggio tardivo';

  @override
  String get scoreLateLandingNote =>
      'Il bonus di atterraggio non viene assegnato.';

  @override
  String get scoreLimiterInvalid => 'Limitatore di lancio non valido';

  @override
  String get scoreLimiterInvalidNote =>
      'Le impostazioni del logger erano diverse da quelle richieste. Punteggio 0.';

  @override
  String get scoreLoadFailed => 'I punteggi non sono stati caricati.';

  @override
  String get scoreLoading => 'Caricamento dei punteggi';

  @override
  String scoreLockAlready(String lock) {
    String _temp0 = intl.Intl.selectLogic(lock, {
      'lock': 'È già bloccato.',
      'other': 'È già sbloccato.',
    });
    return '$_temp0 Non cambia nulla.';
  }

  @override
  String scoreLockBodyGroup(int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: 'Blocca i $scores punteggi di questo gruppo.',
      one: 'Blocca il 1 punteggio di questo gruppo.',
    );
    return '$_temp0 Finché non viene sbloccato, nessuno può inserirli, correggerli, spostarli o rivederli.';
  }

  @override
  String scoreLockBodyRound(int groups, int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups gruppi',
      one: '1 gruppo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores punteggi',
      one: '1 punteggio',
    );
    return 'Blocca $_temp0 e $_temp1 di questa manche. Finché non viene sbloccata, nessuno può inserirli, correggerli, spostarli o rivederli.';
  }

  @override
  String scoreLockBodyScore(int round, String group) {
    return 'Finché non viene sbloccato, nessuno può inserire, correggere, spostare o rivedere questo punteggio nella manche $round, gruppo $group.';
  }

  @override
  String get scoreLockClose => 'Chiudi';

  @override
  String get scoreLockConfirm => 'Blocca';

  @override
  String get scoreLockCoverageChanged =>
      'Ciò che copre è cambiato mentre la finestra era aperta. I numeri sopra sono aggiornati; controllali e conferma di nuovo.';

  @override
  String get scoreLockDoneGroup => 'Gruppo bloccato.';

  @override
  String get scoreLockDoneRound => 'Manche bloccata.';

  @override
  String get scoreLockDoneScore => 'Punteggio bloccata.';

  @override
  String get scoreLockFailed => 'Non è stato possibile cambiare il blocco.';

  @override
  String get scoreLockFollowUpFailed =>
      'Sbloccato, ma i risultati non si sono potuti aggiornare. Riprova per completare.';

  @override
  String get scoreLockMenuGroup => 'Blocca gruppo';

  @override
  String get scoreLockMenuRound => 'Blocca manche';

  @override
  String get scoreLockMenuScore => 'Blocca punteggio';

  @override
  String get scoreLockNoteAdmin => 'Amministrazione bloccata: sbloccala prima';

  @override
  String get scoreLockNoteHelp =>
      'Solo i direttori possono vedere questa nota.';

  @override
  String get scoreLockNoteLabel => 'Nota (facoltativa)';

  @override
  String get scoreLockNoteUnsavedRow =>
      'Salva o scarta prima le modifiche di questa riga';

  @override
  String get scoreLockNoteUnsavedRows =>
      'Salva o scarta prima le righe non salvate';

  @override
  String get scoreLockRetry => 'Riprova';

  @override
  String get scoreLockStale =>
      'Questo è cambiato mentre la finestra era aperta. La pagina mostra ora ciò che è salvato; riprova.';

  @override
  String scoreLockTitleGroup(String group, int round) {
    return 'Bloccare il gruppo $group della manche $round?';
  }

  @override
  String scoreLockTitleRound(int round) {
    return 'Bloccare la manche $round?';
  }

  @override
  String scoreLockTitleScore(String pilot) {
    return 'Bloccare il punteggio di $pilot?';
  }

  @override
  String get scoreLockToolbarHint =>
      'Blocca questo gruppo in modo che nulla possa cambiare.';

  @override
  String get scoreLockedLater =>
      'Correggi un punteggio bloccato · Release successiva';

  @override
  String scoreLockedScoresChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count punteggi bloccati',
      one: '1 punteggio bloccato',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe sono state modificate da quando le hai aperte.',
      one: '1 riga è stata modificata da quando l\'hai aperta.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe marcate come ufficiali.',
      one: '1 riga marcata come ufficiale.',
    );
    return '$_temp0';
  }

  @override
  String get scoreMarkAllNoneValid =>
      'Nessuna riga è pronta per essere marcata come ufficiale. Salva o annulla le righe modificate, attendi un salvataggio in corso o apri prima una revisione.';

  @override
  String get scoreMarkAllNothing =>
      'Nessuna riga è stata marcata come ufficiale.';

  @override
  String get scoreMarkAllOfficial =>
      'Marca tutte le righe valide come ufficiali';

  @override
  String scoreMarkAllQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe sono in attesa di sincronizzazione.',
      one: '1 riga è in attesa di sincronizzazione.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllRefused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe sono state rifiutate.',
      one: '1 riga è stata rifiutata.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllRetry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe non sono state marcate; riprova.',
      one: '1 riga non è stata marcata; riprova.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipClosed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe bloccate vengono escluse.',
      one: '1 riga bloccata viene esclusa.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipEdited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe con modifiche non salvate vengono escluse.',
      one: '1 riga con modifiche non salvate viene esclusa.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipRetired(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piloti ritirati vengono esclusi.',
      one: '1 pilota ritirato viene escluso.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe con una revisione aperta vengono escluse.',
      one: '1 riga con una revisione aperta viene esclusa.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe già in attesa di sincronizzazione vengono escluse.',
      one: '1 riga già in attesa di sincronizzazione viene esclusa.',
    );
    return '$_temp0';
  }

  @override
  String get scoreMarkOfficial => 'Marca come ufficiale';

  @override
  String get scoreMarkOfficialChanged =>
      'Non marcato come ufficiale: l\'inserimento del pilota o il punteggio è cambiato da quando hai aperto questa riga. Controlla i valori visualizzati e marcalo di nuovo come ufficiale.';

  @override
  String get scoreMarkOfficialClosed =>
      'L\'inserimento è chiuso per questa riga.';

  @override
  String get scoreMarkOfficialEdited =>
      'Salva o annulla prima le tue modifiche.';

  @override
  String scoreMarkOfficialFailed(String message) {
    return 'Non marcato come ufficiale. $message';
  }

  @override
  String get scoreMarkOfficialMarking => 'Marcatura…';

  @override
  String scoreMarkOfficialQueued(String pilot) {
    return 'La marcatura ufficiale per $pilot è in coda e verrà esaminata quando questo dispositivo sincronizza.';
  }

  @override
  String get scoreMarkOfficialRefresh => 'Aggiorna';

  @override
  String scoreMarkOfficialRefused(String message) {
    return 'Non marcato come ufficiale: $message';
  }

  @override
  String get scoreMarkOfficialRefusedNoReason =>
      'Non marcato come ufficiale: il server l\'ha rifiutato.';

  @override
  String get scoreMarkOfficialReloadFailed =>
      'Non marcato come ufficiale: l\'inserimento del pilota o il punteggio è cambiato e i valori più recenti non sono stati letti. Aggiorna per visualizzarli.';

  @override
  String get scoreMarkOfficialRetry => 'Riprova';

  @override
  String scoreMarkOfficialTooltip(String pilot) {
    return 'Accetta l\'inserimento di $pilot come punteggio ufficiale.';
  }

  @override
  String get scoreMarkOfficialTryAgain =>
      'Non marcato come ufficiale. Il server è occupato o non raggiungibile. Nulla è stato modificato; riprova.';

  @override
  String get scoreMarkOfficialWaiting =>
      'In coda; il servizio lo deciderà quando questo dispositivo sincronizza.';

  @override
  String scoreMoreTooltip(String pilot) {
    return 'Altro per $pilot';
  }

  @override
  String get scoreMotorRestart => 'Riavvio motore';

  @override
  String get scoreMotorRestartNonDroppable =>
      'Punteggio 0, e lo zero non può essere scartato.';

  @override
  String get scoreMotorRestartZero => 'Punteggio 0.';

  @override
  String get scoreNoAltitude => 'Nessuna altitudine registrata';

  @override
  String get scoreNoAltitudeNote => 'Punteggio 0.';

  @override
  String get scoreNoApiClient => 'Nessun client API disponibile.';

  @override
  String get scoreNoAttempts => 'Punteggio zero, nessun tentativo';

  @override
  String get scoreNoLandingBonus => 'Nessun bonus di atterraggio';

  @override
  String get scoreNoLandingBonusNote =>
      'Il regolamento non assegna un bonus a questo atterraggio. Il tempo di volo conta.';

  @override
  String get scoreNoLandingTable => 'Nessuna tabella di atterraggio';

  @override
  String get scoreNoLandingTableBand =>
      'La gara non ha una tabella di atterraggio. Sceglierla nella pagina Configurazione.';

  @override
  String get scoreNoMatrixBody =>
      'Disegna prima la matrice. Poi i punteggi possono essere inseriti qui.';

  @override
  String get scoreNoMatrixTitle => 'Questa gara non ha ancora una matrice.';

  @override
  String get scoreNoPilotsBody =>
      'Ogni pilota assegnato qui è assente o ritirato.';

  @override
  String get scoreNoPilotsTitle => 'Nessun pilota in questo gruppo.';

  @override
  String get scoreNoTaskAction => 'Scegli una prova nella pagina Matrice';

  @override
  String get scoreNoTaskBody =>
      'La prova stabilisce quali tentativi vengono inseriti e come vengono calcolati i punteggi, quindi questo turno non può ancora ricevere punteggi. I piloti sono elencati di seguito, chiusi all\'inserimento.';

  @override
  String scoreNoTaskRow(int round) {
    return 'Chiuso all\'inserimento finché il turno $round non ha una prova';
  }

  @override
  String scoreNoTaskTitle(int round) {
    return 'Il turno $round non ha una prova';
  }

  @override
  String get scoreNoTeam => 'Nessuna squadra';

  @override
  String scoreNotCountedSemantic(String score) {
    return '$score, non conta per la manche';
  }

  @override
  String get scoreNotSavedNote => 'non salvato';

  @override
  String get scoreOffLateLanding =>
      'Disattivato mentre «Atterraggio tardivo» è attivo';

  @override
  String get scoreOffLimiterInvalid =>
      'Disattivato mentre «Limitatore di lancio non valido» è attivo';

  @override
  String get scoreOffOverThirty =>
      'Disattivato mentre «Oltre 30 secondi di ritardo» è attivo';

  @override
  String get scoreOpenForEntry => 'Aperto per l\'inserimento';

  @override
  String get scoreOpenMatrix => 'Apri la matrice';

  @override
  String get scoreOutOfBounds => 'Fuori dai limiti';

  @override
  String get scoreOutOfBoundsNote =>
      'Atterrato a più di 75 m dal marcatore. Punteggio 0.';

  @override
  String get scoreOutOfBoundsZoneNote =>
      'Atterrato fuori dalla zona di atterraggio stabilita dal direttore di gara. Punteggio 0.';

  @override
  String get scoreOverThirty => 'Oltre 30 secondi di ritardo';

  @override
  String get scoreOverThirtyNote =>
      'Atterrato oltre 30 secondi dopo la fine del tempo di lavoro. Punteggio 0.';

  @override
  String get scoreOverflight => 'Overshoot > 1 min';

  @override
  String get scoreOverflightHint =>
      'Il tempo supera il tempo target di oltre un minuto. Se il volo ha superato di tanto, segnalo come overshoot, che vale 0.';

  @override
  String get scoreOverflightNote =>
      'Più di un minuto oltre il tempo target. Punteggio 0.';

  @override
  String get scorePenaltiesLabel => 'Penalità';

  @override
  String scorePenaltyCumulativeApplied(String count) {
    return 'Applicato: $count punti dal totale gara.';
  }

  @override
  String get scorePenaltyCumulativeContestTotal => 'totale gara';

  @override
  String get scorePenaltyCumulativeHelp1 => 'Sottratto dal ';

  @override
  String get scorePenaltyCumulativeHelp2 => '. ';

  @override
  String get scorePenaltyCumulativeHelp3 =>
      ', e conta ancora se questo volo viene ripetuto.';

  @override
  String get scorePenaltyCumulativeInvalid =>
      'Un numero intero di punti, 0 o più.';

  @override
  String get scorePenaltyCumulativeNeverDropped => 'Mai scartato';

  @override
  String get scorePenaltyCumulativeNone => 'Nessuna penalità cumulativa.';

  @override
  String get scorePenaltyCumulativeOnly =>
      'Detratto dal punteggio finale. Resta se questo turno viene eliminato. Questa disciplina non ha penalità di volo.';

  @override
  String get scorePenaltyCumulativeRemoved =>
      'Rimosso. La rimozione viene registrata come correzione ufficiale.';

  @override
  String get scorePenaltyFlightDropped => 'Scartato';

  @override
  String get scorePenaltyFlightHelp1 => 'Sottratto da ';

  @override
  String get scorePenaltyFlightHelp2 => ' (mai sotto 0). ';

  @override
  String get scorePenaltyFlightHelp3 => ' se questa manche viene scartata.';

  @override
  String get scorePenaltyFlightThisFlight => 'questo volo';

  @override
  String get scorePenaltyGuidance =>
      'Linee guida sulle penalità (solo a titolo di riferimento)';

  @override
  String get scorePenaltyGuideLastLaunch =>
      'Atterraggio dopo la finestra dell\'ultimo lancio della prova C';

  @override
  String get scorePenaltyGuideNote =>
      'Per un singolo tentativo conta solo la penalità di sicurezza più elevata. Toccare il terreno in un\'area di sicurezza non comporta zero: il tentativo mantiene il proprio tempo.';

  @override
  String get scorePenaltyGuideObject =>
      'Il modello tocca un oggetto o il terreno all\'interno di un\'area di sicurezza';

  @override
  String get scorePenaltyGuideOutside =>
      'Il modello in volo tocca una persona, diversa dal suo pilota, all\'esterno di un\'area di sicurezza';

  @override
  String get scorePenaltyGuidePerson =>
      'Il modello in volo tocca una persona all\'interno di un\'area di sicurezza';

  @override
  String get scorePenaltyGuideRetrieve =>
      'Lancio dall\'esterno del campo durante il recupero di un modello';

  @override
  String get scorePenaltyGuideTime =>
      'Volo al di fuori del tempo di prova, del tempo operativo o della finestra di atterraggio';

  @override
  String get scorePenaltyNone => 'Nessuna';

  @override
  String get scorePenaltyRemoveBody =>
      'La rimozione è una correzione ufficiale del punteggio. Inserisci il motivo per registrarla.';

  @override
  String get scorePenaltyRemoveButton => 'Rimuovi penalità';

  @override
  String get scorePenaltyRemoveReason => 'Motivo della correzione';

  @override
  String scorePenaltyRemoveTitleMany(int count) {
    return 'Rimuovere le penalità di $count?';
  }

  @override
  String scorePenaltyRemoveTitleOne(String pilot) {
    return 'Rimuovere la penalità di $pilot?';
  }

  @override
  String get scorePenaltyRemoved => 'Rimosso';

  @override
  String get scorePickerCanChange => 'la prova può ancora cambiare';

  @override
  String get scorePickerGoTo => 'Vai a…';

  @override
  String get scorePickerNoTask => 'Nessuna prova';

  @override
  String get scorePickerNoTaskNote =>
      'Nessuna prova impostata: non può ricevere punteggi';

  @override
  String get scorePilotEntryChip => 'Inserimento pilota';

  @override
  String get scorePilotEntryTooltip =>
      'Inserito da un pilota o da un assistente.';

  @override
  String scorePilotNo(int number) {
    return 'N. $number';
  }

  @override
  String scorePointsNote(String points) {
    return '$points pt';
  }

  @override
  String get scorePreviewTooltip =>
      'Anteprima. Verrà salvato quando salvi la riga.';

  @override
  String scoreRawFrom(String sum) {
    return 'da $sum';
  }

  @override
  String get scoreRawLabel => 'Punteggio grezzo';

  @override
  String get scoreReFlightDetailsMenu => 'Dettagli del re-volo';

  @override
  String get scoreReFlightGranted => 'Re-volo concesso al pilota';

  @override
  String scoreReenterForTask(String task) {
    return 'Inserisci di nuovo per la prova $task';
  }

  @override
  String get scoreRefresh => 'Aggiorna';

  @override
  String scoreReinstateBody(String pilot, int round) {
    return '$pilot volerà di nuovo dalla manche $round in poi. I suoi voli non punteggiati contano di nuovo come mancanti.';
  }

  @override
  String get scoreReinstateButton => 'Riammetti pilota';

  @override
  String scoreReinstateMenu(int round) {
    return 'Riammetti pilota (ritirato dalla manche $round)';
  }

  @override
  String scoreReinstateTitle(String pilot) {
    return 'Riammettere $pilot?';
  }

  @override
  String scoreReinstated(String pilot) {
    return '$pilot riammesso.';
  }

  @override
  String scoreRetireAnyway(int round) {
    return 'Ritira comunque dal turno $round';
  }

  @override
  String scoreRetireBody(String pilot, int round) {
    return '$pilot si ritira dalla manche $round in poi. I suoi voli non punteggiati da allora non sono mancanti e l\'inserimento dei punteggi è chiuso per lui.';
  }

  @override
  String get scoreRetireButton => 'Ritira pilota';

  @override
  String scoreRetireChoiceHeading(int round) {
    return 'Ritiro dal turno $round:';
  }

  @override
  String scoreRetireInstead(int round) {
    return 'Ritira invece dal turno $round';
  }

  @override
  String scoreRetireKeptScores(int count, int round) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count punteggi già inseriti dalla manche $round in poi restano e contano ancora.',
      one:
          '1 punteggio già inserito dalla manche $round in poi resta e conta ancora.',
    );
    return '$_temp0';
  }

  @override
  String get scoreRetireMenu => 'Ritira pilota da questa manche in poi';

  @override
  String get scoreRetireNoChanges => 'Nessuna modifica al numero di manche.';

  @override
  String scoreRetireStranded(String pilot, int round) {
    return '$pilot ha già inserimenti dal turno $round in poi e verrebbe quindi ritirato prima di essi:';
  }

  @override
  String scoreRetireStrandedEntry(int round, int group, String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'waiting': 'in attesa di te',
      'other': 'ufficiale',
    });
    return 'Turno $round, gruppo $group: $_temp0';
  }

  @override
  String scoreRetireStrandedHint(int round) {
    return 'Il ritiro dal turno $round conserva ogni inserimento dei turni volati dal pilota.';
  }

  @override
  String scoreRetireTitle(String pilot) {
    return 'Ritirare $pilot?';
  }

  @override
  String scoreRetiredFromRound(String pilot, int round) {
    return '$pilot ritirato dalla manche $round.';
  }

  @override
  String scoreRetiredNote(int round) {
    return 'Ritirato dalla manche $round';
  }

  @override
  String get scoreRevert => 'Annulla';

  @override
  String get scoreReviewChip => 'Revisione';

  @override
  String get scoreReviewChipLocked => 'Revisione · bloccato';

  @override
  String get scoreRoundInProgress => 'Manche in corso';

  @override
  String get scoreRoundNotFlown => 'Manche non volata';

  @override
  String get scoreRoundScored => 'Manche completata';

  @override
  String scoreRowNotCounted(String pilot) {
    return '$pilot: questo volo non conta per la manche';
  }

  @override
  String scoreSaveAllZeroBody(int count, String pilots) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Queste $count righe verranno salvate come zero: $pilots.',
      one: 'Questa riga verrà salvata come zero: $pilots.',
    );
    return '$_temp0';
  }

  @override
  String get scoreSaveAllZeroCancel => 'Torna indietro';

  @override
  String get scoreSaveAllZeroConfirm => 'Conferma e salva';

  @override
  String get scoreSaveAllZeroTitle => 'Conferma punteggi zero';

  @override
  String get scoreSaveKeepMine => 'Mantieni il mio';

  @override
  String get scoreSaveNeedsZeroConfirm =>
      'Conferma lo zero sopra per abilitare Salva riga.';

  @override
  String scoreSaveNotSaved(String message) {
    return 'Non salvato. $message I tuoi valori sono conservati.';
  }

  @override
  String get scoreSaveNothingEntered => 'niente inserito';

  @override
  String get scoreSaveRefresh => 'Aggiorna';

  @override
  String scoreSaveRefused(String reason) {
    return 'Rifiutato: $reason. I tuoi valori sono conservati.';
  }

  @override
  String get scoreSaveRefusedNoReason => 'l\'inserimento non è stato accettato';

  @override
  String get scoreSaveRetry => 'Riprova';

  @override
  String get scoreSaveRow => 'Salva riga';

  @override
  String scoreSaveStaleText(String mine, String newer) {
    return 'Questa riga è cambiata da quando l\'hai aperta. Tuo: $mine. Più recente: $newer.';
  }

  @override
  String get scoreSaveTakeNewer => 'Prendi il più recente';

  @override
  String scoreSavedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'righe',
      one: 'riga',
    );
    return 'Salvate $count $_temp0.';
  }

  @override
  String get scoreSaving => 'Salvataggio…';

  @override
  String scoreSavingRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Salvataggio di $count righe…',
      one: 'Salvataggio di 1 riga…',
    );
    return '$_temp0';
  }

  @override
  String get scoreSemAcceptedAuto => 'accettato automaticamente';

  @override
  String get scoreSemLocked => 'bloccato';

  @override
  String get scoreSemNotEntered => 'non inserito';

  @override
  String get scoreSemOfficial => 'ufficiale';

  @override
  String get scoreSemRetired => 'ritirato';

  @override
  String get scoreSemSubmitted => 'inviato da un partecipante';

  @override
  String get scoreSemUnsaved => 'modifiche non salvate';

  @override
  String get scoreStaleAnyOrder =>
      'I tempi vengono confrontati dal più lungo al più breve, perché questa prova li accetta in qualsiasi ordine.';

  @override
  String get scoreStaleAttempt => 'Tentativo';

  @override
  String scoreStaleDiffers(String value) {
    return '$value · diverso';
  }

  @override
  String get scoreStaleKeep => 'Mantieni i miei e salva';

  @override
  String get scoreStalePenalty => 'Penalità cumulativa';

  @override
  String get scoreStaleTake => 'Usa i tentativi salvati';

  @override
  String get scoreStaleTheirs => 'Salvati sull\'altro dispositivo';

  @override
  String scoreStaleTime(int number) {
    return 'Tempo $number';
  }

  @override
  String get scoreStaleTitle =>
      'Questa riga è stata salvata su un altro dispositivo mentre stavi digitando.';

  @override
  String get scoreStaleYours => 'I tuoi (non salvati)';

  @override
  String get scoreStatusLocked => 'Bloccato';

  @override
  String get scoreStatusNotEntered => 'Non inserito';

  @override
  String get scoreStatusOfficial => 'Ufficiale';

  @override
  String get scoreStatusRetired => 'Ritirato';

  @override
  String get scoreStatusSubmitted => 'Inviato';

  @override
  String get scoreStatusUnsaved => 'Non salvato';

  @override
  String get scoreSumAttempt => 'Tentativo';

  @override
  String get scoreSumCounts => 'Conta';

  @override
  String scoreSumLimited(String time, int count) {
    return 'Limitato al tempo operativo meno 1 s per ogni tentativo con punteggio: $time − $count s';
  }

  @override
  String scoreSumMatched(String time) {
    return '$time (associato)';
  }

  @override
  String get scoreSumMost => 'Massimo';

  @override
  String get scoreSumNotFlown => 'Non volato';

  @override
  String scoreSumPoints(String points) {
    return '$points punti';
  }

  @override
  String get scoreSumRaw => 'Punteggio grezzo';

  @override
  String scoreSumTarget(String time) {
    return '$time (obiettivo)';
  }

  @override
  String get scoreSumTitlePreview =>
      'Come si calcola il punteggio · anteprima, non salvato';

  @override
  String get scoreSumTitleSaved => 'Come si calcola il punteggio · salvato';

  @override
  String get scoreSumTotal => 'Totale contato';

  @override
  String get scoreSumTyped => 'Come digitato';

  @override
  String get scoreSumZero => '0 (punteggio zero)';

  @override
  String get scoreTaskChange => 'Cambia prova nella pagina Matrice';

  @override
  String scoreTaskChanged(int round, String now, String was) {
    return 'La prova del turno $round è cambiata su un altro dispositivo: ora è la prova $now (prima era la prova $was).';
  }

  @override
  String get scoreTaskChangedCleared =>
      'Questi tempi non salvati erano stati digitati per la vecchia prova e sono stati cancellati. Inseriscili di nuovo dalle schede:';

  @override
  String scoreTaskChangedEnter(String pilot) {
    return 'Inserisci i tempi di $pilot';
  }

  @override
  String scoreTaskChangedFromNone(int round, String now) {
    return 'Il turno $round ora ha una prova: prova $now.';
  }

  @override
  String scoreTaskChangedRow(String pilot, String times) {
    return '$pilot: $times';
  }

  @override
  String scoreTaskChangedToNone(int round, String was) {
    return 'La prova del turno $round è stata rimossa su un altro dispositivo (era la prova $was). Non può ricevere punteggi finché non viene scelta una prova.';
  }

  @override
  String scoreTaskEnterAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Inserisci tutti i $count tentativi, nell\'ordine di volo',
      one: 'Inserisci il tentativo',
    );
    return '$_temp0';
  }

  @override
  String scoreTaskEnterLast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Inserisci gli ultimi $count tentativi, nell\'ordine di volo',
      one: 'Inserisci l\'ultimo tentativo',
    );
    return '$_temp0';
  }

  @override
  String scoreTaskEnterLongest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Inserisci i $count tentativi più lunghi, in qualsiasi ordine',
      one: 'Inserisci il tentativo più lungo',
    );
    return '$_temp0';
  }

  @override
  String get scoreTaskEnterOnly => 'Inserisci l\'unico tentativo';

  @override
  String get scoreTaskEnterTargets =>
      'Inserisci un tempo attribuito per ogni obiettivo raggiunto';

  @override
  String scoreTaskEyebrow(int round, String task) {
    return 'Prova del turno $round · Prova $task';
  }

  @override
  String get scoreTaskFixed => 'Fissa: questo turno ha punteggi';

  @override
  String get scoreTaskLongest => 'Tempo massimo accettato';

  @override
  String get scoreTaskMost => 'Massimo per tentativo';

  @override
  String scoreTaskMostRising(String first, String last) {
    return '$first fino a $last';
  }

  @override
  String get scoreTaskMostTarget => 'L\'obiettivo';

  @override
  String get scoreTaskPokerHint =>
      'Digita il tempo attribuito: l\'obiettivo che il pilota ha annunciato e raggiunto, non il tempo di volo. Per un annuncio finale di “fine del tempo operativo”, digita il tempo di volo fino alla fine. Un obiettivo non raggiunto resta vuoto; 0 non è accettato.';

  @override
  String get scoreTaskTotal => 'Totale';

  @override
  String scoreTaskTotalLimit(String time) {
    return 'al massimo $time − 1 s per ogni tentativo con punteggio';
  }

  @override
  String get scoreTaskTotalNone => 'nessun limite';

  @override
  String get scoreTaskWorking => 'Tempo operativo';

  @override
  String get scoreTaskWorkingNone =>
      'Nessuno · ogni lancio ha la propria finestra';

  @override
  String get scoreTimeLabel => 'Tempo di volo (m:ss)';

  @override
  String get scoreToolbarFirstGroup => 'Primo gruppo';

  @override
  String get scoreToolbarFirstRound => 'Prima manche';

  @override
  String scoreToolbarGroupChoice(String letter) {
    return 'Gruppo $letter';
  }

  @override
  String get scoreToolbarGroupHistory => 'Cronologia gruppo';

  @override
  String scoreToolbarGroupTitle(String letter, int count) {
    return 'Gruppo $letter di $count';
  }

  @override
  String scoreToolbarGroups(int count) {
    return '$count gruppi';
  }

  @override
  String get scoreToolbarLastGroup => 'Ultimo gruppo';

  @override
  String get scoreToolbarLastRound => 'Ultima manche';

  @override
  String get scoreToolbarLock => 'Blocca…';

  @override
  String get scoreToolbarLockHint =>
      'Il blocco non è ancora disponibile in questa build.';

  @override
  String get scoreToolbarMoreTooltip => 'Altre azioni gruppo';

  @override
  String get scoreToolbarNextGroup => 'Gruppo successivo';

  @override
  String get scoreToolbarNextRound => 'Manche successiva';

  @override
  String scoreToolbarPilots(int count) {
    return '$count piloti';
  }

  @override
  String get scoreToolbarPrevGroup => 'Gruppo precedente';

  @override
  String get scoreToolbarPrevRound => 'Manche precedente';

  @override
  String scoreToolbarRoundChoice(int ordinal) {
    return 'Manche $ordinal';
  }

  @override
  String scoreToolbarRoundTitle(int current, int total) {
    return 'Manche $current di $total';
  }

  @override
  String get scoreToolbarSave => 'Salva';

  @override
  String scoreToolbarSaveRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'righe',
      one: 'riga',
    );
    return 'Salva $count $_temp0';
  }

  @override
  String get scoreToolbarScoreCheck => 'Controllo punteggi';

  @override
  String get scoreToolbarShowFocusOrder => 'Mostra ordine tastiera';

  @override
  String get scoreTurnOnNoAltitude => 'Attiva Nessuna altitudine registrata';

  @override
  String get scoreTurnOnOverflight => 'Attiva «Overshoot > 1 min»';

  @override
  String scoreUnlockBodyGroup(int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other:
          'Rimuove il blocco proprio di questo gruppo sui suoi $scores punteggi.',
      one: 'Rimuove il blocco proprio di questo gruppo sul suo 1 punteggio.',
    );
    return '$_temp0 I punteggi bloccati singolarmente restano bloccati e l’inserimento dipende ancora da manche e gara.';
  }

  @override
  String scoreUnlockBodyRound(int groups, int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups gruppi',
      one: '1 gruppo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores punteggi',
      one: '1 punteggio',
    );
    return 'Rimuove il blocco di questa manche su $_temp0 e $_temp1. I gruppi e i punteggi bloccati singolarmente restano bloccati e l’inserimento dipende ancora dalla gara.';
  }

  @override
  String scoreUnlockBodyScore(int round, String group) {
    return 'Rimuove il blocco proprio di questo punteggio nella manche $round, gruppo $group. L’inserimento dipende anche da gruppo, manche e gara: se uno di essi è bloccato o la gara è completata, l’inserimento resta chiuso.';
  }

  @override
  String get scoreUnlockConfirm => 'Sblocca';

  @override
  String get scoreUnlockDoneGroup => 'Gruppo sbloccato.';

  @override
  String get scoreUnlockDoneRound => 'Manche sbloccata.';

  @override
  String get scoreUnlockDoneScore => 'Punteggio sbloccata.';

  @override
  String get scoreUnlockMenuGroup => 'Sblocca gruppo';

  @override
  String get scoreUnlockMenuRound => 'Sblocca manche';

  @override
  String get scoreUnlockMenuScore => 'Sblocca punteggio';

  @override
  String scoreUnlockTitleGroup(String group, int round) {
    return 'Sbloccare il gruppo $group della manche $round?';
  }

  @override
  String scoreUnlockTitleRound(int round) {
    return 'Sbloccare la manche $round?';
  }

  @override
  String scoreUnlockTitleScore(String pilot) {
    return 'Sbloccare il punteggio di $pilot?';
  }

  @override
  String get scoreUnsavedActionClose => 'chiudi l\'app';

  @override
  String get scoreUnsavedActionLeave => 'lasciare questo gruppo';

  @override
  String scoreUnsavedBody(int count, String action) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count righe hanno punteggi non salvati. Salvarli prima di $action?',
      one: '1 riga ha punteggi non salvati. Salvarli prima di $action?',
    );
    return '$_temp0';
  }

  @override
  String get scoreUnsavedCloseTitle => 'Chiudere RC Soar Score?';

  @override
  String get scoreUnsavedDiscard => 'Scarta';

  @override
  String scoreUnsavedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe non salvate',
      one: '1 riga non salvata',
    );
    return '$_temp0';
  }

  @override
  String get scoreUnsavedStay => 'Resta';

  @override
  String get scoreUnsavedTitle => 'Punteggi non salvati';

  @override
  String get scoreZeroConfirmed =>
      'Zero confermato. Salva la riga per registrarlo.';

  @override
  String get scoreZeroHeight =>
      '0 m non è un\'altezza di lancio. Salvare come Nessuna altitudine registrata dà punteggio 0.';

  @override
  String get scoreZeroLimiterInvalid =>
      'Punteggio 0: limitatore di lancio non valido';

  @override
  String get scoreZeroOverThirty => 'Punteggio 0: oltre 30 secondi di ritardo';

  @override
  String get scoreZeroStatusConfirmed => 'Punteggio 0 · confermato';

  @override
  String get scoreZeroStatusCredited => 'Punteggio 0 · nessun tempo attribuito';

  @override
  String get scoreZeroWhy => 'Salvare dà punteggio 0 per questo pilota.';

  @override
  String get scoreZeroWhyBlank =>
      'Niente è inserito. Salvare registra Nessun volo, zero.';

  @override
  String get scoreZeroWhyLandingNoTime =>
      'L\'atterraggio ottiene 0 senza un tempo di volo. Inserisci il tempo oppure conferma lo zero.';

  @override
  String get scoreZeroWhyLateNoTime =>
      'L\'atterraggio in ritardo punteggio 0 senza un tempo di volo. Inserisci il tempo o conferma lo zero.';

  @override
  String get scoreZeroWhyNoBonusNoTime =>
      '«Nessun bonus di atterraggio» dà punteggio 0 senza un tempo di volo. Inserisci il tempo o conferma lo zero.';

  @override
  String get scoresBecomeOfficialEndOfGroup => 'A fine gruppo di volo';

  @override
  String get scoresBecomeOfficialEndOfGroupHelp =>
      'Quando tutti i punteggi di un gruppo di volo sono stati inviati, la gara li accetta.';

  @override
  String get scoresBecomeOfficialEndOfRound => 'A fine manche';

  @override
  String get scoresBecomeOfficialEndOfRoundHelp =>
      'Quando tutti i punteggi di una manche sono stati inviati, la gara li accetta. Questa è l\'impostazione predefinita per una nuova gara.';

  @override
  String get scoresBecomeOfficialHelp =>
      'I punteggi inviati sono provvisori finché non diventano ufficiali. Questo non cambia quando i risultati vengono pubblicati.';

  @override
  String get scoresBecomeOfficialLabel => 'I punteggi diventano ufficiali';

  @override
  String get scoresBecomeOfficialManual => 'Manualmente';

  @override
  String get scoresBecomeOfficialManualHelp =>
      'Solo tu rendi ufficiali i punteggi, un pilota o un gruppo alla volta.';

  @override
  String scoringEnteredOfficialCount(int entered, int total, int official) {
    return '$entered di $total inseriti · $official ufficiali';
  }

  @override
  String get searchAlready => 'Già presente in questa gara';

  @override
  String get searchClear => 'Cancella ricerca';

  @override
  String get searchDirectoryFailed =>
      'Impossibile cercare nell\'elenco. Riprova.';

  @override
  String searchDirectoryId(String id) {
    return 'ID $id';
  }

  @override
  String get searchDirectoryLookup =>
      'Cerca nell\'elenco tramite email esatta, numero FAI o ID nazionale';

  @override
  String searchDirectoryNone(String text) {
    return 'Nessun elenco corrisponde esattamente a “$text”.';
  }

  @override
  String get searchDirectoryOffline =>
      'L\'elenco può essere consultato solo online';

  @override
  String get searchDirectoryRateLimited =>
      'Troppe ricerche nell\'elenco in questo momento. Attendi qualche minuto e riprova.';

  @override
  String searchDirectoryResults(String text) {
    return 'Risultati dell\'elenco per “$text”';
  }

  @override
  String searchDirectorySharedId(String id) {
    return 'Condivide l\'ID $id con un altro pilota';
  }

  @override
  String searchEmailPrefix(String status) {
    return 'Email: $status';
  }

  @override
  String get searchHeaderProfiles => 'Aggiungi dai profili salvati';

  @override
  String get searchHeaderRemote => 'Aggiungi dall\'elenco e dai tuoi profili';

  @override
  String get searchHint =>
      'Inserisci un nome o un\'email per cercare o filtrare';

  @override
  String get searchLoading => 'Caricamento persone…';

  @override
  String get searchNoClub => 'Nessun club';

  @override
  String get searchOffline => 'Offline: ricerca solo nei tuoi profili';

  @override
  String get searchOnline =>
      'Online: trova anche i piloti elencati tramite email esatta, numero FAI o ID nazionale';

  @override
  String get searchProfiles => 'Ricerca nei tuoi profili partecipanti';

  @override
  String get searchRemote => 'Elenco';

  @override
  String get searchYourProfiles => 'I tuoi profili';

  @override
  String get sheetClubHelp =>
      'Disattivato di default. Nascosto: la sua larghezza viene assegnata alle celle di scrittura.';

  @override
  String sheetColumnsContinue(int across, int more) {
    String _temp0 = intl.Intl.pluralLogic(
      more,
      locale: localeName,
      other: 'pagine',
      one: 'pagina',
    );
    return 'Le colonne richiedono più di $across mm attraverso questa pagina: continuano su $more $_temp0 in più per le stesse righe.';
  }

  @override
  String get sheetContinued => ' (Continua)';

  @override
  String get sheetIncludeRetiredHelp =>
      'I piloti ritirati rimangono in ogni round, contrassegnati con (R).';

  @override
  String get sheetPrefillOff =>
      'Stampa i punteggi già inseriti, in modo che il foglio possa essere verificato rispetto a questi.';

  @override
  String get sheetPrefillOn =>
      'Stampa i punteggi già inseriti. * segna i valori non ancora ufficiali.';

  @override
  String sheetRetiredLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'piloti sono',
      one: 'pilota è',
    );
    return '$count $_temp0 esclusi dai round dopo il ritiro.';
  }

  @override
  String sheetTableBlank(String label) {
    return '$label. Le celle dei punteggi sono vuote per essere compilate dagli ufficiali.';
  }

  @override
  String sheetTablePrefilled(String label) {
    return '$label. I punteggi già inseriti sono stampati nelle celle dei punteggi; le altre celle dei punteggi sono vuote per essere compilate dagli ufficiali.';
  }

  @override
  String sheetTargetTime(String time) {
    return 'Tempo obiettivo $time';
  }

  @override
  String get sheetValidated => 'Validato';

  @override
  String get sheetValidatedHelp =>
      'Spazio vuoto per le iniziali o le note degli ufficiali.';

  @override
  String sheetWorkingTime(String time) {
    return 'Tempo di lavoro $time';
  }

  @override
  String sheetWritingCells(int writing, int across) {
    return 'Celle di scrittura $writing mm su $across mm attraverso la pagina';
  }

  @override
  String get shellAccountMenu => 'Menu account';

  @override
  String get shellAccountSettingsAndSignIn => 'Impostazioni e accesso';

  @override
  String shellAccountTooltip(String name) {
    return 'Account: $name';
  }

  @override
  String get shellAddParticipant => 'Aggiungi partecipante';

  @override
  String get shellAdminLocked => 'Bloccata';

  @override
  String get shellAdminUnlocked => 'Sbloccata';

  @override
  String get shellCollapseNav => 'Comprimi navigazione';

  @override
  String get shellContestFallback => 'Gara';

  @override
  String get shellCrumbEdit => 'Modifica';

  @override
  String get shellCrumbNew => 'Nuovo';

  @override
  String get shellCrumbNewContest => 'Nuova gara';

  @override
  String get shellCrumbReFlight => 'Rivolo';

  @override
  String get shellExpandNav => 'Espandi navigazione';

  @override
  String get shellNavAccountSync => 'Sincronizzazione account';

  @override
  String get shellNavActivity => 'Attività';

  @override
  String get shellNavConfiguration => 'Configurazione';

  @override
  String get shellNavContests => 'Gare';

  @override
  String get shellNavLandings => 'Atterraggi';

  @override
  String get shellNavMatrix => 'Matrice';

  @override
  String get shellNavParticipants => 'Partecipanti';

  @override
  String get shellNavPublication => 'Pubblicazione';

  @override
  String get shellNavReports => 'Report';

  @override
  String get shellNavRoles => 'Ruoli';

  @override
  String get shellNavScoring => 'Valutazione';

  @override
  String get shellNavSettings => 'Impostazioni';

  @override
  String get shellNavSync => 'Sincronizza';

  @override
  String get shellNavWorkspace => 'Area di lavoro';

  @override
  String get shellNewLanding => 'Nuovo atterraggio';

  @override
  String get shellNewRole => 'Nuovo ruolo';

  @override
  String get shellNotBuiltDetail =>
      'Questa pagina non è ancora stata creata. Ti preghiamo di controllare più avanti.';

  @override
  String get shellRoundFinished => 'Completata';

  @override
  String shellRoundGroupValue(int round, int total, String group) {
    return '$round di $total, gruppo $group';
  }

  @override
  String get shellRoundLabel => 'Mancata';

  @override
  String get shellRoundNotStarted => 'Non iniziato';

  @override
  String shellRoundSemantics(String label, String value) {
    return '$label: $value. Vai alla valutazione';
  }

  @override
  String shellRoundValue(int round, int total) {
    return '$round di $total';
  }

  @override
  String get shellScoringClosed => 'Chiusa';

  @override
  String get shellScoringOpen => 'Aperta';

  @override
  String get shellSignIn => 'Accedi';

  @override
  String get shellSignOut => 'Esci';

  @override
  String get shellSignedIn => 'Autenticato';

  @override
  String get shellStatusAdministration => 'Amministrazione';

  @override
  String get shellStatusLifecycle => 'Stato';

  @override
  String get shellStatusPanelLabel => 'Stato della gara';

  @override
  String get shellStatusScoring => 'Valutazione partecipanti';

  @override
  String shellStatusSemantics(String label, String value, String target) {
    String _temp0 = intl.Intl.selectLogic(target, {
      'lifecycle': 'Vai al controllo dello stato',
      'scoring': 'Vai al controllo della valutazione dei partecipanti',
      'administration': 'Vai al controllo dell\'amministrazione',
      'other': 'Vai al controllo',
    });
    return '$label: $value. $_temp0';
  }

  @override
  String get standingsClaimantSemantic =>
      'punteggio come richiedente di un re-volo';

  @override
  String get standingsColClass => 'Classe';

  @override
  String get standingsColLineSemantic => 'Riga';

  @override
  String get standingsColNo => 'N.';

  @override
  String get standingsColNoSemantic => 'Numero pilota';

  @override
  String get standingsColPct => 'Pct';

  @override
  String get standingsColPctSemantic => 'Percentuale del vincitore';

  @override
  String get standingsColPenalty => 'Penalità';

  @override
  String get standingsColPilot => 'Pilota';

  @override
  String get standingsColRank => 'Posizione';

  @override
  String get standingsColRaw => 'Grezzo';

  @override
  String get standingsColRawSemantic => 'Punteggio grezzo';

  @override
  String get standingsColTeam => 'Squadra';

  @override
  String get standingsColTotal => 'Totale';

  @override
  String standingsContinuePage(String text, int page) {
    return '$text continua nella pagina $page';
  }

  @override
  String standingsContinuesPage(String text, int page) {
    return '$text continua nella pagina $page';
  }

  @override
  String get standingsDetail => 'Dettaglio';

  @override
  String get standingsDetailHeight => 'Altezza';

  @override
  String get standingsDetailLanding => 'Atterraggio';

  @override
  String get standingsDetailTime => 'Tempo';

  @override
  String standingsDroppedLabel(String score) {
    return 'Manche eliminata, $score';
  }

  @override
  String get standingsFilter => 'Filtro';

  @override
  String get standingsFlightDetails => 'Dettagli di volo';

  @override
  String get standingsFlightDetailsF3J =>
      'Aggiunge il tempo di volo e i punti di atterraggio sotto ogni punteggio di manche.';

  @override
  String get standingsFlightDetailsF5J =>
      'Aggiunge il tempo di volo, i punti di atterraggio e l\'altezza di lancio sotto ogni punteggio di manche.';

  @override
  String get standingsFromRound => 'Dalla manche';

  @override
  String get standingsImprovedSemantic =>
      'migliorato perché il re-volo è stato conteggiato';

  @override
  String standingsIndicator(int start, int end, String rounds) {
    return 'Piloti da $start a $end · $rounds';
  }

  @override
  String get standingsIndicatorPenalty => ' + Penalità';

  @override
  String get standingsKeyClaimant =>
      '† = punteggio come richiedente di un re-volo';

  @override
  String get standingsKeyDropped => '* = manche eliminata (ombreggiata)';

  @override
  String get standingsKeyFlightDetails =>
      'Dettagli di volo: tempo m:ss, punti di atterraggio; — = non registrato';

  @override
  String get standingsKeyFlightDetailsHeight =>
      'Dettagli di volo: tempo m:ss, punti di atterraggio, altezza di lancio; — = non registrato';

  @override
  String get standingsKeyHeading => 'Legenda';

  @override
  String get standingsKeyImproved =>
      '‡ = punteggio migliorato perché il re-volo è stato conteggiato';

  @override
  String get standingsKeyNoScore => '— = nessun punteggio';

  @override
  String standingsKeyPartial(int round, String partial) {
    return 'M$round parziale: $partial';
  }

  @override
  String get standingsKeyPct => 'Pct = totale come % del vincitore';

  @override
  String get standingsKeyPenalty =>
      'Penalità: dedotto dal totale, non eliminato';

  @override
  String get standingsKeyRaw => 'Grezzo = totale più manche eliminate';

  @override
  String get standingsKeyRetired =>
      'R = ritirato: vale 0, nessun volo previsto';

  @override
  String get standingsKeyRoundsNone => 'Nessuna manche';

  @override
  String get standingsKeyRoundsPenalty => 'Penalità';

  @override
  String standingsKeyRoundsRange(int from, int to) {
    return 'Manche da $from a $to';
  }

  @override
  String get standingsKeyTied =>
      'I piloti a pari merito condividono una posizione';

  @override
  String get standingsNoRounds => 'Non è ancora possibile mostrare le manche.';

  @override
  String get standingsNoScore => 'nessun punteggio';

  @override
  String get standingsOptions => 'Opzioni';

  @override
  String get standingsPenaltySub => 'Dedotto dal totale; non eliminato';

  @override
  String get standingsPercentage => 'Percentuale del totale';

  @override
  String get standingsPercentageHelp =>
      'Ogni totale come percentuale del vincitore';

  @override
  String get standingsPilotClass => 'Classe pilota';

  @override
  String get standingsPilotNumber => 'Numero pilota';

  @override
  String standingsProvHelpFull(int full) {
    return 'Solo le manche completamente punteggiate (da 1 a $full) sono ufficiali.';
  }

  @override
  String get standingsProvHelpNoFull =>
      'Nessuna manche è ancora completamente punteggiata.';

  @override
  String get standingsProvHelpNone =>
      'Mostra le manche fino all\'ultima con un punteggio.';

  @override
  String standingsProvHelpPartial(int partial) {
    return 'La manche $partial è parzialmente punteggiata. Mostra le manche fino all\'ultima con un punteggio.';
  }

  @override
  String get standingsProvisional => 'Provisionale';

  @override
  String standingsRangeText(int to) {
    return 'Classifica e totale sono la classifica al momento della manche $to. Vengono elencate solo le manche con punteggio.';
  }

  @override
  String standingsRankCell(int place) {
    return 'Posizione $place';
  }

  @override
  String get standingsRaw => 'Punteggio grezzo';

  @override
  String get standingsRawHelp =>
      'Totale più le manche eliminate. Non è il punteggio di ogni manche.';

  @override
  String get standingsRetiredSemantic => 'ritirato, vale 0';

  @override
  String get standingsReviewChip => 'Revisione';

  @override
  String get standingsReviewChipSemantic => 'Solo schermo. Revisione aperta.';

  @override
  String standingsRoundColumn(int round) {
    return 'M$round';
  }

  @override
  String standingsRoundColumnPartial(int round) {
    return 'M$round parziale';
  }

  @override
  String standingsRoundLabel(int round) {
    return 'Manche $round';
  }

  @override
  String standingsRoundLabelPartial(int round) {
    return 'Manche $round (parzialmente punteggiata)';
  }

  @override
  String standingsRoundSemantic(int round) {
    return 'Manche $round';
  }

  @override
  String get standingsScoreCell => 'Punteggio';

  @override
  String standingsStatusMoreRounds(int count) {
    return '$count altre manche mancano di punteggi';
  }

  @override
  String get standingsStatusNotFinal =>
      'alcuni punteggi non sono ancora definitivi.';

  @override
  String get standingsStatusOpenScoring => 'Apri Punteggi';

  @override
  String standingsStatusProvisionalHint(int round) {
    return ' Disattiva Provisionale per stampare le manche da 1 a $round come Ufficiali.';
  }

  @override
  String standingsStatusReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'piloti hanno',
      one: 'pilota ha',
    );
    return '$count $_temp0 un punteggio in revisione';
  }

  @override
  String standingsStatusRoundMissing(int round, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'punteggi',
      one: 'punteggio',
    );
    return 'la manche $round ha $count $_temp0 mancanti';
  }

  @override
  String get standingsStatusStale =>
      'questi risultati sono stati calcolati prima dell\'ultima modifica ai punteggi, alla configurazione o alla matrice.';

  @override
  String standingsTableSemantics(int page) {
    return 'Risultati generali, pagina $page';
  }

  @override
  String get standingsTeam => 'Squadra';

  @override
  String get standingsToRound => 'Fino alla manche';

  @override
  String get startupInitializing => 'Inizializzazione del sistema...';

  @override
  String get startupSplashDescription =>
      'Ha effetto la prossima volta che l\'app viene avviata.';

  @override
  String get startupSplashHeading => 'Schermata di avvio';

  @override
  String get startupSplashSaveFailed =>
      'L\'impostazione non può essere salvata. Rimane come prima.';

  @override
  String get startupSplashSwitch => 'Mostra schermata di avvio';

  @override
  String get startupStarting => 'Avvio...';

  @override
  String get startupUpdating => 'Aggiornamento del sistema...';

  @override
  String get storageDetailClose => 'OK';

  @override
  String storageDetailError(String error) {
    return 'Errore: $error';
  }

  @override
  String storageDetailLastObserved(String time) {
    return 'Ultima rilevazione: $time';
  }

  @override
  String get storageDetailNote =>
      'Dove questo dispositivo conserva i concorsi e i punteggi. Se non è disponibile, le modifiche non possono essere salvate.';

  @override
  String storageDetailStatus(String status) {
    return 'Stato: $status';
  }

  @override
  String get storageIndicatorName => 'Archiviazione locale';

  @override
  String storageIndicatorTooltip(String name, String status) {
    return '$name: $status';
  }

  @override
  String get storageNeverObserved => 'Mai';

  @override
  String get storageRetry => 'Riprova ora';

  @override
  String get storageStatusAvailable => 'Disponibile';

  @override
  String get storageStatusChecking => 'Verifica in corso';

  @override
  String get storageStatusUnavailable => 'Non disponibile';

  @override
  String get submissionConflictAcknowledge => 'Conferma';

  @override
  String get submissionConflictAcknowledgeTooltip =>
      'Segna come controllato. L\'inserimento resta conservato nel registro.';

  @override
  String submissionConflictTheirs(String name, String time, String values) {
    return 'Inserito da $name · $time: $values';
  }

  @override
  String submissionConflictTheirsUnknown(String time, String values) {
    return 'Inserimento di pilota o aiutante · $time: $values';
  }

  @override
  String submissionConflictWhere(String pilot, int round, String group) {
    return '$pilot · Round $round, gruppo $group';
  }

  @override
  String submissionConflictYours(String values) {
    return 'Il tuo punteggio: $values';
  }

  @override
  String get submissionConflictsIntro =>
      'Un pilota o un aiutante ha inserito per questi voli un punteggio diverso dal tuo. Il tuo prevale. Conferma ciascuno dopo averlo controllato; resta conservato nel registro.';

  @override
  String get submissionConflictsLoadFailed =>
      'Non è stato possibile leggere i conflitti di inserimento.';

  @override
  String submissionConflictsTitle(int count) {
    return 'Conflitti di inserimento ($count)';
  }

  @override
  String get syncBack => 'Indietro';

  @override
  String get syncChecking => 'Verifica in corso…';

  @override
  String get syncConflictsLoading => 'Caricamento…';

  @override
  String get syncConflictsNone =>
      'Nessuno. Niente è in attesa della tua decisione.';

  @override
  String get syncConflictsToDecide => 'Conflitti da risolvere';

  @override
  String get syncDecideLater => 'Decidi più tardi';

  @override
  String syncDecisionFailed(String problem) {
    return 'Decisione inviata. La sincronizzazione successiva non è riuscita ($problem), quindi questa schermata verrà aggiornata dopo la prossima sincronizzazione riuscita.';
  }

  @override
  String get syncDecisionSaved => 'Decisione salvata.';

  @override
  String get syncEdit => 'Modifica';

  @override
  String get syncKeepAccepted => 'Mantieni il valore accettato';

  @override
  String get syncKeepEdited => 'Mantieni il valore modificato';

  @override
  String get syncLastSynced => 'Ultima sincronizzazione';

  @override
  String get syncLocalOnlyText =>
      'Questo concorso è solo locale. Non ha un backup remoto e non viene sincronizzato finché non viene associato a un account.';

  @override
  String get syncNotSyncedYet => 'Non ancora sincronizzato';

  @override
  String get syncNow => 'Sincronizza ora';

  @override
  String get syncRefusedByService => 'Rifiutate dal servizio';

  @override
  String get syncRefusedDismiss => 'Ignora';

  @override
  String get syncRefusedDismissAll => 'Ignora tutto';

  @override
  String syncRefusedDismissedAt(String time) {
    return 'Ignorato $time';
  }

  @override
  String syncRefusedDismissedTitle(int count) {
    return 'Ignorati ($count)';
  }

  @override
  String get syncRefusedFinalExplain =>
      'Il servizio non le accetterà mai. Non contano tra le cose che richiedono attenzione.';

  @override
  String get syncRefusedFinalHeading => 'Non correggibile';

  @override
  String get syncRefusedFinalRow => 'Rifiutate, non correggibili';

  @override
  String get syncRefusedLoading => 'Caricamento…';

  @override
  String get syncRefusedNone =>
      'Nessuna. Il servizio ha accettato tutte le modifiche a cui ha risposto.';

  @override
  String get syncRefusedReplaced =>
      'Sostituito da una modifica successiva accettata';

  @override
  String get syncRefusedScorePromotion => 'Segna come ufficiale';

  @override
  String get syncRefusedTitle => 'Modifiche rifiutate dal servizio';

  @override
  String syncResolveTitle(String entityType) {
    return 'Risolvi il conflitto $entityType';
  }

  @override
  String get syncReview => 'Rivedi';

  @override
  String syncSemanticsLabel(String status) {
    return 'Sincronizzazione: $status';
  }

  @override
  String get syncStatusChecking => 'Verifica in corso…';

  @override
  String get syncStatusConflicts => 'Conflitti di sincronizzazione';

  @override
  String get syncStatusFailed => 'Sincronizzazione non riuscita';

  @override
  String get syncStatusLocalOnly => 'Solo locale';

  @override
  String get syncStatusNotSynced => 'Non ancora sincronizzato';

  @override
  String get syncStatusPending => 'Modifiche in sospeso';

  @override
  String get syncStatusRefused => 'Modifiche rifiutate';

  @override
  String get syncStatusSuccessful => 'Sincronizzazione riuscita';

  @override
  String get syncStatusSyncing => 'Sincronizzazione in corso…';

  @override
  String get syncSyncing => 'Sincronizzazione in corso…';

  @override
  String get syncTitle => 'Sincronizzazione';

  @override
  String get syncTooltipAction => 'Fai clic per sincronizzare ora';

  @override
  String syncTooltipAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifiche richiedono la tua attenzione',
      one: '1 modifica richiede la tua attenzione',
    );
    return '$_temp0';
  }

  @override
  String syncTooltipLastSynced(String time) {
    return 'Ultima sincronizzazione $time';
  }

  @override
  String get syncTooltipLocalOnly =>
      'Questi dati sono presenti solo su questo dispositivo e non sono archiviati nel cloud.';

  @override
  String syncTooltipPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifiche in attesa di invio',
      one: '1 modifica in attesa di invio',
    );
    return '$_temp0';
  }

  @override
  String syncTooltipRefusedFinal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifiche rifiutate non sono correggibili',
      one: '1 modifica rifiutata non è correggibile',
    );
    return '$_temp0';
  }

  @override
  String get syncUnrecoverableWarning =>
      'Le modifiche apportate dopo l\'ultima sincronizzazione riuscita non possono essere recuperate se questa installazione viene persa.';

  @override
  String get syncUseCompeting => 'Usa la modifica in conflitto';

  @override
  String get syncWaitingForNewerService =>
      'In attesa di un servizio più recente';

  @override
  String get syncWaitingToSend => 'In attesa di invio';

  @override
  String get syncWindowsOnly =>
      'La sincronizzazione viene utilizzata solo nell\'app per Windows.';

  @override
  String get taskChange => 'Modifica';

  @override
  String taskChangeLabel(int round) {
    return 'Modifica compito per il round $round';
  }

  @override
  String get taskChoose => 'Scegli compito';

  @override
  String taskChooseLabel(int round) {
    return 'Scegli compito per il round $round';
  }

  @override
  String taskEach(String time) {
    return '$time ciascuno';
  }

  @override
  String get taskFixed => 'Fissato: questo round ha punteggi';

  @override
  String get taskFlyOffWarning =>
      'Le regole F3K definiscono il Compito M per i fly-off. Puoi comunque usarlo.';

  @override
  String get taskForFlyOffs => 'Per i fly-off';

  @override
  String taskHideDescription(int round) {
    return 'Nascondi la descrizione del compito del round $round';
  }

  @override
  String taskLaunches(String launches) {
    return '$launches lanci';
  }

  @override
  String taskListAnd(String first, String last) {
    return '$first e $last';
  }

  @override
  String taskListBefore(int round, String task) {
    return 'Prima di questi, il round $round vola $task';
  }

  @override
  String get taskListComplete => 'Ogni round ha un compito';

  @override
  String get taskListEmptyHint =>
      'Scegli un compito per ogni round, oppure lascia che \"Suggerisci compiti\" li riempia in modo casuale. In entrambi i casi, puoi modificare qualsiasi round in seguito.';

  @override
  String taskListFixedCount(int count) {
    return '$count fissi';
  }

  @override
  String taskListOr(String first, String last) {
    return '$first o $last';
  }

  @override
  String taskListRange(int count, int first, int last) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compiti per i round da $first a $last',
      one: 'Compito per il round $first',
    );
    return '$_temp0';
  }

  @override
  String get taskListRangeComplete =>
      'Ogni round di questo elenco ha un compito';

  @override
  String taskListStatus(int done, int rounds, int missing) {
    return '$done round su $rounds hanno un compito · $missing ancora da scegliere';
  }

  @override
  String taskListTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compiti · $count round',
      one: 'Compiti · 1 round',
    );
    return '$_temp0';
  }

  @override
  String get taskMissing => 'Nessun compito ancora';

  @override
  String taskMissingError(int round) {
    return 'Scegli un compito per il round $round';
  }

  @override
  String taskPickerIntro(int round) {
    return 'Ogni gruppo nel round $round vola questo compito. Selezionarlo non cambia chi vola con chi.';
  }

  @override
  String taskPickerTitle(int round) {
    return 'Compito per il round $round';
  }

  @override
  String taskReplaceBody(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I round $rounds ricevono nuovi compiti casuali.',
      one: 'Il round $rounds riceve un nuovo compito casuale.',
    );
    return '$_temp0';
  }

  @override
  String get taskReplaceCancel => 'Mantieni i miei compiti';

  @override
  String get taskReplaceConfirm => 'Sostituisci compiti';

  @override
  String taskReplaceKeepsFixed(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I round $rounds hanno punteggi e mantengono i loro compiti.',
      one: 'Il round $rounds ha punteggi e mantiene il suo compito.',
    );
    return '$_temp0';
  }

  @override
  String taskReplaceKeepsFlyOff(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I round $rounds mantengono il Compito M.',
      one: 'Il round $rounds mantiene il Compito M.',
    );
    return '$_temp0';
  }

  @override
  String taskReplaceTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sostituire $count compiti?',
      one: 'Sostituire 1 compito?',
    );
    return '$_temp0';
  }

  @override
  String taskRound(int round) {
    return 'Turno $round';
  }

  @override
  String taskSameAs(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stesso compito dei round vicini $rounds',
      one: 'Stesso compito del round vicino $rounds',
    );
    return '$_temp0';
  }

  @override
  String taskShowDescription(int round) {
    return 'Mostra la descrizione del compito del round $round';
  }

  @override
  String get taskSuggest => 'Suggerisci compiti';

  @override
  String get taskSuggestAgain => 'Suggerisci di nuovo';

  @override
  String taskSuggested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count compiti suggeriti. Puoi modificare qualsiasi round.',
      one: '1 compito suggerito. Puoi modificare qualsiasi round.',
    );
    return '$_temp0';
  }

  @override
  String taskTooFewDifferent(int count, int rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Solo $count compiti diversi in $rounds round',
      one: 'Solo 1 compito in $rounds round',
    );
    return '$_temp0';
  }

  @override
  String get taskTooFewDifferentBody =>
      'Le regole F3K richiedono almeno cinque compiti diversi in una gara preliminare. Puoi comunque continuare, ad esempio per una gara di club.';

  @override
  String get taskTooFewRounds => 'Meno di 5 round';

  @override
  String get taskTooFewRoundsBody =>
      'Una gara preliminare F3K dovrebbe avere 5 o più round. Un fly-off può averne meno. Puoi comunque continuare.';

  @override
  String taskUpTo(String time) {
    return 'fino a $time';
  }

  @override
  String get taskUse => 'Usa questo compito';

  @override
  String taskUsedIn(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usato nei round $rounds',
      one: 'Usato nel round $rounds',
    );
    return '$_temp0';
  }

  @override
  String get taskVariant => 'Variante';

  @override
  String taskWorkingTime(String time) {
    return 'Tempo di lavoro $time';
  }

  @override
  String get teamCaseIgnored =>
      ' · squadra esistente, maiuscole/minuscole ignorate';

  @override
  String get teamClearSubtitle =>
      'Cancella il nome. Il pilota rimane non assegnato.';

  @override
  String teamCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partecipanti',
      one: '1 partecipante',
    );
    return '$_temp0';
  }

  @override
  String teamCreate(String name) {
    return 'Crea squadra “$name”';
  }

  @override
  String get teamNew => 'Nuova squadra';

  @override
  String get teamUnassigned => 'Non assegnato';

  @override
  String get textSizeDefault => 'Predefinito';

  @override
  String get textSizeDescription =>
      'Rendi il testo più grande su questo dispositivo. Questo viene salvato per il tuo account e non viene condiviso con altri dispositivi. L\'impostazione della dimensione del testo del tuo dispositivo si applica comunque in aggiunta.';

  @override
  String get textSizeExtraLarge => 'Extra grande';

  @override
  String get textSizeHeading => 'Dimensione del testo';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizePreview => 'Esempio: Round 3, Gruppo B, Pilota 12';

  @override
  String get textSizeSaveFailed =>
      'La dimensione del testo non può essere salvata. Si applica fino alla chiusura dell\'app.';

  @override
  String get themeDark => 'Scuro';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeSaveFailed =>
      'Il tema non può essere salvato. Si applica fino alla chiusura dell\'app.';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get timeZoneDescription =>
      'Gli orari visualizzati nell\'app, ad esempio quando qualcosa è stato salvato o sincronizzato per l\'ultima volta, utilizzano questo fuso orario. Gli orari visualizzati dai piloti utilizzano sempre il fuso orario della gara. Questo segue il tuo account.';

  @override
  String get timeZoneDeviceButton => 'Usa il fuso orario di questo dispositivo';

  @override
  String get timeZoneFollowsDevice => 'Segue questo dispositivo.';

  @override
  String get timeZoneHeading => 'Fuso orario';

  @override
  String get timeZoneSaveFailed =>
      'Il fuso orario non può essere salvato. Si applica fino alla chiusura dell\'app.';

  @override
  String unsyncedWarningBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifiche',
      one: '1 modifica',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'esse',
      one: 'essa',
    );
    return '$_temp0 non è stata inviata al servizio. Se continui, $_temp1 non potrà essere recuperata.';
  }

  @override
  String get unsyncedWarningCancel => 'Annulla';

  @override
  String get unsyncedWarningContinue => 'Continua comunque';

  @override
  String get unsyncedWarningTitle =>
      'Le modifiche non sono state sincronizzate';

  @override
  String get viewerBackToContests => 'Torna alle gare';

  @override
  String get viewerBackToReports => 'Torna ai report';

  @override
  String get viewerBuildingPages => 'Creazione pagine…';

  @override
  String get viewerClearFilters => 'Reimposta filtri';

  @override
  String get viewerCloseReport => 'Chiudi report';

  @override
  String get viewerCopyLink => 'Copia link';

  @override
  String get viewerCrowdedLead => 'Affollato.';

  @override
  String get viewerDataLoadFailedLead =>
      'Impossibile caricare i punteggi per questi round.';

  @override
  String get viewerDataLoadFailedText =>
      'Il foglio mostra ancora gli ultimi round caricati.';

  @override
  String get viewerDataUnavailableBody =>
      'Non è stato possibile caricarli da questo dispositivo o dal server. I tuoi filtri sono mantenuti.';

  @override
  String get viewerDataUnavailableTitle =>
      'Impossibile leggere i punteggi per questo report';

  @override
  String get viewerDone => 'Fatto';

  @override
  String get viewerFilterOptions => 'Filtri e opzioni';

  @override
  String get viewerFiltersButton => 'Filtri';

  @override
  String viewerFiltersSummary(String summary) {
    return 'Filtri · $summary';
  }

  @override
  String viewerGenerated(String time) {
    return 'Generato $time';
  }

  @override
  String get viewerHideScreenMarks =>
      'Nascondi i segni solo per schermo e le etichette di interruzione di pagina';

  @override
  String get viewerLoadingLabel => 'Caricamento dati gara…';

  @override
  String get viewerNoPages => 'Nessuna pagina';

  @override
  String get viewerNotFoundBody =>
      'Potrebbe essere stato eliminato, oppure il link punta a una gara a cui non hai più accesso. Non c\'è nulla da stampare.';

  @override
  String get viewerNotFoundTitle => 'Questa gara non può essere trovata';

  @override
  String get viewerNothingToPrint => 'Niente da stampare';

  @override
  String get viewerNothingToShow => 'Niente da mostrare';

  @override
  String get viewerOfficialDefault =>
      'Tutti i punteggi sono ufficiali, non ci sono revisioni aperte e le classifiche sono aggiornate. Le pagine stampate non riportano timbri.';

  @override
  String get viewerOfficialLead => 'Ufficiale.';

  @override
  String get viewerOffline => 'Offline.';

  @override
  String get viewerOfflineLocalOnly =>
      'Generato dai dati su questo dispositivo.';

  @override
  String viewerOfflinePending(int count, String change) {
    return 'Generato dai dati di questo dispositivo. $count$change non ancora sincronizzati.';
  }

  @override
  String get viewerOpenSync => 'Apri Sincronizzazione';

  @override
  String get viewerOrientation => 'Orientamento';

  @override
  String viewerOrientationDefault(String orientation) {
    return 'Il valore predefinito di questo report è $orientation.';
  }

  @override
  String get viewerOutdatedLead => 'Non aggiornato.';

  @override
  String get viewerOutdatedText =>
      'I punteggi, la matrice o la configurazione sono stati modificati dopo la generazione di questo report. Il foglio non è stato modificato.';

  @override
  String get viewerOverflowTooltip => 'Impostazioni pagina e altro';

  @override
  String viewerPageBreak(int page) {
    return 'Interruzione di pagina · Pagina $page';
  }

  @override
  String get viewerPageGroup => 'Pagina';

  @override
  String viewerPageIndicator(int page, int count) {
    return 'Pagina $page di $count';
  }

  @override
  String viewerPageOf(int page, int count) {
    return 'Pagina $page di $count';
  }

  @override
  String get viewerPageSetup => 'Impostazioni pagina…';

  @override
  String viewerPageWindow(String title, String name) {
    return '$title — $name';
  }

  @override
  String get viewerPagesToPrint => 'Pagine da stampare';

  @override
  String viewerPagesToPrintAll(int count, String word) {
    return 'Tutti i $count$word. Digita 1 o 2-4 per stamparne solo alcuni.';
  }

  @override
  String viewerPagesToPrintHint(int count) {
    return 'Tutte le $count';
  }

  @override
  String viewerPagesToPrintSome(int count, int total, String word) {
    return '$count di $total$word verranno stampati.';
  }

  @override
  String get viewerPanelSubtitle =>
      'Le modifiche aggiornano il foglio immediatamente.';

  @override
  String get viewerPanelSummarySeparator => ' · ';

  @override
  String get viewerPaper => 'Formato carta';

  @override
  String get viewerPdfUnavailableLead =>
      'Questo browser non può stampare o salvare PDF.';

  @override
  String get viewerPdfUnavailableText =>
      'Copia il link e aprilo in un browser che può stampare.';

  @override
  String get viewerPreliminaryDefault => 'Alcuni punteggi non sono definitivi.';

  @override
  String get viewerPreliminaryLead => 'Preliminare:';

  @override
  String get viewerPrint => 'Stampa';

  @override
  String get viewerPrintAsShown =>
      'Le pagine bianche vengono stampate esattamente come mostrato. Tutto ciò che le circonda è solo per schermo.';

  @override
  String get viewerPrintAsShownCompact =>
      'Le pagine bianche vengono stampate come mostrato';

  @override
  String get viewerPrintFailedLead => 'Impossibile stampare.';

  @override
  String get viewerPrintFailedText =>
      'Il sistema ha segnalato un errore della stampante. I tuoi filtri e opzioni non sono stati modificati.';

  @override
  String get viewerPrintPreview => 'Anteprima di stampa';

  @override
  String get viewerPrintPreviewLegend =>
      'Anteprima di stampa: le pagine bianche sono esattamente ciò che viene stampato.';

  @override
  String viewerPrintTitle(String title, String name) {
    return '$title – $name';
  }

  @override
  String get viewerPrintingUnavailableLead =>
      'La stampa non è disponibile qui.';

  @override
  String get viewerPrintingUnavailableText =>
      'Salva come PDF, quindi stampa o invia il file da un altro dispositivo.';

  @override
  String get viewerRefresh => 'Aggiorna';

  @override
  String get viewerReportPages => 'Pagine del report';

  @override
  String get viewerReportWord => 'Report';

  @override
  String get viewerResetFilters => 'Reimposta filtri e opzioni';

  @override
  String viewerResultStampSemantics(String text) {
    return 'Risultato $text';
  }

  @override
  String get viewerSaveAsPdf => 'Salva come PDF';

  @override
  String get viewerSetupPrintingUnavailable => 'Stampa non disponibile';

  @override
  String viewerSetupSummary(String setup, int count, String word) {
    return '$setup · $count$word';
  }

  @override
  String viewerSheetPageLabel(String reportName, int page, int count) {
    return '$reportName, pagina $page di $count';
  }

  @override
  String get viewerShortcutPrint => 'Ctrl+P';

  @override
  String get viewerStampNotFinal => 'Non definitivo · punteggi incompleti';

  @override
  String get viewerStatusOfficial => 'UFFICIALE';

  @override
  String get viewerStatusPreliminary => 'PRELIMINARE';

  @override
  String get viewerTryAgain => 'Riprova';

  @override
  String get viewerUnavailableBody =>
      'I punteggi per questo report non sono stati caricati da questo dispositivo o dal server. I tuoi filtri sono mantenuti.';

  @override
  String get viewerUnavailableTitle => 'Impossibile leggere i dati della gara';

  @override
  String get viewerUnknownReportBody =>
      'Il link non corrisponde a uno dei report della gara. Non c\'è nulla da stampare.';

  @override
  String get viewerUnknownReportTitle => 'Questo report non esiste';

  @override
  String get viewerZoom => 'Zoom';

  @override
  String viewerZoomFitPrefix(String percent) {
    return 'Adatta · $percent';
  }

  @override
  String get viewerZoomFitSwitchTo =>
      'Zoom: adatta larghezza. Passa al 100 percento.';

  @override
  String viewerZoomFixedSwitchTo(String percent) {
    return 'Zoom $percent. Passa ad adatta larghezza.';
  }

  @override
  String get viewerZoomIn => 'Aumenta zoom';

  @override
  String get viewerZoomOut => 'Riduci zoom';

  @override
  String get welcomeNoticeAcknowledge =>
      'Capisco che non c’è alcuna garanzia e che gli sviluppatori non sono responsabili di eventuali problemi nelle gare.';

  @override
  String get welcomeNoticeContinue => 'Inizia';

  @override
  String get welcomeNoticeDisclaimer =>
      'RC Soar Score è fornito «così com’è», senza garanzie di alcun tipo. Gli sviluppatori non possono essere ritenuti responsabili di eventuali problemi in una gara, inclusa la perdita di dati o punteggi errati.';

  @override
  String get welcomeNoticeIntro =>
      'Grazie per aver provato RC Soar Score. L’applicazione è ancora molto nuova e il tuo feedback è apprezzato: facci sapere cosa funziona bene e cosa no.';

  @override
  String get welcomeNoticeTitle => 'Benvenuto in RC Soar Score';

  @override
  String windowTitleContest(String app, String contest) {
    return '$app: $contest';
  }

  @override
  String get wizardAddParticipant => 'Aggiungi partecipante';

  @override
  String get wizardAddParticipantTitle => 'Aggiungi partecipante';

  @override
  String get wizardAddScoringPilots => 'aggiungi almeno 2 piloti di punteggio.';

  @override
  String wizardAddedAsPilot(String name) {
    return '$name è stato aggiunto come Pilota.';
  }

  @override
  String wizardAddedAsPilotShort(String name) {
    return '$name aggiunto come Pilota.';
  }

  @override
  String get wizardAfterCreate => 'Dopo la creazione';

  @override
  String get wizardAfterCreateDraw =>
      '«Crea gara e sorteggia matrice» sorteggia anche la matrice di volo, poi apre l’area di lavoro.';

  @override
  String get wizardAfterCreatePage =>
      '«Crea gara» apre la pagina di configurazione della gara.';

  @override
  String get wizardAfterCreatePrivate =>
      'Resta non pubblicata e privata finché non la pubblichi.';

  @override
  String wizardAfterCreateReview(String discipline) {
    return 'Rivedi le sovrascritture della disciplina $discipline e le impostazioni rimanenti lì.';
  }

  @override
  String get wizardAllPilots => 'Tutti i piloti';

  @override
  String get wizardAllowed => 'Consentito';

  @override
  String wizardAlreadyInContest(String name) {
    return '$name è già presente nella gara.';
  }

  @override
  String wizardAndMore(int count) {
    return ' e $count altri';
  }

  @override
  String get wizardAvoided => 'Evitato';

  @override
  String get wizardBack => 'Indietro';

  @override
  String get wizardBackToBack => 'Consenti voli consecutivi';

  @override
  String get wizardBackToBackDesc =>
      'Un pilota può volare l\'ultimo gruppo di una mancia e il primo gruppo della successiva.';

  @override
  String get wizardBackToBackFairness =>
      'La correttezza del sorteggio diminuisce';

  @override
  String get wizardBackToBackFairnessBody =>
      'Mantenere i piloti fuori da voli consecutivi limita come il sorteggio può mescolare i piloti, quindi alcune combinazioni si ripetono più spesso.';

  @override
  String get wizardBackToBackTooSmall =>
      'Questo concorso è troppo piccolo per il vincolo';

  @override
  String wizardBackToBackTooSmallBody(int groups, String plural) {
    return 'Con $groups gruppo$plural, un pilota nell\'ultimo gruppo di una mancia volerebbe anche nel primo gruppo della successiva. Usa almeno 3 gruppi o consenti voli consecutivi.';
  }

  @override
  String get wizardBulkClear => 'Svuota selezione';

  @override
  String get wizardBulkEditLabel =>
      'Modifica in blocco i partecipanti selezionati';

  @override
  String get wizardBulkRemove => 'Rimuovi';

  @override
  String get wizardBulkSetClass => 'Imposta classe';

  @override
  String wizardBulkSetClassTitle(int count) {
    return 'Imposta classe per $count';
  }

  @override
  String get wizardBulkSetRole => 'Imposta ruolo';

  @override
  String wizardBulkSetRoleTitle(int count) {
    return 'Imposta ruolo per $count';
  }

  @override
  String get wizardBulkSetTeam => 'Imposta squadra';

  @override
  String wizardBulkSetTeamTitle(int count) {
    return 'Imposta squadra per $count';
  }

  @override
  String get wizardCancel => 'Annulla';

  @override
  String wizardCannotCreate(String reason) {
    return 'Impossibile creare per ora: $reason';
  }

  @override
  String wizardChangeDisciplineBody(String current, String target) {
    return 'Alcuni valori impostati per $current non si applicano a $target e verranno svuotati:';
  }

  @override
  String wizardChangeDisciplineCancel(String discipline) {
    return 'Mantieni $discipline';
  }

  @override
  String get wizardChangeDisciplineConfirm => 'Cambia e svuota';

  @override
  String get wizardChangeDisciplineFootnote =>
      'Dettagli, partecipanti e opzioni di sorteggio restano invariati.';

  @override
  String get wizardChangeDisciplineFootnoteDraw =>
      'I dettagli, i partecipanti e le altre opzioni di sorteggio restano invariati.';

  @override
  String get wizardChangeDisciplineGroupScore =>
      'Modalità di punteggio di squadra e precisione, reimpostate ai nuovi valori predefiniti';

  @override
  String wizardChangeDisciplineLanding(String discipline) {
    return 'Tabella bonus di atterraggio $discipline';
  }

  @override
  String wizardChangeDisciplineLanes(String discipline) {
    return 'Corsie casuali: $discipline si vola senza corsie di lancio';
  }

  @override
  String wizardChangeDisciplineRules(String discipline, String rules) {
    return 'Regole specifiche per $discipline ($rules)';
  }

  @override
  String wizardChangeDisciplineSeeded(String discipline) {
    return 'Sorteggio con seeding: $discipline si sorteggia sempre Man on Man';
  }

  @override
  String wizardChangeDisciplineTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I compiti che hai scelto per $count round',
      one: 'Il compito che hai scelto per 1 round',
    );
    return '$_temp0';
  }

  @override
  String wizardChangeDisciplineTasksStep(String discipline) {
    return 'Il passaggio Compiti, che $discipline non ha';
  }

  @override
  String wizardChangeDisciplineTitle(String discipline) {
    return 'Cambiare disciplina in $discipline?';
  }

  @override
  String wizardChangedFrom(String value) {
    return 'Modificato da $value';
  }

  @override
  String get wizardChooseEndDate => 'Scegli la data di fine';

  @override
  String get wizardChoosePilots => 'Scegli i piloti';

  @override
  String wizardChoosePilotsBody(int selected, int total) {
    return 'Ogni pilota viene copiato con la sua classe. $selected di $total selezionati.';
  }

  @override
  String get wizardChoosePilotsTitle => 'Scegli i piloti da copiare';

  @override
  String get wizardChooseStartDate => 'Scegli la data di inizio';

  @override
  String get wizardCityLabel => 'Città';

  @override
  String wizardClassSet(String value, int count) {
    return 'Classe impostata su $value per $count partecipanti.';
  }

  @override
  String get wizardClasses => 'Classi';

  @override
  String get wizardColumnClass => 'Classe';

  @override
  String get wizardColumnEmail => 'Email';

  @override
  String get wizardColumnModels => 'Modelli';

  @override
  String get wizardColumnName => 'Nome';

  @override
  String get wizardColumnOptional => 'facoltativo';

  @override
  String get wizardColumnPilotNo => 'N. pilota';

  @override
  String get wizardColumnProvisional => 'provvisorio';

  @override
  String get wizardColumnRequired => 'obbligatorio';

  @override
  String get wizardColumnRole => 'Ruolo';

  @override
  String get wizardColumnTeam => 'Squadra';

  @override
  String get wizardColumnsPreview => 'Colonne nel passaggio Partecipanti';

  @override
  String get wizardConstraints => 'Vincoli';

  @override
  String get wizardContestDetails => 'Dettagli del concorso';

  @override
  String get wizardContestNameLabel => 'Nome del concorso *';

  @override
  String get wizardContestParticipantsLabel => 'Partecipanti alla gara';

  @override
  String get wizardContestsLoadFailed =>
      'I concorsi non hanno potuto essere caricati.';

  @override
  String get wizardContinueDraft => 'Continuare la bozza?';

  @override
  String wizardContinueDraftBody(String when) {
    return 'Hai iniziato una gara che non è ancora stata creata$when. Continualo o ricomincia da zero ed eliminalo.';
  }

  @override
  String get wizardContinueDraftButton => 'Continua bozza';

  @override
  String wizardCopyAllPilots(int count) {
    return 'Tutti i $count';
  }

  @override
  String get wizardCopyCopiesLabel => 'Copia';

  @override
  String get wizardCopyFromContest => 'Copia da un concorso esistente';

  @override
  String get wizardCopyModeAllPilots => 'Configurazione + tutti i piloti';

  @override
  String get wizardCopyModeAllPilotsDesc =>
      'Ogni pilota del concorso di origine, con la sua classe.';

  @override
  String get wizardCopyModeConfiguration => 'Solo configurazione';

  @override
  String get wizardCopyModeConfigurationDesc =>
      'Disciplina, opzioni, punteggio e impostazioni di sorteggio.';

  @override
  String get wizardCopyModeLabel => 'Modalità di copia';

  @override
  String get wizardCopyModeNone => 'Non copiare';

  @override
  String get wizardCopyModeNoneDesc =>
      'Inizia con una configurazione vuota e nessun pilota.';

  @override
  String get wizardCopyModeSelectedPilots =>
      'Configurazione + piloti selezionati';

  @override
  String get wizardCopyModeSelectedPilotsDesc =>
      'Scegli alcuni piloti, con la loro classe, ad esempio per un fly-off.';

  @override
  String get wizardCopyNeverBrings =>
      'La copia non porta mai punteggi, matrice di volo, cronologia di pubblicazione, inviti o cronologia di audit.';

  @override
  String get wizardCopyNone => 'Nessuno';

  @override
  String get wizardCopyNotCopied => 'Non copiato';

  @override
  String get wizardCopyNotCopiedValue =>
      'Squadre, modelli, partecipanti non volanti, punteggi, matrice, cronologia di pubblicazione, inviti, cronologia di audit';

  @override
  String get wizardCopyPerPilot => 'Per pilota';

  @override
  String get wizardCopyPerPilotValue => 'Partecipazione e classe';

  @override
  String get wizardCopyPilotsLabel => 'Piloti';

  @override
  String get wizardCopySourceLabel => 'Origine';

  @override
  String get wizardCopySourceSection => 'Origine copia';

  @override
  String get wizardCopySummaryLabel => 'Riepilogo copia';

  @override
  String get wizardCopySummaryTitle => 'RIEPILOGO COPIA';

  @override
  String get wizardCountryLabel => 'Paese';

  @override
  String get wizardCreateContest => 'Crea concorso';

  @override
  String get wizardCreateContestAndDraw => 'Crea gara e sorteggia matrice';

  @override
  String get wizardCreatedAnnouncement => 'Concorso creato.';

  @override
  String get wizardCreatedUnpublished => 'Creato non pubblicato e privato';

  @override
  String get wizardCreatedUnpublishedBody =>
      'Nessuno al di fuori della squadra del concorso può vederlo. Lo pubblicherai più tardi dalla pagina di configurazione del concorso.';

  @override
  String get wizardCreating => 'Creazione del concorso…';

  @override
  String get wizardCreatingAnnouncement => 'Creazione del concorso.';

  @override
  String get wizardCreatingContest =>
      'Il concorso sta venendo creato. Aspetta che finisca.';

  @override
  String get wizardDateHint => 'MMM G, AAAA';

  @override
  String get wizardDates => 'Date';

  @override
  String get wizardDetails => 'Dettagli';

  @override
  String get wizardDetailsFieldContestName => 'Nome del concorso';

  @override
  String get wizardDetailsFieldEndDate => 'Data di fine';

  @override
  String get wizardDetailsFieldStartDate => 'Data di inizio';

  @override
  String get wizardDetailsFieldVenue => 'Sede / organizzatore';

  @override
  String get wizardDiscardDraft => 'Scartare la bozza?';

  @override
  String wizardDiscardDraftBody(String when) {
    return 'Una bozza salvata$when non può essere aperta da questa versione dell\'app. Scartala per iniziare un nuovo concorso.';
  }

  @override
  String get wizardDiscardDraftButton => 'Scarta bozza';

  @override
  String wizardDisciplineChanged(String discipline) {
    return 'Disciplina cambiata in $discipline. I valori incompatibili sono stati svuotati.';
  }

  @override
  String get wizardDisciplineDefault => 'predefinito';

  @override
  String get wizardDisciplineNote =>
      'Questi sono i valori predefiniti di partenza. Puoi sovrascrivere i tempi dei compiti, i bonus di atterraggio e le regole dopo la creazione del concorso, nella pagina di configurazione del concorso.';

  @override
  String get wizardDisciplineSection => 'Disciplina';

  @override
  String get wizardDisciplineUnsupported => 'Non ancora supportato';

  @override
  String get wizardDraftExplanation =>
      'Una bozza alla volta. Viene conservata su questo dispositivo e non viene elencata con le gare.';

  @override
  String get wizardDraftKeptNote =>
      'La configurazione in corso viene conservata fino alla chiusura dell\'app o alla creazione del concorso.';

  @override
  String get wizardDraftNotDeleted =>
      'Concorso creato, ma la sua bozza salvata non poteva essere eliminata. Potrebbe essere offerta di nuovo; scegli Ricomincia da zero.';

  @override
  String get wizardDraftNotSaved => 'Bozza non salvata';

  @override
  String get wizardDraftNotSavedBody =>
      'Le tue ultime modifiche non sono state salvate. Tutto ciò che hai inserito è ancora sullo schermo.';

  @override
  String get wizardDraftSaved => 'Bozza salvata.';

  @override
  String wizardDraftSavedAt(String time) {
    return 'Bozza salvata $time';
  }

  @override
  String wizardDraftSavedDot(String time) {
    return 'Bozza salvata · $time';
  }

  @override
  String get wizardDrawMode => 'Modalità di sorteggio';

  @override
  String wizardDrawModeFixed(String discipline) {
    return '$discipline si sorteggia sempre Man on Man.';
  }

  @override
  String get wizardDrawModeManOnMan => 'Man on Man';

  @override
  String get wizardDrawModeManOnManDesc =>
      'Gruppi casuali ogni mancia, mescolati in modo che i piloti incontrino il maggior numero possibile di altri.';

  @override
  String get wizardDrawModeSeeded => 'Man on Man con seeding';

  @override
  String get wizardDrawModeSeededDesc =>
      'Dopo le mance con seeding, i piloti con punteggi simili volano insieme.';

  @override
  String wizardDrawModeUnavailable(String reason) {
    return 'Non disponibile mentre la protezione delle squadre è attiva. $reason Disattiva la protezione delle squadre per selezionarlo.';
  }

  @override
  String get wizardDrawModeWhyExclusive =>
      'I sorteggi con seeding posizionano i piloti per classifica, quindi non possono anche mantenere i compagni di squadra in gruppi separati.';

  @override
  String get wizardDropAfterRound => 'Scarto dopo la mancia';

  @override
  String get wizardDropAfterRoundDesc =>
      'Una volta completate questo numero di mance, la mancia peggiore di ogni pilota viene esclusa.';

  @override
  String get wizardDropDisabled => 'Disabilitato';

  @override
  String get wizardDropOne => 'Uno scartato';

  @override
  String get wizardDropTwo => 'Due scartati';

  @override
  String get wizardDroppedRoundsDesc =>
      'Mance peggiori escluse dal totale di ogni pilota.';

  @override
  String get wizardDroppedRoundsLabel => 'Mance scartate';

  @override
  String get wizardDroppedRoundsNeedFixing =>
      'Le manche eliminate necessitano di correzione';

  @override
  String get wizardEdit => 'Modifica';

  @override
  String get wizardEnabledOptions => 'Opzioni attive';

  @override
  String get wizardEndDateHelp => 'Data di fine';

  @override
  String get wizardEndDateLabel => 'Data di fine *';

  @override
  String get wizardF3kRuleGroups => 'Almeno 5 piloti in un gruppo';

  @override
  String get wizardF3kRuleTasks =>
      '14 compiti tra cui scegliere, da A a N; uno per ogni round';

  @override
  String get wizardF3kRuleTimes =>
      'I tempi sono registrati con precisione di 0,1 s e non vengono mai arrotondati per eccesso';

  @override
  String get wizardF3kTask =>
      'Alianti lanciati a mano. In ogni round si vola un compito diverso, come ultimo volo o i cinque voli più lunghi.';

  @override
  String get wizardF3kTime =>
      '10:00 Tempo di lavoro nella maggior parte dei compiti · 1 cifra decimale';

  @override
  String wizardFewPilotsBanner(int count) {
    return 'Solo $count piloti in gara';
  }

  @override
  String get wizardFewPilotsBannerBody =>
      'Puoi continuare. Con meno di 3 piloti, usa 1 gruppo per manche.';

  @override
  String get wizardFewer => 'Meno';

  @override
  String wizardFieldsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count campi richiedono attenzione prima di continuare',
      one: '1 campo richiede attenzione prima di continuare',
    );
    return '$_temp0';
  }

  @override
  String wizardFieldsNeedAttentionSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count campi richiedono attenzione',
      one: '1 campo richiede attenzione',
    );
    return '$_temp0';
  }

  @override
  String get wizardFirstDropLabel => 'Primo scarto dopo la mancia';

  @override
  String get wizardFromSource => 'Da origine';

  @override
  String wizardGoToStep(String title) {
    return 'Vai a $title';
  }

  @override
  String get wizardGroupScoreLabel => 'Punteggio di gruppo';

  @override
  String get wizardGroupScoreNormalized => 'Normalizzato';

  @override
  String get wizardGroupScoreNormalizedDesc =>
      'Normalizzato: punti di volo più bonus di atterraggio, normalizzati a 1000 in ogni gruppo.';

  @override
  String get wizardGroupScoreRaw => 'Grezzo';

  @override
  String get wizardGroupScoreRawDesc =>
      'Grezzo: punti di volo più bonus di atterraggio, non normalizzati.';

  @override
  String get wizardGroupScoreTime => 'Tempo';

  @override
  String get wizardGroupScoreTimeDesc =>
      'Tempo: il tempo di volo è normalizzato a 1000 in ogni gruppo, quindi viene aggiunto il bonus di atterraggio.';

  @override
  String wizardGroupScoreTraditional(String discipline) {
    return 'Non più un concorso $discipline tradizionale';
  }

  @override
  String wizardGroupScoreTraditionalBody(String discipline, String mode) {
    return '$discipline usa il punteggio di gruppo $mode per impostazione predefinita.';
  }

  @override
  String get wizardGroupSettingsBlocked =>
      'Le impostazioni di gruppo sono bloccate';

  @override
  String get wizardGroupsAndRounds => 'Gruppi e mance';

  @override
  String get wizardGroupsPerRound => 'Gruppi per mancia';

  @override
  String wizardGroupsRange(int min, int max, int scoring) {
    return 'Tra $min e $max per $scoring piloti di punteggio.';
  }

  @override
  String get wizardIfOn => 'Se attivo: ';

  @override
  String get wizardInParticipants => 'In Partecipanti: ';

  @override
  String get wizardIntroDetailsCopySource =>
      'Dai un nome al concorso e indica dove si svolge. Puoi anche partire da un concorso precedente.';

  @override
  String get wizardIntroDiscipline =>
      'Scegli una disciplina. Imposta il compito predefinito, il bonus di atterraggio e le regole di punteggio.';

  @override
  String get wizardIntroDrawOptions =>
      'Imposta come vengono raggruppati i piloti. Il sorteggio della matrice viene effettuato dopo la creazione del concorso.';

  @override
  String get wizardIntroParticipantOptions =>
      'Attiva solo ciò che questo concorso richiede. Ogni opzione aggiunge colonne al passaggio Partecipanti.';

  @override
  String get wizardIntroParticipants =>
      'Aggiungi piloti e assistenti. Ogni pilota di punteggio ha bisogno delle colonne contrassegnate con *.';

  @override
  String get wizardIntroScoringPublication =>
      'Rivedi i valori predefiniti per questa disciplina e modifica ciò che questo concorso fa in modo diverso.';

  @override
  String get wizardIntroSummaryCreate =>
      'Controlla ogni sezione, quindi crea il concorso.';

  @override
  String get wizardIntroTasks =>
      'Scegli cosa si vola in ogni round. Tutti i gruppi di un round volano lo stesso compito. Il compito non cambia mai chi vola con chi.';

  @override
  String get wizardKeepEditing => 'Continua a modificare';

  @override
  String get wizardKeepTeams => 'Mantieni le squadre';

  @override
  String get wizardKeyboardHelp =>
      'Tab si sposta tra le celle · Invio conferma e scende · Spazio seleziona una riga · Esc chiude un menu';

  @override
  String get wizardLanding => 'Atterraggio';

  @override
  String get wizardLandingLabel => 'Atterraggio';

  @override
  String get wizardLaneMode => 'Modalità corsia';

  @override
  String get wizardLaneModeDesc =>
      'Se i piloti ottengono una corsia di lancio all\'interno del loro gruppo.';

  @override
  String wizardLaneModeFixed(String discipline) {
    return '$discipline si vola senza corsie di lancio.';
  }

  @override
  String get wizardLaneNone => 'Nessuna';

  @override
  String get wizardLaneRandom => 'Casuale';

  @override
  String get wizardLanes => 'Corsie';

  @override
  String get wizardLeave => 'Lascia';

  @override
  String get wizardLeaveBody =>
      'La tua bozza è conservata su questo dispositivo. Puoi completarla più tardi da Concorsi.';

  @override
  String get wizardLeaveErrors =>
      'I campi con errori in questo passaggio devono essere corretti prima che il concorso possa essere creato.';

  @override
  String get wizardLeaveSaveFailed =>
      'Le tue ultime modifiche non hanno potuto essere salvate e andranno perse.';

  @override
  String get wizardLeaveTitle => 'Lasciare il nuovo concorso?';

  @override
  String get wizardLeftMessage =>
      'Hai lasciato la procedura guidata. La tua bozza è stata conservata.';

  @override
  String get wizardLoadingSource =>
      'Caricamento della configurazione e dell\'elenco dei piloti…';

  @override
  String get wizardLocation => 'Località';

  @override
  String get wizardMatrixNotDrawn => 'La matrice non viene sorteggiata qui';

  @override
  String get wizardMatrixNotDrawnBody =>
      'Dopo la creazione del concorso, esegui il sorteggio della matrice dalla configurazione del concorso. Utilizzerà queste impostazioni.';

  @override
  String get wizardMinPilotsBanner => 'Aggiungi almeno 2 piloti in gara';

  @override
  String get wizardMinPilotsBannerBody =>
      'Una gara richiede 2 o più piloti in gara. I ruoli non volanti non vengono conteggiati.';

  @override
  String wizardMinimumGroups(int min, int team) {
    return 'Minimo $min: la protezione delle squadre mantiene i $team piloti della tua squadra più grande in gruppi separati.';
  }

  @override
  String get wizardModels => 'Modelli';

  @override
  String wizardModelsEntered(int count) {
    return '$count inseriti; i piloti senza modello sono a posto';
  }

  @override
  String wizardModelsEnteredSimple(int count) {
    return '$count inseriti';
  }

  @override
  String get wizardMore => 'Di più';

  @override
  String get wizardName => 'Nome';

  @override
  String get wizardNeedsAtLeast2 => 'Richiede almeno 2 piloti in gara';

  @override
  String wizardNeedsAttention(String title) {
    return '$title richiede attenzione.';
  }

  @override
  String wizardNeedsFixing(int count) {
    return 'Necessita di correzione ($count)';
  }

  @override
  String wizardNeedsFixingFilter(int count) {
    return 'Necessita di correzione ($count)';
  }

  @override
  String get wizardNewContest => 'Nuovo concorso';

  @override
  String wizardNext(String title) {
    return 'Avanti: $title';
  }

  @override
  String get wizardNoContests => 'Non ci sono ancora gare da copiare.';

  @override
  String get wizardNoLaneAssignment => 'Nessuna assegnazione corsia';

  @override
  String wizardNoMatch(String query) {
    return 'Nessuno in questa gara corrisponde a “$query”.';
  }

  @override
  String get wizardNoParticipants => 'Nessun partecipante';

  @override
  String get wizardNoParticipantsBody =>
      'Cerca persone per nome o email qui sopra, oppure aggiungi qualcuno di nuovo. La gara richiede almeno 2 piloti in gara.';

  @override
  String get wizardNoParticipantsHelp =>
      'Cerca persone per nome o email qui sopra, oppure aggiungi qualcuno di nuovo. La gara richiede almeno 2 piloti in gara.';

  @override
  String get wizardNoPilotsChosen => 'Nessun pilota selezionato';

  @override
  String get wizardNonFlying => 'Non volanti';

  @override
  String wizardNonFlyingCount(int count) {
    return '$count non volanti';
  }

  @override
  String get wizardNoneAssigned => 'Nessuno assegnato';

  @override
  String get wizardNotCopying => 'Non in copia';

  @override
  String get wizardNotCreated => 'Il concorso non è stato creato';

  @override
  String wizardNotCreatedBody(String error) {
    return '$error Tutto ciò che hai inserito è conservato nella bozza.';
  }

  @override
  String get wizardOff => 'Disattivo';

  @override
  String wizardOfflineNote(String local) {
    return 'Sei offline. I concorsi pubblici possono essere cercati quando sei di nuovo online. $local sono ancora disponibili.';
  }

  @override
  String get wizardOn => 'Attivo';

  @override
  String get wizardOnThisDevice => 'Su questo dispositivo';

  @override
  String get wizardOptionClassesDesc =>
      'Punteggia i piloti in classi come Open o Sportsman.';

  @override
  String get wizardOptionClassesEffect =>
      'Aggiunge una colonna Classe obbligatoria per ogni pilota di punteggio.';

  @override
  String get wizardOptionClassesTitle => 'Classi';

  @override
  String get wizardOptionModelsDesc =>
      'Registra i modelli che ogni pilota vola.';

  @override
  String get wizardOptionModelsEffect =>
      'Aggiunge una colonna Modelli per i piloti di punteggio.';

  @override
  String get wizardOptionModelsNote =>
      'Aggiungi modelli in qualsiasi momento. Un pilota senza modello non rallenta mai il concorso.';

  @override
  String get wizardOptionModelsTitle => 'Modelli dei piloti';

  @override
  String get wizardOptionPilotNumbersDesc =>
      'Assegna a ogni pilota un numero per questo concorso.';

  @override
  String get wizardOptionPilotNumbersEffect =>
      'Aggiunge una colonna N. pilota. I numeri vengono assegnati al primo sorteggio.';

  @override
  String get wizardOptionPilotNumbersNote =>
      'Qualsiasi numero mostrato prima del primo sorteggio è etichettato come provvisorio.';

  @override
  String get wizardOptionPilotNumbersTitle => 'Numeri pilota del concorso';

  @override
  String get wizardOptionRolesDesc =>
      'Includi persone non volanti come cronometristi e il CD.';

  @override
  String get wizardOptionRolesEffect =>
      'Aggiunge una colonna Ruolo. Le nuove persone iniziano come Pilota. I ruoli non volanti non hanno righe di punteggio.';

  @override
  String get wizardOptionRolesTitle => 'Ruoli del concorso';

  @override
  String get wizardOptionTeamsDesc =>
      'Raggruppa i piloti in squadre per un punteggio di squadra.';

  @override
  String get wizardOptionTeamsEffect =>
      'Aggiunge una colonna Squadra. Digita un nome per creare una squadra. I piloti senza squadra sono non assegnati. La protezione delle squadre diventa disponibile nelle opzioni di sorteggio.';

  @override
  String get wizardOptionTeamsTitle => 'Squadre';

  @override
  String get wizardOptional => 'Facoltativo';

  @override
  String get wizardParticipantsLabel => 'Partecipanti alla gara';

  @override
  String wizardParticipantsNeedFixing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partecipanti da correggere.',
      one: '1 partecipante da correggere.',
    );
    return '$_temp0';
  }

  @override
  String wizardParticipantsNeedFixingBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count partecipanti necessitano di correzione prima di continuare',
      one: '1 partecipante necessita di correzione prima di continuare',
    );
    return '$_temp0';
  }

  @override
  String get wizardParticipantsPublication => 'Partecipanti e pubblicazione';

  @override
  String wizardParticipantsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partecipanti rimossi da questa gara.',
      one: '1 partecipante rimosso da questa gara.',
    );
    return '$_temp0';
  }

  @override
  String get wizardParticipantsSection => 'Partecipanti';

  @override
  String get wizardParticipantsStepLabel => 'Opzioni partecipanti';

  @override
  String get wizardPeople => 'Persone';

  @override
  String wizardPeopleCount(int count) {
    return '$count persone';
  }

  @override
  String get wizardPilots => 'Piloti';

  @override
  String wizardPilotsCount(int count) {
    return '$count piloti';
  }

  @override
  String wizardPilotsCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piloti',
      one: '1 pilota',
    );
    return '$_temp0';
  }

  @override
  String get wizardPilotsPerGroup => 'Piloti per gruppo';

  @override
  String wizardPilotsPerGroupBlocked(int groups, int max) {
    return 'con $groups gruppi alcuni avrebbero meno di 2 piloti di punteggio. Usa $max o meno.';
  }

  @override
  String wizardPilotsPerGroupCount(
    int scoring,
    int groups,
    String plural,
    int min,
    int max,
  ) {
    return '$scoring piloti di punteggio in $groups gruppo$plural · gruppo più piccolo $min, più grande $max';
  }

  @override
  String wizardPilotsPerGroupCountNoGroups(int scoring) {
    return '$scoring piloti di punteggio';
  }

  @override
  String get wizardPilotsPerGroupEnter1 => 'inserisci almeno 1 gruppo.';

  @override
  String get wizardPilotsPerGroupOk =>
      'ogni gruppo ha almeno 2 piloti di punteggio.';

  @override
  String wizardPilotsPerGroupProtection(int min, int team) {
    return 'la protezione delle squadre richiede almeno $min gruppi. La tua squadra più grande ha $team piloti di punteggio.';
  }

  @override
  String get wizardPilotsPerGroupProtectionOff =>
      'La protezione delle squadre è disattivata, quindi i compagni di squadra possono condividere un gruppo.';

  @override
  String get wizardPilotsPerGroupTitle =>
      'PILOTI PER GRUPPO · SI AGGIORNA MENTRE MODIFICHI';

  @override
  String wizardPilotsSelected(int chosen, int total) {
    return '$chosen di $total piloti selezionati';
  }

  @override
  String get wizardPlatformDefault => 'Predefinito della piattaforma';

  @override
  String get wizardPrecisionDesc =>
      'Cifre mostrate e salvate dopo la virgola decimale.';

  @override
  String wizardPrecisionExample(String result) {
    return 'Esempio: 987,4567 → $result';
  }

  @override
  String get wizardPrecisionLabel => 'Precisione decimale del punteggio totale';

  @override
  String get wizardProtectionImpossible =>
      'La protezione delle squadre non è possibile con queste squadre';

  @override
  String wizardProtectionImpossibleBody(int team, int pilots, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max gruppi',
      one: '1 gruppo',
    );
    return 'La tua squadra più grande ha $team piloti in gara, quindi servono $team gruppi. $pilots piloti in gara riempiono al massimo $_temp0 di 2 o più. Disattiva la protezione delle squadre, cambia le squadre o aggiungi piloti.';
  }

  @override
  String get wizardPublic => 'Pubblico';

  @override
  String get wizardPublicNeedsConnection => 'Pubblico (richiede connessione)';

  @override
  String wizardPublicUnavailable(String local) {
    return 'La ricerca dei concorsi pubblici non è ancora disponibile. Copia da $local per ora.';
  }

  @override
  String get wizardPublicUpdateAutomatic => 'Automatico';

  @override
  String get wizardPublicUpdateAutomaticDesc =>
      'I risultati pubblici si aggiornano man mano che vengono inseriti i punteggi.';

  @override
  String get wizardPublicUpdateDesc =>
      'Quando i risultati pubblici si aggiornano una volta pubblicato il concorso.';

  @override
  String get wizardPublicUpdateLabel => 'Politica di aggiornamento pubblico';

  @override
  String get wizardPublicUpdateManual => 'Manuale';

  @override
  String get wizardPublicUpdateManualDesc =>
      'I risultati pubblici si aggiornano solo quando pubblichi.';

  @override
  String get wizardPublicUpdateRoundCompletion =>
      'Al completamento della mancia';

  @override
  String get wizardPublicUpdateRoundCompletionDesc =>
      'I risultati pubblici si aggiornano quando una mancia è completa.';

  @override
  String get wizardRegionLabel => 'Stato / provincia';

  @override
  String get wizardRemoveSource => 'Rimuovi origine';

  @override
  String get wizardRequired => '* Obbligatorio';

  @override
  String get wizardResetToDefault => 'Reimposta al predefinito';

  @override
  String get wizardRetry => 'Riprova';

  @override
  String get wizardRetrySave => 'Riprova salvataggio';

  @override
  String get wizardReviewRequestsDesc =>
      'Consenti ai piloti di chiedere al direttore del concorso di rivedere un punteggio.';

  @override
  String get wizardReviewRequestsLabel =>
      'Richieste di revisione del punteggio';

  @override
  String wizardRoleSet(String value, int count) {
    return 'Ruolo impostato su $value per $count partecipanti.';
  }

  @override
  String get wizardRoundingDesc =>
      'Cosa succede alle cifre oltre la precisione scelta.';

  @override
  String get wizardRoundingLabel => 'Arrotondamento';

  @override
  String get wizardRoundingRound => 'Arrotonda';

  @override
  String get wizardRoundingTruncate => 'Tronca';

  @override
  String get wizardRounds => 'Manche';

  @override
  String get wizardRoundsAppendNote =>
      'Le mance possono essere aggiunte dopo l\'inizio del concorso.';

  @override
  String get wizardRoundsGroups => 'Manche e gruppi';

  @override
  String get wizardRoundsTasksNote =>
      'Ogni round avrà un compito nel passaggio successivo.';

  @override
  String wizardRowsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selezionati',
      one: '1 selezionato',
    );
    return '$_temp0';
  }

  @override
  String get wizardScoringCard => 'Punteggio';

  @override
  String get wizardScoringPilots => 'Piloti in gara';

  @override
  String wizardScoringPilotsCount(int count) {
    return '$count piloti in gara';
  }

  @override
  String get wizardSecondDropAfterRound => 'Secondo scarto dopo la mancia';

  @override
  String get wizardSecondDropDesc =>
      'Una volta completate questo numero di mance, anche la seconda mancia peggiore viene esclusa. Deve essere successiva alla prima.';

  @override
  String get wizardSecondDropLater =>
      'Il secondo scarto deve avvenire dopo il primo.';

  @override
  String get wizardSeededRounds => 'Mance con seeding';

  @override
  String get wizardSeededRoundsAtLeast1 => 'Almeno 1 mancia con seeding';

  @override
  String get wizardSeededRoundsDesc =>
      'Mance man on man volate prima che inizi il seeding. Minimo 1.';

  @override
  String get wizardSeededUnavailableNote =>
      'Non disponibile con Man on Man con seeding';

  @override
  String get wizardSeededUnavailableNote2 =>
      'Man on Man con seeding non è più disponibile';

  @override
  String get wizardSeededUnavailableNote2Body =>
      'I due non possono essere combinati. Disattivalo se vuoi un sorteggio con seeding.';

  @override
  String wizardSeededUnavailableNoteBody(String reason) {
    return '$reason Scegli Man on Man per usare la protezione delle squadre.';
  }

  @override
  String get wizardSelected => 'Selezionato';

  @override
  String wizardShowing(int shown, int total, String query) {
    return 'Mostrando $shown di $total corrispondenti a “$query”';
  }

  @override
  String wizardShowingMatching(int shown, int total, String query) {
    return 'Mostrando $shown di $total corrispondenti a “$query”';
  }

  @override
  String wizardSmallGroups(int count, int size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gruppi hanno meno di $size piloti',
      one: '1 gruppo ha meno di $size piloti',
    );
    return '$_temp0';
  }

  @override
  String wizardSmallGroupsPilots(String discipline, int size, int pilots) {
    return 'Le regole $discipline richiedono almeno $size piloti per gruppo e questa gara ha $pilots piloti in gara. Puoi comunque continuare.';
  }

  @override
  String wizardSmallGroupsProtection(int minimum, String discipline, int size) {
    return 'La protezione delle squadre è la causa: richiede almeno $minimum gruppi. Le regole $discipline richiedono almeno $size piloti per gruppo. Puoi comunque continuare, oppure disattivare la protezione delle squadre.';
  }

  @override
  String wizardSmallGroupsTooMany(String discipline, int size, int groups) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: 'Con $groups gruppi',
      one: 'Con 1 gruppo',
    );
    return 'Le regole $discipline richiedono almeno $size piloti per gruppo. $_temp0, ogni gruppo ne ha abbastanza. Puoi comunque continuare.';
  }

  @override
  String get wizardSourceContest => 'Concorso di origine';

  @override
  String wizardSourceFailed(String name) {
    return 'Impossibile caricare “$name”';
  }

  @override
  String get wizardSourceFailedBody =>
      'Il concorso non è stato caricato. Riprova, oppure rimuovi l\'origine e continua senza copiare.';

  @override
  String get wizardSourceRemoved =>
      'Origine rimossa. Puoi continuare senza copiare.';

  @override
  String get wizardStartDateHelp => 'Data di inizio';

  @override
  String get wizardStartDateLabel => 'Data di inizio *';

  @override
  String get wizardStartFresh => 'Ricomincia da zero';

  @override
  String get wizardStepComplete => 'Completato';

  @override
  String get wizardStepCurrent => 'Passaggio attuale';

  @override
  String get wizardStepCurrentNeedsAttention => 'Attuale · richiede attenzione';

  @override
  String get wizardStepDetailsCopySource => 'Dettagli e copia da origine';

  @override
  String get wizardStepDiscipline => 'Disciplina';

  @override
  String get wizardStepDrawOptions => 'Opzioni di sorteggio';

  @override
  String wizardStepHeader(int step, int total) {
    return 'PASSO $step DI $total';
  }

  @override
  String get wizardStepListLabel => 'Passaggi della procedura guidata';

  @override
  String get wizardStepNeedsAttention => 'Richiede attenzione';

  @override
  String get wizardStepNotStarted => 'Non iniziato';

  @override
  String wizardStepOf(int step, int total, String title) {
    return 'Passo $step di $total, $title.';
  }

  @override
  String get wizardStepParticipantOptions => 'Opzioni partecipanti';

  @override
  String get wizardStepParticipants => 'Partecipanti';

  @override
  String get wizardStepScoringPublication => 'Punteggio e pubblicazione';

  @override
  String get wizardStepSummaryCreate => 'Riepilogo e creazione';

  @override
  String get wizardStepTasks => 'Compiti';

  @override
  String get wizardStepVisited => 'Visitato';

  @override
  String wizardStepsComplete(int complete, int total) {
    return '$complete di $total passaggi completati';
  }

  @override
  String get wizardTask => 'Compito';

  @override
  String wizardTasksAdded(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I round $rounds hanno bisogno di un compito',
      one: 'Il round $rounds ha bisogno di un compito',
    );
    return '$_temp0';
  }

  @override
  String get wizardTasksAddedBody =>
      'Hai aumentato il numero di round in «Opzioni di sorteggio».';

  @override
  String get wizardTasksClear => 'Cancella tutti i compiti';

  @override
  String get wizardTasksCleared => 'Tutti i compiti cancellati.';

  @override
  String wizardTasksCopied(String contest) {
    return 'Compiti copiati da $contest';
  }

  @override
  String get wizardTasksCopiedBody =>
      'Controlla che siano adatti a questa competizione. Per un fly-off potresti volerne di diversi.';

  @override
  String get wizardTasksNeedRounds =>
      'Inserisci prima un numero di round valido in «Opzioni di sorteggio».';

  @override
  String wizardTasksRestored(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I tuoi compiti per i round $rounds sono di nuovo presenti',
      one: 'Il tuo compito per il round $rounds è di nuovo presente',
    );
    return '$_temp0';
  }

  @override
  String get wizardTasksStepAdded =>
      'Aggiunge un passaggio «Compiti» dopo «Opzioni di sorteggio»';

  @override
  String get wizardTasksUndo => 'Annulla';

  @override
  String wizardTeamCount(String count) {
    return '$count conteggio per il punteggio di squadra';
  }

  @override
  String get wizardTeamPilotCountHelper =>
      'I migliori N piloti per squadra fanno il punteggio di squadra.';

  @override
  String get wizardTeamPilotCountLabel =>
      'Piloti conteggiati per il punteggio di squadra *';

  @override
  String get wizardTeamProtection => 'Protezione delle squadre';

  @override
  String get wizardTeamProtectionAvailable =>
      'La protezione delle squadre è ora disponibile nelle opzioni di sorteggio. Mantiene i compagni di squadra fuori dallo stesso gruppo.';

  @override
  String wizardTeamProtectionDesc(int count) {
    return 'Mantiene i compagni di squadra fuori dallo stesso gruppo. Richiede almeno tanti gruppi quanti sono i piloti della tua squadra più grande ($count).';
  }

  @override
  String get wizardTeamProtectionDescOff =>
      'Mantiene i compagni di squadra fuori dallo stesso gruppo.';

  @override
  String wizardTeamSet(int count) {
    return 'Squadra impostata per $count partecipanti.';
  }

  @override
  String get wizardTeams => 'Squadre';

  @override
  String get wizardTeamsClasses => 'Squadre e classi';

  @override
  String get wizardTeamsOffNote => 'Le squadre sono disattivate';

  @override
  String get wizardTeamsOffNoteBody =>
      'Attiva Squadre nelle opzioni partecipanti per usare la protezione delle squadre.';

  @override
  String get wizardTeamsTurnedOff =>
      'Squadre disattivate. Gli assegnamenti di squadra e i non piloti sono stati rimossi.';

  @override
  String get wizardTimeLabel => 'Tempo';

  @override
  String get wizardTimeZoneDefault =>
      'Predefiniti dal paese, altrimenti il fuso orario di questo dispositivo.';

  @override
  String get wizardTimeZoneLabel => 'Fuso orario';

  @override
  String get wizardTurnOffAndRemove => 'Disattiva e rimuovi';

  @override
  String get wizardTurnOffTeams => 'Disattivare le squadre?';

  @override
  String wizardTurnOffTeamsAssignments(
    int count,
    String plural,
    int teams,
    String teamPlural,
  ) {
    return 'Gli assegnamenti di squadra vengono rimossi da $count partecipante$plural ($teams squadra$teamPlural).';
  }

  @override
  String get wizardTurnOffTeamsGroupSize =>
      'Controlla la dimensione del gruppo nelle opzioni di sorteggio. La protezione delle squadre non imposta più un minimo.';

  @override
  String wizardTurnOffTeamsNonPilots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count partecipanti che non sono piloti vengono rimossi dal concorso.',
      one: '1 partecipante che non è un pilota viene rimosso dal concorso.',
    );
    return '$_temp0';
  }

  @override
  String get wizardUse => 'Usa';

  @override
  String get wizardUseThesePilots => 'Usa questi piloti';

  @override
  String get wizardValidationChooseDiscipline => 'Scegli una disciplina.';

  @override
  String wizardValidationEndDateBeforeStart(String start) {
    return 'La data di fine non può essere prima della data di inizio ($start).';
  }

  @override
  String get wizardValidationEndDateFormat => 'Usa una data come 15 nov 2026.';

  @override
  String get wizardValidationEnterEndDate => 'Inserisci una data di fine.';

  @override
  String get wizardValidationEnterName => 'Inserisci un nome del concorso.';

  @override
  String get wizardValidationEnterStartDate => 'Inserisci una data di inizio.';

  @override
  String get wizardValidationEnterVenue =>
      'Inserisci la sede o il club organizzatore.';

  @override
  String wizardValidationGroupsMax(int max) {
    return 'Usa $max o meno in modo che ogni gruppo abbia almeno 2 piloti di punteggio.';
  }

  @override
  String wizardValidationGroupsMin(int min) {
    return 'La protezione delle squadre richiede almeno $min gruppi.';
  }

  @override
  String wizardValidationMustBeAfterRound(int round) {
    return 'Deve essere dopo la mancia $round.';
  }

  @override
  String get wizardValidationProtectionImpossible =>
      'Con la protezione delle squadre nessun numero di gruppi va bene. Disattivala, cambia le squadre o aggiungi piloti.';

  @override
  String wizardValidationRoundsMax(int max) {
    return 'Inserisci $max round o meno.';
  }

  @override
  String get wizardValidationSeededRounds => 'Inserisci 1 o più.';

  @override
  String get wizardValidationStartDateFormat =>
      'Usa una data come 14 nov 2026.';

  @override
  String get wizardValidationWholeNumber =>
      'Inserisci un numero intero maggiore di 0.';

  @override
  String get wizardVenueHelper =>
      'Nome del campo o club organizzatore come dovrebbe apparire nei risultati.';

  @override
  String get wizardVenueHost => 'Sede / organizzatore';

  @override
  String get wizardVenueLabel => 'Sede / organizzatore *';

  @override
  String get wizardVisibility => 'Visibilità';

  @override
  String get wizardYourContests => 'I tuoi concorsi';

  @override
  String get workspaceActionRefresh => 'Aggiorna';

  @override
  String get workspaceActionUndo => 'Annulla';

  @override
  String get workspaceAdminLockScope =>
      'Il blocco impedisce modifiche alla configurazione, ai partecipanti, alla matrice e ai punteggi.';

  @override
  String get workspaceAdminLocked => 'Bloccato';

  @override
  String get workspaceAdminUnlockScope =>
      'Lo sblocco consente nuovamente modifiche alla configurazione, ai partecipanti, alla matrice e ai punteggi.';

  @override
  String get workspaceAdminUnlocked => 'Sbloccato';

  @override
  String get workspaceArchiveArchived => 'Archiviato';

  @override
  String get workspaceArchiveButton => 'Archivia gara';

  @override
  String get workspaceArchiveNotArchived => 'Non archiviato';

  @override
  String get workspaceArchiveScope =>
      'L\'archiviazione sposta la gara in un secondo piano su questa installazione.';

  @override
  String get workspaceArchiveUnavailable =>
      'L\'archiviazione non è ancora disponibile: il server non ha un\'azione di archiviazione.';

  @override
  String get workspaceAttentionEmptySynced =>
      'Ogni round completato ha tutte le valutazioni, non ci sono richieste di revisione aperte e tutto è sincronizzato.';

  @override
  String get workspaceAttentionEmptyText =>
      'Ogni round completato ha tutte le valutazioni, non ci sono richieste di revisione aperte.';

  @override
  String get workspaceAttentionIncomplete =>
      'Questo elenco potrebbe non essere completo';

  @override
  String get workspaceAttentionLoading =>
      'Verifica di cosa richiede attenzione…';

  @override
  String get workspaceAttentionTitle => 'Richiede attenzione';

  @override
  String get workspaceAttentionUnknown =>
      'Impossibile determinare cosa richiede attenzione';

  @override
  String get workspaceBannerOfflineLocal =>
      'Offline. Il punteggio e gli altri controlli continuano a funzionare su questo dispositivo e si sincronizzano quando sei di nuovo online. La pubblicazione, la visibilità e la rimozione dall\'elenco richiedono una connessione.';

  @override
  String get workspaceBannerOfflineNoLocal =>
      'Offline. Le modifiche non possono essere salvate finché non sei di nuovo online; ciò che è sullo schermo potrebbe non essere aggiornato.';

  @override
  String workspaceBannerStaleChange(String change) {
    return 'La tua modifica a $change non è stata applicata. Questa pagina non è aggiornata.';
  }

  @override
  String get workspaceBannerStaleRefresh => 'Aggiorna';

  @override
  String get workspaceBannerTryAgain => 'Riprova';

  @override
  String workspaceBannerUnreachable(String copyTime) {
    return 'Impossibile raggiungere il server Soar Score. Viene mostrata la copia di questo dispositivo del $copyTime. Il punteggio continua a funzionare qui e si sincronizzerà; la pubblicazione, la visibilità e la rimozione dall\'elenco sono disattivate finché il server non torna online.';
  }

  @override
  String get workspaceChecklistLoadFailed =>
      'Impossibile caricare la checklist di configurazione.';

  @override
  String get workspaceChecklistLoading =>
      'Caricamento della checklist di configurazione…';

  @override
  String get workspaceChecklistOptional => 'Facoltativo';

  @override
  String get workspaceChecklistOptionalNote =>
      'Non necessario per eseguire la gara';

  @override
  String get workspaceChecklistTitle => 'Checklist configurazione';

  @override
  String get workspaceCompleteAllClear =>
      'Ogni volo ha un punteggio e ogni round è stato volato.';

  @override
  String get workspaceCompleteBody =>
      'Il completamento chiude il punteggio dei partecipanti e termina l\'occultamento dei risultati. Non è possibile tornare allo stato In corso. Le correzioni di punteggio autorizzate restano possibili.';

  @override
  String get workspaceCompleteButton => 'Completa gara';

  @override
  String workspaceCompleteFewRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sono stati volati solo $count round',
      one: 'È stato volato solo 1 round',
      zero: 'Nessun round è stato volato',
    );
    return '$_temp0';
  }

  @override
  String get workspaceCompleteLifecycle =>
      'Ciclo di vita: In corso → Completata';

  @override
  String workspaceCompleteMissingScores(int count, String word) {
    return '• $count$word senza punteggio';
  }

  @override
  String get workspaceCompleteScope =>
      'Il completamento termina la gara: il punteggio si chiude e i risultati sono definitivi.';

  @override
  String get workspaceCompleteScoresUnknown =>
      'Impossibile caricare i punteggi, quindi i punteggi mancanti e i round non volati non sono elencati.';

  @override
  String get workspaceCompleteStillOpen => 'Ancora aperto:';

  @override
  String get workspaceCompleteTitle => 'Completare la gara?';

  @override
  String workspaceCompleteUnflownRounds(String word, String rounds) {
    return '• $word$rounds non volate';
  }

  @override
  String get workspaceControlAdministration => 'Amministrazione';

  @override
  String get workspaceControlArchive => 'Archivio';

  @override
  String workspaceControlGoesHere(String label) {
    return '$label va qui';
  }

  @override
  String get workspaceControlLifecycle => 'Ciclo di vita';

  @override
  String get workspaceControlNow => 'Ora: ';

  @override
  String get workspaceControlPublication => 'Pubblicazione';

  @override
  String get workspaceControlResults => 'Risultati complessivi';

  @override
  String get workspaceControlScoring => 'Punteggio partecipanti';

  @override
  String get workspaceFactsDates => 'Date';

  @override
  String get workspaceFactsHost => 'Organizzatore';

  @override
  String get workspaceFactsLocation => 'Luogo';

  @override
  String get workspaceFactsTimezone => 'Fuso orario';

  @override
  String get workspaceFactsTitle => 'Gara';

  @override
  String workspaceLoadFailedBody(String message) {
    return '$message Niente è cambiato.';
  }

  @override
  String get workspaceLoadFailedRetry => 'Riprova';

  @override
  String get workspaceLoadFailedTitle => 'Impossibile caricare questa gara';

  @override
  String get workspaceLoadingLabel => 'Caricamento gara';

  @override
  String get workspaceLockBody =>
      'La gara può ancora essere visualizzata e pubblicata. Il blocco non la completa né chiude il punteggio dei partecipanti.';

  @override
  String get workspaceLockButton => 'Blocca amministrazione';

  @override
  String get workspaceLockConfigItem => '• Configurazione gara';

  @override
  String get workspaceLockLifecycle => 'Amministrazione: Sbloccato → Bloccato';

  @override
  String get workspaceLockMatrixItem => '• La matrice e le sue assegnazioni';

  @override
  String get workspaceLockParticipantsItem => '• Partecipanti e i loro ruoli';

  @override
  String get workspaceLockRejected =>
      'Durante il blocco, queste modifiche vengono rifiutate:';

  @override
  String get workspaceLockScoresItem => '• Punteggi';

  @override
  String get workspaceLockTitle => 'Bloccare l\'amministrazione?';

  @override
  String get workspaceNextStepFailed =>
      'Impossibile determinare il prossimo passo.';

  @override
  String get workspaceNextStepLoading => 'Calcolo del prossimo passo…';

  @override
  String get workspaceNextStepUnavailable =>
      'Alcune informazioni non hanno potuto essere caricate.';

  @override
  String get workspaceNoApiClient => 'Nessun client API disponibile.';

  @override
  String get workspaceNotFoundBack => 'Torna alle Gare';

  @override
  String get workspaceNotFoundBody =>
      'Questo link non corrisponde a una gara su questo dispositivo o sul server. Potrebbe essere stata eliminata, oppure il link è incompleto.';

  @override
  String get workspaceNotFoundTitle => 'Gara non trovata';

  @override
  String get workspaceRetry => 'Riprova';

  @override
  String get workspaceScoringCloseScope =>
      'La chiusura impedisce a piloti e assistenti di inserire i propri punteggi.';

  @override
  String get workspaceScoringClosed => 'Chiuso';

  @override
  String get workspaceScoringOpen => 'Aperto';

  @override
  String get workspaceScoringOpenScope =>
      'L\'apertura consente a piloti e assistenti di inserire i propri punteggi.';

  @override
  String get workspaceSectionActivity => 'Attività recente';

  @override
  String get workspaceSectionAttention => 'Richiede attenzione';

  @override
  String get workspaceSectionChecklist => 'Checklist configurazione';

  @override
  String get workspaceSectionControls => 'Controlli gara';

  @override
  String get workspaceSectionFacts => 'Dati gara';

  @override
  String workspaceSectionGoesHere(String label) {
    return '$label va qui';
  }

  @override
  String get workspaceSectionInvitations => 'Inviti pilota';

  @override
  String get workspaceSectionNextStep => 'Prossimo passo';

  @override
  String get workspaceSectionProgress => 'Avanzamento round';

  @override
  String get workspaceStatusTitle => 'Stato';

  @override
  String get workspaceSuggestionDismissed =>
      'Suggerimento ignorato. Tornerà se altre 48 ore passano senza punteggi.';

  @override
  String get workspaceTasksChoose => 'Scegli i compiti';

  @override
  String get workspaceTasksLocked =>
      'L’amministrazione è bloccata, quindi i compiti non possono cambiare finché non la sblocchi.';

  @override
  String get workspaceTasksNeeded =>
      'Ogni round ha bisogno di un compito prima di poter sorteggiare la matrice. Sceglili nella pagina Matrice.';

  @override
  String workspaceTasksReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count round, tutti con un compito.',
      one: '1 round, con un compito.',
    );
    return '$_temp0';
  }

  @override
  String workspaceTasksRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count round',
      one: '1 round',
    );
    return '$_temp0';
  }

  @override
  String get workspaceTasksThen => 'Poi scegli i compiti.';
}
