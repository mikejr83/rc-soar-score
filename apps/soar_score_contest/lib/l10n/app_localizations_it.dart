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
      'Impossibile aprire il collegamento. Controlla la connessione di rete e riprova.';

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
      'Le decisioni che i tuoi dispositivi non hanno potuto prendere da soli sono in attesa qui.';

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
  String get activityFilterContest => 'Gara e piloti';

  @override
  String get activityFilterLabel => 'Mostra';

  @override
  String get activityFilterMatrix => 'Matrice';

  @override
  String get activityFilterPublication => 'Pubblicazione';

  @override
  String get activityFilterScores => 'Correzioni punteggi';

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
      'you': 'Hai disegnato la matrice',
      'other': 'La matrice è stata disegnata',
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
      'Impossibile caricare i risultati pubblicati, quindi le pubblicazioni potrebbero mancare in questa lista.';

  @override
  String get activityPageIntro =>
      'Tutto ciò che i direttori della gara hanno fatto, dal più recente al più vecchio. Gli orari sono nel fuso orario della gara.';

  @override
  String get activityPageLoadMore => 'Carica altro';

  @override
  String get activityPageLoading => 'Caricamento attività…';

  @override
  String get activityPageMoreFailed => 'Impossibile caricare altre attività.';

  @override
  String get activityPageNotFound => 'Questo concorso non è stato trovato';

  @override
  String get activityPageOffline =>
      'Sei offline. Vengono mostrati gli elementi caricati; Riprova funzionerà una volta che sarai di nuovo online.';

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
  String get alphaNoticeAcknowledge =>
      'Lo comprendo e non terrò gli sviluppatori dell\'applicazione responsabili.';

  @override
  String get alphaNoticeContinue => 'Continua';

  @override
  String get alphaNoticeIntro =>
      'RC Soar Score è un rilascio iniziale. Si prega di leggere quanto segue prima di continuare.';

  @override
  String get alphaNoticeMissing =>
      'Funzionalità principali come l\'autovalutazione del pilota e la condivisione dei risultati della gara non sono state completate.';

  @override
  String get alphaNoticePrimary =>
      'Il software è ancora in fase di rilascio iniziale e non dovrebbe essere il tuo metodo principale per il tracciamento della gara e la valutazione.';

  @override
  String get alphaNoticeScoring =>
      'Il sistema di valutazione dovrebbe essere corretto, ma dovrebbero essere eseguiti controlli manuali.';

  @override
  String get alphaNoticeStorage =>
      'I direttori di gara non dovrebbero aspettarsi che questa applicazione conservi i dati della gara a lungo termine. Il prossimo rilascio potrebbe richiedere il reimpostamento del database.';

  @override
  String get alphaNoticeTitle => 'Rilascio alpha';

  @override
  String get appearanceDescription =>
      'Scegli un aspetto chiaro o scuro, oppure segui il tuo dispositivo. Questa impostazione viene salvata su questo dispositivo per il tuo account e non viene condivisa con altri dispositivi.';

  @override
  String get appearanceHeading => 'Aspetto';

  @override
  String get cancelButton => 'Annulla';

  @override
  String get cardsAddTeam => 'Aggiungi un team';

  @override
  String get cardsAddTeamHint => 'Aggiungi i piloti di un team alla selezione';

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
      'I piloti ritirati sono contrassegnati come “Ritirato” sulle loro schede.';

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
  String get cardsNoPilotsYet => 'Nessun pilota in questa competizione.';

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
  String get cardsQuarterPage => 'Schede di un quarto di pagina';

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
    return '$rounds giri ne stanno quattro per pagina (fino a $max con righe da 8 mm).';
  }

  @override
  String cardsRoundsHalfPage(int rounds, int max) {
    return '$rounds giri su schede di mezza pagina. Fino a $max possono stare.';
  }

  @override
  String cardsRoundsNotFour(int rounds, int max) {
    return '$rounds giri non ne stanno quattro per pagina; ne vengono stampati due. Quattro ne contengono fino a $max.';
  }

  @override
  String get cardsRowsUnderEight => 'Le righe sarebbero inferiori a 8 mm';

  @override
  String get cardsScanToEnter => 'Scansiona per inserire i punteggi';

  @override
  String get cardsSearchPilots => 'Cerca piloti';

  @override
  String get cardsSelectAll => 'Seleziona tutti';

  @override
  String get cardsSelectNone => 'Seleziona nessuno';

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
    return 'Questa competizione ha troppi giri per una scheda di punteggio. Una scheda di mezza pagina può contenere fino a $max giri con un\'altezza minima della riga di 8 mm.';
  }

  @override
  String get cardsTwoPerPage => 'Due per pagina';

  @override
  String get cardsUsingFourPerPage => 'In uso: quattro per pagina';

  @override
  String get cardsUsingTwoPerPage => 'In uso: due per pagina';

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
  String get competitionImportBack => 'Indietro';

  @override
  String get competitionImportButton => 'Importa da GliderScore…';

  @override
  String get competitionImportCancelReading => 'Annulla';

  @override
  String get competitionImportChoosing => 'Scegli un file GliderScore…';

  @override
  String competitionImportChosenCount(int count) {
    return '$count selezionate';
  }

  @override
  String get competitionImportCompleted => 'Segna la gara come Completata';

  @override
  String get competitionImportCompletedHint =>
      'Chiude la gara: le manche sono bloccate e le manche non volate sono annullate. Lascialo disattivato per continuare a fare il punteggio in Soar Score.';

  @override
  String get competitionImportConfirm => 'Importa';

  @override
  String get competitionImportConfirmIntro =>
      'Controlla cosa verrà scritto, quindi importa.';

  @override
  String get competitionImportConfirmReplace =>
      'Comprendo che ciò che ho modificato in queste gare dopo l\'ultimo import viene sostituito.';

  @override
  String get competitionImportContinue => 'Continua';

  @override
  String get competitionImportDoneButton => 'Fatto';

  @override
  String competitionImportFailComparison(int count, String flights) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voli',
      one: '1 volo',
    );
    return 'Soar Score non ha potuto riprodurre i punteggi di GliderScore per $_temp0, quindi nulla di questa competizione è stato conservato. Primo: $flights.';
  }

  @override
  String get competitionImportFailConfigInvalid =>
      'Le sue impostazioni non sono valide per le regole di punteggio.';

  @override
  String competitionImportFailDrawParticipant(String pilots) {
    return 'I piloti che hanno volato o sono stati sorteggiati non sono stati selezionati nel passaggio dei piloti (numeri pilota GliderScore $pilots). Importa di nuovo e aggiungili.';
  }

  @override
  String get competitionImportFailNoAccount =>
      'Non esiste un account per possedere la gara.';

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
  String competitionImportFailed(String error) {
    return 'L\'importazione è fallita: $error';
  }

  @override
  String get competitionImportIntro =>
      'Scegli le competizioni da importare. Ciascuna diventa una gara con le sue impostazioni, partecipanti, sorteggio e punteggi, così come li ha tenuti GliderScore. Importare di nuovo la stessa competizione sostituisce ciò che è stato importato in precedenza.';

  @override
  String competitionImportMismatchFlight(int round, int group, int pilot) {
    return 'round $round, gruppo $group, pilota $pilot';
  }

  @override
  String get competitionImportNothingImportable =>
      'Questo file non contiene competizioni importabili.';

  @override
  String get competitionImportOpen => 'Apri';

  @override
  String competitionImportReading(String file) {
    return 'Lettura di $file…';
  }

  @override
  String get competitionImportReasonClassNotSupportedYet =>
      'Questa classe non è ancora importata.';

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
    return 'Alcuni punteggi non possono essere convertiti in punteggi di Soar Score: $detail';
  }

  @override
  String get competitionImportReasonMoved =>
      'Un volo è stato spostato in un altro round in GliderScore. I voli spostati non possono essere importati.';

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
      'Questa competizione ha un re-volo che non copre un intero gruppo. Questi non possono essere importati.';

  @override
  String get competitionImportReasonRounds =>
      'I round o i voli di questa competizione non sono in una forma che può essere importata.';

  @override
  String get competitionImportRefuseConfirm =>
      'La gara è stata modificata in Soar Score. Conferma la sostituzione e riprova.';

  @override
  String get competitionImportRefuseNotRestorable =>
      'La gara da sostituire non è stata creata da un import.';

  @override
  String get competitionImportRefusePublished =>
      'I suoi risultati sono pubblicati. Despubblicali prima.';

  @override
  String get competitionImportRefuseSynced =>
      'Questa gara è stata inviata al server e non può ancora essere sostituita.';

  @override
  String competitionImportResultFailed(String name, String reason) {
    return '$name: non importato. $reason';
  }

  @override
  String competitionImportResultRefused(String name, String reason) {
    return '$name: non importato. $reason';
  }

  @override
  String competitionImportResultReplaced(String name, int flights) {
    String _temp0 = intl.Intl.pluralLogic(
      flights,
      locale: localeName,
      other: '$flights voli con punteggio.',
      one: '1 volo con punteggio.',
      zero: 'Nessun volo con punteggio.',
    );
    return '$name: sostituito con il contenuto del file. $_temp0';
  }

  @override
  String competitionImportResultRestored(String name, int flights) {
    String _temp0 = intl.Intl.pluralLogic(
      flights,
      locale: localeName,
      other: '$flights voli con punteggio.',
      one: '1 volo con punteggio.',
      zero: 'Nessun volo con punteggio.',
    );
    return '$name: importato. $_temp0';
  }

  @override
  String competitionImportResultSkippedPilots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count partecipanti sono stati esclusi perché non è stato scelto un pilota per loro.',
      one: '1 partecipante è stato escluso perché non è stato scelto un pilota per lui/lei.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportResultUnchanged(String name) {
    return '$name: già aggiornato. Nulla è stato modificato.';
  }

  @override
  String competitionImportRowDetails(String date, String className, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partecipanti',
      one: '1 partecipante',
    );
    return '$date · $className · $_temp0';
  }

  @override
  String competitionImportRowFlights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voli con punteggio',
      one: '1 volo con punteggio',
      zero: 'nessun volo con punteggio',
    );
    return '$_temp0';
  }

  @override
  String get competitionImportSaving => 'Importazione…';

  @override
  String get competitionImportSelectAll => 'Seleziona tutto';

  @override
  String get competitionImportSelectNone => 'Deseleziona tutto';

  @override
  String get competitionImportSummaryCheck =>
      'Soar Score ricalcola ogni volo e lo confronta con il punteggio di GliderScore. Se uno differisce, nulla di quella competizione viene conservato.';

  @override
  String competitionImportSummaryCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gare verranno contrassegnate come Completate.',
      one: '1 gara verrà contrassegnata come Completata.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportSummaryContests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gare verranno create.',
      one: '1 gara verrà creata.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportSummaryFlights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voli con punteggio verranno importati.',
      one: '1 volo con punteggio verrà importato.',
      zero: 'Nessun volo con punteggio verrà importato.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportSummaryPilots(int added, int updated) {
    return '$added partecipanti verranno aggiunti e $updated aggiornati.';
  }

  @override
  String competitionImportSummaryReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gare verranno sostituite.',
      one: '1 gara verrà sostituita.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportSummaryUnchanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gare sono già aggiornate.',
      one: '1 gara è già aggiornata.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportTargetChanges(int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores punteggi inseriti',
      one: '1 punteggio inserito',
      zero: 'nessun punteggio inserito',
    );
    return 'Modificato in Soar Score dal: $_temp0. L\'importazione li sostituirà.';
  }

  @override
  String competitionImportTargetNumberMatch(
    int number,
    String name,
    String date,
  ) {
    return 'Esiste una gara importata dal numero di competizione $number: \"$name\", $date. Questa competizione non ha un ID per determinare se è la stessa.';
  }

  @override
  String get competitionImportTargetPublished =>
      'I suoi risultati sono pubblicati. Despubblicali prima di importare nuovamente.';

  @override
  String competitionImportTargetReplaces(String name) {
    return 'Importato in precedenza come \"$name\". L\'importazione sostituisce quella gara e ne mantiene la posizione nella tua lista.';
  }

  @override
  String competitionImportTargetSame(String name) {
    return 'È la stessa competizione: sostituisci \"$name\"';
  }

  @override
  String get competitionImportTargetSynced =>
      'Questa gara è stata inviata al server e non può ancora essere sostituita. Eliminala per importare nuovamente la competizione.';

  @override
  String get competitionImportTargetUnchanged =>
      'Importato in precedenza e il file non è stato modificato. Non verrà scritto nulla.';

  @override
  String get competitionImportTitle => 'Importa competizioni GliderScore';

  @override
  String competitionImportWarningLanding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count valori di atterraggio non sono nella tabella degli atterraggi e vengono esclusi.',
      one: '1 valore di atterraggio non è nella tabella degli atterraggi e viene escluso.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningOther(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count note aggiuntive: le impostazioni sono state modificate',
      one: '1 nota aggiuntiva: una impostazione è stata modificata',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningReflights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count rivoli sono importati come gruppi extra dopo i gruppi regolari delle loro manche.',
      one: '1 rivolo è importato come gruppo extra dopo i gruppi regolari della sua manche.',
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
      'Le squadre sono nominate Squadra 1, Squadra 2 e così via, perché GliderScore non ha nomi delle squadre. Puoi rinominarle in seguito.';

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
  String get configBarMatrixChip => 'Rende la matrice disegnata obsoleta';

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
      'Non disponibile mentre la protezione squadra è attiva. I gruppi seed sono formati in base al punteggio, quindi i compagni di squadra potrebbero dover volare insieme.';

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
      'La configurazione è in sola lettura. Restano solo le correzioni dei punteggi, che vengono effettuate nella pagina Punteggi.';

  @override
  String get configCompletedTitle => 'Concorso completato';

  @override
  String configDefaultMatches(String label) {
    return 'Tutte le opzioni corrispondono al $label';
  }

  @override
  String get configDetailsSaved => 'Dettagli del concorso salvati.';

  @override
  String get configDiscardAndLeave => 'Scarta e vai via';

  @override
  String get configFixTurnOffTeamProtection =>
      'Disattiva la protezione del team';

  @override
  String get configFixedChip => 'Fisso';

  @override
  String configFixedChipSemantics(String reason) {
    return 'Fisso: $reason';
  }

  @override
  String get configGoToMatrix => 'Vai alla matrice';

  @override
  String get configGoToWorkspace => 'Vai al Workspace';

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
  String get configLandingChange => 'Cambia tabella';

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
  String get configLandingKeyHeaderPoints => 'Chiave di atterraggio';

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
    return 'Non è $defaultLabel ($name). Va bene; qualsiasi tabella funziona per qualsiasi disciplina. L\'unità è $unit.';
  }

  @override
  String get configLandingOutdatesMatrix =>
      'Salvando, la matrice disegnata diventa obsoleta.';

  @override
  String get configLandingPointsRange => 'Intervallo punti';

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
    return 'Hai ${count}SMART_ARB_PH_1__ non salvati in $sections. $action li scarta.';
  }

  @override
  String get configLeaveTitle => 'Vai via senza salvare?';

  @override
  String get configLoadFailed => 'Impossibile caricare la configurazione.';

  @override
  String get configLoading => 'Caricamento della configurazione';

  @override
  String get configMatrixReadiness => 'Prontezza matrice';

  @override
  String get configNotSavedBody =>
      'Questo concorso non ha una configurazione salvata e la sua disciplina non può essere scelta in questa pagina. Crea di nuovo il concorso con la procedura guidata Nuovo concorso per impostarla.';

  @override
  String get configNotSavedTitle => 'Configurazione non ancora salvata';

  @override
  String configNoteCleared(String label, String saved) {
    return '$label ($saved) è nascosto e verrà cancellato quando salvi.';
  }

  @override
  String configNoteDropOne(String round1) {
    return 'Scarta il round peggiore dopo il round $round1.';
  }

  @override
  String configNoteDropTwo(String round1, String round2) {
    return 'Scarta il round peggiore dopo il round $round1 e un secondo dopo il round $round2.';
  }

  @override
  String get configNoteDropsChecked =>
      'Verificato rispetto ai round disegnati nella pagina Matrice.';

  @override
  String configNoteDuration(String display, int seconds) {
    return 'Inserito come minuti:secondi. $display = $seconds s.';
  }

  @override
  String configNoteExample(String result, String mode) {
    return 'Esempio: 987.654 → ${result}SMART_ARB_PH_1__';
  }

  @override
  String configNoteHouseRule(String label, String official, String seconds) {
    return '$label: ${official}SMART_ARB_PH_2__.';
  }

  @override
  String get configNoteMotorRestart =>
      'Un round con riavvio del motore non può essere scartato (Modalità riavvio motore: Consentito, non scartato).';

  @override
  String get configNoteNoDrops => 'Nessun round viene scartato.';

  @override
  String get configNoteNumbersFixed =>
      'I numeri assegnati al sorteggio non cambiano.';

  @override
  String get configNoteRecalculates =>
      'Salvando, tutti i risultati vengono ricalcolati.';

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
      'I gruppi per round, impostati nella pagina Matrice, devono essere almeno della dimensione della squadra più grande.';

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
    return 'Una matrice richiede almeno 2 piloti di punteggio. Questa gara ha $count.';
  }

  @override
  String get configParticipantsOther => 'Altri partecipanti';

  @override
  String get configParticipantsScoringPilots => 'Piloti in valutazione';

  @override
  String get configParticipantsTeams => 'Squadre';

  @override
  String get configSaveConfirm => 'Salva configurazione';

  @override
  String get configSaveMatrixHead => 'La matrice disegnata diventa obsoleta';

  @override
  String configSaveMatrixRevision(int revision) {
    return ' (revisione $revision)';
  }

  @override
  String configSaveMatrixText(String names, String revision) {
    return '$names modificato. La matrice disegnata$revision non corrisponde più; ridisegna le manche non valutate nella pagina Matrice.';
  }

  @override
  String configSaveOtherText(String names) {
    return 'Salvataggio anche di, senza effetto sulla matrice o sui risultati: $names.';
  }

  @override
  String get configSaveTitle => 'Salvare la configurazione?';

  @override
  String configSavedRevision(int revision, String warning) {
    return 'Configurazione salvata come revisione $revision.$warning';
  }

  @override
  String get configScoringStartedBody =>
      'Le impostazioni strutturali, le opzioni di disciplina e la tabella di atterraggio sono fisse. Le impostazioni di punteggio possono ancora cambiare; salvarle ricalcola tutti i risultati.';

  @override
  String get configScoringStartedTitle => 'Punteggio avviato';

  @override
  String get configStateAdminLockedDetail =>
      'La configurazione, i partecipanti e la matrice sono in sola lettura.';

  @override
  String get configStateAdminUnlockedDetail =>
      'La gara può essere amministrata.';

  @override
  String get configStateScoringClosedDetail =>
      'I partecipanti non possono inviare punteggi.';

  @override
  String get configStateScoringOpenDetail =>
      'I partecipanti possono inviare punteggi.';

  @override
  String get configSummaryOnly => 'Solo riepilogo';

  @override
  String configUpdatedRevision(int revision) {
    return 'La revisione $revision è stata salvata da un altro dispositivo. Questa pagina mostra ora la versione più recente. Le tue modifiche non salvate vengono mantenute; controllale prima di salvare di nuovo.';
  }

  @override
  String get configUpdatedText =>
      'Questo concorso è stato modificato da un altro dispositivo. Questa pagina mostra ora la versione più recente. Le tue modifiche non salvate vengono mantenute.';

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
    return 'Il sorteggio è già stato effettuato. $name verrà aggiunto alla gara. Posizionalo in un gruppo dalla pagina Matrice. È anche possibile effettuare un nuovo sorteggio.';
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
    return '$roleName è un ruolo non volante, quindi ${name}SMART_ARB_PH_2__ righe di punteggio$classCleared.';
  }

  @override
  String get contestParticipantsChangeRoleConfirm => 'Cambia ruolo';

  @override
  String get contestParticipantsChangeRoleDrawNote =>
      'Le loro posizioni nel sorteggio verranno rimosse al salvataggio e sarà necessario ripetere il sorteggio.';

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
      'Ogni partecipante viene salvato separatamente.';

  @override
  String get contestParticipantsFewPilots =>
      'Con meno di 3 piloti, usa 1 gruppo per turno.';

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
      'Ruolo, classe e team alimentano la matrice, quindi sono disattivati durante il blocco. L\'aggiunta e la rimozione delle persone sono anch\'esse disattivate.';

  @override
  String get contestParticipantsLockedTitle =>
      'La gestione è bloccata. Sblocca per modificare.';

  @override
  String get contestParticipantsMinPilots =>
      'Aggiungi almeno 2 piloti di punteggio prima del sorteggio.';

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
    return '$name non è in ogni turno';
  }

  @override
  String get contestParticipantsNotRemoved => 'Non rimossi';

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
    return '${options}SMART_ARB_PH_1__ attivi.';
  }

  @override
  String contestParticipantsPartialRemoved(int removed, int total) {
    return '$removed di $total rimossi';
  }

  @override
  String get contestParticipantsPlaceAllRounds => 'Posiziona in tutti i turni';

  @override
  String get contestParticipantsPlaceFromMatrix =>
      'Posizionali in quei turni dalla pagina Matrice.';

  @override
  String contestParticipantsPlacedEverywhere(String name) {
    return '$name è in ogni turno';
  }

  @override
  String contestParticipantsPlacedInRounds(
    String name,
    int count,
    String roundWord,
  ) {
    return '$name è stato aggiunto all\'ultimo gruppo che poteva accoglierlo in ${count}SMART_ARB_PH_2__.';
  }

  @override
  String get contestParticipantsReadOnlyText =>
      'Questo concorso è completato. I partecipanti non possono essere modificati.';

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
    return '${names}SMART_ARB_PH_1__ nel sorteggio e $hasHave nessun punteggio, quindi i loro posti sono stati rimossi. I gruppi non sono bilanciati per i piloti rimasti finché la matrice non viene disegnata di nuovo.';
  }

  @override
  String get contestParticipantsRedoDrawTitle =>
      'Il sorteggio deve essere rifatto';

  @override
  String contestParticipantsRedrawBody(String name) {
    return 'Non sono stati inseriti punteggi, quindi la matrice può essere generata di nuovo per includere $name in modo equo. Oppure mantieni la matrice così com\'è: $name verrà quindi aggiunto all\'ultimo gruppo di ogni round, nel rispetto delle dimensioni dei gruppi e della protezione dei team della gara.';
  }

  @override
  String get contestParticipantsRedrawDo => 'Ripeti il sorteggio';

  @override
  String get contestParticipantsRedrawKeep => 'Mantieni la matrice';

  @override
  String contestParticipantsRedrawTitle(String name) {
    return 'Ripetere il sorteggio della matrice con $name?';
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
    return '${names}SMART_ARB_PH_1__ nel sorteggio. Le loro posizioni in esso verranno rimosse anche, e sarà necessario ripetere il sorteggio.';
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
    return '${names}SMART_ARB_PH_1__ rimossi da questo concorso.';
  }

  @override
  String get contestParticipantsRetireNote =>
      'Per rimuovere un pilota con punteggi dai risultati, ritiralo in Punteggi.';

  @override
  String contestParticipantsRound(String number) {
    return 'Mancata $number';
  }

  @override
  String contestParticipantsRoundReason(int round, String reason) {
    return 'Turno $round: $reason.';
  }

  @override
  String contestParticipantsRounds(String numbers) {
    return 'Mancate $numbers';
  }

  @override
  String get contestParticipantsRowsLocked =>
      'Le righe sono bloccate fino al completamento.';

  @override
  String get contestParticipantsSaveChanges => 'Salva modifiche';

  @override
  String get contestParticipantsSaveDiscard => 'Scarta le modifiche';

  @override
  String contestParticipantsSavedSummary(int saved, int failed) {
    return '$saved salvati. $failed non salvati. I valori inseriti vengono mantenuti.';
  }

  @override
  String get contestParticipantsSavingProgress =>
      'Salvataggio dei partecipanti';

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
      'Mettili nell\'ultimo gruppo di ogni turno o posizionali dalla pagina Matrice. È anche possibile un nuovo sorteggio.';

  @override
  String contestParticipantsUnplacedTitle(String names, String isnt) {
    return '${names}SMART_ARB_PH_1__ non posizionati ancora';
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
    return '${rounds}SMART_ARB_PH_1__ hanno già segnato, quindi hanno ricevuto uno zero $where. Correggi i punteggi in Punteggi se necessario.';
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
  String get createContestLabel => 'Crea concorso';

  @override
  String get delistDialogBody =>
      'La rimozione dall\'elenco rimuove la pubblicazione dalla vista pubblica. Un amministratore di sistema approva o rifiuta la richiesta e puoi ritirarla mentre è in sospeso. Niente nel concorso diventa di sola lettura mentre una richiesta è in sospeso.';

  @override
  String get delistDialogConfirm => 'Richiedi rimozione dall\'elenco';

  @override
  String get delistDialogReasonLabel => 'Motivo (facoltativo)';

  @override
  String get delistDialogTitle => 'Richiedere la rimozione dall\'elenco?';

  @override
  String directoryCopyFailed(String name) {
    return 'Impossibile aggiungere $name dal directory. Riprova.';
  }

  @override
  String get discardRecoveryConfirm => 'Annulla inserimento e scarta';

  @override
  String get discardRecoveryFailed =>
      'Non è stato possibile richiedere l\'eliminazione. Aggiorna e riprova.';

  @override
  String get discardRecoveryMessage =>
      'Un\'iscrizione al punteggio non completata impedisce l\'eliminazione di questo punteggio. Annullare quell\'iscrizione ed eliminare il punteggio? Se il resto dell\'iscrizione arriverà in seguito, verrà registrato come un conflitto.';

  @override
  String get discardRecoveryQueued => 'Richiesta di scarto in coda.';

  @override
  String get discardRecoveryTitle => 'Inserimento del punteggio incompleto';

  @override
  String get discardedScoreWriteExplanation =>
      'Questa voce è arrivata dopo che il punteggio è stato scartato. Mantieni lo stato accettato per preservare lo scarto. Se è necessario un punteggio, inseriscilo nella pagina di valutazione.';

  @override
  String get drawCancelButton => 'Annulla disegno';

  @override
  String get drawCancelFailed =>
      'L\'annullamento non ha raggiunto il server. Il disegno è ancora in corso. Riprova con Annulla.';

  @override
  String get drawCancelled => 'Disegno annullato. Nulla è stato modificato.';

  @override
  String get drawCancelling => 'Annullamento…';

  @override
  String drawProgress(int percent, int seed, int seedCount) {
    return 'Disegno della matrice: $percent% (seed $seed di $seedCount)';
  }

  @override
  String get drawProgressStarting => 'Avvio del disegno…';

  @override
  String get drawRunningNote =>
      'Puoi annullare il disegno. Nulla cambia finché non termina.';

  @override
  String get exportContestButton => 'Esporta…';

  @override
  String get exportDialogDescription =>
      'Salva l\'intero concorso in un file .rcsoar, per assistenza o come backup. Nessun dato viene inviato altrove.';

  @override
  String exportDialogTitle(String name) {
    return 'Esporta $name';
  }

  @override
  String get exportFailed => 'Il concorso non può essere esportato.';

  @override
  String exportFailedWithReason(String reason) {
    return 'Il concorso non può essere esportato. $reason';
  }

  @override
  String exportFileSaveFailed(String reason) {
    return 'Il concorso non può essere salvato in un file. $reason';
  }

  @override
  String get exportForSupportSubtitle =>
      'Per individuare un problema. Il file conserva gli indirizzi e-mail e tutti gli altri dati del concorso e include il registro dell\'app e i dettagli di questa installazione.';

  @override
  String get exportForSupportTitle => 'Esporta per l\'assistenza';

  @override
  String get exportNotice =>
      'Il file non è crittografato. Chiunque lo possiede può leggere il concorso. Inviarlo solo a persone di cui ti fidi.';

  @override
  String get exportRedactionSubtitle =>
      'Disattiva questa opzione per un backup completo. Nomi, club e punteggi vengono comunque conservati.';

  @override
  String get exportRedactionTitle => 'Rimuovi gli indirizzi e-mail';

  @override
  String get exportSaveButton => 'Salva file…';

  @override
  String exportSaved(String name) {
    return 'Salvato $name';
  }

  @override
  String get fileOperationRetryHint => 'Scegli un\'altra posizione e riprova.';

  @override
  String get importButton => 'Importa concorso…';

  @override
  String get importConfirmButton => 'Importa';

  @override
  String importDialogTitle(String name) {
    return 'Importa $name';
  }

  @override
  String get importDoneEditable => 'Importato come copia modificabile.';

  @override
  String get importDoneInspection =>
      'Importato come copia locale. Non viene sincronizzato.';

  @override
  String importFailed(String reason) {
    return 'Il concorso non è stato importato. $reason';
  }

  @override
  String importFileRefused(String name, String reason) {
    return '$name non può essere importato. $reason';
  }

  @override
  String get importModeEditableNotice =>
      'Di proprietà dell\'account in uso, come un concorso creato qui. L\'installazione originale potrebbe ancora eseguire il concorso fino a quando non viene spostato qui, e la sincronizzazione può essere rifiutata fino ad allora.';

  @override
  String get importModeEditableTitle => 'Importa come copia modificabile';

  @override
  String get importModeInspectionNotice =>
      'Conservato solo su questo computer. Nulla di ciò che fai con esso viene inviato al servizio, indipendentemente da chi è acceduto.';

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
      other: '$rounds round',
      one: '1 round',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores punteggi',
      one: '1 punteggio',
    );
    return 'Esportato $exportedAt. $_temp0, $_temp1, $_temp2. Gli indirizzi e-mail sono inclusi.';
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
      other: '$rounds round',
      one: '1 round',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores punteggi',
      one: '1 punteggio',
    );
    return 'Esportato $exportedAt da $source. $_temp0, $_temp1, $_temp2. Gli indirizzi e-mail sono inclusi.';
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
      other: '$rounds round',
      one: '1 round',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores punteggi',
      one: '1 punteggio',
    );
    return 'Esportato $exportedAt. $_temp0, $_temp1, $_temp2. Gli indirizzi e-mail sono stati rimossi.';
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
      other: '$rounds round',
      one: '1 round',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores punteggi',
      one: '1 punteggio',
    );
    return 'Esportato $exportedAt da $source. $_temp0, $_temp1, $_temp2. Gli indirizzi e-mail sono stati rimossi.';
  }

  @override
  String get importedChipLabel => 'Importato da GliderScore';

  @override
  String importedChipTooltip(String date) {
    return 'Importato da GliderScore il $date';
  }

  @override
  String get importedContestNoteBody =>
      'Il sorteggio, i punteggi, i re-voli e i ritiri sono come li teneva GliderScore quando il file è stato creato. L\'importazione della competizione li sostituirà.';

  @override
  String get importedContestNoteNoLanes =>
      'GliderScore non ha usato corsie, quindi nessuna è impostata.';

  @override
  String importedContestNoteTitle(String date) {
    return 'Importato da GliderScore il $date';
  }

  @override
  String get inspectionChipLabel => 'Copia importata, non sincronizzata';

  @override
  String get inspectionNotice =>
      'Questo concorso è stato importato per ispezione. Rimane su questo computer: nulla al suo interno viene inviato al servizio, indipendentemente da chi è acceduto.';

  @override
  String get invitationsCopyFailed => 'Il link non poteva essere copiato.';

  @override
  String invitationsCoverage(int have, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total piloti hanno',
      one: '1 pilota ha',
    );
    return '$have di $_temp0 un codice QR. L\'invio crea il resto e invia un\'e-mail ai piloti che hanno un indirizzo.';
  }

  @override
  String invitationsCoverageAll(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Tutti gli $total piloti hanno',
      one: 'Il pilota ha',
    );
    return '$_temp0 un codice QR. Stampa le carte dei piloti per distribuirle, oppure invia di nuovo per inviare di nuovo il link via e-mail.';
  }

  @override
  String get invitationsLinkCopied => 'Link copiato.';

  @override
  String get invitationsLoadFailed =>
      'Le invitazioni non sono state caricate. Controlla la connessione e riprova.';

  @override
  String get invitationsLoading => 'Caricamento delle invitazioni…';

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
      'Questo pilota non ha ancora un invito. Invialo prima.';

  @override
  String get invitationsNoPilots =>
      'Aggiungi piloti alla gara per inviare le invitazioni.';

  @override
  String get invitationsNotReady => 'Gli inviti sono ancora in caricamento.';

  @override
  String get invitationsOffline =>
      'Sei offline, quindi gli inviti non possono essere inviati ora.';

  @override
  String get invitationsOnlyPilots => 'Solo i piloti ricevono inviti.';

  @override
  String get invitationsOpenCards => 'Apri carte piloti';

  @override
  String get invitationsResultClose => 'Chiudi';

  @override
  String get invitationsResultLead =>
      'I link e i codici QR sono pronti. Copia i link di questi piloti o stampa le loro carte per consegnarli.';

  @override
  String get invitationsResultLimit =>
      'Raggiunto il limite orario di email. Riprova più tardi';

  @override
  String get invitationsResultNoAddress => 'Nessun indirizzo email in archivio';

  @override
  String get invitationsResultNotSent => 'Email non inviata';

  @override
  String get invitationsResultServiceDown =>
      'L\'email non poteva essere inviata in questo momento, quindi nessuno ha ricevuto un\'email. I link e i codici QR sono pronti: copiali o stampa le carte, oppure riprova più tardi.';

  @override
  String get invitationsResultTitle =>
      'Alcuni piloti non hanno ricevuto un\'email';

  @override
  String get invitationsResultUnknown => 'Potrebbe o non essere stata inviata';

  @override
  String invitationsResultUnnamed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piloti i cui nomi non potevano essere caricati',
      one: '1 pilota il cui nome non poteva essere caricato',
    );
    return '$_temp0';
  }

  @override
  String get invitationsSectionTitle => 'Invitazioni piloti';

  @override
  String get invitationsSelectOne => 'Seleziona un pilota per copiare un link.';

  @override
  String get invitationsSelectPilots =>
      'Seleziona i piloti a cui inviare gli inviti.';

  @override
  String invitationsSendAgainNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count di questi piloti hanno già ricevuto un\'email e ne riceveranno un\'altra.',
      one: '1 di questi piloti ha già ricevuto un\'email e ne riceverà un\'altra.',
    );
    return '$_temp0';
  }

  @override
  String get invitationsSendEmailNote =>
      'I piloti con un indirizzo email in archivio ricevono il loro link dall\'indirizzo di notifica. Le risposte a quell\'indirizzo non vengono lette. Il link e il codice QR funzionano indipendentemente da ciò che accade con l\'email.';

  @override
  String get invitationsSendFailedSnack =>
      'Gli inviti non potevano essere creati. Nulla è stato inviato. Riprova.';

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
      'Gli inviti sono stati creati, ma non potevano essere ricaricati. Ricarica la pagina per visualizzarli.';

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
      other: '$emailed piloti hanno ricevuto un\'email.',
      one: '1 pilota ha ricevuto un\'email.',
      zero: 'Nessuno ha ricevuto un\'email.',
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
    return '$_temp0. $emailed confermati via email, $unknown non confermati: potrebbero o non aver ricevuto un\'email, quindi controlla prima di inviare di nuovo.';
  }

  @override
  String get invitationsServerUnreachable =>
      'Il server non è raggiungibile, quindi gli inviti non possono essere inviati ora.';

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
  String get landingEditorUnitLabel => 'Significato delle chiavi';

  @override
  String get landingHelp => 'Guida';

  @override
  String get landingOfflineNote =>
      'I concorsi offline rimangono su questo dispositivo a meno che non li pubblichi o non accedi per abilitare la sincronizzazione.';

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
  String get landingPickerCurrent => 'Attuale';

  @override
  String get landingPickerNote =>
      'Qualsiasi tabella funziona per qualsiasi disciplina. Verifica che l\'unità corrisponda a come misurano i tuoi giudici.';

  @override
  String get landingPickerPreview => 'Anteprima';

  @override
  String get landingPickerProfileDefault => 'Predefinito del profilo';

  @override
  String get landingPickerTitle => 'Scegli una tabella di atterraggio';

  @override
  String get landingPickerUse => 'Usa questa tabella';

  @override
  String get landingPublicSite => 'Sito pubblico del concorso';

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
      'Gestisci e valuta i concorsi di planata per ali da competizione.';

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
    return '$reason Una tabella non cambia mai; crea una copia per crearne una diversa.';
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
  String get lifecycleCompleted => 'Completato';

  @override
  String get lifecycleConfiguring => 'In configurazione';

  @override
  String get lifecycleCreated => 'Creato';

  @override
  String get lifecycleReady => 'Pronto';

  @override
  String get lifecycleRunning => 'In corso';

  @override
  String get localeDe => 'Tedesco';

  @override
  String get localeDescription =>
      'Imposta la lingua e il modo in cui date e numeri vengono scritti per te. Questa impostazione segue il tuo account.';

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
      'La lingua non può essere salvata. Rimarrà attiva fino alla chiusura dell\'app.';

  @override
  String get matrixActionLocked =>
      'L\'amministrazione è bloccata. Sblocca la gara per aggiungere o ridisegnare i round.';

  @override
  String get matrixActionNotEditable =>
      'I round possono essere aggiunti o ridisegnati dal primo disegno fino al completamento della gara.';

  @override
  String get matrixActionReload => 'Ricarica la gara prima della generazione.';

  @override
  String get matrixAddAction => 'Aggiungi round';

  @override
  String get matrixAddActionBusy => 'Aggiunta dei round…';

  @override
  String get matrixAddConfirmTitle => 'Aggiungere round?';

  @override
  String matrixAddIntro(int last) {
    return 'I nuovi round continuano dopo il round $last. I piloti che si sono già incontrati vengono tenuti separati come nel primo disegno e il riepilogo di equità conta ogni round. I piloti ritirati non vengono disegnati.';
  }

  @override
  String get matrixAddRoundsButton => 'Aggiungi round';

  @override
  String matrixAddRoundsNote(String span) {
    return 'Disegna $span.';
  }

  @override
  String get matrixAddTitle => 'Aggiungi round';

  @override
  String get matrixAdditionalChosenHelp =>
      'Aggiunge una colonna per ogni elemento selezionato';

  @override
  String get matrixAdditionalDefaultHelp =>
      'Colonne Club, ID FAI e ID Nazionale';

  @override
  String get matrixAdditionalInfo => 'Informazioni aggiuntive pilota';

  @override
  String get matrixAdditionalKept =>
      'Mantenute come impostate. Verranno applicate di nuovo quando la modalità compatta è disattivata.';

  @override
  String get matrixAdditionalUnavailable =>
      'Non disponibile in modalità compatta';

  @override
  String get matrixAdvancedSaveFailed =>
      'La scelta della sezione non può essere salvata. Rimarrà attiva fino alla chiusura dell\'app.';

  @override
  String get matrixAdvancedSubtitle =>
      'Seed casuale, tentativi per round, numero di seed';

  @override
  String get matrixAdvancedTitle => 'Avanzate';

  @override
  String get matrixAllTeams => 'Tutte le squadre';

  @override
  String get matrixAttemptsHelp =>
      'Gruppi che il server prova per ogni manche. Più tentativi possono migliorare l\'equità.';

  @override
  String get matrixAttemptsLabel => 'Tentativi per manche';

  @override
  String get matrixBackToBackLabel => 'Voli consecutivi';

  @override
  String get matrixBackToBackOffNote =>
      'Nessun pilota vola nell\'ultimo gruppo di una manche e nel primo gruppo della successiva.';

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
  String get matrixCompactHelp => 'Due colonne per pagina, testo 9 pt';

  @override
  String get matrixCompactMode => 'Modalità compatta';

  @override
  String get matrixConfigChangedBanner =>
      'Configurazione modificata dopo questo sorteggio';

  @override
  String get matrixConfigFromTitle => 'Dalla configurazione della gara';

  @override
  String get matrixConfigReadOnlyNote =>
      'Sola lettura qui. Modificali in Configurazione.';

  @override
  String get matrixConfigRevisionLabel => 'Revisione della configurazione';

  @override
  String get matrixConfirmAddNote =>
      'Le manche possono essere aggiunte di nuovo in seguito. Le nuove manche possono essere ridisegnate finché non hanno punteggi.';

  @override
  String matrixConfirmAdds(String span) {
    return 'Aggiunge $span';
  }

  @override
  String get matrixConfirmCancel => 'Annulla';

  @override
  String matrixConfirmConfiguration(String revision) {
    return 'Revisione configurazione $revision';
  }

  @override
  String matrixConfirmGroups(int groups, String sizes) {
    return '$groups gruppi per manche ($sizes piloti)';
  }

  @override
  String matrixConfirmPilots(int count) {
    return '$count piloti in gara';
  }

  @override
  String get matrixConfirmRedrawNote =>
      'Le manche sostituite non possono essere ripristinate. Le manche con punteggi non vengono modificate.';

  @override
  String matrixConfirmReplaces(String span) {
    return 'Ridisegna $span';
  }

  @override
  String matrixConfirmRevision(int revision) {
    return 'Revisione attuale della matrice $revision';
  }

  @override
  String get matrixConflictFirstBody =>
      'Una matrice è già stata generata per questa gara, oppure la gara non può più essere generata. Ricarica per vedere lo stato attuale. I tuoi valori rimarranno fino al ricaricamento.';

  @override
  String get matrixConflictTitle => 'Questa gara è stata modificata sul server';

  @override
  String get matrixContinued => ' (continuato)';

  @override
  String get matrixCopySeedTooltip => 'Copia il seme casuale';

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
  String get matrixDrawAction => 'Sorteggia matrice';

  @override
  String get matrixDrawActionBusy => 'Sorteggio matrice…';

  @override
  String get matrixDrawConfirmAction => 'Sorteggia matrice';

  @override
  String matrixDrawConfirmGroups(int groups, String sizes) {
    return '$groups gruppi per manche ($sizes piloti)';
  }

  @override
  String get matrixDrawConfirmNumbers =>
      'I numeri dei piloti della gara vengono assegnati da questo sorteggio.';

  @override
  String matrixDrawConfirmRounds(int count, String rounds) {
    return '${count}SMART_ARB_PH_1__';
  }

  @override
  String get matrixDrawConfirmRoundsWord => 'manche';

  @override
  String get matrixDrawConfirmSeededRounds => 'manche preliminari predefinite';

  @override
  String get matrixDrawConfirmTitle => 'Sorteggiare la matrice?';

  @override
  String get matrixDrawConfirmWarning =>
      'La matrice non può essere annullata. Le manche non punteggiate possono essere risorteggiate in seguito.';

  @override
  String get matrixDrawDetails => 'Dettagli della generazione';

  @override
  String get matrixDrawFirstTitle => 'Genera la prima matrice';

  @override
  String get matrixDrawn => 'Matrice generata.';

  @override
  String matrixDriftBanner(String differences) {
    return '$differences La matrice non è cambiata. Ridisegna le manche senza punteggio per applicare queste modifiche; le manche con punteggio mantengono il loro disegno.';
  }

  @override
  String matrixDriftBannerBlocked(String differences, String reason) {
    return '$differences La matrice non è cambiata. $reason';
  }

  @override
  String matrixDropSemantics(int dropNumber) {
    return 'Lo scarto $dropNumber inizia dopo questo round';
  }

  @override
  String matrixDropTooltip(int dropNumber) {
    return 'Scarto $dropNumber: il punteggio del round più basso viene scartato una volta completato questo round';
  }

  @override
  String get matrixEdited => 'Modificato';

  @override
  String get matrixErrorsKept =>
      'I tuoi valori sono stati mantenuti. Nulla è stato generato.';

  @override
  String get matrixExactlyOnce =>
      'Ogni pilota di scoring appare esattamente una volta in questa manche';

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
    return 'Correggi $count campo$plural prima della generazione';
  }

  @override
  String matrixGridCellSemantics(int round, String group, int count) {
    return 'Round $round, gruppo $group, $count piloti';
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
    return 'Minimo $min gruppi. La protezione di squadra mantiene i compagni separati e la squadra più numerosa$team ha $min piloti in gara.';
  }

  @override
  String matrixGroupPilots(int count, String plural) {
    return '$count pilot$plural';
  }

  @override
  String matrixGroupRow(String label) {
    return 'Gruppo $label';
  }

  @override
  String matrixGroupSeeded(int rounds) {
    return 'Man on Man con seeding: solo i $rounds turni preliminari vengono estratti ora. I turni con seeding vengono estratti in seguito dai risultati preliminari.';
  }

  @override
  String matrixGroupSize(int size, String word) {
    return '${size}SMART_ARB_PH_1__';
  }

  @override
  String get matrixGroupSizesEnter =>
      'Inserisci i gruppi per turno per vedere le dimensioni dei gruppi.';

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
    return 'Gruppi per round: $error';
  }

  @override
  String matrixGroupsFromRound(int round) {
    return 'Dal round $round della matrice corrente.';
  }

  @override
  String get matrixGroupsLabel => 'Gruppi per round';

  @override
  String matrixGroupsText(int count) {
    return '$count gruppi per round';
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
  String get matrixLaneNoneNote => 'Ai piloti non vengono assegnate corsie.';

  @override
  String get matrixLaneRandom => 'Casuale';

  @override
  String get matrixLaneRandomNote =>
      'Ogni pilota ottiene una corsia in ogni gruppo.';

  @override
  String get matrixLaneUniformityLabel => 'Uniformità delle corsie';

  @override
  String get matrixLaneUniformitySub =>
      'distribuzione dell\'uso delle corsie, più basso è più uniforme; le corsie sono casuali all\'interno di ogni gruppo';

  @override
  String matrixLiveMatches(int count) {
    return '$count piloti corrispondono.';
  }

  @override
  String get matrixLiveNoMatches => 'Nessun pilota corrispondente.';

  @override
  String matrixLiveSelected(String name, int rounds) {
    return '$name evidenziato in $rounds round. Pannello avversari aperto.';
  }

  @override
  String matrixLiveTeamFilter(String name, int count) {
    return 'Mostrando solo $name: $count piloti in ogni round.';
  }

  @override
  String get matrixLoadFailed => 'Impossibile caricare la matrice.';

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
    return 'Il pilota vola già in questo gruppo nella manche $round.';
  }

  @override
  String get matrixMoveBlockCurrent =>
      'Il pilota vola attualmente in questo gruppo.';

  @override
  String get matrixMoveBlockGroupLocked =>
      'Questo gruppo è bloccato. Sblocca prima il gruppo.';

  @override
  String get matrixMoveBlockRoundLocked =>
      'Questa manche è bloccata. Sblocca prima la manche.';

  @override
  String get matrixMoveBlockTeam =>
      'La protezione di squadra è attiva e un compagno di squadra vola in questo gruppo.';

  @override
  String get matrixMoveCancel => 'Annulla';

  @override
  String get matrixMoveChanged =>
      'La matrice o la gara è cambiata da quando questa pagina è stata caricata. Niente è stato spostato. Ricarica per vedere la matrice attuale.';

  @override
  String get matrixMoveChecking => 'Verifica dei punteggi…';

  @override
  String get matrixMoveConfirm => 'Sposta pilota';

  @override
  String get matrixMoveConfirmDiscard => 'Scarta punteggio e sposta';

  @override
  String matrixMoveFrom(int round, String group) {
    return 'Attualmente in gara nella round $round, gruppo $group.';
  }

  @override
  String matrixMoveFromLane(int round, String group, int lane) {
    return 'Attualmente in gara nella round $round, gruppo $group, corsia $lane.';
  }

  @override
  String get matrixMoveGroupHeading => 'Sposta nel gruppo';

  @override
  String matrixMoveGroupLabel(String group) {
    return 'Gruppo $group';
  }

  @override
  String get matrixMoveGroupRequired =>
      'Seleziona un gruppo per spostare il pilota.';

  @override
  String get matrixMoveLane => 'Corsia';

  @override
  String matrixMoveLaneFree(int lane) {
    return 'Corsia $lane';
  }

  @override
  String get matrixMoveLaneRequired => 'Seleziona una corsia.';

  @override
  String matrixMoveLaneTaken(int lane, String name) {
    return 'Corsia $lane, occupata da $name';
  }

  @override
  String get matrixMoveLocked =>
      'La gestione è bloccata. Sblocca la gara per spostare un pilota.';

  @override
  String get matrixMoveMenu => 'Sposta';

  @override
  String get matrixMoveNetwork =>
      'Soar Score non riesce a raggiungere il server. Niente è stato spostato. Riprova.';

  @override
  String get matrixMoveNotEditable =>
      'I piloti possono essere spostati dopo il primo sorteggio e fino al completamento della gara.';

  @override
  String get matrixMoveNotIdeal => 'Non ideale';

  @override
  String get matrixMoveReasonHasScores =>
      'I piloti in questo gruppo hanno già dei punteggi.';

  @override
  String get matrixMoveReasonHelp =>
      'Obbligatorio. Conservato con lo spostamento nella cronologia.';

  @override
  String get matrixMoveReasonLabel => 'Motivo';

  @override
  String get matrixMoveReasonRequired => 'Inserisci un motivo.';

  @override
  String get matrixMoveReasonRoundCompleted =>
      'Questa manche sembra essere completata.';

  @override
  String get matrixMoveReasonTeammate =>
      'Un compagno di squadra vola in questo gruppo.';

  @override
  String get matrixMoveRecommended => 'Consigliato';

  @override
  String get matrixMoveReload => 'Ricarica';

  @override
  String get matrixMoveRound => 'Round';

  @override
  String matrixMoveRoundOption(int round) {
    return 'Round $round';
  }

  @override
  String get matrixMoveScoredWarning =>
      'Questo volo ha un punteggio. Spostando il pilota, il punteggio verrà scartato: rimarrà nella cronologia come reset e non verrà più conteggiato. Questo non è il metodo standard per correggere un volo, quindi verifica di voler procedere prima di continuare.';

  @override
  String matrixMoveScoresFailed(String error) {
    return 'Non è stato possibile verificare i punteggi, quindi il pilota non è stato spostato. $error';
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
  String get matrixMoveWorking => 'Spostamento in corso…';

  @override
  String get matrixMovedHeading => 'Spostamenti';

  @override
  String get matrixMovedLabel => 'Spostato';

  @override
  String matrixMovedLine(int round, String reason) {
    return 'Manche $round: $reason';
  }

  @override
  String get matrixNationalId => 'ID Nazionale';

  @override
  String get matrixNeedsAttention => 'Richiede attenzione';

  @override
  String get matrixNetworkFirstBody =>
      'La matrice non è stata generata e la pagina non è cambiata. I tuoi valori sono stati mantenuti.';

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
      'Nessuna matrice di volo è stata generata per questa gara. Genera la prima matrice qui; in seguito puoi aggiungere round e rigenerare i round senza punteggi.';

  @override
  String get matrixNoMatrixTitle => 'Nessuna matrice ancora generata';

  @override
  String matrixNoPilotMatches(String query) {
    return 'Nessun pilota corrisponde a “$query”';
  }

  @override
  String get matrixNoTeam => 'Nessuna squadra';

  @override
  String matrixNonFlyingExcluded(int count, String plural) {
    return '$count partecipante$plural non in volo escluso.';
  }

  @override
  String matrixNoteEdited(int configured) {
    return 'Differisce dal valore suggerito ($configured). La modifica qui non cambia la configurazione della gara.';
  }

  @override
  String matrixNoteFrom(String source, String text) {
    return 'Da $source: $text';
  }

  @override
  String get matrixNoteNoValue =>
      'La configurazione della gara non ha un valore. Inseriscilo qui o impostalo in Configurazione.';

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
      'Incontri più frequenti in primo luogo. Le ripetizioni sono marcate.';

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
  String get matrixPilotsInDrawLabel => 'Piloti nel sorteggio';

  @override
  String matrixPilotsInDrawValue(int count, String plural) {
    return '$count pilota$plural di scoring';
  }

  @override
  String matrixPilotsMatch(int count, String plural, String es) {
    return '$count pilota$plural corrispondenza$es';
  }

  @override
  String matrixPilotsOnce(int count) {
    return '$count piloti, ciascuno una volta';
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
  String get matrixReasonHint => 'Conservato nella cronologia della matrice';

  @override
  String get matrixReasonLabel => 'Motivo (facoltativo)';

  @override
  String get matrixRedrawAction => 'Ridisegna round';

  @override
  String get matrixRedrawActionBusy => 'Ridisegno dei round…';

  @override
  String get matrixRedrawAllScored =>
      'Ogni round ha un punteggio, quindi non c\'è nulla da ridisegnare.';

  @override
  String get matrixRedrawButton => 'Ridisegna i round senza punteggio';

  @override
  String get matrixRedrawConfirmTitle => 'Ridisegnare i round senza punteggio?';

  @override
  String matrixRedrawGroupLocked(int round) {
    return 'Un gruppo del round $round è bloccato. Sbloccalo prima di ridisegnare.';
  }

  @override
  String matrixRedrawIntro(String span) {
    return 'Sostituisce $span senza punteggio. I round precedenti restano come sono e contano per chi ha incontrato chi. I piloti ritirati non vengono disegnati. Ogni ridisegno usa un nuovo seed casuale a meno che tu non ne imposti uno in Avanzate.';
  }

  @override
  String matrixRedrawRoundLocked(int round) {
    return 'Il round $round è bloccato. Sbloccalo prima di ridisegnare.';
  }

  @override
  String matrixRedrawRoundsNote(String span) {
    return 'Disegna $span al posto dei round senza punteggio.';
  }

  @override
  String matrixRedrawRoundsRemoved(String span, String removed) {
    return 'Disegna $span. $removed verranno rimossi.';
  }

  @override
  String get matrixRedrawTitle => 'Ridisegna i round senza punteggio';

  @override
  String get matrixReload => 'Ricarica';

  @override
  String get matrixReset => 'Ripristina';

  @override
  String matrixResetTo(String value) {
    return 'Ripristina a $value';
  }

  @override
  String matrixRoundLabel(int round) {
    return 'Manche $round';
  }

  @override
  String matrixRoundLabelNotDrawn(int round) {
    return 'Manche $round · non estratta';
  }

  @override
  String get matrixRoundLocked => 'Round bloccato';

  @override
  String matrixRoundRow(int ordinal) {
    return 'Giro $ordinal';
  }

  @override
  String matrixRoundSpan(int count, int first, int last) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'manche $first a $last',
      one: 'manche $first',
    );
    return '$_temp0';
  }

  @override
  String matrixRoundTitle(int round) {
    return 'Round $round';
  }

  @override
  String get matrixRoundsAdded => 'Manche aggiunte.';

  @override
  String get matrixRoundsConflict =>
      'La matrice è stata modificata sul server. Ricarica per vedere lo stato attuale. I tuoi valori restano finché non ricarichi.';

  @override
  String get matrixRoundsLabel => 'Numero di round';

  @override
  String get matrixRoundsNetworkFailure =>
      'La matrice non è stata modificata e la pagina non è cambiata. I tuoi valori sono conservati.';

  @override
  String get matrixRoundsRedrawn => 'Manche ridisegnate.';

  @override
  String get matrixRoundsRejected => 'Il server non ha modificato la matrice';

  @override
  String matrixRoundsText(int count) {
    return '$count round';
  }

  @override
  String get matrixRoundsToAdd => 'Round da aggiungere';

  @override
  String get matrixRoundsToDraw => 'Round da disegnare';

  @override
  String get matrixRowHighlighted => ', evidenziato';

  @override
  String matrixRowLane(int lane) {
    return ', corsia $lane';
  }

  @override
  String matrixRowLaneShort(int lane) {
    return 'L$lane';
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
    return ', round $round, gruppo $group';
  }

  @override
  String get matrixSeedCopied => 'Seed casuale copiato.';

  @override
  String get matrixSeedCountHelp =>
      'Avvii indipendenti eseguiti dal server. Viene mantenuto il risultato più equo.';

  @override
  String get matrixSeedCountLabel => 'Numero di semi';

  @override
  String get matrixSeedHelp =>
      'Lo stesso seme e le stesse impostazioni producono la stessa matrice. Lascia vuoto e il server ne sceglierà uno.';

  @override
  String get matrixSeedHint => 'Scegline uno per me';

  @override
  String get matrixSeedLabel => 'Seme casuale';

  @override
  String get matrixSeededOneRound =>
      'Le manche seeded vengono disegnate una alla volta.';

  @override
  String matrixSeededPrelimNote(int count) {
    return 'Solo le $count manche preliminari vengono sorteggiate ora.';
  }

  @override
  String get matrixSeededRoundsLabel => 'Manche preliminari con sorteggio';

  @override
  String matrixSeededRoundsText(int count) {
    return '$count round preliminari con seeding';
  }

  @override
  String matrixSeededStatusDone(int rounds) {
    return 'Seeded Man on Man: $rounds manche preliminari, tutte con punteggio. Una manche seeded richiede anche punteggi ufficiali e classifiche attuali; il server lo verifica quando disegni.';
  }

  @override
  String matrixSeededStatusWaiting(int rounds, int missing) {
    return 'Seeded Man on Man: $rounds manche preliminari, $missing voli hanno ancora bisogno di un punteggio. Una manche seeded può essere disegnata una volta che sono ufficiali.';
  }

  @override
  String get matrixSelectAgain =>
      'Seleziona di nuovo il pilota o premi Esc per cancellare.';

  @override
  String get matrixServerPrefix => 'Server: ';

  @override
  String get matrixServerRejected => 'Il server ha rifiutato la generazione';

  @override
  String get matrixShowAllDrawn => 'Mostra tutte le manche estratte';

  @override
  String get matrixShowAllRounds => 'Mostra tutti i giri';

  @override
  String get matrixShowSummary => 'Mostra riepilogo';

  @override
  String get matrixSourceConfiguration => 'configurazione della gara';

  @override
  String get matrixSourceWizard => 'la procedura guidata Nuova gara';

  @override
  String get matrixSummarySaveFailed =>
      'La scelta del riepilogo non può essere salvata. Rimane attiva fino alla chiusura dell\'app.';

  @override
  String matrixTableLabel(int page) {
    return 'Pagina $page';
  }

  @override
  String matrixTableLabelColumn(int page, int column) {
    return 'Pagina $page, colonna $column';
  }

  @override
  String matrixTeamFilterLabel(String name) {
    return 'Squadra: $name';
  }

  @override
  String get matrixTeamProtectionNote =>
      'I compagni di squadra non volano mai nello stesso gruppo.';

  @override
  String get matrixTeamProtectionSeededOffNote =>
      'Disattivo perché l\'ordine predefinito è attivo.';

  @override
  String get matrixTeamsOutlinedNote =>
      'Le squadre 13 e successive utilizzano marcatori delineati. Le loro lettere restano uniche.';

  @override
  String get matrixTryAgain => 'Riprova';

  @override
  String get matrixUnavailableBody =>
      'Soar Score non riesce a raggiungere il server, quindi la matrice non può essere visualizzata. Niente in questa gara è cambiato.';

  @override
  String get matrixUnavailableTitle => 'Matrice non disponibile';

  @override
  String get matrixUnmetLabel => 'Avversari non incontrati';

  @override
  String get matrixUnmetSub => 'coppie che non si incontrano mai';

  @override
  String get matrixValueOff => 'Disattivo';

  @override
  String get matrixValueOn => 'Attivo';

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
      'Un pilota senza modello va bene. Aggiungi modelli in qualsiasi momento.';

  @override
  String modelsDetailContestId(String value) {
    return 'Gara $value';
  }

  @override
  String modelsDetailModelId(String value) {
    return 'ID $value';
  }

  @override
  String get modelsDialogEmpty =>
      'Nessun modello presente. La gara può procedere senza di essi.';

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
    return 'Modifica modelli per $name';
  }

  @override
  String get modelsFieldContestId => 'Identificativo gara';

  @override
  String get modelsFieldContestIdHelper =>
      'Applicato da te per questa gara, ad esempio un numero di serie';

  @override
  String get modelsFieldManufacturer => 'Produttore';

  @override
  String get modelsFieldModelId => 'ID modello';

  @override
  String get modelsFieldModelIdHelper =>
      'La marcatura applicata dal pilota sul modello';

  @override
  String get modelsFieldName => 'Nome modello *';

  @override
  String get modelsFormCancel => 'Annulla';

  @override
  String get modelsNameRequired => 'Inserisci un nome per il modello.';

  @override
  String get modelsPickHint => 'Oppure digita un nuovo modello qui sotto';

  @override
  String get modelsPickLabel => 'Seleziona uno dei loro modelli';

  @override
  String get modelsProfileRetry => 'Riprova';

  @override
  String get modelsProfileUnavailable =>
      'Impossibile caricare i modelli salvati. Puoi comunque digitare un modello.';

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
      'I pannelli che nascondi o minimizzi, come il riepilogo della matrice, rimarranno in questo stato su questo dispositivo per il tuo account, in ogni concorso.';

  @override
  String get panelsHeading => 'Pannelli';

  @override
  String get panelsResetButton => 'Ripristina i pannelli ai valori predefiniti';

  @override
  String get panelsResetDone =>
      'I pannelli sono stati ripristinati ai valori predefiniti.';

  @override
  String get panelsResetSaveFailed =>
      'Il ripristino non può essere salvato. Rimarrà attivo fino alla chiusura dell\'app.';

  @override
  String get participantActionCopy => 'Copia URL dell\'invito';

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
  String get participantClassNotScored => 'Non punteggiato';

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
  String get participantDiscardAndLeave => 'Scarta e esci';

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
      'Torna alla configurazione del concorso';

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
      'Chiudendo l\'app perderai le modifiche non salvate a questo partecipante.';

  @override
  String get participantEditorDiscardTitle => 'Scartare le modifiche?';

  @override
  String participantEditorDuplicateAdds(String name) {
    return 'Aggiunge $name a questo concorso. Niente di nuovo viene creato e quello che hai digitato qui non viene salvato.';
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
      'Serve una decisione. Niente è stato salvato.';

  @override
  String participantEditorDuplicateNote(String name) {
    return 'Due partecipanti non possono condividere un\'email. Torna indietro e inseriscine una diversa per $name.';
  }

  @override
  String participantEditorDuplicateOpens(String name) {
    return 'Apre $name. Niente di nuovo viene creato e quello che hai digitato qui non viene salvato.';
  }

  @override
  String get participantEditorDuplicateTitle =>
      'Esiste già qualcuno con questa email';

  @override
  String participantEditorEmailPrefix(String letter) {
    return 'Email nascosta, inizia con $letter';
  }

  @override
  String get participantEditorKeepClubLocation =>
      'Mantieni club e posizione per il prossimo partecipante';

  @override
  String get participantEditorKeepClubLocationSub =>
      'Usato da Salva e aggiungi un altro, in modo che una riga di piloti di un club ne abbia bisogno una sola volta.';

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
      'Scegli il valore da mantenere per ogni campo che differisce. I campi che hai modificato partono dalla tua versione; i campi modificati solo da loro partono dalla loro.';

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
      'Niente è stato salvato e le tue voci sono conservate, quindi è sicuro riprovare.';

  @override
  String get participantEditorSaveFailedTitle => 'Impossibile salvare';

  @override
  String get participantEditorSaveFailedTry => 'Riprova';

  @override
  String get participantEditorSaving => 'Salvataggio…';

  @override
  String participantEditorStaleBody(String fields, String verb) {
    return '${fields}SMART_ARB_PH_1__ modificati altrove. Niente è stato salvato e le tue modifiche sono conservate.';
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
  String get participantEditorUseExisting => 'Usa il partecipante esistente';

  @override
  String get participantEditorWas => 'è stato';

  @override
  String get participantEditorWere => 'sono stati';

  @override
  String get participantEmailHas => 'Ha email';

  @override
  String get participantEmailHasExplanation => 'Email nel profilo';

  @override
  String get participantEmailNone => 'Nessuna';

  @override
  String get participantEmailNoneExplanation => 'Nessuna email nel profilo';

  @override
  String get participantEmailPrivate => 'Privata';

  @override
  String get participantEmailPrivateExplanation =>
      'Questa persona non ha autorizzato la visualizzazione della sua email.';

  @override
  String participantLeaveBody(int count, String plural, String action) {
    return 'Hai modifiche non salvate per $count partecipante$plural. $action le scarta.';
  }

  @override
  String get participantLeaveClosing => 'Chiusura dell\'app';

  @override
  String get participantLeaveLeaving => 'Uscita';

  @override
  String get participantLeaveTitle => 'Uscire con modifiche non salvate?';

  @override
  String get participantLoadFailed => 'Impossibile caricare i partecipanti.';

  @override
  String get participantLoading => 'Caricamento dei partecipanti';

  @override
  String get participantNameFlights => 'Ha voli';

  @override
  String participantNeeds(String issues) {
    return 'Serve $issues';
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
      'I partecipanti non possono essere rimossi da questa gara ora.';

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
  String get participantsEmpty => 'Nessun partecipante presente.';

  @override
  String get participantsEmptyText =>
      'Aggiungi persone che hai salvato prima o creane una nuova.';

  @override
  String get participantsEmptyTitle => 'Nessun partecipante ancora';

  @override
  String get participantsFaiNumber => 'Numero FAI';

  @override
  String get participantsLoadFailed => 'Impossibile caricare i partecipanti.';

  @override
  String get participantsLoading => 'Caricamento partecipanti';

  @override
  String get participantsNationalOrgId => 'ID organizzazione nazionale';

  @override
  String get participantsNoMatch => 'Nessun partecipante corrisponde.';

  @override
  String get participantsSearchHint =>
      'Cerca per nome, email, numero FAI o ID nazionale';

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
  String get pilotCardsCancel => 'Annulla';

  @override
  String get pilotCardsDismiss => 'Ignora';

  @override
  String get pilotCardsFailedLead => 'Impossibile creare i codici QR.';

  @override
  String get pilotCardsFailedText =>
      'Nessun codice QR è stato aggiunto. Controlla la connessione e riprova, oppure stampa senza codici QR.';

  @override
  String get pilotCardsLoadCodes => 'Carica codici QR';

  @override
  String get pilotCardsLoadFailedLead => 'Impossibile caricare i codici QR.';

  @override
  String get pilotCardsLoadFailedText =>
      'Le carte vengono stampate senza codici QR finché non vengono caricati. Controlla la connessione e riprova.';

  @override
  String get pilotCardsMissingAll =>
      'Alcune carte non hanno un codice QR. Invia le invitazioni per aggiungerli.';

  @override
  String pilotCardsMissingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte hanno',
      one: '1 carta ha',
    );
    return '$_temp0 un codice QR mancante. Invia le invitazioni per aggiungerli.';
  }

  @override
  String get pilotCardsMissingLead => 'Nessun codice QR.';

  @override
  String pilotCardsMissingReason(String reason) {
    return '$reason Puoi comunque stampare senza codici QR.';
  }

  @override
  String get pilotCardsNotLoadedLead => 'Codici QR creati.';

  @override
  String get pilotCardsNotLoadedText =>
      'I codici QR non sono stati caricati, quindi le carte non li mostrano ancora. Non è necessario crearli di nuovo: esistono già.';

  @override
  String get pilotCardsOfflineLead => 'Offline.';

  @override
  String get pilotCardsOfflineText =>
      'Connettiti per inviare le invitazioni. I codici QR già emessi vengono comunque stampati.';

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
      'Sei offline, quindi le invitazioni non possono essere inviate ora. I codici QR già emessi vengono comunque stampati.';

  @override
  String get pilotCardsReminderSend => 'Invia invitazioni e stampa';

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
    return '$missing di $_temp0 $_temp1 ancora un codice QR. I piloti senza codice non possono scansionare per inserire i punteggi.';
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
      'Per inviare di nuovo il link a questi piloti via e-mail, invia le invitazioni. Non viene creato nulla di nuovo.';

  @override
  String get pilotCardsRetry => 'Riprova';

  @override
  String get pilotCardsSendAction => 'Invia invitazioni';

  @override
  String get pilotCardsSendBody =>
      'Verrà creato un link e un codice QR per ciascuno di questi piloti che non ne ha, in modo che le carte possano portarli. Ai piloti con un indirizzo e-mail in archivio verrà anche inviato il loro link via e-mail.';

  @override
  String get pilotCardsSendConfirm => 'Invia inviti';

  @override
  String get pilotCardsSendCountNote =>
      ' — uno per pilota, lo stesso in ogni ristampa.';

  @override
  String get pilotCardsSendTitle => 'Inviare inviti?';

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
  String get pilotCardsSentText => 'Le carte li contengono ora.';

  @override
  String get pilotCardsUnavailableLinks =>
      'Alcune invitazioni non possono essere visualizzate come codici QR perché il segreto di invito del server è stato modificato dopo la loro emissione.';

  @override
  String get pilotCardsUnavailableServer =>
      'Questo server non emette invitazioni, quindi i codici QR non possono essere creati.';

  @override
  String get pilotCardsUnavailableSignIn =>
      'Accedi per inviare le invitazioni.';

  @override
  String get pilotCardsUnavailableVersion =>
      'L\'invio delle invitazioni non è ancora disponibile in questa versione dell\'app.';

  @override
  String get pilotCardsUnsyncedLead => 'Nessun codice QR al momento.';

  @override
  String get pilotCardsUnsyncedText =>
      'Questa gara è stata organizzata offline e non è stata sincronizzata. Sincronizzala prima per creare i codici QR. Le carte vengono stampate senza di essi.';

  @override
  String get pilotImportButton => 'Importa piloti da GliderScore…';

  @override
  String get pilotImportChangedDuringReview =>
      'I tuoi partecipanti sono cambiati durante la revisione. Rivedi prima di importare.';

  @override
  String get pilotImportChoiceAdd => 'Aggiungi come nuovo';

  @override
  String get pilotImportChoiceSkip => 'Salta';

  @override
  String pilotImportChoiceUpdate(String name) {
    return 'Collega a $name';
  }

  @override
  String get pilotImportChooseAgain => 'Scegli un file di nuovo';

  @override
  String get pilotImportChooseButton => 'Scegli file…';

  @override
  String get pilotImportChoosing =>
      'Seleziona un database GliderScore (.mdb) da cui leggere i piloti.';

  @override
  String get pilotImportConfirm => 'Importa';

  @override
  String get pilotImportConflict =>
      'La loro email e i numeri di registrazione corrispondono a persone diverse nella tua lista.';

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
      'Sembra un altro pilota presente più avanti in questo file.';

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
      'In attesa della tua decisione nella sincronizzazione account: due dispositivi hanno collegato questo pilota a partecipanti diversi.';

  @override
  String get pilotImportLinkReviewPending =>
      'Un pilota in questa importazione è stato collegato a partecipanti diversi su due dispositivi. Decidi il collegamento nella sincronizzazione account, quindi rivedi di nuovo.';

  @override
  String pilotImportLinkedTo(String name) {
    return 'Collegato a $name';
  }

  @override
  String get pilotImportManagedElsewhere =>
      'Un altro computer gestisce i collegamenti pilota GliderScore memorizzati per questo account, quindi questa importazione non può riutilizzarli o modificarli. Puoi importare senza collegamenti memorizzati: confermi tu stesso ogni corrispondenza e i collegamenti salvati restano invariati.';

  @override
  String get pilotImportManagedElsewhereNow =>
      'Un altro computer ora gestisce i collegamenti pilota memorizzati, quindi nulla è stato salvato. Rivedi di nuovo, quindi importa senza collegamenti memorizzati.';

  @override
  String pilotImportMaybeHeading(int count) {
    return 'Forse la stessa persona ($count)';
  }

  @override
  String get pilotImportMaybeHint =>
      'Il collegamento aggiunge i dettagli mancanti da GliderScore al partecipante che selezioni. Nomi e numeri di registrazione non vengono mai sovrascritti.';

  @override
  String pilotImportNewHeading(int count) {
    return 'Nuovi ($count)';
  }

  @override
  String get pilotImportNoPilots =>
      'Nessun pilota è stato trovato in questo file.';

  @override
  String get pilotImportNothingNew => 'Niente di nuovo da aggiungere';

  @override
  String pilotImportPlan(int added, int updated, int unchanged, int skipped) {
    return '$added da aggiungere, $updated da aggiornare, $unchanged invariati, $skipped esclusi';
  }

  @override
  String pilotImportReading(String file) {
    return 'Lettura di $file…';
  }

  @override
  String get pilotImportReviewAgain => 'Rivedi di nuovo';

  @override
  String get pilotImportReviewIntro =>
      'Scegli quali piloti aggiungere ai tuoi partecipanti. I piloti già presenti nell\'elenco riceveranno eventuali nuovi dettagli; i loro nomi non verranno mai modificati.';

  @override
  String get pilotImportSaving => 'Salvataggio piloti…';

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
      'I dettagli di GliderScore sono stati modificati. Seleziona per approvare questa importazione.';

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
  String pilotImportUpdateHeading(int count) {
    return 'Già presenti nell\'elenco ($count)';
  }

  @override
  String pilotImportWillUpdate(String fields) {
    return 'Verranno aggiornati: $fields';
  }

  @override
  String get pilotImportWithoutLinks =>
      'Importa senza collegamenti memorizzati';

  @override
  String get pilotImportWithoutLinksActive =>
      'Importazione senza collegamenti memorizzati: conferma ogni corrispondenza qui sotto. I collegamenti salvati restano invariati.';

  @override
  String get pilotLinkReviewChanged =>
      'Il collegamento di questo pilota è cambiato durante la revisione. Il confronto è stato aggiornato; decidi di nuovo.';

  @override
  String get pilotLinkReviewIntro =>
      'Due dispositivi hanno collegato questo pilota a partecipanti diversi. Scegli il partecipante a cui questo pilota è collegato su tutti i dispositivi.';

  @override
  String pilotLinkReviewKeep(String name) {
    return 'Mantieni $name';
  }

  @override
  String pilotLinkReviewKept(String name) {
    return 'Collegamento dell\'account attuale: $name';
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
      'Accedi per conservare questa impostazione sul tuo account. Rimarrà attiva fino alla chiusura dell\'app.';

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
  String get publicationActionOpenPage => 'Apri pagina Pubblicazione';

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
      'Ritira la richiesta di rimozione dall\'elenco';

  @override
  String get publicationCardTitle => 'Pubblicazione';

  @override
  String get publicationChangePolicy => 'Cambia in Configurazione';

  @override
  String get publicationDelistRequestedDone =>
      'Richiesta di rimozione dall\'elenco inviata.';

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
      'Non è stato possibile raggiungere il server. Controlla la tua connessione e riprova.';

  @override
  String get publicationFailNotDirector =>
      'Solo il direttore del concorso può pubblicarlo.';

  @override
  String get publicationFailNotPublic =>
      'La rimozione dall\'elenco può essere richiesta solo per una pubblicazione pubblica.';

  @override
  String get publicationFailNotReady =>
      'Il concorso non è ancora pronto per la pubblicazione.';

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
      'Il concorso è cambiato da quando hai aperto questa pagina. Rivedilo e pubblica di nuovo.';

  @override
  String get publicationFailStaleResults =>
      'I risultati sono obsoleti. Ricalcolali e pubblica di nuovo.';

  @override
  String get publicationFailUnavailable =>
      'Questo server non pubblica concorsi.';

  @override
  String get publicationNeedsConnection => 'Richiede una connessione.';

  @override
  String get publicationNotCompletedHint =>
      'Puoi pubblicare in qualsiasi momento. La maggior parte dei direttori pubblica una volta completato il concorso.';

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
    return 'Creata dalla revisione di gara $revision';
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
    return 'Copia $number, dalla revisione del concorso $revision, $time';
  }

  @override
  String get publicationPageHistoryFailed =>
      'Non è stato possibile leggere la cronologia delle pubblicazioni.';

  @override
  String get publicationPageHistoryTitle => 'Cronologia delle pubblicazioni';

  @override
  String get publicationPageLatestCopy => 'Ultima copia pubblicata';

  @override
  String get publicationPageLoadFailed => 'Impossibile caricare la gara.';

  @override
  String get publicationPageNoCopy => 'Non è stato ancora pubblicato nulla.';

  @override
  String publicationPagePublishedAt(String time) {
    return 'Pubblicata $time';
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
      'Aggiornamenti pubblici: impossibile leggere la policy.';

  @override
  String get publicationPublishedDone => 'Risultati pubblicati.';

  @override
  String publicationScopePublished(String time) {
    return 'Ultima pubblicazione $time.';
  }

  @override
  String get publicationScopeUnpublished =>
      'La pubblicazione mette una copia dei risultati sul sito pubblico. Inizia come Non elencato: solo le persone con il link possono vederlo.';

  @override
  String get publicationSignInReason =>
      'Accedi per pubblicare. La pubblicazione avviene tramite il server ospitato.';

  @override
  String publicationStatePublished(String visibility) {
    return 'Pubblicato, $visibility';
  }

  @override
  String publicationStatePublishedDelistPending(String visibility) {
    return 'Pubblicato, $visibility. Richiesta di rimozione dall\'elenco in sospeso.';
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
  String get publicationUnavailableReason =>
      'Questo server non pubblica concorsi.';

  @override
  String get publicationUnknownReason =>
      'Non è stato possibile leggere la pubblicazione, quindi il suo stato non viene mostrato.';

  @override
  String get publicationVisibilityDelisted => 'Rimosso dall\'elenco';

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
      'Questo copia il concorso così com\'è ora sul sito pubblico.';

  @override
  String get publishDialogConfirm => 'Pubblica';

  @override
  String publishDialogRevision(String revision) {
    return 'Revisione del concorso: $revision';
  }

  @override
  String get publishDialogTitle => 'Pubblicare i risultati?';

  @override
  String publishDialogVisibility(String visibility) {
    return 'Visibilità: $visibility';
  }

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
      'Il tuo browser ha bloccato la nuova scheda. Consenti i popup per Soar Score, oppure apri il report qui e usa Indietro per tornare.';

  @override
  String get reportCardNeedsMatrix => 'Richiede una matrice';

  @override
  String get reportCardNeedsScores => 'Richiede punteggi';

  @override
  String get reportCardNoScoresNeeded => 'Nessun punteggio richiesto';

  @override
  String get reportCardOpen => 'Apri';

  @override
  String get reportCardOpenHere => 'Apri qui';

  @override
  String get reportCardOpened => 'Aperto in una nuova scheda';

  @override
  String get reportOptionsDescription =>
      'Le opzioni di report vengono memorizzate ogni volta che le modifichi. Puoi ripristinarle tutte ai valori predefiniti.';

  @override
  String get reportOptionsHeading => 'Opzioni di report';

  @override
  String get reportOptionsResetButton => 'Ripristina le opzioni di report';

  @override
  String get reportOptionsResetDone =>
      'Le opzioni di report sono state ripristinate ai valori predefiniti.';

  @override
  String get reportOptionsResetSaveFailed =>
      'Il ripristino non può essere salvato.';

  @override
  String get reportsBuiltFrom => 'I report sono costruiti da';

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
  String get reportsFactNoneSaved => 'Nessuna salvata';

  @override
  String get reportsFactScoringProgress => 'Avanzamento valutazione';

  @override
  String get reportsLoadingLabel => 'Caricamento report';

  @override
  String get reportsLoadingText => 'Caricamento report…';

  @override
  String get reportsOfflineLocalOnly => 'Basato su dati locali.';

  @override
  String reportsOfflinePending(int count, String change) {
    return 'Basato su dati locali, ${count}SMART_ARB_PH_1__ non ancora sincronizzati.';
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
  String get reportsResultStatusLead => 'La classifica prodotta ora sarebbe';

  @override
  String get reportsUnavailableBody =>
      'L\'elenco dei report richiede la matrice e i punteggi della gara, che non sono stati caricati da questo dispositivo o dal server. Nulla è cambiato.';

  @override
  String get reportsUnavailableRetry => 'Riprova';

  @override
  String get reportsUnavailableTitle =>
      'Impossibile leggere i dati di questa gara';

  @override
  String get resultStatusHelpButton => 'Cosa significano?';

  @override
  String get resultStatusHelpFooter =>
      'Ogni pagina stampata ripete lo stato nel suo piè di pagina.';

  @override
  String get resultStatusHelpTitle => 'Stato del risultato';

  @override
  String get resultStatusOfficial =>
      'Ogni round fino all\'ultimo round mostrato è completo: ogni pilota ha un punteggio ufficiale e non ci sono revisioni aperte. Le pagine stampate non riportano timbri.';

  @override
  String get resultStatusPreliminary =>
      'Un round fino all\'ultimo round mostrato ha un punteggio mancante, un punteggio non ancora dichiarato ufficiale o una revisione aperta. Ogni pagina è timbrata PRELIMINARE.';

  @override
  String resultsCardHidden(int round, String time) {
    return 'Nascosto fino al round $round, termina alle $time';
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
    return 'Mancano $time prima che i risultati vengano mostrati di nuovo.';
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
      'I punteggi complessivi e le classifiche sono nascosti dal sito pubblico e dalle viste dei partecipanti. La nascondibilità termina automaticamente 24 ore dopo l\'attivazione o al completamento della gara. Mostrare i risultati la termina immediatamente.';

  @override
  String get resultsCardScopeVisible =>
      'Nascondendo vengono rimossi i punteggi complessivi e le classifiche dal sito pubblico e dalle viste dei partecipanti. I punteggi dei round restano visibili.';

  @override
  String get resultsCardShow => 'Mostra risultati';

  @override
  String get resultsCardShowBusy => 'In visualizzazione…';

  @override
  String get resultsCardShownMessage => 'I risultati sono di nuovo visibili.';

  @override
  String get resultsCardVisible => 'Visibile';

  @override
  String get resultsCardWhat => 'nascosta dei risultati';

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
    return '$name verrà rimosso dai tuoi ruoli. I concorsi non sono interessati.';
  }

  @override
  String get rolesDeleteTitle => 'Eliminare il ruolo?';

  @override
  String rolesDeleteTooltip(String name) {
    return 'Elimina $name';
  }

  @override
  String get rolesInUseExplanation =>
      'Un ruolo assegnato a dei partecipanti non può essere eliminato. Modifica prima quei partecipanti in un altro ruolo.';

  @override
  String get rolesInUseTooltip => 'In uso, non eliminabile';

  @override
  String get rolesLoadFailed => 'Impossibile caricare i ruoli.';

  @override
  String get rolesLoading => 'Caricamento ruoli';

  @override
  String get rolesNameError => 'Inserisci un nome per il ruolo.';

  @override
  String get rolesNameLabel => 'Nome del ruolo';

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
  String get rolesUsageEmpty => 'Nessuna gara utilizza ancora questo ruolo.';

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
  String get scoreAcceptedAutomatically => 'Ufficiale · auto';

  @override
  String get scoreAdoptionWaiting => 'Segna come ufficiale in coda';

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
  String scoreCheckFindings(int findings, int pilots, int checked) {
    return '$findings da esaminare per $pilots di $checked piloti.';
  }

  @override
  String get scoreConfirm => 'Conferma';

  @override
  String get scoreConfirmChanged =>
      'Non confermato: il punteggio è cambiato da quando hai aperto questa riga. Controlla i valori visualizzati e conferma di nuovo.';

  @override
  String scoreConfirmQueued(String pilot) {
    return 'La conferma per $pilot è in coda e verrà decisa quando questo dispositivo sincronizzerà.';
  }

  @override
  String get scoreConfirmQueuedNote =>
      'Conferma in coda; il servizio la deciderà quando questo dispositivo sincronizzerà.';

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
      'Impossibile confermare. Il server era occupato o non raggiungibile, quindi la conferma potrebbe o non potrebbe essere stata registrata. Controlla la riga, poi riprova.';

  @override
  String get scoreConfirmWaiting => 'Conferma in coda';

  @override
  String get scoreConfirmZero => 'Conferma zero';

  @override
  String get scoreConfirming => 'Conferma in corso…';

  @override
  String scoreCumulativePenalty(int count) {
    return '$count totale';
  }

  @override
  String get scoreCumulativePenaltyTitle => 'Penalità cumulativa';

  @override
  String get scoreDiscardAuditReason => 'Scartato dal direttore della gara.';

  @override
  String scoreDiscardDone(String pilot) {
    return 'Punteggio scartato per $pilot.';
  }

  @override
  String get scoreDiscardFailed =>
      'Impossibile scartare il punteggio. Aggiorna e riprova.';

  @override
  String get scoreDiscardMenu => 'Scarta punteggio';

  @override
  String scoreDiscardMessage(String pilot, int round, int group) {
    return 'Eliminare il punteggio di $pilot nella manche $round, gruppo $group? Il volo verrà mostrato come non valutato.';
  }

  @override
  String get scoreDiscardOfficial =>
      'Questo punteggio è stato contrassegnato come ufficiale.';

  @override
  String scoreDiscardQueued(String pilot) {
    return 'Scarto richiesto per $pilot. Il punteggio verrà eliminato quando il servizio della gara lo accetterà.';
  }

  @override
  String get scoreDiscardTitle => 'Scartare il punteggio?';

  @override
  String get scoreEnterHint =>
      'Invio passa al successivo. Invio sulla penalità salva e apre il prossimo pilota.';

  @override
  String get scoreFixToSave => 'Correggi per salvare';

  @override
  String get scoreFlagLateLanding => 'Atterraggio in ritardo';

  @override
  String get scoreFlagMotorRestart => 'Riavvio motore';

  @override
  String get scoreFlagNoAltitude => 'Nessuna altitudine';

  @override
  String get scoreFlagOutOfBounds => 'Fuori dai limiti';

  @override
  String scoreFlightPenalty(int count) {
    return '$count volo';
  }

  @override
  String get scoreFlightPenaltyTitle => 'Penalità di volo';

  @override
  String get scoreGroupLabel => 'Punteggio di gruppo';

  @override
  String get scoreHeightLabel => 'Altezza di lancio (m)';

  @override
  String scoreHighLaunch(int height) {
    return '$height m è un lancio elevato. È corretto? Puoi comunque salvare.';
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
  String get scoreHistoryCurrent => 'Attuale';

  @override
  String get scoreHistoryDirector => 'Direttore';

  @override
  String get scoreHistoryDiscarded => 'Scartato';

  @override
  String scoreHistoryDiscardedBy(String actor, String time) {
    return 'Scartato da $actor · $time';
  }

  @override
  String get scoreHistoryEmpty => 'Non sono stati ancora inseriti punteggi.';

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
    return '$value non è presente nella tabella di atterraggio. Usa $hint';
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
  String get scoreLandingLate => '0 · in ritardo';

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
      'Il bonus per l\'atterraggio non viene assegnato.';

  @override
  String get scoreLoadFailed => 'Impossibile caricare i punteggi.';

  @override
  String get scoreLoading => 'Caricamento dei punteggi';

  @override
  String get scoreLockedLater =>
      'Correggi un punteggio bloccato · Rilascio successivo';

  @override
  String scoreMarkAllChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe sono cambiate da quando le hai aperte.',
      one: '1 riga è cambiata da quando l\'hai aperta.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe segnate come ufficiali.',
      one: '1 riga segnata come ufficiale.',
    );
    return '$_temp0';
  }

  @override
  String get scoreMarkAllNoneValid =>
      'Nessuna riga è pronta per essere segnata come ufficiale. Salva o annulla le righe modificate, attendi un salvataggio in corso o apri prima una revisione.';

  @override
  String get scoreMarkAllNothing =>
      'Nessuna riga è stata segnata come ufficiale.';

  @override
  String get scoreMarkAllOfficial =>
      'Segna tutte le righe valide come ufficiali';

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
      other: '$count righe non sono state segnate; riprova.',
      one: '1 riga non è stata segnata; riprova.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipClosed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe bloccate sono escluse.',
      one: '1 riga bloccata è esclusa.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipEdited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe con modifiche non salvate sono escluse.',
      one: '1 riga con modifiche non salvate è esclusa.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipRetired(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piloti ritirati sono esclusi.',
      one: '1 pilota ritirato è escluso.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe con una revisione aperta sono escluse.',
      one: '1 riga con una revisione aperta è esclusa.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe già in attesa di sincronizzazione sono escluse.',
      one: '1 riga già in attesa di sincronizzazione è esclusa.',
    );
    return '$_temp0';
  }

  @override
  String get scoreMarkOfficial => 'Segna come ufficiale';

  @override
  String get scoreMarkOfficialChanged =>
      'Non segnato come ufficiale: l\'inserimento del pilota o il punteggio è cambiato da quando hai aperto questa riga. Controlla i valori visualizzati e segnalo di nuovo come ufficiale.';

  @override
  String get scoreMarkOfficialClosed =>
      'L\'inserimento è chiuso per questa riga.';

  @override
  String get scoreMarkOfficialEdited =>
      'Salva o annulla prima le tue modifiche.';

  @override
  String scoreMarkOfficialFailed(String message) {
    return 'Non segnato come ufficiale. $message';
  }

  @override
  String get scoreMarkOfficialMarking => 'Segnatura…';

  @override
  String scoreMarkOfficialQueued(String pilot) {
    return 'La segnatura come ufficiale per $pilot è in coda e verrà esaminata quando questo dispositivo si sincronizza.';
  }

  @override
  String get scoreMarkOfficialRefresh => 'Aggiorna';

  @override
  String scoreMarkOfficialRefused(String message) {
    return 'Non segnato come ufficiale: $message';
  }

  @override
  String get scoreMarkOfficialRefusedNoReason =>
      'Non segnato come ufficiale: il server lo ha rifiutato.';

  @override
  String get scoreMarkOfficialReloadFailed =>
      'Non segnato come ufficiale: l\'inserimento del pilota o il punteggio è cambiato e i valori più recenti non sono stati letti. Aggiorna per visualizzarli.';

  @override
  String get scoreMarkOfficialRetry => 'Riprova';

  @override
  String scoreMarkOfficialTooltip(String pilot) {
    return 'Accetta l\'inserimento di $pilot come punteggio ufficiale.';
  }

  @override
  String get scoreMarkOfficialTryAgain =>
      'Non segnato come ufficiale. Il server è occupato o non raggiungibile. Nulla è stato modificato; riprova.';

  @override
  String get scoreMarkOfficialWaiting =>
      'In coda; il servizio lo deciderà quando questo dispositivo si sincronizza.';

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
  String get scoreNoLandingTable => 'Nessuna tabella di atterraggio';

  @override
  String get scoreNoLandingTableBand =>
      'La gara non ha una tabella di atterraggio. Selezionala nella pagina Configurazione.';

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
  String get scoreNoTeam => 'Nessuna squadra';

  @override
  String get scoreOpenForEntry => 'Aperto per l\'inserimento';

  @override
  String get scoreOpenMatrix => 'Apri la matrice';

  @override
  String get scoreOutOfBounds => 'Fuori dai limiti';

  @override
  String get scoreOutOfBoundsNote =>
      'Atterrato a più di 75 m dal segnaposto. Punteggio 0.';

  @override
  String get scorePenaltiesLabel => 'Penalità';

  @override
  String scorePenaltyCumulativeApplied(String count) {
    return 'Applicato: $count punti dal totale della gara.';
  }

  @override
  String get scorePenaltyCumulativeContestTotal => 'totale della gara';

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
  String get scorePenaltyCumulativeRemoved =>
      'Rimosso. La rimozione viene registrata come correzione ufficiale.';

  @override
  String get scorePenaltyFlightDropped => 'Scartato';

  @override
  String get scorePenaltyFlightHelp1 => 'Sottratto da ';

  @override
  String get scorePenaltyFlightHelp2 => ' (mai sotto 0). ';

  @override
  String get scorePenaltyFlightHelp3 =>
      ' se questa mancanza di punteggio viene scartata.';

  @override
  String get scorePenaltyFlightThisFlight => 'questo volo';

  @override
  String get scorePenaltyNone => 'Nessuna';

  @override
  String get scorePenaltyRemoveBody =>
      'La rimozione è una correzione ufficiale del punteggio. Inserire il motivo per registrarla.';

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
  String get scorePenaltyRemoved => 'Rimossa';

  @override
  String get scorePickerGoTo => 'Vai a…';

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
  String get scorePreviewTooltip => 'Anteprima. Salvato quando salvi la riga.';

  @override
  String get scoreRawLabel => 'Punteggio grezzo';

  @override
  String get scoreRefresh => 'Aggiorna';

  @override
  String scoreReinstateBody(String pilot, int round) {
    return '$pilot volerà di nuovo dalla mancata $round in poi. I suoi voli non valutati saranno di nuovo considerati mancati.';
  }

  @override
  String get scoreReinstateButton => 'Riattiva pilota';

  @override
  String scoreReinstateMenu(int round) {
    return 'Riabilita il pilota (ritirato dalla manche $round)';
  }

  @override
  String scoreReinstateTitle(String pilot) {
    return 'Riattivare $pilot?';
  }

  @override
  String scoreReinstated(String pilot) {
    return '$pilot riammesso.';
  }

  @override
  String scoreRetireBody(String pilot, int round) {
    return '$pilot si ritira dalla mancata $round in poi. I suoi voli non valutati da quel momento non sono considerati mancati e l\'inserimento del punteggio è chiuso per lui/lei.';
  }

  @override
  String get scoreRetireButton => 'Ritira pilota';

  @override
  String scoreRetireKeptScores(int count, int round) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count punteggi già inseriti dalla mancata $round in poi restano e continuano a contare.',
      one:
          '1 punteggio già inserito dalla mancata $round in poi resta e continua a contare.',
    );
    return '$_temp0';
  }

  @override
  String get scoreRetireMenu => 'Ritira il pilota da questa manche in poi';

  @override
  String get scoreRetireNoChanges => 'Nessuna modifica al numero di mancate.';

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
  String get scoreReviewTooltip =>
      'Una richiesta di revisione è in sospeso. Il pannello di revisione sarà disponibile in una release successiva.';

  @override
  String get scoreRoundInProgress => 'Mancanza di punteggio in corso';

  @override
  String get scoreRoundNotFlown => 'Mancanza di punteggio';

  @override
  String get scoreRoundScored => 'Mancanza di punteggio completato';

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
  String get scoreSaveKeepMine => 'Mantieni i tuoi';

  @override
  String get scoreSaveNeedsZeroConfirm =>
      'Conferma lo zero sopra per abilitare Salva riga.';

  @override
  String scoreSaveNotSaved(String message) {
    return 'Non salvato. $message I tuoi valori sono mantenuti.';
  }

  @override
  String get scoreSaveNothingEntered => 'niente inserito';

  @override
  String get scoreSaveRefresh => 'Aggiorna';

  @override
  String scoreSaveRefused(String reason) {
    return 'Rifiutato: $reason. I tuoi valori sono mantenuti.';
  }

  @override
  String get scoreSaveRefusedNoReason => 'l\'inserimento non è stato accettato';

  @override
  String get scoreSaveRetry => 'Riprova';

  @override
  String get scoreSaveRow => 'Salva riga';

  @override
  String scoreSaveStaleText(String mine, String newer) {
    return 'Questa riga è cambiata da quando l\'hai aperta. I tuoi: $mine. Più recenti: $newer.';
  }

  @override
  String get scoreSaveTakeNewer => 'Prendi i più recenti';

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
  String get scoreSemRetired => 'archiviato';

  @override
  String get scoreSemSubmitted => 'inviato da un partecipante';

  @override
  String get scoreSemUnsaved => 'modifiche non salvate';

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
  String get scoreTimeLabel => 'Tempo di volo (m:ss)';

  @override
  String get scoreToolbarFirstGroup => 'Primo gruppo';

  @override
  String get scoreToolbarFirstRound => 'Prima mancata';

  @override
  String scoreToolbarGroupChoice(String letter) {
    return 'Gruppo $letter';
  }

  @override
  String get scoreToolbarGroupHistory => 'Cronologia del gruppo';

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
  String get scoreToolbarLastRound => 'Ultima mancata';

  @override
  String get scoreToolbarLock => 'Blocca…';

  @override
  String get scoreToolbarLockHint =>
      'Il blocco non è ancora disponibile in questa build.';

  @override
  String get scoreToolbarMoreTooltip => 'Altre azioni di gruppo';

  @override
  String get scoreToolbarNextGroup => 'Gruppo successivo';

  @override
  String get scoreToolbarNextRound => 'Mancata successiva';

  @override
  String scoreToolbarPilots(int count) {
    return '$count piloti';
  }

  @override
  String get scoreToolbarPrevGroup => 'Gruppo precedente';

  @override
  String get scoreToolbarPrevRound => 'Mancata precedente';

  @override
  String get scoreToolbarReflightGroup =>
      'Ripetizione gruppo · Rilascio successivo';

  @override
  String get scoreToolbarReflightRound =>
      'Ripetizione mancata · Rilascio successivo';

  @override
  String scoreToolbarRoundChoice(int ordinal) {
    return 'Mancata $ordinal';
  }

  @override
  String scoreToolbarRoundTitle(int current, int total) {
    return 'Mancata $current di $total';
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
    return 'Salva $_temp0 $count';
  }

  @override
  String get scoreToolbarScoreCheck => 'Verifica punteggio';

  @override
  String get scoreToolbarShowFocusOrder => 'Mostra ordine tastiera';

  @override
  String get scoreTurnOnNoAltitude => 'Attiva Nessuna altitudine registrata';

  @override
  String get scoreUnsavedActionClose => 'chiudere l\'app';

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
  String get scoreUnsavedCloseTitle => 'Chiudere il punteggio RC Soar?';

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
  String get scoreUnsavedStay => 'Rimani';

  @override
  String get scoreUnsavedTitle => 'Punteggi non salvati';

  @override
  String get scoreZeroConfirmed =>
      'Zero confermato. Salva la riga per registrarlo.';

  @override
  String get scoreZeroHeight =>
      '0 m non è un\'altezza di lancio. Salvando verrà registrato \'Nessuna altitudine registrata\' con punteggio 0.';

  @override
  String get scoreZeroWhy =>
      'Salvando verrà assegnato punteggio 0 a questo pilota.';

  @override
  String get scoreZeroWhyBlank =>
      'Non è stato inserito nulla. Salvando verrà registrato \'Nessun volo\', con punteggio zero.';

  @override
  String get scoresBecomeOfficialEndOfGroup => 'A fine gruppo di volo';

  @override
  String get scoresBecomeOfficialEndOfGroupHelp =>
      'Quando tutti i punteggi di un gruppo di volo sono stati inviati, la gara li accetta.';

  @override
  String get scoresBecomeOfficialEndOfRound => 'A fine giro';

  @override
  String get scoresBecomeOfficialEndOfRoundHelp =>
      'Quando tutti i punteggi di un giro sono stati inviati, la gara li accetta. Questa è l\'impostazione predefinita per una nuova gara.';

  @override
  String get scoresBecomeOfficialHelp =>
      'I punteggi inviati sono provvisori finché non diventano ufficiali. Questo non cambia quando i risultati vengono pubblicati.';

  @override
  String get scoresBecomeOfficialLabel => 'I punteggi diventano ufficiali';

  @override
  String get scoresBecomeOfficialManual => 'Manualmente';

  @override
  String get scoresBecomeOfficialManualHelp =>
      'Solo tu rendi i punteggi ufficiali, un pilota o un gruppo alla volta.';

  @override
  String scoringEnteredOfficialCount(int entered, int total, int official) {
    return '$entered di $total inseriti · $official ufficiali';
  }

  @override
  String get searchAlready => 'Già in questa gara';

  @override
  String get searchClear => 'Cancella ricerca';

  @override
  String get searchDirectoryFailed =>
      'Impossibile cercare nel directory. Riprova.';

  @override
  String searchDirectoryId(String id) {
    return 'ID $id';
  }

  @override
  String get searchDirectoryLookup =>
      'Cerca nel directory tramite email esatta, numero FAI o ID nazionale';

  @override
  String searchDirectoryNone(String text) {
    return 'Nessun elenco corrisponde esattamente a “$text”.';
  }

  @override
  String get searchDirectoryOffline =>
      'Il directory può essere cercato solo online';

  @override
  String get searchDirectoryRateLimited =>
      'Troppe ricerche nel directory in questo momento. Attendi qualche minuto e riprova.';

  @override
  String searchDirectoryResults(String text) {
    return 'Risultati directory per “$text”';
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
  String get searchHeaderRemote => 'Aggiungi dal directory e dai tuoi profili';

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
  String get searchRemote => 'Directory';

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
    return 'Le colonne richiedono più dei $across mm trasversali di questa pagina: continuano su $more $_temp0 aggiuntive per le stesse righe.';
  }

  @override
  String get sheetContinued => ' (Continua)';

  @override
  String get sheetIncludeRetiredHelp =>
      'I piloti ritirati restano in ogni giro, contrassegnati con (R).';

  @override
  String get sheetPrefillOff =>
      'Stampa i punteggi già inseriti, in modo che il foglio possa essere confrontato con essi.';

  @override
  String get sheetPrefillOn =>
      'Stampa i punteggi già inseriti. * indica i valori non ancora ufficiali.';

  @override
  String sheetRetiredLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'piloti ritirati sono',
      one: 'pilota ritirato è',
    );
    return '$count $_temp0 esclusi dai giri dopo il ritiro.';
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
  String get sheetValidated => 'Validato';

  @override
  String get sheetValidatedHelp =>
      'Uno spazio vuoto per le iniziali o le note degli ufficiali.';

  @override
  String sheetWorkingTime(String time) {
    return 'Tempo di lavoro $time';
  }

  @override
  String sheetWritingCells(int writing, int across) {
    return 'Celle di scrittura $writing mm su $across mm per pagina';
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
  String get shellAdminLocked => 'Bloccato';

  @override
  String get shellAdminUnlocked => 'Sbloccato';

  @override
  String get shellCollapseNav => 'Comprimi navigazione';

  @override
  String get shellContestFallback => 'Concorso';

  @override
  String get shellCrumbEdit => 'Modifica';

  @override
  String get shellCrumbNew => 'Nuovo';

  @override
  String get shellCrumbNewContest => 'Nuovo concorso';

  @override
  String get shellExpandNav => 'Espandi navigazione';

  @override
  String get shellNavAccountSync => 'Sincronizzazione account';

  @override
  String get shellNavActivity => 'Attività';

  @override
  String get shellNavConfiguration => 'Configurazione';

  @override
  String get shellNavContests => 'Concorsi';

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
  String get shellNavSync => 'Sincronizzazione';

  @override
  String get shellNavWorkspace => 'Area di lavoro';

  @override
  String get shellNewLanding => 'Nuovo atterraggio';

  @override
  String get shellNewRole => 'Nuovo ruolo';

  @override
  String get shellNotBuiltDetail =>
      'Questa pagina non è ancora stata creata. Torna a trovarci presto.';

  @override
  String get shellRoundFinished => 'Completato';

  @override
  String shellRoundGroupValue(int round, int total, String group) {
    return '$round di $total, gruppo $group';
  }

  @override
  String get shellRoundLabel => 'Round';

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
  String get shellScoringClosed => 'Chiuso';

  @override
  String get shellScoringOpen => 'Aperto';

  @override
  String get shellSignIn => 'Accedi';

  @override
  String get shellSignOut => 'Esci';

  @override
  String get shellSignedIn => 'Accesso effettuato';

  @override
  String get shellStatusAdministration => 'Amministrazione';

  @override
  String get shellStatusLifecycle => 'Stato';

  @override
  String get shellStatusPanelLabel => 'Stato del concorso';

  @override
  String get shellStatusScoring => 'Punteggio dei partecipanti';

  @override
  String shellStatusSemantics(String label, String value, String target) {
    String _temp0 = intl.Intl.selectLogic(target, {
      'lifecycle': 'Vai al controllo dello stato',
      'scoring': 'Vai al controllo del punteggio dei partecipanti',
      'administration': 'Vai al controllo dell\'amministrazione',
      'other': 'Vai al controllo',
    });
    return '$label: $value. $_temp0';
  }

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
    return '$text continuano nella pagina $page';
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
    return 'Manche scartata, $score';
  }

  @override
  String get standingsFilter => 'Filtro';

  @override
  String get standingsFlightDetails => 'Dettagli volo';

  @override
  String get standingsFlightDetailsF3J =>
      'Aggiunge tempo di volo e punti di atterraggio sotto ogni punteggio di manche.';

  @override
  String get standingsFlightDetailsF5J =>
      'Aggiunge tempo di volo, punti di atterraggio e altezza di lancio sotto ogni punteggio di manche.';

  @override
  String get standingsFromRound => 'Dalla manche';

  @override
  String standingsIndicator(int start, int end, String rounds) {
    return 'Piloti $start a $end · $rounds';
  }

  @override
  String get standingsIndicatorPenalty => ' + Penalità';

  @override
  String get standingsKeyDropped => '* = giro scartato (ombreggiato)';

  @override
  String get standingsKeyFlightDetails =>
      'Dettagli del volo: tempo m:ss, punti di atterraggio; — = non registrato';

  @override
  String get standingsKeyFlightDetailsHeight =>
      'Dettagli del volo: tempo m:ss, punti di atterraggio, altezza di lancio; — = non registrato';

  @override
  String get standingsKeyHeading => 'Legenda';

  @override
  String get standingsKeyNoScore => '— = nessun punteggio';

  @override
  String standingsKeyPartial(int round, String partial) {
    return 'R$round parziale: $partial';
  }

  @override
  String get standingsKeyPct => 'Pct = totale come % del vincitore';

  @override
  String get standingsKeyPenalty =>
      'Penalità: detratto dal totale, non scartato';

  @override
  String get standingsKeyRaw => 'Raw = totale più giri scartati';

  @override
  String get standingsKeyRoundsNone => 'Nessun giro';

  @override
  String get standingsKeyRoundsPenalty => 'Penalità';

  @override
  String standingsKeyRoundsRange(int from, int to) {
    return 'Giri $from a $to';
  }

  @override
  String get standingsKeyTied => 'I piloti a pari merito condividono un rango';

  @override
  String get standingsNoRounds => 'Non ci sono ancora manche da mostrare.';

  @override
  String get standingsNoScore => 'nessun punteggio';

  @override
  String get standingsOptions => 'Opzioni';

  @override
  String get standingsPenaltySub => 'Dedotto dal totale; non scartato';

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
    return 'Solo le manche completamente valutate (da 1 a $full) sono ufficiali.';
  }

  @override
  String get standingsProvHelpNoFull =>
      'Nessuna manche è ancora completamente valutata.';

  @override
  String get standingsProvHelpNone =>
      'Mostra le manche fino all\'ultima con un punteggio.';

  @override
  String standingsProvHelpPartial(int partial) {
    return 'La manche $partial è parzialmente valutata. Mostra le manche fino all\'ultima con un punteggio.';
  }

  @override
  String get standingsProvisional => 'Provisionale';

  @override
  String standingsRangeText(int to) {
    return 'Il piazzamento e il totale sono la classifica al termine della manche $to. Vengono elencate solo le manche con punteggi.';
  }

  @override
  String standingsRankCell(int place) {
    return 'Posizione $place';
  }

  @override
  String get standingsRaw => 'Punteggio grezzo';

  @override
  String get standingsRawHelp =>
      'Totale più le manche scartate. Non è il punteggio di ciascuna manche.';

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
    return 'Manche $round (parzialmente valutata)';
  }

  @override
  String standingsRoundSemantic(int round) {
    return 'Manche $round';
  }

  @override
  String get standingsScoreCell => 'Punteggio';

  @override
  String standingsStatusMoreRounds(int count) {
    return '$count giri aggiuntivi hanno punteggi mancanti';
  }

  @override
  String get standingsStatusNotFinal =>
      'alcuni punteggi non sono ancora definitivi.';

  @override
  String get standingsStatusOpenScoring => 'Apri Punteggi';

  @override
  String standingsStatusProvisionalHint(int round) {
    return ' Disattiva Provvisorio per stampare le manche da 1 a $round come Ufficiali.';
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
    return 'il giro $round ha $count $_temp0 mancanti';
  }

  @override
  String get standingsStatusStale =>
      'questi risultati sono stati calcolati prima dell\'ultima modifica ai punteggi, alla configurazione o alla matrice.';

  @override
  String standingsTableSemantics(int page) {
    return 'Risultati complessivi, pagina $page';
  }

  @override
  String get standingsTeam => 'Squadra';

  @override
  String get standingsToRound => 'Alla manche';

  @override
  String get startupInitializing => 'Inizializzazione del sistema...';

  @override
  String get startupSplashDescription =>
      'Ha effetto la prossima volta che l\'app viene avviata.';

  @override
  String get startupSplashHeading => 'Schermata di avvio';

  @override
  String get startupSplashSaveFailed =>
      'L\'impostazione non può essere salvata. Rimarrà invariata.';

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
      'Dove questo dispositivo conserva le gare e i punteggi. Quando non è disponibile, le modifiche non possono essere salvate.';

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
  String get syncKeepEdited => 'Mantieni valore modificato';

  @override
  String get syncLastSynced => 'Ultima sincronizzazione';

  @override
  String get syncLocalOnlyText =>
      'Questa competizione è solo locale. Non ha un backup remoto e non viene sincronizzata finché non viene associata a un account.';

  @override
  String get syncNotSyncedYet => 'Non ancora sincronizzato';

  @override
  String get syncNow => 'Sincronizza ora';

  @override
  String get syncRefusedByService => 'Rifiutate dal servizio';

  @override
  String get syncRefusedLoading => 'Caricamento…';

  @override
  String get syncRefusedNone =>
      'Nessuna. Il servizio ha accettato ogni modifica a cui ha risposto.';

  @override
  String get syncRefusedScorePromotion => 'Segna come ufficiale';

  @override
  String get syncRefusedTitle => 'Modifiche rifiutate dal servizio';

  @override
  String syncResolveTitle(String entityType) {
    return 'Risolvi il conflitto di $entityType';
  }

  @override
  String get syncReview => 'Rivedi';

  @override
  String syncSemanticsLabel(String status) {
    return 'Sincronizza: $status';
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
      'Questi dati sono presenti solo su questo dispositivo e non sono backuppati.';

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
  String get syncUnrecoverableWarning =>
      'Le modifiche apportate dopo l\'ultima sincronizzazione riuscita non possono essere recuperate se questa installazione viene persa.';

  @override
  String get syncUseCompeting => 'Usa modifica in conflitto';

  @override
  String get syncWaitingForNewerService =>
      'In attesa di un servizio più recente';

  @override
  String get syncWaitingToSend => 'In attesa di invio';

  @override
  String get syncWindowsOnly =>
      'La sincronizzazione viene utilizzata solo nell\'app per Windows.';

  @override
  String get teamCaseIgnored =>
      ' · team esistente, maiuscole/minuscole ignorate';

  @override
  String get teamClearSubtitle =>
      'Svuota il nome. Il pilota rimane non assegnato.';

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
    return 'Crea team “$name”';
  }

  @override
  String get teamNew => 'Nuovo team';

  @override
  String get teamUnassigned => 'Non assegnato';

  @override
  String get textSizeDefault => 'Predefinita';

  @override
  String get textSizeDescription =>
      'Rendi il testo più grande su questo dispositivo. Questa impostazione viene salvata per il tuo account e non viene condivisa con altri dispositivi. L\'impostazione della dimensione del testo del dispositivo continua ad essere applicata in aggiunta.';

  @override
  String get textSizeExtraLarge => 'Extra grande';

  @override
  String get textSizeHeading => 'Dimensione del testo';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizePreview => 'Esempio: Giro 3, Gruppo B, Pilota 12';

  @override
  String get textSizeSaveFailed =>
      'La dimensione del testo non può essere salvata. Rimarrà attiva fino alla chiusura dell\'app.';

  @override
  String get themeDark => 'Scuro';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeSaveFailed =>
      'Il tema non può essere salvato. Rimarrà attivo fino alla chiusura dell\'app.';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get timeZoneDescription =>
      'Gli orari mostrati nell\'app, come l\'ultimo salvataggio o sincronizzazione, utilizzano questo fuso orario. Gli orari visualizzati dai piloti utilizzano sempre il fuso orario del concorso. Questa impostazione segue il tuo account.';

  @override
  String get timeZoneDeviceButton => 'Usa il fuso orario di questo dispositivo';

  @override
  String get timeZoneFollowsDevice => 'Segue questo dispositivo.';

  @override
  String get timeZoneHeading => 'Fuso orario';

  @override
  String get timeZoneSaveFailed =>
      'Il fuso orario non può essere salvato. Rimarrà attivo fino alla chiusura dell\'app.';

  @override
  String unsyncedWarningBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifiche non sono state',
      one: '1 modifica non è stata',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'esse',
      one: 'essa',
    );
    return '$_temp0 inviata al servizio. Se continui, $_temp1 non potrà essere recuperata.';
  }

  @override
  String get unsyncedWarningCancel => 'Annulla';

  @override
  String get unsyncedWarningContinue => 'Continua comunque';

  @override
  String get unsyncedWarningTitle =>
      'Le modifiche non sono state sincronizzate';

  @override
  String get viewerBackToContests => 'Torna ai concorsi';

  @override
  String get viewerBackToReports => 'Torna ai Report';

  @override
  String get viewerBuildingPages => 'Creazione delle pagine…';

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
      'Impossibile caricare i punteggi per queste manche.';

  @override
  String get viewerDataLoadFailedText =>
      'Il foglio mostra ancora le ultime manche caricate.';

  @override
  String get viewerDataUnavailableBody =>
      'Non sono stati caricati da questo dispositivo o dal server. I tuoi filtri sono stati mantenuti.';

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
      'Nascondi i segni solo a schermo e le etichette di interruzione di pagina';

  @override
  String get viewerLoadingLabel => 'Caricamento dati del concorso…';

  @override
  String get viewerNoPages => 'Nessuna pagina';

  @override
  String get viewerNotFoundBody =>
      'Potrebbe essere stato eliminato o il link punta a un concorso a cui non hai più accesso. Non c\'è nulla da stampare.';

  @override
  String get viewerNotFoundTitle => 'Questo concorso non può essere trovato';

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
      'Prodotto dai dati su questo dispositivo.';

  @override
  String viewerOfflinePending(int count, String change) {
    return 'Prodotto dai dati su questo dispositivo. ${count}SMART_ARB_PH_1__ non ancora sincronizzati.';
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
    return 'Tutte le ${count}SMART_ARB_PH_1__. Digita 1 o 2-4 per stampare solo alcune.';
  }

  @override
  String viewerPagesToPrintHint(int count) {
    return 'Tutte le $count';
  }

  @override
  String viewerPagesToPrintSome(int count, int total, String word) {
    return '$count di ${total}SMART_ARB_PH_2__ verranno stampate.';
  }

  @override
  String get viewerPanelSubtitle =>
      'Le modifiche aggiornano il foglio immediatamente.';

  @override
  String get viewerPanelSummarySeparator => ' · ';

  @override
  String get viewerPaper => 'Carta';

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
      'Le pagine bianche vengono stampate esattamente come mostrato. Tutto ciò che le circonda è solo sullo schermo.';

  @override
  String get viewerPrintAsShownCompact =>
      'Le pagine bianche vengono stampate come mostrato';

  @override
  String get viewerPrintFailedLead => 'Impossibile stampare.';

  @override
  String get viewerPrintFailedText =>
      'Il sistema ha segnalato un errore della stampante. I filtri e le opzioni non sono stati modificati.';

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
    return '$setup · ${count}SMART_ARB_PH_2__';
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
      'I punteggi per questo report non sono stati caricati da questo dispositivo o dal server. I tuoi filtri sono stati mantenuti.';

  @override
  String get viewerUnavailableTitle =>
      'Impossibile leggere i dati del concorso';

  @override
  String get viewerUnknownReportBody =>
      'Il link non corrisponde a nessuno dei report della competizione. Non c\'è nulla da stampare.';

  @override
  String get viewerUnknownReportTitle => 'Questo report non esiste';

  @override
  String get viewerZoom => 'Zoom';

  @override
  String viewerZoomFitPrefix(String percent) {
    return 'Adattamento · $percent';
  }

  @override
  String get viewerZoomFitSwitchTo =>
      'Zoom: adattamento alla larghezza. Passa al 100 percento.';

  @override
  String viewerZoomFixedSwitchTo(String percent) {
    return 'Zoom $percent. Passa all\'adattamento alla larghezza.';
  }

  @override
  String get viewerZoomIn => 'Aumenta zoom';

  @override
  String get viewerZoomOut => 'Riduci zoom';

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
  String get wizardAfterCreateConfig =>
      'La pagina di configurazione della gara viene aperta.';

  @override
  String get wizardAfterCreateMatrix =>
      'La matrice di volo non è stata ancora creata. Il sorteggio può essere creato dalla schermata successiva.';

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
    return '$name è già nella gara.';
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
      'Un pilota può volare l\'ultimo gruppo di una manche e il primo gruppo della successiva.';

  @override
  String get wizardBackToBackFairness => 'La fairness del sorteggio diminuisce';

  @override
  String get wizardBackToBackFairnessBody =>
      'Escludere i piloti da voli consecutivi limita come il sorteggio può mescolare i piloti, quindi alcune combinazioni si ripetono più spesso.';

  @override
  String get wizardBackToBackTooSmall =>
      'Questo concorso è troppo piccolo per il vincolo';

  @override
  String wizardBackToBackTooSmallBody(int groups, String plural) {
    return 'Con $groups gruppo$plural, un pilota nell\'ultimo gruppo di una manche volerebbe anche nel primo gruppo della successiva. Usa almeno 3 gruppi o consenti i voli consecutivi.';
  }

  @override
  String get wizardBulkClear => 'Annulla selezione';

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
    return 'Alcuni valori impostati per $current non si applicano a $target e verranno cancellati:';
  }

  @override
  String wizardChangeDisciplineCancel(String discipline) {
    return 'Mantieni $discipline';
  }

  @override
  String get wizardChangeDisciplineConfirm => 'Cambia e cancella';

  @override
  String get wizardChangeDisciplineFootnote =>
      'Dettagli, partecipanti e opzioni di sorteggio restano come sono.';

  @override
  String get wizardChangeDisciplineGroupScore =>
      'Modalità e precisione del punteggio di gruppo, reimpostati ai nuovi valori predefiniti';

  @override
  String wizardChangeDisciplineLanding(String discipline) {
    return 'Tabella bonus di atterraggio $discipline';
  }

  @override
  String wizardChangeDisciplineRules(String discipline, String rules) {
    return 'Regole specifiche per $discipline ($rules)';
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
  String get wizardContestDetails => 'Dettagli della gara';

  @override
  String get wizardContestNameLabel => 'Nome della gara *';

  @override
  String get wizardContestParticipantsLabel => 'Partecipanti alla gara';

  @override
  String get wizardContestsLoadFailed => 'Impossibile caricare le gare.';

  @override
  String get wizardContinueDraft => 'Continuare la bozza?';

  @override
  String wizardContinueDraftBody(String when) {
    return 'Hai iniziato una gara che non è ancora stata creata$when. Continualala o inizia da capo ed eliminala.';
  }

  @override
  String get wizardContinueDraftButton => 'Continua bozza';

  @override
  String wizardCopyAllPilots(int count) {
    return 'Tutti i $count';
  }

  @override
  String get wizardCopyCopiesLabel => 'Copie';

  @override
  String get wizardCopyFromContest => 'Copia da una gara esistente';

  @override
  String get wizardCopyModeAllPilots => 'Configurazione + tutti i piloti';

  @override
  String get wizardCopyModeAllPilotsDesc =>
      'Ogni pilota della competizione di origine, con la sua classe.';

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
      'Seleziona alcuni piloti, con la loro classe, ad esempio per una finale.';

  @override
  String get wizardCopyNeverBrings =>
      'La copia non porta mai i punteggi, la matrice di volo, la cronologia delle pubblicazioni, gli inviti o la cronologia di audit.';

  @override
  String get wizardCopyNone => 'Nessuno';

  @override
  String get wizardCopyNotCopied => 'Non copiato';

  @override
  String get wizardCopyNotCopiedValue =>
      'Squadre, modelli, partecipanti non volanti, punteggi, matrice, cronologia delle pubblicazioni, inviti, cronologia delle verifiche';

  @override
  String get wizardCopyPerPilot => 'Per pilota';

  @override
  String get wizardCopyPerPilotValue => 'Partecipazione e classe';

  @override
  String get wizardCopyPilotsLabel => 'Piloti';

  @override
  String get wizardCopySourceLabel => 'Origine';

  @override
  String get wizardCopySourceSection => 'Origine della copia';

  @override
  String get wizardCopySummaryLabel => 'Riepilogo copia';

  @override
  String get wizardCopySummaryTitle => 'RIEPILOGO COPIA';

  @override
  String get wizardCountryLabel => 'Paese';

  @override
  String get wizardCreateContest => 'Crea gara';

  @override
  String get wizardCreatedAnnouncement => 'Gara creata.';

  @override
  String get wizardCreatedUnpublished => 'Creato non pubblicato e privato';

  @override
  String get wizardCreatedUnpublishedBody =>
      'Nessuno al di fuori della squadra della gara può vederlo. Lo pubblicherai più tardi dalla pagina di configurazione della gara.';

  @override
  String get wizardCreating => 'Creazione gara…';

  @override
  String get wizardCreatingAnnouncement => 'Creazione gara.';

  @override
  String get wizardCreatingContest =>
      'La gara sta venendo creata. Aspetta che finisca.';

  @override
  String get wizardDateHint => 'MMM G, AAAA';

  @override
  String get wizardDates => 'Date';

  @override
  String get wizardDetails => 'Dettagli';

  @override
  String get wizardDetailsFieldContestName => 'Nome della gara';

  @override
  String get wizardDetailsFieldEndDate => 'Data di fine';

  @override
  String get wizardDetailsFieldStartDate => 'Data di inizio';

  @override
  String get wizardDetailsFieldVenue => 'Sede / ospite';

  @override
  String get wizardDiscardDraft => 'Scartare la bozza?';

  @override
  String wizardDiscardDraftBody(String when) {
    return 'Una bozza salvata$when non può essere aperta da questa versione dell\'app. Scartala per iniziare una nuova gara.';
  }

  @override
  String get wizardDiscardDraftButton => 'Scarta bozza';

  @override
  String wizardDisciplineChanged(String discipline) {
    return 'Disciplina cambiata in $discipline. I valori incompatibili sono stati cancellati.';
  }

  @override
  String get wizardDisciplineDefault => 'predefinito';

  @override
  String get wizardDisciplineNote =>
      'Questi sono i valori predefiniti iniziali. È possibile sovrascrivere i tempi dei task, i bonus di atterraggio e le regole dopo la creazione della gara, nella pagina di configurazione della gara.';

  @override
  String get wizardDisciplineSection => 'Disciplina';

  @override
  String get wizardDisciplineUnsupported => 'Non ancora supportato';

  @override
  String get wizardDraftExplanation =>
      'Una bozza alla volta. Viene conservata su questo dispositivo e non viene elencata tra i concorsi.';

  @override
  String get wizardDraftKeptNote =>
      'La configurazione in corso viene mantenuta fino alla chiusura dell\'app o alla creazione della gara.';

  @override
  String get wizardDraftNotDeleted =>
      'Gara creata, ma la bozza salvata non poteva essere eliminata. Potrebbe essere offerta di nuovo; scegli Inizia da zero.';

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
  String get wizardDrawModeManOnMan => 'Uomo contro uomo';

  @override
  String get wizardDrawModeManOnManDesc =>
      'Gruppi casuali ogni round, mescolati in modo che i piloti incontrino il maggior numero possibile di altri piloti.';

  @override
  String get wizardDrawModeSeeded => 'Uomo contro uomo con seeding';

  @override
  String get wizardDrawModeSeededDesc =>
      'Dopo i round con seeding, i piloti con punteggi simili volano insieme.';

  @override
  String wizardDrawModeUnavailable(String reason) {
    return 'Non disponibile mentre la protezione della squadra è attiva. $reason Disattiva la protezione della squadra per selezionarla.';
  }

  @override
  String get wizardDrawModeWhyExclusive =>
      'I sorteggi con seeding posizionano i piloti in base alla classifica, quindi non possono anche mantenere i compagni di squadra in gruppi separati.';

  @override
  String get wizardDropAfterRound => 'Eliminazione dopo il round';

  @override
  String get wizardDropAfterRoundDesc =>
      'Una volta completate questo numero di manche, la manche peggiore di ciascun pilota viene esclusa.';

  @override
  String get wizardDropDisabled => 'Disabilitato';

  @override
  String get wizardDropOne => 'Uno scartato';

  @override
  String get wizardDropTwo => 'Due scartati';

  @override
  String get wizardDroppedRoundsDesc =>
      'Le peggiori manche escluse dal totale di ciascun pilota.';

  @override
  String get wizardDroppedRoundsLabel => 'Manche scartate';

  @override
  String get wizardDroppedRoundsNeedFixing =>
      'I round eliminati richiedono correzioni';

  @override
  String get wizardEdit => 'Modifica';

  @override
  String get wizardEnabledOptions => 'Opzioni abilitate';

  @override
  String get wizardEndDateHelp => 'Data di fine';

  @override
  String get wizardEndDateLabel => 'Data di fine *';

  @override
  String wizardFewPilotsBanner(int count) {
    return 'Solo $count piloti di punteggio';
  }

  @override
  String get wizardFewPilotsBannerBody =>
      'Puoi continuare. Con meno di 3 piloti, usa 1 gruppo per round.';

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
  String get wizardFirstDropLabel => 'Primo scarto dopo la manche';

  @override
  String get wizardFromSource => 'Dall\'origine';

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
      'Normalizzato: punti di volo più bonus di atterraggio, normalizzato a 1000 in ogni gruppo.';

  @override
  String get wizardGroupScoreRaw => 'Grezzo';

  @override
  String get wizardGroupScoreRawDesc =>
      'Grezzo: punti di volo più bonus di atterraggio, non normalizzato.';

  @override
  String get wizardGroupScoreTime => 'Tempo';

  @override
  String get wizardGroupScoreTimeDesc =>
      'Tempo: il tempo di volo è normalizzato a 1000 in ogni gruppo, quindi viene aggiunto il bonus di atterraggio.';

  @override
  String wizardGroupScoreTraditional(String discipline) {
    return 'Non più un concorso tradizionale $discipline';
  }

  @override
  String wizardGroupScoreTraditionalBody(String discipline, String mode) {
    return '$discipline usa il punteggio di gruppo $mode per impostazione predefinita.';
  }

  @override
  String get wizardGroupSettingsBlocked =>
      'Le impostazioni del gruppo sono bloccate';

  @override
  String get wizardGroupsAndRounds => 'Gruppi e round';

  @override
  String get wizardGroupsPerRound => 'Gruppi per round';

  @override
  String wizardGroupsRange(int min, int max, int scoring) {
    return 'Tra $min e $max per $scoring piloti in valutazione.';
  }

  @override
  String get wizardIfOn => 'Se attivo: ';

  @override
  String get wizardInParticipants => 'In Partecipanti: ';

  @override
  String get wizardIntroDetailsCopySource =>
      'Dai un nome alla gara e indica dove si svolge. Puoi anche partire da una gara precedente.';

  @override
  String get wizardIntroDiscipline =>
      'Scegli una disciplina. Imposta il task predefinito, il bonus di atterraggio e le regole di punteggio.';

  @override
  String get wizardIntroDrawOptions =>
      'Imposta come vengono raggruppati i piloti. Il matrice viene estratto dopo la creazione della gara.';

  @override
  String get wizardIntroParticipantOptions =>
      'Attiva solo ciò che serve per questa gara. Ogni opzione aggiunge colonne al passaggio Partecipanti.';

  @override
  String get wizardIntroParticipants =>
      'Aggiungi piloti e assistenti. Ogni pilota di punteggio ha bisogno delle colonne contrassegnate con *.';

  @override
  String get wizardIntroScoringPublication =>
      'Rivedi i valori predefiniti per questa disciplina e modifica ciò che questa gara fa in modo diverso.';

  @override
  String get wizardIntroSummaryCreate =>
      'Controlla ogni sezione, poi crea la gara.';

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
  String get wizardLaneNone => 'Nessuna';

  @override
  String get wizardLaneRandom => 'Casuale';

  @override
  String get wizardLanes => 'Corsie';

  @override
  String get wizardLeave => 'Lascia';

  @override
  String get wizardLeaveBody =>
      'La tua bozza è conservata su questo dispositivo. Puoi completarla più tardi da Gare.';

  @override
  String get wizardLeaveErrors =>
      'I campi con errori in questo passaggio devono essere corretti prima che la gara possa essere creata.';

  @override
  String get wizardLeaveSaveFailed =>
      'I tuoi ultimi cambiamenti non hanno potuto essere salvati e andranno persi.';

  @override
  String get wizardLeaveTitle => 'Lasciare la nuova gara?';

  @override
  String get wizardLeftMessage =>
      'Hai lasciato la procedura guidata. La tua bozza è conservata.';

  @override
  String get wizardLoadingSource =>
      'Caricamento della configurazione e dell\'elenco dei piloti…';

  @override
  String get wizardLocation => 'Posizione';

  @override
  String get wizardMatrixNotDrawn => 'La matrice non viene disegnata qui';

  @override
  String get wizardMatrixNotDrawnBody =>
      'Dopo aver creato la gara, disegna la matrice dalla configurazione della gara. Utilizzerà queste impostazioni.';

  @override
  String get wizardMinPilotsBanner => 'Aggiungi almeno 2 piloti di punteggio';

  @override
  String get wizardMinPilotsBannerBody =>
      'Una gara richiede 2 o più piloti di punteggio. I ruoli non volanti non contano.';

  @override
  String wizardMinimumGroups(int min, int team) {
    return 'Minimo $min: la protezione della squadra mantiene i $team piloti della tua squadra più grande in gruppi separati.';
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
  String get wizardMore => 'Più';

  @override
  String get wizardName => 'Nome';

  @override
  String get wizardNeedsAtLeast2 => 'Servono almeno 2 piloti di punteggio';

  @override
  String wizardNeedsAttention(String title) {
    return '$title richiede attenzione.';
  }

  @override
  String wizardNeedsFixing(int count) {
    return 'Da correggere ($count)';
  }

  @override
  String wizardNeedsFixingFilter(int count) {
    return 'Richiede correzioni ($count)';
  }

  @override
  String get wizardNewContest => 'Nuova gara';

  @override
  String wizardNext(String title) {
    return 'Avanti: $title';
  }

  @override
  String get wizardNoContests => 'Non ci sono ancora gare da copiare.';

  @override
  String get wizardNoLaneAssignment => 'Nessuna assegnazione di corsia';

  @override
  String wizardNoMatch(String query) {
    return 'Nessuno in questa gara corrisponde a “$query”.';
  }

  @override
  String get wizardNoParticipants => 'Nessun partecipante al momento';

  @override
  String get wizardNoParticipantsBody =>
      'Trova persone per nome o email qui sopra, oppure aggiungi qualcuno di nuovo. La gara richiede almeno 2 piloti di punteggio.';

  @override
  String get wizardNoParticipantsHelp =>
      'Cerca persone per nome o email qui sopra, oppure aggiungi una nuova persona. Il concorso richiede almeno 2 piloti in gara.';

  @override
  String get wizardNoPilotsChosen => 'Nessun pilota selezionato';

  @override
  String get wizardNonFlying => 'Non volanti';

  @override
  String wizardNonFlyingCount(int count) {
    return '$count non volanti';
  }

  @override
  String get wizardNoneAssigned => 'Nessuna assegnata';

  @override
  String get wizardNotCopying => 'Nessuna copia';

  @override
  String get wizardNotCreated => 'La gara non è stata creata';

  @override
  String wizardNotCreatedBody(String error) {
    return '$error Tutto ciò che hai inserito viene mantenuto nella bozza.';
  }

  @override
  String get wizardOff => 'Disattivo';

  @override
  String wizardOfflineNote(String local) {
    return 'Sei offline. Le gare pubbliche possono essere cercate quando sarai di nuovo online. $local sono ancora disponibili.';
  }

  @override
  String get wizardOn => 'Attivo';

  @override
  String get wizardOnThisDevice => 'Su questo dispositivo';

  @override
  String get wizardOptionClassesDesc =>
      'Classifica i piloti in classi come Open o Sportsman.';

  @override
  String get wizardOptionClassesEffect =>
      'Aggiunge una colonna Classe obbligatoria per ogni pilota in gara.';

  @override
  String get wizardOptionClassesTitle => 'Classi';

  @override
  String get wizardOptionModelsDesc =>
      'Registra i modelli che ogni pilota vola.';

  @override
  String get wizardOptionModelsEffect =>
      'Aggiunge una colonna Modelli per la valutazione dei piloti.';

  @override
  String get wizardOptionModelsNote =>
      'Aggiungi modelli in qualsiasi momento. Un pilota senza modello non blocca mai la competizione.';

  @override
  String get wizardOptionModelsTitle => 'Modelli dei piloti';

  @override
  String get wizardOptionPilotNumbersDesc =>
      'Assegna a ogni pilota un numero per questa competizione.';

  @override
  String get wizardOptionPilotNumbersEffect =>
      'Aggiunge una colonna N. pilota. I numeri vengono assegnati al primo sorteggio.';

  @override
  String get wizardOptionPilotNumbersNote =>
      'Qualsiasi numero mostrato prima del primo sorteggio è etichettato come provvisorio.';

  @override
  String get wizardOptionPilotNumbersTitle =>
      'Numeri pilota della competizione';

  @override
  String get wizardOptionRolesDesc =>
      'Includi persone non in volo come cronometristi e il CD.';

  @override
  String get wizardOptionRolesEffect =>
      'Aggiunge una colonna Ruolo. Le nuove persone iniziano come Pilota. I ruoli non in volo non hanno righe di punteggio.';

  @override
  String get wizardOptionRolesTitle => 'Ruoli nella competizione';

  @override
  String get wizardOptionTeamsDesc =>
      'Raggruppa i piloti in squadre per un punteggio di squadra.';

  @override
  String get wizardOptionTeamsEffect =>
      'Aggiunge una colonna Squadra. Digita un nome per creare una squadra. I piloti senza squadra sono non assegnati. La protezione di squadra diventa disponibile nelle opzioni di sorteggio.';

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
      other: '$count partecipanti richiedono correzione.',
      one: '1 partecipante richiede correzione.',
    );
    return '$_temp0';
  }

  @override
  String wizardParticipantsNeedFixingBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partecipanti richiedono correzioni prima di continuare',
      one: '1 partecipante richiede correzioni prima di continuare',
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
    return 'con $groups gruppi, alcuni avrebbero meno di 2 piloti in gara. Usa $max o meno.';
  }

  @override
  String wizardPilotsPerGroupCount(
    int scoring,
    int groups,
    String plural,
    int min,
    int max,
  ) {
    return '$scoring piloti in gara in $groups gruppo$plural · gruppo più piccolo $min, più grande $max';
  }

  @override
  String wizardPilotsPerGroupCountNoGroups(int scoring) {
    return '$scoring piloti in gara';
  }

  @override
  String get wizardPilotsPerGroupEnter1 => 'inserisci almeno 1 gruppo.';

  @override
  String get wizardPilotsPerGroupOk =>
      'ogni gruppo ha almeno 2 piloti in gara.';

  @override
  String wizardPilotsPerGroupProtection(int min, int team) {
    return 'la protezione di squadra richiede almeno $min gruppi. La tua squadra più grande ha $team piloti in gara.';
  }

  @override
  String get wizardPilotsPerGroupProtectionOff =>
      'La protezione di squadra è disattivata, quindi i compagni di squadra possono condividere un gruppo.';

  @override
  String get wizardPilotsPerGroupTitle =>
      'PILOTI PER GRUPPO · AGGIORNATO DURANTE LA MODIFICA';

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
    return 'Esempio: 987.4567 → $result';
  }

  @override
  String get wizardPrecisionLabel => 'Precisione decimale del punteggio totale';

  @override
  String get wizardPreliminaryRounds => 'Round preliminari';

  @override
  String get wizardPublic => 'Pubblico';

  @override
  String get wizardPublicNeedsConnection => 'Pubblico (richiede connessione)';

  @override
  String wizardPublicUnavailable(String local) {
    return 'La ricerca delle gare pubbliche non è ancora disponibile. Copia da $local per ora.';
  }

  @override
  String get wizardPublicUpdateAutomatic => 'Automatico';

  @override
  String get wizardPublicUpdateAutomaticDesc =>
      'I risultati pubblici vengono aggiornati man mano che vengono inseriti i punteggi.';

  @override
  String get wizardPublicUpdateDesc =>
      'Quando i risultati pubblici vengono aggiornati una volta pubblicato il concorso.';

  @override
  String get wizardPublicUpdateLabel => 'Politica di aggiornamento pubblico';

  @override
  String get wizardPublicUpdateManual => 'Manuale';

  @override
  String get wizardPublicUpdateManualDesc =>
      'I risultati pubblici vengono aggiornati solo quando pubblichi.';

  @override
  String get wizardPublicUpdateRoundCompletion => 'Al completamento del round';

  @override
  String get wizardPublicUpdateRoundCompletionDesc =>
      'I risultati pubblici vengono aggiornati quando un round è completato.';

  @override
  String get wizardRegionLabel => 'Stato / provincia';

  @override
  String get wizardRemoveSource => 'Rimuovi origine';

  @override
  String get wizardRequired => '* Obbligatorio';

  @override
  String get wizardResetToDefault => 'Ripristina predefinito';

  @override
  String get wizardRetry => 'Riprova';

  @override
  String get wizardRetrySave => 'Riprova a salvare';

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
  String get wizardRounds => 'Mancate';

  @override
  String get wizardRoundsAppendNote =>
      'I round possono essere aggiunti dopo l\'inizio della competizione.';

  @override
  String get wizardRoundsGroups => 'Mancate e gruppi';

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
  String get wizardScoringPilots => 'Piloti di punteggio';

  @override
  String wizardScoringPilotsCount(int count) {
    return '$count piloti di punteggio';
  }

  @override
  String get wizardSecondDropAfterRound => 'Seconda eliminazione dopo il round';

  @override
  String get wizardSecondDropDesc =>
      'Una volta completate questo numero di manche, anche la seconda manche peggiore viene esclusa. Deve essere successiva alla prima.';

  @override
  String get wizardSecondDropLater =>
      'Il secondo scarto deve avvenire dopo il primo.';

  @override
  String get wizardSeededRounds => 'Round con sorteggio';

  @override
  String get wizardSeededRoundsAtLeast1 => 'Almeno 1 round con seeding';

  @override
  String get wizardSeededRoundsDesc =>
      'Round uomo contro uomo volati prima dell\'inizio del seeding. Minimo 1.';

  @override
  String get wizardSeededUnavailableNote =>
      'Non disponibile con Uomo contro uomo con seeding';

  @override
  String get wizardSeededUnavailableNote2 =>
      'Uomo contro uomo con seeding non è più disponibile';

  @override
  String get wizardSeededUnavailableNote2Body =>
      'I due non possono essere combinati. Disattiva questa opzione se desideri un sorteggio con seeding.';

  @override
  String wizardSeededUnavailableNoteBody(String reason) {
    return '$reason Scegli Uomo contro uomo per utilizzare la protezione della squadra.';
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
  String get wizardSourceContest => 'Gara di origine';

  @override
  String wizardSourceFailed(String name) {
    return 'Impossibile caricare “$name”';
  }

  @override
  String get wizardSourceFailedBody =>
      'La gara non è stata caricata. Riprova, oppure rimuovi l\'origine e continua senza copia.';

  @override
  String get wizardSourceRemoved =>
      'Origine rimossa. Puoi continuare senza copia.';

  @override
  String get wizardStartDateHelp => 'Data di inizio';

  @override
  String get wizardStartDateLabel => 'Data di inizio *';

  @override
  String get wizardStartFresh => 'Inizia da capo';

  @override
  String get wizardStepComplete => 'Completato';

  @override
  String get wizardStepCurrent => 'Passo corrente';

  @override
  String get wizardStepCurrentNeedsAttention =>
      'Corrente · richiede attenzione';

  @override
  String get wizardStepDetailsCopySource => 'Dettagli e copia sorgente';

  @override
  String get wizardStepDiscipline => 'Disciplina';

  @override
  String get wizardStepDrawOptions => 'Opzioni sorteggio';

  @override
  String wizardStepHeader(int step, int total) {
    return 'PASSO $step DI $total';
  }

  @override
  String get wizardStepListLabel => 'Passi della procedura guidata';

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
  String get wizardStepScoringPublication => 'Punteggi e pubblicazione';

  @override
  String get wizardStepSummaryCreate => 'Riepilogo e creazione';

  @override
  String get wizardStepVisited => 'Visitato';

  @override
  String wizardStepsComplete(int complete, int total) {
    return '$complete di $total passaggi completati';
  }

  @override
  String get wizardTask => 'Compito';

  @override
  String wizardTeamCount(String count) {
    return '$count per il punteggio di squadra';
  }

  @override
  String get wizardTeamPilotCountHelper =>
      'I migliori N piloti per squadra determinano il punteggio di squadra.';

  @override
  String get wizardTeamPilotCountLabel =>
      'Piloti conteggiati per il punteggio di squadra *';

  @override
  String get wizardTeamProtection => 'Protezione della squadra';

  @override
  String get wizardTeamProtectionAvailable =>
      'La protezione delle squadre è ora disponibile nelle opzioni di estrazione. Mantiene i compagni di squadra fuori dallo stesso gruppo.';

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
      'Attiva le squadre nelle opzioni dei partecipanti per utilizzare la protezione della squadra.';

  @override
  String get wizardTeamsTurnedOff =>
      'Squadre disattivate. Le assegnazioni di squadra e i non piloti sono stati rimossi.';

  @override
  String get wizardTimeLabel => 'Tempo';

  @override
  String get wizardTimeZoneDefault =>
      'Predefinito dal paese, altrimenti il fuso orario di questo dispositivo.';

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
    return 'Le assegnazioni di squadra vengono rimosse da $count partecipante$plural ($teams squadra$teamPlural).';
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
          '$count partecipanti che non sono piloti vengono rimossi dalla gara.',
      one: '1 partecipante che non è un pilota viene rimosso dalla gara.',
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
    return 'La data di fine non può essere precedente alla data di inizio ($start).';
  }

  @override
  String get wizardValidationEndDateFormat => 'Usa una data come 15 nov 2026.';

  @override
  String get wizardValidationEnterEndDate => 'Inserisci una data di fine.';

  @override
  String get wizardValidationEnterName =>
      'Inserisci un nome per la competizione.';

  @override
  String get wizardValidationEnterStartDate => 'Inserisci una data di inizio.';

  @override
  String get wizardValidationEnterVenue =>
      'Inserisci la sede o il club ospitante.';

  @override
  String wizardValidationGroupsMax(int max) {
    return 'Usa $max o meno in modo che ogni gruppo abbia almeno 2 piloti in gara.';
  }

  @override
  String wizardValidationGroupsMin(int min) {
    return 'La protezione di squadra richiede almeno $min gruppi.';
  }

  @override
  String wizardValidationMustBeAfterRound(int round) {
    return 'Deve essere dopo la manche $round.';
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
      'Nome del campo o del club organizzatore come dovrebbe apparire nei risultati.';

  @override
  String get wizardVenueHost => 'Sede / organizzatore';

  @override
  String get wizardVenueLabel => 'Sede / organizzatore *';

  @override
  String get wizardVisibility => 'Visibilità';

  @override
  String get wizardYourContests => 'Le tue gare';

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
  String get workspaceArchiveButton => 'Archivia concorso';

  @override
  String get workspaceArchiveNotArchived => 'Non archiviato';

  @override
  String get workspaceArchiveScope =>
      'L\'archiviazione sposta un concorso da parte in questa installazione.';

  @override
  String get workspaceArchiveUnavailable =>
      'L\'archiviazione non è ancora disponibile: il server non ha un\'azione di archiviazione.';

  @override
  String get workspaceAttentionIncomplete =>
      'Questo elenco potrebbe non essere completo';

  @override
  String get workspaceAttentionLoading =>
      'Verifica di ciò che richiede attenzione…';

  @override
  String get workspaceAttentionTitle => 'Richiede attenzione';

  @override
  String get workspaceAttentionUnknown =>
      'Impossibile determinare cosa richiede attenzione';

  @override
  String get workspaceBannerOfflineLocal =>
      'Offline. La valutazione e gli altri controlli continuano a funzionare su questo dispositivo e verranno sincronizzati quando sarai di nuovo online. La pubblicazione, la visibilità e la rimozione dall\'elenco richiedono una connessione.';

  @override
  String get workspaceBannerOfflineNoLocal =>
      'Offline. Le modifiche non possono essere salvate finché non sarai di nuovo online; ciò che è sullo schermo potrebbe non essere aggiornato.';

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
    return 'Impossibile raggiungere il server Soar Score. Viene mostrata la copia di questo dispositivo di $copyTime. La valutazione funziona ancora qui e verrà sincronizzata; la pubblicazione, la visibilità e la rimozione dall\'elenco sono disattivate finché il server non sarà di nuovo disponibile.';
  }

  @override
  String get workspaceChecklistLoadFailed =>
      'Impossibile caricare l\'elenco di configurazione.';

  @override
  String get workspaceChecklistLoading =>
      'Caricamento dell\'elenco di configurazione…';

  @override
  String get workspaceChecklistOptional => 'Facoltativo';

  @override
  String get workspaceChecklistOptionalNote =>
      'Non necessario per eseguire il concorso';

  @override
  String get workspaceChecklistTitle => 'Elenco di configurazione';

  @override
  String get workspaceCompleteAllClear =>
      'Ogni volo ha un punteggio e ogni manche è stata volata.';

  @override
  String get workspaceCompleteBody =>
      'Il completamento chiude la valutazione dei partecipanti e termina l\'occultamento dei risultati. Non c\'è modo di tornare allo stato In corso. Le correzioni dei punteggi autorizzate restano possibili.';

  @override
  String get workspaceCompleteButton => 'Completa concorso';

  @override
  String get workspaceCompleteLifecycle =>
      'Ciclo di vita: In corso → Completato';

  @override
  String workspaceCompleteMissingScores(int count, String word) {
    return '• ${count}SMART_ARB_PH_1__ nessun punteggio';
  }

  @override
  String get workspaceCompleteScope =>
      'Il completamento termina il concorso: la valutazione si chiude e i risultati sono definitivi.';

  @override
  String get workspaceCompleteScoresUnknown =>
      'I punteggi non hanno potuto essere caricati, quindi i punteggi mancanti e le manche non volate non sono elencati.';

  @override
  String get workspaceCompleteStillOpen => 'Ancora aperto:';

  @override
  String get workspaceCompleteTitle => 'Concorso completato?';

  @override
  String workspaceCompleteUnflownRounds(String word, String rounds) {
    return '• ${word}SMART_ARB_PH_1__ non volate';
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
  String get workspaceControlScoring => 'Punteggio dei partecipanti';

  @override
  String get workspaceFactsDates => 'Date';

  @override
  String get workspaceFactsHost => 'Organizzatore';

  @override
  String get workspaceFactsLocation => 'Luogo';

  @override
  String get workspaceFactsTimezone => 'Fuso orario';

  @override
  String get workspaceFactsTitle => 'Concorso';

  @override
  String workspaceLoadFailedBody(String message) {
    return '$message Niente è cambiato.';
  }

  @override
  String get workspaceLoadFailedRetry => 'Riprova';

  @override
  String get workspaceLoadFailedTitle => 'Impossibile caricare questo concorso';

  @override
  String get workspaceLoadingLabel => 'Caricamento concorso';

  @override
  String get workspaceLockBody =>
      'Il concorso può ancora essere visualizzato e pubblicato. Il blocco non lo completa né chiude la valutazione dei partecipanti.';

  @override
  String get workspaceLockButton => 'Blocca amministrazione';

  @override
  String get workspaceLockConfigItem => '• Configurazione del concorso';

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
  String get workspaceLockTitle => 'Blocco amministrazione?';

  @override
  String get workspaceNextStepFailed =>
      'Non è stato possibile calcolare il passo successivo.';

  @override
  String get workspaceNextStepLoading => 'Calcolo del passo successivo…';

  @override
  String get workspaceNextStepUnavailable =>
      'Alcune informazioni non sono state caricate.';

  @override
  String get workspaceNoApiClient => 'Nessun client API disponibile.';

  @override
  String get workspaceNotFoundBack => 'Torna ai Concorsi';

  @override
  String get workspaceNotFoundBody =>
      'Questo link non corrisponde a un concorso su questo dispositivo o sul server. Potrebbe essere stato eliminato o il link è incompleto.';

  @override
  String get workspaceNotFoundTitle => 'Concorso non trovato';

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
  String get workspaceSectionChecklist => 'Elenco di configurazione';

  @override
  String get workspaceSectionControls => 'Controlli della gara';

  @override
  String get workspaceSectionFacts => 'Fatti del concorso';

  @override
  String workspaceSectionGoesHere(String label) {
    return '$label va qui';
  }

  @override
  String get workspaceSectionInvitations => 'Inviti ai piloti';

  @override
  String get workspaceSectionNextStep => 'Prossimo passo';

  @override
  String get workspaceSectionProgress => 'Avanzamento del turno';

  @override
  String get workspaceStatusTitle => 'Stato';

  @override
  String get workspaceSuggestionDismissed =>
      'Suggerimento ignorato. Tornerà se passeranno altre 48 ore senza punteggi.';
}
