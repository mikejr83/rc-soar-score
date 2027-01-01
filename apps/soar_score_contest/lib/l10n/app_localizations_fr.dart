// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get aboutHeading => 'À propos';

  @override
  String get aboutLicencesOnThisDevice => 'Licences sur cet appareil';

  @override
  String get aboutLicencesOnThisDeviceHint =>
      'Fonctionne sans connexion réseau';

  @override
  String get aboutLinkFailed =>
      'Impossible d\'ouvrir le lien. Vérifiez votre connexion réseau et réessayez.';

  @override
  String get aboutOpenSourceLicences => 'Licences open source';

  @override
  String get aboutOpenSourceLicencesHint =>
      'Ouvre la liste sur le site web RC Soar Score';

  @override
  String get aboutPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get aboutSourceCode => 'Code source (AGPL-3.0)';

  @override
  String get aboutSupport => 'Obtenir de l\'assistance';

  @override
  String get aboutTermsOfService => 'Conditions d\'utilisation';

  @override
  String get accountSyncIntro =>
      'Les décisions que vos appareils n\'ont pas pu prendre seuls attendent ici.';

  @override
  String activityActorAccount(String id) {
    return 'Compte $id';
  }

  @override
  String get activityActorSystem => 'Système';

  @override
  String get activityActorYou => 'Vous';

  @override
  String activityCloseScoring(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Vous avez fermé la notation des participants',
      'other': 'La notation des participants a été fermée',
    });
    return '$_temp0';
  }

  @override
  String activityComplete(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Vous avez terminé le concours. La notation des participants a été fermée.',
      'other': 'Le concours a été terminé. La notation des participants a été fermée.',
    });
    return '$_temp0';
  }

  @override
  String activityConfigurationSaved(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Vous avez enregistré la configuration du concours',
      'other': 'La configuration du concours a été enregistrée',
    });
    return '$_temp0';
  }

  @override
  String get activityEmpty => 'Rien ne s\'est passé pour l\'instant';

  @override
  String get activityFailed => 'L\'activité récente n\'a pas pu être chargée.';

  @override
  String get activityFilterAll => 'Tout';

  @override
  String get activityFilterConfiguration => 'Configuration';

  @override
  String get activityFilterContest => 'Concours et pilotes';

  @override
  String get activityFilterLabel => 'Afficher';

  @override
  String get activityFilterMatrix => 'Matrice';

  @override
  String get activityFilterPublication => 'Publication';

  @override
  String get activityFilterScores => 'Corrections de scores';

  @override
  String get activityHeading => 'Activité récente';

  @override
  String get activityLoading => 'Chargement de l\'activité récente…';

  @override
  String activityLock(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Vous avez verrouillé l\'administration',
      'other': 'L\'administration a été verrouillée',
    });
    return '$_temp0';
  }

  @override
  String activityMatrixDrawn(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Vous avez tiré la matrice',
      'other': 'La matrice a été tirée',
    });
    return '$_temp0';
  }

  @override
  String activityOpenScoring(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Vous avez ouvert la notation des participants',
      'other': 'La notation des participants a été ouverte',
    });
    return '$_temp0';
  }

  @override
  String get activityPageEmpty => 'Rien ne s\'est passé pour l\'instant';

  @override
  String get activityPageEmptyFiltered => 'Aucune activité de ce type';

  @override
  String get activityPageEmptyFilteredBody =>
      'Choisissez un autre type, ou affichez tout.';

  @override
  String get activityPageEnd => 'C\'est tout';

  @override
  String get activityPageFailed => 'L\'activité n\'a pas pu être chargée';

  @override
  String get activityPageIncomplete =>
      'Les résultats publiés n\'ont pas pu être chargés, des publications peuvent donc manquer dans cette liste.';

  @override
  String get activityPageIntro =>
      'Tout ce que les directeurs du concours ont fait, du plus récent au plus ancien. Les heures sont dans le fuseau horaire du concours.';

  @override
  String get activityPageLoadMore => 'Charger plus';

  @override
  String get activityPageLoading => 'Chargement de l\'activité…';

  @override
  String get activityPageMoreFailed =>
      'Plus d\'activité n\'a pas pu être chargée.';

  @override
  String get activityPageNotFound => 'Ce concours n\'a pas été trouvé';

  @override
  String get activityPageOffline =>
      'Vous êtes hors ligne. Affichage de ce qui a été chargé ; Réessayer fonctionne une fois que vous êtes de nouveau en ligne.';

  @override
  String get activityPageShowEverything => 'Tout afficher';

  @override
  String activityPilotReinstated(String actor, String pilot) {
    String _temp0 = intl.Intl.selectLogic(pilot, {
      'none': 'un pilote',
      'other': 'le pilote $pilot',
    });
    String _temp1 = intl.Intl.selectLogic(pilot, {
      'none': 'Un pilote',
      'other': 'Le pilote $pilot',
    });
    String _temp2 = intl.Intl.selectLogic(actor, {
      'you': 'Vous avez réintégré $_temp0',
      'other': '$_temp1 a été réintégré',
    });
    return '$_temp2';
  }

  @override
  String activityPilotRetired(String actor, String pilot, int round) {
    String _temp0 = intl.Intl.selectLogic(pilot, {
      'none': 'un pilote',
      'other': 'le pilote $pilot',
    });
    String _temp1 = intl.Intl.selectLogic(pilot, {
      'none': 'Un pilote',
      'other': 'Le pilote $pilot',
    });
    String _temp2 = intl.Intl.selectLogic(actor, {
      'you': 'Vous avez retiré $_temp0 de la manche $round',
      'other': '$_temp1 a été retiré de la manche $round',
    });
    return '$_temp2';
  }

  @override
  String activityPublication(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Vous avez mis à jour les résultats publiés',
      'other': 'Les résultats publiés ont été mis à jour',
    });
    return '$_temp0';
  }

  @override
  String get activityRetry => 'Réessayer';

  @override
  String activityScoreCorrected(String actor, String pilot, int round) {
    String _temp0 = intl.Intl.selectLogic(pilot, {
      'none': 'un pilote',
      'other': 'le pilote $pilot',
    });
    String _temp1 = intl.Intl.selectLogic(pilot, {
      'none': 'un pilote',
      'other': 'le pilote $pilot',
    });
    String _temp2 = intl.Intl.selectLogic(actor, {
      'you': 'Vous avez corrigé un score pour $_temp0 dans la manche $round',
      'other': 'Un score a été corrigé pour $_temp1 dans la manche $round',
    });
    return '$_temp2';
  }

  @override
  String activityUnlock(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Vous avez déverrouillé l\'administration',
      'other': 'L\'administration a été déverrouillée',
    });
    return '$_temp0';
  }

  @override
  String get activityViewAll => 'Tout afficher';

  @override
  String get appearanceDescription =>
      'Choisissez un aspect clair ou sombre, ou suivez votre appareil. Cela est enregistré sur cet appareil pour votre compte et n\'est pas partagé avec d\'autres appareils.';

  @override
  String get appearanceHeading => 'Apparence';

  @override
  String get cancelButton => 'Annuler';

  @override
  String get cardsAddTeam => 'Ajouter une équipe';

  @override
  String get cardsAddTeamHint =>
      'Ajouter les pilotes d\'une équipe à la sélection';

  @override
  String get cardsAutomatic => 'Automatique';

  @override
  String cardsCardSemantics(String pilot) {
    return 'Carte de notation, $pilot';
  }

  @override
  String get cardsClearShown => 'Effacer les éléments affichés';

  @override
  String get cardsFourPerPage => 'Quatre par page';

  @override
  String get cardsGroup => 'Cartes';

  @override
  String get cardsHalfPage => 'Cartes de demi-page';

  @override
  String get cardsIncludeRetired => 'Inclure les pilotes à la retraite';

  @override
  String get cardsIncludeRetiredHelp =>
      'Les pilotes à la retraite sont marqués « Retraité » sur leurs cartes.';

  @override
  String cardsMarginLabel(String label) {
    return 'Marge $label';
  }

  @override
  String get cardsMarginStandard => 'Standard';

  @override
  String get cardsMarginStandardHelp =>
      '6,35 mm (¼ po) à partir du bord du papier.';

  @override
  String get cardsMarginWide => 'Large';

  @override
  String get cardsMarginWideHelp =>
      '10 mm du bord du papier, pour une imprimatrice qui découpe les cartes.';

  @override
  String get cardsNoCards => 'Aucune carte';

  @override
  String cardsNoPilotMatches(String query) {
    return 'Aucun pilote ne correspond à « $query ».';
  }

  @override
  String get cardsNoPilotsYet =>
      'Aucun pilote dans ce concours pour le moment.';

  @override
  String get cardsNoRoundsInRange => 'Aucun tour dans la plage.';

  @override
  String get cardsOptions => 'Options';

  @override
  String cardsPageLabel(int page, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cartes',
      one: 'carte',
    );
    return 'Page $page, $count $_temp0';
  }

  @override
  String cardsPilotCount(int count, int total) {
    return '$count sur $total sélectionnés';
  }

  @override
  String get cardsPilotList => 'Liste des pilotes';

  @override
  String get cardsPilotsHeading => 'Pilotes';

  @override
  String get cardsPrefill => 'Préremplir';

  @override
  String get cardsPrefillHelp =>
      'Affiche les scores déjà saisis, afin que les pilotes puissent les vérifier.';

  @override
  String get cardsPrefillUnavailable => 'Aucun score n\'a encore été saisi.';

  @override
  String get cardsQrLabel => 'Code QR, scannez pour saisir les scores';

  @override
  String get cardsQuarterPage => 'Cartes de quart de page';

  @override
  String get cardsRetired => 'Retiré';

  @override
  String cardsRetiredLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sont',
      one: 'est',
    );
    return '$count pilote(s) retiré(s) $_temp0 exclu(s).';
  }

  @override
  String cardsRoundsFitFour(int rounds, int max) {
    return '$rounds tours tiennent quatre par page (jusqu\'à $max pour des lignes de 8 mm).';
  }

  @override
  String cardsRoundsHalfPage(int rounds, int max) {
    return '$rounds tours sur des cartes demi-page. Jusqu\'à $max peuvent tenir.';
  }

  @override
  String cardsRoundsNotFour(int rounds, int max) {
    return '$rounds tours ne tiennent pas quatre par page ; deux sont utilisés. Quatre tient jusqu\'à $max.';
  }

  @override
  String get cardsRowsUnderEight => 'Les lignes seraient inférieures à 8 mm';

  @override
  String get cardsScanToEnter => 'Scannez pour saisir les scores';

  @override
  String cardsScoresNotPrintedLead(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Scores non imprimés pour les manches $rounds.',
      one: 'Scores non imprimés pour la manche $rounds.',
    );
    return '$_temp0';
  }

  @override
  String get cardsScoresNotPrintedText =>
      'Un re-vol compte dans cette manche et il n\'a pas été possible de confirmer quel vol compte (les résultats sont en cours de recalcul ou n\'ont pas pu être lus). Rouvrez le rapport dans un instant ; les cartes vierges ne sont pas concernées.';

  @override
  String get cardsSearchPilots => 'Rechercher des pilotes';

  @override
  String get cardsSelectAll => 'Tout sélectionner';

  @override
  String get cardsSelectNone => 'Tout désélectionner';

  @override
  String cardsSelectShown(int count) {
    return 'Sélectionner $count affichés';
  }

  @override
  String cardsSummary(int cards, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: 'cards',
      one: 'carte',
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
  String get cardsTooManyRounds => 'Trop de manches';

  @override
  String cardsTooManyRoundsMessage(int max) {
    return 'Ce concours comporte trop de manches pour une carte de score. Une carte de demi-page peut contenir jusqu\'à $max manches avec une hauteur de ligne minimale de 8 mm.';
  }

  @override
  String get cardsTwoPerPage => 'Deux par page';

  @override
  String get cardsUsingFourPerPage => 'Utilisation de quatre par page';

  @override
  String get cardsUsingTwoPerPage => 'Utilisation de deux par page';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonKeepOpen => 'Garder ouvert';

  @override
  String get commonOk => 'OK';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonUndo => 'Annuler';

  @override
  String get competitionImportCancelReading => 'Annuler';

  @override
  String competitionImportChosenCount(int count) {
    return '$count choisis';
  }

  @override
  String get competitionImportCompleted =>
      'Marquer la compétition comme terminée';

  @override
  String get competitionImportConfirm => 'Importer';

  @override
  String get competitionImportContinue => 'Continuer';

  @override
  String get competitionImportFailConfigInvalid =>
      'Ses réglages ne sont pas valides pour les règles de notation.';

  @override
  String competitionImportFailDrawParticipant(String pilots) {
    return 'Les pilotes qui ont volé ou ont été tirés n\'ont pas été choisis à l\'étape des pilotes (numéros de pilote GliderScore $pilots). Importez à nouveau et ajoutez-les.';
  }

  @override
  String get competitionImportFailNoAccount =>
      'Il n\'y a pas de compte pour posséder la compétition.';

  @override
  String get competitionImportFailNotImportable =>
      'Cette compétition ne peut pas être importée.';

  @override
  String get competitionImportFailOther =>
      'Une erreur s\'est produite et rien de cette compétition n\'a été conservé.';

  @override
  String get competitionImportFailProfileMissing =>
      'Un participant que vous avez choisi n\'est plus dans votre liste.';

  @override
  String get competitionImportFailProfileUnavailable =>
      'Aucune règle de notation n\'est disponible pour cette classe.';

  @override
  String get competitionImportNothingImportable =>
      'Ce fichier ne contient aucune compétition qui peut être importée.';

  @override
  String competitionImportReading(String file) {
    return 'Lecture de $file…';
  }

  @override
  String get competitionImportReasonClassNotSupportedYet =>
      'Cette classe n\'est pas encore importée.';

  @override
  String get competitionImportReasonClassOutOfScope =>
      'Soar Score ne prend pas en charge cette classe.';

  @override
  String get competitionImportReasonClassUnknown =>
      'Cette classe n\'est pas connue.';

  @override
  String get competitionImportReasonConfigInvalid =>
      'Les réglages de cette compétition ne sont pas valides.';

  @override
  String get competitionImportReasonConfigMissing =>
      'Les réglages de cette compétition manquent dans le fichier.';

  @override
  String get competitionImportReasonDateMissing =>
      'Cette compétition n\'a pas de date.';

  @override
  String competitionImportReasonFlights(String detail) {
    return 'Certains scores ne peuvent pas être convertis en scores Soar Score : $detail';
  }

  @override
  String get competitionImportReasonMoved =>
      'Un vol a été déplacé vers une autre manche dans GliderScore. Les vols déplacés ne peuvent pas être importés.';

  @override
  String get competitionImportReasonNoParticipants =>
      'Personne dans cette compétition ne peut être importé.';

  @override
  String get competitionImportReasonNoScores =>
      'Les scores de cette compétition ne sont pas dans le fichier.';

  @override
  String get competitionImportReasonOther =>
      'Cette compétition ne peut pas être importée.';

  @override
  String get competitionImportReasonReflights =>
      'Cette compétition a un re-vol qui ne couvre pas un groupe entier. Ceux-ci ne peuvent pas être importés.';

  @override
  String get competitionImportReasonRounds =>
      'Les manches ou les vols de cette compétition ne sont pas dans un format qui peut être importé.';

  @override
  String get competitionImportRefuseConfirm =>
      'La compétition a été modifiée dans Soar Score. Confirmez le remplacement et réessayez.';

  @override
  String get competitionImportRefuseNotRestorable =>
      'La compétition à remplacer n\'est pas une créée par une importation.';

  @override
  String competitionImportRowFlights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vols notés',
      one: '1 vol noté',
      zero: 'aucun vol noté',
    );
    return '$_temp0';
  }

  @override
  String get competitionImportSelectNone => 'Tout désélectionner';

  @override
  String get competitionImportSummaryCheck =>
      'Soar Score recalcule chaque vol et le compare au score de GliderScore. Si l\'un diffère, rien de cette compétition n\'est conservé.';

  @override
  String get competitionImportWarningDrops =>
      'Les manches éliminées de cette compétition diffèrent de la règle FAI pour la classe. Le concours conserve le réglage de GliderScore.';

  @override
  String competitionImportWarningLanding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count valeurs d\'atterrissage ne sont pas dans le tableau d\'atterrissage et sont exclues.',
      one: '1 valeur d\'atterrissage n\'est pas dans le tableau d\'atterrissage et est exclue.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningReflights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count re-vols sont importés en tant que groupes supplémentaires après les groupes réguliers de leurs manches.',
      one: '1 re-vol est importé en tant que groupe supplémentaire après les groupes réguliers de sa manche.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningRestart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count vols ont un redémarrage moteur que GliderScore n\'a pas compté. Leurs scores sont conservés.',
      one: '1 vol a un redémarrage moteur que GliderScore n\'a pas compté. Son score est conservé.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningRetirement(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count pilotes sont marqués comme retraités. La manche dont ils se sont retirés est prise de leur dernier score.',
      one: '1 pilote est marqué comme retraité. La manche dont il s\'est retiré est prise de son dernier score.',
    );
    return '$_temp0';
  }

  @override
  String get competitionImportWarningTeamNames =>
      'Les équipes sont nommées Équipe 1, Équipe 2, etc., car GliderScore n\'a pas de noms d\'équipes. Vous pouvez les renommer ensuite.';

  @override
  String competitionImportWarningUnflown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count manches ont des vols sans score.',
      one: '1 manche a des vols sans score.',
    );
    return '$_temp0';
  }

  @override
  String get competitionImportWarningWorkingTime =>
      'GliderScore n\'enregistre pas de temps de travail pour cette classe. Le concours utilise le temps de travail FAI de 9:00.';

  @override
  String competitionImportWarningZero(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count vols n\'ont pas de temps, d\'atterrissage ou de pénalité et sont importés comme des zéros.',
      one: '1 vol n\'a pas de temps, d\'atterrissage ou de pénalité et est importé comme un zéro.',
    );
    return '$_temp0';
  }

  @override
  String get configActionClosing => 'Fermeture de l\'application';

  @override
  String get configActionLeaving => 'Quitter';

  @override
  String get configAdminLockedBody =>
      'La configuration est en lecture seule tant que l\'administration est verrouillée. Déverrouillez-la depuis l\'Espace de travail.';

  @override
  String get configAdminLockedTitle => 'L\'administration est verrouillée';

  @override
  String configBarErrorItem(String label, String value) {
    return '$label : $value';
  }

  @override
  String configBarFixErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erreurs',
      one: '1 erreur',
    );
    return 'Corriger $_temp0 pour enregistrer';
  }

  @override
  String get configBarMatrixChip => 'Rend la matrice tirée obsolète';

  @override
  String get configBarNoEffectChip =>
      'Aucun effet sur la matrice ou les résultats';

  @override
  String get configBarRecalcChip => 'Recalcule tous les résultats';

  @override
  String get configBarRetry => 'Réessayer';

  @override
  String get configBarSaveFailed =>
      'Impossible d\'enregistrer la configuration';

  @override
  String configBarSaveFailedSub(String error) {
    return '$error Toutes les valeurs saisies sont conservées.';
  }

  @override
  String get configBarSaveShort => 'Enregistrement…';

  @override
  String get configBarSaving => 'Enregistrement de la configuration…';

  @override
  String get configBarSavingLocked =>
      'La page est verrouillée jusqu\'à la fin de l\'enregistrement.';

  @override
  String get configBarSavingProgress => 'Enregistrement de la configuration';

  @override
  String configBarSettingsNeedFixing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paramètres doivent être',
      one: '1 paramètre doit être',
    );
    return '$_temp0 corrigé(s) avant de pouvoir enregistrer';
  }

  @override
  String configBarUnsaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications non enregistrées',
      one: '1 modification non enregistrée',
    );
    return '$_temp0';
  }

  @override
  String get configBarUnsavedLabel => 'Modifications non enregistrées';

  @override
  String get configBlockedTeamProtection =>
      'Non disponible lorsque la protection d\'équipe est activée. Les groupes tirés sont formés par score, donc les coéquipiers peuvent devoir voler ensemble.';

  @override
  String get configChangeInWorkspace => 'Modifier dans l\'Espace de travail';

  @override
  String get configChangesDiscarded => 'Modifications abandonnées.';

  @override
  String get configChipError => 'Erreur';

  @override
  String get configChipHouseRule => 'Règle locale';

  @override
  String get configChipUnsaved => 'Non enregistré';

  @override
  String get configCloseAndDiscard => 'Fermer et abandonner';

  @override
  String get configCompletedBody =>
      'La configuration est en lecture seule. Seules les corrections de score restent possibles, et elles sont effectuées sur la page Notation.';

  @override
  String get configCompletedTitle => 'Concours terminé';

  @override
  String configDefaultMatches(String label) {
    return 'Chaque option correspond au $label';
  }

  @override
  String get configDetailsSaved => 'Détails du concours enregistrés.';

  @override
  String get configDiscardAndLeave => 'Abandonner et quitter';

  @override
  String get configDrawPurposeTasks =>
      'Comment la page Matrice répartit les pilotes en groupes, et la tâche de chaque manche.';

  @override
  String get configFixTurnOffTeamProtection =>
      'Désactiver la protection d\'équipe';

  @override
  String get configFixedChip => 'Figé';

  @override
  String configFixedChipSemantics(String reason) {
    return 'Figé : $reason';
  }

  @override
  String get configGoToMatrix => 'Aller à la matrice';

  @override
  String get configGoToWorkspace => 'Aller à l\'Espace de travail';

  @override
  String configHouseRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count règles locales',
      one: '1 règle locale',
    );
    return '$_temp0';
  }

  @override
  String get configKeepEditing => 'Continuer à modifier';

  @override
  String get configLandingChange => 'Modifier le tableau';

  @override
  String get configLandingChoose => 'Choisir le tableau';

  @override
  String get configLandingEntries => 'Entrées';

  @override
  String configLandingEntriesCount(int count) {
    return '$count entrées';
  }

  @override
  String configLandingEntriesLabel(String name) {
    return '$name entrées';
  }

  @override
  String get configLandingHideEntries => 'Masquer les entrées';

  @override
  String get configLandingKeyHeaderFeet => 'Distance (pi)';

  @override
  String get configLandingKeyHeaderMeters => 'Distance (m)';

  @override
  String get configLandingKeyHeaderPoints => 'Clé d\'atterrissage';

  @override
  String get configLandingNoEntries => 'Aucune entrée';

  @override
  String get configLandingNoTable =>
      'Aucun tableau d\'atterrissage choisi. Les notateurs ne peuvent pas enregistrer les bonus d\'atterrissage tant qu\'aucun n\'est défini.';

  @override
  String get configLandingNone => 'Aucun';

  @override
  String configLandingNotDefault(
    String defaultLabel,
    String name,
    String unit,
  ) {
    return 'Ce n\'est pas le $defaultLabel ($name). Ce n\'est pas grave ; n\'importe quel tableau fonctionne pour n\'importe quelle discipline. L\'unité est $unit.';
  }

  @override
  String get configLandingOutdatesMatrix =>
      'L\'enregistrement rend la matrice tirée obsolète.';

  @override
  String get configLandingPointsRange => 'Plage de points';

  @override
  String configLandingPointsRangeValue(int low, int high) {
    return '$low–$high points';
  }

  @override
  String configLandingSaved(String name) {
    return 'Enregistré : $name';
  }

  @override
  String get configLandingShowEntries => 'Afficher les entrées';

  @override
  String get configLandingUnit => 'Unité';

  @override
  String configLeaveBody(
    int count,
    String changes,
    String sections,
    String action,
  ) {
    return 'Vous avez $count$changes non enregistrés dans $sections. $action les supprime.';
  }

  @override
  String get configLeaveTitle => 'Quitter sans enregistrer ?';

  @override
  String get configLoadFailed => 'La configuration n\'a pas pu être chargée.';

  @override
  String get configLoading => 'Chargement de la configuration';

  @override
  String get configMatrixReadiness => 'Préparation de la matrice';

  @override
  String get configNotSavedBody =>
      'Ce concours n\'a pas de configuration enregistrée, et sa discipline ne peut pas être choisie sur cette page. Recréez le concours avec l\'assistant Nouveau concours pour en définir une.';

  @override
  String get configNotSavedTitle => 'Configuration non encore enregistrée';

  @override
  String configNoteCleared(String label, String saved) {
    return '$label ($saved) est masqué et sera effacé lors de l\'enregistrement.';
  }

  @override
  String configNoteDropOne(String round1) {
    return 'Éliminer la pire manche après la manche $round1.';
  }

  @override
  String configNoteDropTwo(String round1, String round2) {
    return 'Éliminer la pire manche après la manche $round1, et une deuxième après la manche $round2.';
  }

  @override
  String get configNoteDropsChecked =>
      'Vérifié par rapport aux manches tirées sur la page Matrice.';

  @override
  String configNoteDuration(String display, int seconds) {
    return 'Saisi en minutes:secondes. $display = $seconds s.';
  }

  @override
  String configNoteExample(String result, String mode) {
    return 'Exemple : 987,654 → $result$mode';
  }

  @override
  String configNoteHouseRule(String label, String official, String seconds) {
    return '$label : $official$seconds.';
  }

  @override
  String get configNoteMotorRestart =>
      'Une manche avec redémarrage moteur ne peut pas être éliminée (Mode redémarrage moteur : Autorisé, non éliminé).';

  @override
  String get configNoteNoDrops => 'Aucune manche n\'est éliminée.';

  @override
  String get configNoteNumbersFixed =>
      'Les numéros attribués lors du tirage ne changent pas.';

  @override
  String get configNoteRecalculates =>
      'L\'enregistrement recalcule tous les résultats.';

  @override
  String configNoteResetTo(String label) {
    return 'Réinitialiser à $label';
  }

  @override
  String get configNoteRounded => '(arrondi)';

  @override
  String configNoteSaved(String value) {
    return 'Enregistré : $value';
  }

  @override
  String get configNoteTeamProtectionSeeded =>
      'Non disponible avec le tirage individuel par score. Les groupes tirés sont formés par score, donc les coéquipiers peuvent devoir voler ensemble.';

  @override
  String get configNoteTeamProtectionSize =>
      'Les groupes par manche, définis sur la page Matrice, doivent être au moins de la taille de la plus grande équipe.';

  @override
  String get configNoteTruncated => '(tronqué)';

  @override
  String get configNoteUseManOnMan => 'Utiliser le mode individuel à la place';

  @override
  String get configOpenLandings => 'Ouvrir les Atterrissages';

  @override
  String get configOpenParticipants => 'Ouvrir les Participants';

  @override
  String get configParticipantsEditedThere =>
      'Les participants sont modifiés ici.';

  @override
  String configParticipantsMinPilotsNote(int count) {
    return 'Une matrice nécessite au moins 2 pilotes de notation. Ce concours en a $count.';
  }

  @override
  String get configParticipantsOther => 'Autres participants';

  @override
  String get configParticipantsScoringPilots => 'Pilotes de notation';

  @override
  String get configParticipantsTeams => 'Équipes';

  @override
  String get configSaveConfirm => 'Enregistrer la configuration';

  @override
  String get configSaveMatrixHead => 'La matrice tirée devient obsolète';

  @override
  String configSaveMatrixRevision(int revision) {
    return ' (révision $revision)';
  }

  @override
  String configSaveMatrixText(String names, String revision) {
    return '$names modifié. La matrice tirée$revision ne correspond plus ; redessinez les manches non notées sur la page Matrice.';
  }

  @override
  String configSaveOtherText(String names) {
    return 'Enregistre également, sans effet sur la matrice ou les résultats : $names.';
  }

  @override
  String get configSaveTitle => 'Enregistrer la configuration ?';

  @override
  String configSavedRevision(int revision, String warning) {
    return 'Configuration enregistrée en tant que révision $revision.$warning';
  }

  @override
  String get configScoringStartedBody =>
      'Les paramètres structurels, les options de discipline et le tableau d\'atterrissage sont figés. Les paramètres de notation peuvent encore changer ; leur enregistrement recalcule tous les résultats.';

  @override
  String get configScoringStartedTitle => 'La notation a commencé';

  @override
  String get configStateAdminLockedDetail =>
      'La configuration, les participants et la matrice sont en lecture seule.';

  @override
  String get configStateAdminUnlockedDetail =>
      'Le concours peut être administré.';

  @override
  String get configStateScoringClosedDetail =>
      'Les participants ne peuvent pas soumettre de scores.';

  @override
  String get configStateScoringOpenDetail =>
      'Les participants peuvent soumettre des scores.';

  @override
  String get configSummaryOnly => 'Résumé uniquement';

  @override
  String get configTasksChange => 'Modifier sur la page Matrice';

  @override
  String get configTasksHelp =>
      'Chaque manche se vole selon une tâche. Les tâches se choisissent sur la page Matrice.';

  @override
  String get configTasksNone => 'Aucune tâche choisie pour l’instant';

  @override
  String get configTasksTitle => 'Tâches des manches';

  @override
  String configUpdatedRevision(int revision) {
    return 'La révision $revision a été enregistrée depuis un autre appareil. Cette page affiche désormais la dernière version. Vos modifications non enregistrées sont conservées ; vérifiez-les avant de réenregistrer.';
  }

  @override
  String get configUpdatedText =>
      'Ce concours a été modifié depuis un autre appareil. Cette page affiche désormais la dernière version. Vos modifications non enregistrées sont conservées.';

  @override
  String get configUpdatedTitle => 'Configuration mise à jour';

  @override
  String contestDateRange(String start, String end) {
    return 'de $start à $end';
  }

  @override
  String contestListCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count concours',
      one: '1 concours',
    );
    return '$_temp0';
  }

  @override
  String get contestListHeading => 'Concours';

  @override
  String get contestParticipantsAddAfterDrawTitle =>
      'Ajouter après le tirage ?';

  @override
  String contestParticipantsAddBody(String name, String asRole) {
    return '$name sera ajouté à la compétition$asRole.';
  }

  @override
  String contestParticipantsAddBodyLate(String name) {
    return 'Le tirage a déjà été effectué. $name sera ajouté à la compétition. Placez-les dans un groupe depuis la page Matrice. Un redessin est également possible.';
  }

  @override
  String get contestParticipantsAddConfirm => 'Ajouter le participant';

  @override
  String contestParticipantsAddFailedRetry(String failure) {
    return '$failure Rien n\'a été ajouté. Réessayer ne les ajoutera pas deux fois.';
  }

  @override
  String contestParticipantsAddFailedRoom(String failure) {
    return '$failure Rien n\'a été ajouté. Réessayez une fois les groupes modifiés.';
  }

  @override
  String contestParticipantsAddFailedTitle(String name) {
    return 'Impossible d\'ajouter $name';
  }

  @override
  String get contestParticipantsAddRoleLabel => 'Rôle';

  @override
  String contestParticipantsAddTitle(String name) {
    return 'Ajouter $name ?';
  }

  @override
  String get contestParticipantsChangeInConfiguration =>
      'Modification dans la Configuration.';

  @override
  String contestParticipantsChangeRoleBody(
    String roleName,
    String name,
    String verb,
    String classCleared,
  ) {
    return '$roleName est un rôle non volant, donc $name$verb pas de lignes de score$classCleared.';
  }

  @override
  String get contestParticipantsChangeRoleConfirm => 'Changer le rôle';

  @override
  String get contestParticipantsChangeRoleDrawNote =>
      'Leurs places dans le tirage seront supprimées à l\'enregistrement, et le tirage devra être refait.';

  @override
  String contestParticipantsChangeRoleTitle(String name, String roleName) {
    return 'Changer $name en $roleName ?';
  }

  @override
  String get contestParticipantsChangeRoleUndoNote =>
      'Vous pouvez toujours annuler cette action avant d\'enregistrer.';

  @override
  String contestParticipantsCountNonFlying(int count) {
    return ', $count non-volants';
  }

  @override
  String get contestParticipantsCountNone => 'Aucun participant';

  @override
  String contestParticipantsCountPilots(int count, String nonFlying) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilotes',
      one: '1 pilote',
    );
    return '$_temp0$nonFlying';
  }

  @override
  String get contestParticipantsDismiss => 'Ignorer';

  @override
  String get contestParticipantsEachSaves =>
      'Chaque participant s\'enregistre individuellement.';

  @override
  String get contestParticipantsFewPilots =>
      'Avec moins de 3 pilotes, utilisez 1 groupe par manche.';

  @override
  String contestParticipantsFixRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes',
      one: '1 ligne',
    );
    return 'Corriger $_temp0 avant d\'enregistrer.';
  }

  @override
  String get contestParticipantsLockedText =>
      'Le rôle, la classe et l\'équipe alimentent la matrice, ils sont donc désactivés pendant le verrouillage. L\'ajout et la suppression de personnes sont également désactivés.';

  @override
  String get contestParticipantsLockedTitle =>
      'L\'administration est verrouillée. Déverrouillez pour modifier.';

  @override
  String get contestParticipantsMinPilots =>
      'Ajoutez au moins 2 pilotes scorés avant le tirage.';

  @override
  String contestParticipantsMissingClass(String name) {
    return '$name : saisir une classe';
  }

  @override
  String get contestParticipantsMissingClassText =>
      'Les résultats sont groupés par classe. Cela ne vous empêche pas d\'enregistrer, de tirer ou de scorer.';

  @override
  String contestParticipantsMissingClassTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants ont',
      one: '1 participant a',
    );
    return '$_temp0 pas de classe';
  }

  @override
  String get contestParticipantsNoChanges =>
      'Aucune modification à enregistrer.';

  @override
  String contestParticipantsNotPlacedEverywhere(String name) {
    return '$name n\'est pas dans toutes les manches';
  }

  @override
  String get contestParticipantsNotRemoved => 'Non supprimés';

  @override
  String get contestParticipantsOpenMatrix => 'Ouvrir la Matrice';

  @override
  String get contestParticipantsOpenScoring => 'Ouvrir le Scoring';

  @override
  String get contestParticipantsOptionClasses => 'classes';

  @override
  String get contestParticipantsOptionPilotModels => 'modèles de pilotes';

  @override
  String get contestParticipantsOptionPilotNumbers => 'numéros de pilotes';

  @override
  String get contestParticipantsOptionRoles => 'rôles';

  @override
  String get contestParticipantsOptionTeams => 'équipes';

  @override
  String get contestParticipantsOptionsNone =>
      'Aucune option de participant n\'est activée.';

  @override
  String contestParticipantsOptionsOn(String options, String verb) {
    return '$options$verb activées.';
  }

  @override
  String contestParticipantsPartialRemoved(int removed, int total) {
    return '$removed sur $total supprimés';
  }

  @override
  String get contestParticipantsPlaceAllRounds =>
      'Placer dans toutes les manches';

  @override
  String get contestParticipantsPlaceFromMatrix =>
      'Placez-les dans ces manches depuis la page Matrice.';

  @override
  String contestParticipantsPlacedEverywhere(String name) {
    return '$name est dans toutes les manches';
  }

  @override
  String contestParticipantsPlacedInRounds(
    String name,
    int count,
    String roundWord,
  ) {
    return '$name a été ajouté au dernier groupe qui pouvait les accueillir dans $count$roundWord.';
  }

  @override
  String get contestParticipantsReadOnlyText =>
      'Cette compétition est terminée. Les participants ne peuvent pas être modifiés.';

  @override
  String contestParticipantsRecalculatedText(String names) {
    return '$names a changé. Tous les résultats seront recalculés.';
  }

  @override
  String get contestParticipantsRecalculatedTitle =>
      'Les résultats sont recalculés';

  @override
  String get contestParticipantsRedoDraw => 'Refaire le tirage';

  @override
  String contestParticipantsRedoDrawText(
    String names,
    String wasWere,
    String hasHave,
  ) {
    return '$names$wasWere dans le tirage au sort et $hasHave pas de scores, leurs places ont donc été supprimées. Les groupes ne sont pas équilibrés pour les pilotes restants tant que la matrice n\'est pas redessinée.';
  }

  @override
  String get contestParticipantsRedoDrawTitle => 'Le tirage doit être refait';

  @override
  String contestParticipantsRedrawBody(String name) {
    return 'Aucun score n\'a été saisi, la matrice peut donc être redessinée pour inclure $name équitablement. Ou conserver la matrice telle quelle : $name sera alors ajouté au dernier groupe de chaque manche, dans le respect des tailles de groupes et de la protection des équipes de la compétition.';
  }

  @override
  String get contestParticipantsRedrawDo => 'Redessiner';

  @override
  String get contestParticipantsRedrawKeep => 'Conserver la matrice';

  @override
  String contestParticipantsRedrawTitle(String name) {
    return 'Redessiner la matrice avec $name ?';
  }

  @override
  String get contestParticipantsRefresh => 'Actualiser';

  @override
  String contestParticipantsRefused(String name, String reason) {
    return '$name n\'a pas été : $reason';
  }

  @override
  String contestParticipantsRemoveBody(String contestName) {
    return 'Cela les supprime uniquement de $contestName. Leurs profils enregistrés restent, et vous pouvez les réajouter plus tard.';
  }

  @override
  String contestParticipantsRemoveButton(int count) {
    return 'Supprimer $count';
  }

  @override
  String contestParticipantsRemoveInDraw(String names, String verb) {
    return '$names$verb dans le tirage au sort. Leurs places y sont également supprimées, et le tirage au sort devra être refait.';
  }

  @override
  String contestParticipantsRemoveTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes',
      one: '1 personne',
    );
    return 'Supprimer $_temp0 de cette compétition ?';
  }

  @override
  String contestParticipantsRemovedFrom(String names, String verb) {
    return '$names$verb retirés de cette compétition.';
  }

  @override
  String get contestParticipantsRetireNote =>
      'Pour retirer un pilote avec des scores des résultats, retirez-le dans le Scoring.';

  @override
  String contestParticipantsRound(String number) {
    return 'Manche $number';
  }

  @override
  String contestParticipantsRoundReason(int round, String reason) {
    return 'Manche $round : $reason.';
  }

  @override
  String contestParticipantsRounds(String numbers) {
    return 'Manches $numbers';
  }

  @override
  String get contestParticipantsRowsLocked =>
      'Les lignes sont verrouillées jusqu\'à la fin.';

  @override
  String get contestParticipantsSaveChanges => 'Enregistrer les modifications';

  @override
  String get contestParticipantsSaveDiscard => 'Abandonner les modifications';

  @override
  String contestParticipantsSavedSummary(int saved, int failed) {
    return '$saved enregistrés. $failed non enregistrés. Leurs valeurs saisies sont conservées.';
  }

  @override
  String get contestParticipantsSavingProgress =>
      'Enregistrement des participants';

  @override
  String contestParticipantsSavingRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return 'Enregistrement de $_temp0…';
  }

  @override
  String get contestParticipantsSavingShort => 'Enregistrement…';

  @override
  String get contestParticipantsShowRow => 'Afficher la ligne';

  @override
  String get contestParticipantsStaleTitle =>
      'Quelqu\'un a modifié ce participant. Actualiser pour continuer.';

  @override
  String get contestParticipantsTryAgain => 'Réessayer';

  @override
  String get contestParticipantsUnlock => 'Déverrouiller';

  @override
  String get contestParticipantsUnplacedText =>
      'Placez-les dans le dernier groupe de chaque manche, ou placez-les depuis la page Matrice. Un redessin est également possible.';

  @override
  String contestParticipantsUnplacedTitle(String names, String isnt) {
    return '$names$isnt pas encore placés';
  }

  @override
  String contestParticipantsUnsavedChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return 'Modifications non enregistrées pour $_temp0';
  }

  @override
  String contestParticipantsZeroedRounds(
    String rounds,
    String wasWere,
    String where,
  ) {
    return '$rounds$wasWere ont déjà été notés, ils ont donc reçu un zéro $where. Corrigez les scores dans la notation si nécessaire.';
  }

  @override
  String get contestsEmpty => 'Aucun concours pour le moment.';

  @override
  String get contestsLoadFailed => 'Impossible de charger les concours.';

  @override
  String get contestsLoading => 'Chargement des concours';

  @override
  String get continueConfigurationLabel => 'Continuer la configuration';

  @override
  String get createContestLabel => 'Créer une compétition';

  @override
  String get delistDialogBody =>
      'La désindexation retire la publication de la vue publique. Un administrateur système approuve ou refuse la demande, et vous pouvez la retirer tant qu\'elle est en attente. Rien dans le concours ne devient en lecture seule tant qu\'une demande est en attente.';

  @override
  String get delistDialogConfirm => 'Demander la désindexation';

  @override
  String get delistDialogReasonLabel => 'Raison (facultatif)';

  @override
  String get delistDialogTitle => 'Demander la désindexation ?';

  @override
  String directoryCopyFailed(String name) {
    return 'Impossible d\'ajouter $name depuis l\'annuaire. Réessayez.';
  }

  @override
  String get directoryKeepMyDetails => 'Conserver mes détails';

  @override
  String directoryListedNotice(String name) {
    return '$name est répertorié dans l\'annuaire des pilotes';
  }

  @override
  String get directoryUpdateBannerTitle =>
      'Détails plus récents dans l\'annuaire des pilotes';

  @override
  String directoryUpdateNotice(String name) {
    return '$name a des détails plus récents dans l\'annuaire des pilotes';
  }

  @override
  String get directoryUsePilotDetails => 'Utiliser les détails du pilote';

  @override
  String directoryUsePilotDetailsOf(String name) {
    return 'Utiliser les détails de $name';
  }

  @override
  String get discardRecoveryConfirm => 'Annuler l\'entrée et abandonner';

  @override
  String get discardRecoveryFailed =>
      'La demande d\'abandon n\'a pas pu être effectuée. Actualisez et réessayez.';

  @override
  String get discardRecoveryMessage =>
      'Une entrée de score incomplète empêche l\'abandon de ce score. Annulez cette entrée et abandonnez le score ? Si le reste de l\'entrée arrive plus tard, il sera enregistré comme un conflit.';

  @override
  String get discardRecoveryQueued =>
      'Demande d\'abandon mise en file d\'attente.';

  @override
  String get discardRecoveryTitle => 'Entrée de score incomplète';

  @override
  String get discardedScoreWriteExplanation =>
      'Cette entrée est arrivée après l\'abandon du score. Conservez l\'état accepté pour préserver l\'abandon. Si un score est nécessaire, saisissez-le sur la page de notation.';

  @override
  String get drawCancelButton => 'Annuler le tirage';

  @override
  String get drawCancelFailed =>
      'L’annulation n’a pas pu atteindre le serveur. Le tirage est toujours en cours. Réessayez avec Annuler.';

  @override
  String get drawCancelled => 'Tirage annulé. Rien n’a été modifié.';

  @override
  String get drawCancelling => 'Annulation…';

  @override
  String drawProgress(int percent, int seed, int seedCount) {
    return 'Tirage de la matrice : $percent % (graine $seed sur $seedCount)';
  }

  @override
  String get drawProgressStarting => 'Démarrage du tirage…';

  @override
  String get drawRunningNote =>
      'Vous pouvez annuler le tirage. Rien ne change tant qu’il n’est pas terminé.';

  @override
  String get editorDirectoryRetry => 'Réessayer';

  @override
  String get editorDirectoryUnavailable =>
      'La correspondance à distance n\'est pas disponible pour le moment';

  @override
  String get editorDirectoryUnavailableBody =>
      'Seuls vos profils locaux ont été vérifiés. L\'enregistrement n\'est pas affecté.';

  @override
  String get exportContestButton => 'Exporter…';

  @override
  String get exportDialogDescription =>
      'Enregistre toute la compétition dans un fichier .rcsoar, pour le support ou comme sauvegarde. Rien n\'est envoyé nulle part.';

  @override
  String exportDialogTitle(String name) {
    return 'Exporter $name';
  }

  @override
  String get exportFailed => 'La compétition n\'a pas pu être exportée.';

  @override
  String exportFailedWithReason(String reason) {
    return 'La compétition n\'a pas pu être exportée. $reason';
  }

  @override
  String exportFileSaveFailed(String reason) {
    return 'La compétition n\'a pas pu être enregistrée dans un fichier. $reason';
  }

  @override
  String get exportForSupportSubtitle =>
      'Pour trouver un problème. Le fichier conserve les adresses e-mail et toutes les autres données de la compétition et inclut le journal de l\'application et les détails de cette installation.';

  @override
  String get exportForSupportTitle => 'Exporter pour le support';

  @override
  String get exportNotice =>
      'Le fichier n\'est pas chiffré. Toute personne qui le possède peut lire la compétition. Ne l\'envoyez qu\'à des personnes de confiance.';

  @override
  String get exportRedactionSubtitle =>
      'Désactivez cette option pour une sauvegarde complète. Les noms, les clubs et les scores sont conservés dans tous les cas.';

  @override
  String get exportRedactionTitle => 'Supprimer les adresses e-mail';

  @override
  String get exportSaveButton => 'Enregistrer le fichier…';

  @override
  String exportSaved(String name) {
    return 'Enregistré $name';
  }

  @override
  String f3kTaskDescriptionA(String time) {
    return 'Nombre de lancers libre en $time. Seul le dernier essai compte, jusqu’à 5:00. Chaque nouveau lancer annule le temps précédent.';
  }

  @override
  String f3kTaskDescriptionB(String time, String max) {
    return 'Nombre de lancers libre en $time. Seuls les deux derniers essais comptent, jusqu’à $max chacun.';
  }

  @override
  String f3kTaskDescriptionC(String launches) {
    return 'Tout le groupe lance en même temps, $launches fois. Chaque lancer doit avoir lieu dans les 3 secondes après le début du signal ; un lancer trop tôt ou trop tard compte zéro. Tous les essais comptent, jusqu’à 3:00.';
  }

  @override
  String get f3kTaskDescriptionD =>
      'Deux lancers en 10:00. Les deux essais comptent, jusqu’à 5:00 chacun.';

  @override
  String f3kTaskDescriptionE(String time) {
    return 'Un temps cible est annoncé avant le lancer. S’il est atteint, le temps cible est marqué et le suivant peut être annoncé ; une cible manquée doit être retentée et ne peut pas être changée. Jusqu’à trois cibles comptent en $time. La dernière annonce peut être « fin du temps de travail » : un seul lancer, qui marque le temps volé si le modèle vole encore à la fin.';
  }

  @override
  String get f3kTaskDescriptionF =>
      'Jusqu’à six lancers en 10:00. Les trois essais les plus longs comptent, jusqu’à 3:00 chacun.';

  @override
  String get f3kTaskDescriptionG =>
      'Nombre de lancers libre en 10:00. Les cinq essais les plus longs comptent, jusqu’à 2:00 chacun.';

  @override
  String get f3kTaskDescriptionH =>
      'Nombre de lancers libre en 10:00, dans n’importe quel ordre. Les quatre essais les plus longs comptent : le plus long jusqu’à 4:00, le suivant jusqu’à 3:00, puis 2:00 et 1:00.';

  @override
  String get f3kTaskDescriptionI =>
      'Nombre de lancers libre en 10:00. Les trois essais les plus longs comptent, jusqu’à 3:20 chacun.';

  @override
  String get f3kTaskDescriptionJ =>
      'Nombre de lancers libre en 10:00. Seuls les trois derniers essais comptent, jusqu’à 3:00 chacun.';

  @override
  String get f3kTaskDescriptionK =>
      'Cinq lancers en 10:00, avec des cibles de 1:00, 1:30, 2:00, 2:30 et 3:00 dans cet ordre. Chaque essai marque le temps volé, jusqu’à sa cible. La cible n’a pas à être atteinte.';

  @override
  String f3kTaskDescriptionL(String time, String max) {
    return 'Un lancer en $time. Il compte jusqu’à $max.';
  }

  @override
  String get f3kTaskDescriptionM =>
      'Trois lancers en 15:00, avec des cibles de 3:00, 5:00 et 7:00 dans cet ordre. Chaque essai marque le temps volé, jusqu’à sa cible. La cible n’a pas à être atteinte.';

  @override
  String get f3kTaskDescriptionN =>
      'Nombre de lancers libre en 10:00. Seul l’essai le plus long compte, jusqu’à 9:59.';

  @override
  String get f3kTaskNameA => 'Dernier vol';

  @override
  String get f3kTaskNameB => 'Deux derniers vols';

  @override
  String get f3kTaskNameC => 'All up, last down';

  @override
  String get f3kTaskNameD => 'Deux vols';

  @override
  String get f3kTaskNameE => 'Poker';

  @override
  String get f3kTaskNameF => 'Les trois plus longs sur six';

  @override
  String get f3kTaskNameG => 'Cinq vols les plus longs';

  @override
  String get f3kTaskNameH => 'Un, deux, trois, quatre';

  @override
  String get f3kTaskNameI => 'Trois vols les plus longs';

  @override
  String get f3kTaskNameJ => 'Trois derniers vols';

  @override
  String get f3kTaskNameK => 'Grande échelle';

  @override
  String get f3kTaskNameL => 'Un vol';

  @override
  String get f3kTaskNameM => 'Échelle géante';

  @override
  String get f3kTaskNameN => 'Meilleur vol';

  @override
  String get fileOperationRetryHint =>
      'Choisissez un autre emplacement et réessayez.';

  @override
  String get importButton => 'Importer une compétition…';

  @override
  String get importConfirmButton => 'Importer';

  @override
  String importDialogTitle(String name) {
    return 'Importer $name';
  }

  @override
  String get importDoneEditable => 'Importé en tant que copie modifiable.';

  @override
  String get importDoneInspection =>
      'Importé en tant que copie locale. Il n\'est pas synchronisé.';

  @override
  String importFailed(String reason) {
    return 'La compétition n\'a pas été importée. $reason';
  }

  @override
  String importFileRefused(String name, String reason) {
    return '$name ne peut pas être importé. $reason';
  }

  @override
  String get importModeEditableNotice =>
      'Appartient au compte utilisé, comme une compétition créée ici. L\'installation d\'origine peut toujours exécuter la compétition jusqu\'à ce qu\'elle soit déplacée ici, et la synchronisation peut être refusée jusqu\'à ce moment-là.';

  @override
  String get importModeEditableTitle => 'Importer en tant que copie modifiable';

  @override
  String get importModeInspectionNotice =>
      'Conservé uniquement sur cet ordinateur. Rien de ce que vous faites avec n\'est envoyé au service, quel que soit le compte connecté.';

  @override
  String get importModeInspectionTitle =>
      'Ouvrir en tant que copie locale pour inspection';

  @override
  String importOpenFailed(String reason) {
    return 'Le fichier n\'a pas pu être ouvert. $reason';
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
      other: '$rounds manches',
      one: '1 manche',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores scores',
      one: '1 score',
    );
    return 'Exporté $exportedAt. $_temp0, $_temp1, $_temp2. Les adresses e-mail sont incluses.';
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
      other: '$rounds manches',
      one: '1 manche',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores scores',
      one: '1 score',
    );
    return 'Exporté $exportedAt depuis $source. $_temp0, $_temp1, $_temp2. Les adresses e-mail sont incluses.';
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
      other: '$rounds manches',
      one: '1 manche',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores scores',
      one: '1 score',
    );
    return 'Exporté $exportedAt. $_temp0, $_temp1, $_temp2. Les adresses e-mail ont été supprimées.';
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
      other: '$rounds manches',
      one: '1 manche',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores scores',
      one: '1 score',
    );
    return 'Exporté $exportedAt depuis $source. $_temp0, $_temp1, $_temp2. Les adresses e-mail ont été supprimées.';
  }

  @override
  String get importWizardAdjustClasses =>
      'Les classes de pilotes ne sont pas importées, car les classes sont désactivées dans la compétition.';

  @override
  String get importWizardAdjustDropInvalid =>
      'Un paramètre de manche éliminée n\'est pas un numéro de manche utilisable et est ignoré.';

  @override
  String get importWizardAdjustDrops =>
      'Seuls les deux premiers paramètres de manches éliminées sont conservés.';

  @override
  String get importWizardAdjustLanes =>
      'Les voies sont attribuées au hasard, car Soar Score n\'a pas de nombre de voies.';

  @override
  String get importWizardAdjustLock =>
      'Le verrouillage des scores de GliderScore n\'est pas importé.';

  @override
  String get importWizardAdjustModels =>
      'Les noms de modèles ne sont pas importés, car les modèles sont désactivés dans la compétition.';

  @override
  String get importWizardAdjustMotorRestart =>
      'La règle de redémarrage moteur n\'est pas définie dans le fichier, donc la valeur par défaut est utilisée.';

  @override
  String get importWizardAdjustName =>
      'La compétition n\'a pas de nom, donc un substitut est utilisé.';

  @override
  String get importWizardAdjustOmitTeam =>
      'Exclure les pilotes isolés du score d\'équipe n\'est pas pris en charge et n\'est pas importé.';

  @override
  String importWizardAdjustOther(String setting) {
    return 'Un autre paramètre a été ajusté ($setting).';
  }

  @override
  String importWizardAdjustOutOfRange(String setting) {
    return 'Un paramètre est en dehors de ce que Soar Score autorise, donc la valeur par défaut est utilisée ($setting).';
  }

  @override
  String get importWizardAdjustPrelim =>
      'Son lien vers une compétition préliminaire n\'est pas importé.';

  @override
  String get importWizardAdjustRoleComposite =>
      'Les participants avec un rôle combiné sont importés comme pilotes.';

  @override
  String get importWizardAdjustRoleConflict =>
      'Un rôle et le paramètre pilote étaient en désaccord, donc le paramètre pilote est utilisé.';

  @override
  String get importWizardAdjustRoleUnknown => 'Un rôle inconnu a été remplacé.';

  @override
  String get importWizardAdjustRolesOff =>
      'Des rôles sont définis alors que la compétition les a désactivés.';

  @override
  String importWizardAdjustRounded(String setting) {
    return 'Un paramètre a été arrondi à un nombre entier ($setting).';
  }

  @override
  String get importWizardAdjustStartNumber =>
      'Un numéro de départ a été utilisé deux fois, donc le participant le plus tardif en reçoit un nouveau.';

  @override
  String get importWizardAdjustTeamCount =>
      'Le nombre de pilotes comptés pour une équipe n\'était pas défini, donc 1 est utilisé.';

  @override
  String get importWizardAdjustTeamIgnored =>
      'Les numéros d\'équipe sont ignorés, car les équipes sont désactivées dans la compétition.';

  @override
  String get importWizardAdjustments => 'Ajustements appliqués';

  @override
  String get importWizardAllDropped =>
      'Chaque compétition que vous avez choisie nécessite un pilote ignoré.';

  @override
  String get importWizardAllScored =>
      'Chaque manche volée est notée dans GliderScore.';

  @override
  String get importWizardBusy =>
      'Importation en cours. Vous pouvez partir une fois qu’elle est terminée.';

  @override
  String get importWizardChangeDraw => 'tirage au sort modifié';

  @override
  String get importWizardChangeParticipants => 'participants modifiés';

  @override
  String importWizardChangeScores(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scores saisis',
      one: '1 score saisi',
    );
    return '$_temp0';
  }

  @override
  String get importWizardChangeSettings => 'paramètres modifiés';

  @override
  String get importWizardChangedBody =>
      'Vérifiez à nouveau les pilotes afin que l\'importation utilise votre liste actuelle. Rien n\'a été écrit.';

  @override
  String get importWizardChangedReason =>
      'Vérifiez d\'abord à nouveau les pilotes.';

  @override
  String importWizardChangedSince(String changes) {
    return 'Modifié dans Soar Score depuis : $changes. L\'importation les remplace.';
  }

  @override
  String get importWizardChangedTitle =>
      'Votre liste de participants a changé pendant la vérification';

  @override
  String importWizardChoiceLabel(String name) {
    return 'Que faire de $name';
  }

  @override
  String get importWizardChoiceOther => 'Une autre personne…';

  @override
  String importWizardChooseCompetition(String name) {
    return 'Importer $name';
  }

  @override
  String get importWizardChooseDifferent => 'Choisir un autre fichier…';

  @override
  String get importWizardChooseOne => 'Choisissez au moins une compétition.';

  @override
  String get importWizardClose => 'Fermer';

  @override
  String get importWizardColumnCompetition => 'Compétition';

  @override
  String get importWizardColumnFlights => 'Vols notés';

  @override
  String get importWizardColumnPilots => 'Pilotes';

  @override
  String get importWizardColumnResult => 'Résultat';

  @override
  String importWizardCompared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vérifié par rapport à GliderScore : les $count vols notés correspondent.',
      one: 'Vérifié par rapport à GliderScore : son 1 vol noté correspond.',
      zero: 'Rien à comparer : elle n’a aucun vol noté.',
    );
    return '$_temp0';
  }

  @override
  String importWizardComparedDiffer(int count, int total) {
    return 'Comparé à GliderScore : $count vols notés sur $total sont différents.';
  }

  @override
  String importWizardCompetitionTotal(int count, String file) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count compétitions dans $file',
      one: '1 compétition dans $file',
    );
    return '$_temp0';
  }

  @override
  String get importWizardCompletedOff =>
      'Laissé décoché, il reste En cours afin que vous puissiez continuer à noter.';

  @override
  String get importWizardCompletedOn =>
      'Terminé verrouille les manches et annule celles qui n\'ont pas été volées.';

  @override
  String get importWizardConfirmReason =>
      'Cochez la confirmation pour importer.';

  @override
  String importWizardConfirmText(String contests, String changes) {
    return 'Je comprends que cela remplace $contests et annule les modifications apportées depuis : $changes.';
  }

  @override
  String get importWizardConfirmTitle =>
      'Les modifications apportées dans Soar Score seront perdues';

  @override
  String get importWizardCountryBlank =>
      'Le pays n\'est pas reconnu, il est donc laissé vide. Vous pouvez le définir plus tard.';

  @override
  String importWizardDiscards(String changes) {
    return 'Annule les modifications apportées dans Soar Score depuis la dernière importation : $changes.';
  }

  @override
  String get importWizardDoneAll =>
      'Tout ce que vous avez choisi a été importé et enregistré sur cet ordinateur. Cela se synchronise avec votre compte lorsque vous êtes connecté.';

  @override
  String importWizardDoneFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importation terminée avec $count échecs',
      one: 'Importation terminée avec 1 échec',
    );
    return '$_temp0';
  }

  @override
  String importWizardDoneFailedBody(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ceux-ci n’ont pas été importés, et rien d’eux n’a été conservé : $names.',
      one: '$names n’a pas été importée, et rien de celle-ci n’a été conservé.',
    );
    return '$_temp0';
  }

  @override
  String importWizardDoneOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Les $count autres compétitions ont été importées et restent importées.',
      one: 'L’autre compétition a été importée et reste importée.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardDonePilots => 'Pilotes importés';

  @override
  String importWizardDonePilotsBody(int added, int updated) {
    return '$added ajoutés et $updated mis à jour dans votre liste de participants. La liste se synchronise avec votre compte lorsque vous êtes connecté.';
  }

  @override
  String get importWizardDoneSome =>
      'Ce qui a été importé est enregistré sur cet ordinateur et se synchronise avec votre compte lorsque vous êtes connecté. Le reste est expliqué ci-dessous.';

  @override
  String get importWizardDoneTitle => 'Importation terminée';

  @override
  String importWizardDotCaption(
    int step,
    int total,
    String title,
    String status,
  ) {
    return 'Étape $step sur $total · $title · $status';
  }

  @override
  String importWizardDrawnIn(String competitions) {
    return 'Tiré au sort dans $competitions';
  }

  @override
  String importWizardDroppedLine(String competition, String pilots) {
    return '$competition : $pilots ignoré.';
  }

  @override
  String importWizardDroppedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count compétitions ne seront pas importées',
      one: '1 compétition ne sera pas importée',
    );
    return '$_temp0';
  }

  @override
  String get importWizardEach => 'Compétition par compétition';

  @override
  String get importWizardEmptyBody =>
      'Créez un concours, ou importez des compétitions terminées depuis GliderScore pour comparer Soar Score aux résultats que vous connaissez déjà.';

  @override
  String get importWizardEmptyHint =>
      'Lit un fichier GliderScore .mdb sur cet ordinateur. Le fichier n\'est jamais modifié.';

  @override
  String importWizardErrorDetail(String error) {
    return 'Détails : $error';
  }

  @override
  String get importWizardFactAdded => 'Pilotes ajoutés';

  @override
  String get importWizardFactClass => 'Classe';

  @override
  String get importWizardFactContest => 'Concours';

  @override
  String get importWizardFactDate => 'Date';

  @override
  String get importWizardFactInFile => 'Dans le fichier';

  @override
  String get importWizardFactLocalBody =>
      'Le fichier est lu sur cet ordinateur et n\'est jamais envoyé ailleurs. Ce que vous importez est synchronisé avec votre compte lorsque vous êtes connecté.';

  @override
  String get importWizardFactLocalTitle => 'Le fichier reste ici';

  @override
  String get importWizardFactParticipants => 'Participants';

  @override
  String get importWizardFactPilotsBody =>
      'Vous vérifiez chaque pilote avant que votre liste ne change. Les noms ne sont jamais modifiés.';

  @override
  String get importWizardFactPilotsTitle => 'Vous décidez';

  @override
  String get importWizardFactReadBody =>
      'Soar Score ne modifie jamais votre fichier GliderScore.';

  @override
  String get importWizardFactReadTitle => 'Lecture seule';

  @override
  String get importWizardFactStatus => 'Statut';

  @override
  String get importWizardFactUpdated => 'Pilotes mis à jour';

  @override
  String get importWizardFactWholeBody =>
      'Chaque compétition est importée entièrement, ou pas du tout.';

  @override
  String get importWizardFactWholeTitle => 'Tout ou rien';

  @override
  String get importWizardFactsTitle => 'Ce qui arrive à votre fichier';

  @override
  String importWizardFileCompetitions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count compétitions',
      one: '1 compétition',
    );
    return '$_temp0';
  }

  @override
  String get importWizardFileErrorBody =>
      'Il ne s\'agit peut-être pas d\'une base de données GliderScore, ou elle est peut-être endommagée ou ouverte dans GliderScore. GliderScore conserve les compétitions dans un fichier se terminant par .mdb. Fermez GliderScore et réessayez. Rien n\'a été écrit.';

  @override
  String importWizardFileErrorCard(String file) {
    return '$file n\'a pas pu être lu';
  }

  @override
  String get importWizardFileErrorNoName => 'Impossible d\'ouvrir un fichier';

  @override
  String importWizardFileErrorTitle(String file) {
    return 'Impossible de lire « $file »';
  }

  @override
  String importWizardFilePilots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilotes',
      one: '1 pilote',
    );
    return '$_temp0';
  }

  @override
  String importWizardFileReadAt(String time) {
    return 'lu à $time';
  }

  @override
  String importWizardFileSizeKb(String size) {
    return '$size Ko';
  }

  @override
  String importWizardFileSizeMb(String size) {
    return '$size Mo';
  }

  @override
  String importWizardFilterAll(int count) {
    return 'Toutes ($count)';
  }

  @override
  String importWizardFilterBefore(int count) {
    return 'Déjà importées ($count)';
  }

  @override
  String importWizardFilterCant(int count) {
    return 'Ne peuvent pas être importées ($count)';
  }

  @override
  String get importWizardFilterLabel => 'Afficher les compétitions';

  @override
  String importWizardFilterReady(int count) {
    return 'Prêtes ($count)';
  }

  @override
  String get importWizardFinish => 'Terminer';

  @override
  String get importWizardFinished =>
      'Importation terminée. Vos concours sont répertoriés ici.';

  @override
  String get importWizardFinishedPilots =>
      'Importation terminée. Vos participants sont répertoriés ici.';

  @override
  String importWizardFlewIn(String competitions) {
    return 'A volé dans $competitions';
  }

  @override
  String importWizardFooterNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux concours',
      one: '1 nouveau concours',
    );
    return '$_temp0';
  }

  @override
  String importWizardFooterReplace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count remplacent des concours',
      one: '1 remplace un concours',
    );
    return '$_temp0';
  }

  @override
  String importWizardFooterUnchanged(int count) {
    return '$count inchangé';
  }

  @override
  String importWizardGlossary(String competition, String contest) {
    return '$competition désigne ce qui se trouve dans GliderScore. $contest désigne ce que Soar Score en crée. Chaque compétition que vous choisissez devient un concours.';
  }

  @override
  String get importWizardGroupBefore => 'Déjà importées';

  @override
  String get importWizardGroupBeforeHint =>
      'Importer à nouveau remplace ce concours sur place. Il garde sa place dans votre liste.';

  @override
  String get importWizardGroupCant => 'Ne peuvent pas être importées';

  @override
  String get importWizardGroupCantHint =>
      'Elles restent dans GliderScore. La raison est indiquée pour chacune.';

  @override
  String get importWizardGroupReady => 'Prêtes à importer';

  @override
  String get importWizardGroupReadyHint =>
      'Chacune de celles que vous choisissez devient un nouveau concours dans votre liste.';

  @override
  String get importWizardIntroCompetitions =>
      'Choisissez les compétitions à importer. Chacune de celles que vous choisissez devient un concours dans Soar Score. Rien n\'est choisi tant que vous ne l\'avez pas choisi.';

  @override
  String get importWizardIntroFile =>
      'Choisissez la base de données GliderScore qui contient vos compétitions. Soar Score la lit et vous montre tout avant que quoi que ce soit ne soit écrit.';

  @override
  String get importWizardIntroFilePilots =>
      'Choisissez la base de données GliderScore qui contient vos pilotes. Soar Score la lit et vous montre tout avant que quoi que ce soit ne soit écrit.';

  @override
  String get importWizardIntroPilots =>
      'Voici les pilotes utilisés par les compétitions choisies. Repérez qui est nouveau, qui figure déjà dans votre liste, et répondez pour toute personne qui pourrait être la même.';

  @override
  String get importWizardIntroPilotsOnly =>
      'Voici les pilotes du fichier. Repérez qui est nouveau, qui figure déjà dans votre liste, et répondez pour toute personne qui pourrait être la même.';

  @override
  String get importWizardIntroReview =>
      'Voici tout ce que l\'importation fera. Rien n\'a encore été écrit.';

  @override
  String get importWizardIntroSummary =>
      'Ce que l\'importation a fait, compétition par compétition.';

  @override
  String get importWizardIntroSummaryPilots =>
      'Ce que l\'importation a modifié dans votre liste de participants.';

  @override
  String get importWizardKeepReviewing => 'Poursuivre la revue';

  @override
  String get importWizardKnownHint =>
      'Mis à jour avec les nouvelles informations du fichier. Les noms ne changent jamais.';

  @override
  String get importWizardKnownTitle => 'Déjà dans votre liste';

  @override
  String importWizardLeadComparison(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Les scores ne correspondaient pas à GliderScore pour $count vols, donc rien de cette compétition n’a été conservé. Vérifiez ces vols dans GliderScore, puis importez à nouveau la compétition.',
      one: 'Les scores ne correspondaient pas à GliderScore pour 1 vol, donc rien de cette compétition n’a été conservé. Vérifiez-la dans GliderScore, puis importez à nouveau la compétition.',
    );
    return '$_temp0';
  }

  @override
  String importWizardLeadDiscarded(String changes) {
    return 'A annulé les modifications apportées depuis la dernière importation : $changes.';
  }

  @override
  String importWizardLeadImported(String name) {
    return 'Importée comme nouveau concours, « $name ».';
  }

  @override
  String importWizardLeadReplaced(String name) {
    return 'A remplacé « $name » sur place. Le concours conserve sa place dans votre liste.';
  }

  @override
  String importWizardLeadUnchanged(String name) {
    return 'Déjà à jour en tant que « $name ». Rien n’a été écrit.';
  }

  @override
  String get importWizardLeaveAnswers =>
      'Vos réponses sur les pilotes seront perdues.';

  @override
  String get importWizardLeaveBody =>
      'Rien n’a été écrit, et votre fichier GliderScore n’est pas modifié.';

  @override
  String importWizardLeaveCompetitions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Votre choix de $count compétitions sera perdu.',
      one: 'Votre choix de 1 compétition sera perdu.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardLeaveTitle => 'Quitter l’importation ?';

  @override
  String get importWizardLinked => 'Lié à';

  @override
  String get importWizardLinksOnly =>
      'Aucune information de participant ne change. L\'importation enregistre à quel participant correspond chaque pilote GliderScore, afin que la prochaine importation les reconnaisse.';

  @override
  String get importWizardLinksReason =>
      'Choisissez d\'abord comment importer sans les liens mémorisés.';

  @override
  String get importWizardLinksTitle =>
      'Un autre ordinateur gère les liens mémorisés';

  @override
  String importWizardMarkCompleted(String name) {
    return 'Marquer $name comme terminé';
  }

  @override
  String get importWizardMatchesDifferent =>
      'Correspond à des personnes différentes';

  @override
  String get importWizardMaybeHint =>
      'Ceux-ci ressemblent à des personnes déjà dans votre liste. Pour chacun, ignorez-le, ajoutez-le comme une nouvelle personne, ou mettez à jour la personne que vous avez déjà. La mise à jour ajoute les informations manquantes ; les noms et les numéros d\'enregistrement ne sont jamais écrasés.';

  @override
  String get importWizardMaybeSame => 'Peut-être la même personne que';

  @override
  String get importWizardMaybeTitle => 'Peut-être la même personne';

  @override
  String get importWizardMismatchGroup => 'Groupe';

  @override
  String get importWizardMismatchNone => 'Aucun score';

  @override
  String get importWizardMismatchPilot => 'Pilote (n° GliderScore)';

  @override
  String importWizardMismatchReflight(String group, int reflight) {
    return '$group (re-vol $reflight)';
  }

  @override
  String get importWizardMismatchRound => 'Manche';

  @override
  String get importWizardMismatchTitle =>
      'Vols qui ne correspondaient pas à GliderScore';

  @override
  String importWizardNamesMore(String names, int count) {
    return '$names et $count de plus';
  }

  @override
  String get importWizardNeedPilotsBody =>
      'Si vous en ignorez un, la compétition dans laquelle il a volé ne peut pas être importée. Chaque ligne indique la compétition concernée.';

  @override
  String get importWizardNeedPilotsTitle =>
      'Les pilotes qui ont volé ou ont été tirés au sort doivent être ajoutés ou associés';

  @override
  String get importWizardNewHint =>
      'Ajouté à votre liste de participants. Décochez toute personne que vous souhaitez exclure.';

  @override
  String get importWizardNewTitle => 'Nouveaux';

  @override
  String get importWizardNoDate => 'Aucune date';

  @override
  String get importWizardNoFile => 'Aucun fichier choisi pour l\'instant';

  @override
  String get importWizardNoFileCard => 'Aucun fichier choisi';

  @override
  String get importWizardNoFileHint =>
      'GliderScore conserve toutes vos compétitions dans un seul fichier de base de données se terminant par .mdb.';

  @override
  String get importWizardNoNewDetails => 'Aucune nouvelle information';

  @override
  String get importWizardNoPilotChosen => 'Choisissez au moins un pilote.';

  @override
  String get importWizardNone => 'Aucun';

  @override
  String get importWizardNoneChosen => 'Aucune choisie';

  @override
  String get importWizardNotAllScored =>
      'Certaines manches volées comportent des vols sans score dans GliderScore.';

  @override
  String get importWizardNotComparedNothing =>
      'Non comparée : rien n’a été écrit.';

  @override
  String get importWizardNotComparedStopped =>
      'Non comparée : l’importation de la compétition s’est arrêtée avant la vérification de ses scores.';

  @override
  String get importWizardNotImportedTitle => 'Ce qui n’a pas été importé';

  @override
  String get importWizardNotWritten => 'Non importée';

  @override
  String get importWizardNoteDrops =>
      'Les manches éliminées diffèrent des règles';

  @override
  String get importWizardNoteLanding =>
      'Valeurs d\'atterrissage absentes du tableau';

  @override
  String get importWizardNoteOther => 'Autres paramètres ajustés';

  @override
  String importWizardNoteOtherBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count paramètres ont été ajustés pour convenir à Soar Score. Le résumé énumère chaque modification.',
      one: '1 paramètre a été ajusté pour convenir à Soar Score. Le résumé l\'indique.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardNotePartly => 'Manches partiellement volées';

  @override
  String get importWizardNoteReflights =>
      'Les re-vols deviennent des groupes supplémentaires';

  @override
  String get importWizardNoteRestarts => 'Redémarrages moteur conservés';

  @override
  String get importWizardNoteRetired => 'Pilotes retirés';

  @override
  String get importWizardNoteTeams => 'Noms d\'équipe générés';

  @override
  String get importWizardNoteWorkingTime => 'Temps de travail supposé';

  @override
  String get importWizardNoteZeros => 'Vols importés comme des zéros';

  @override
  String importWizardNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes à propos de cette importation',
      one: '1 note à propos de cette importation',
    );
    return '$_temp0';
  }

  @override
  String importWizardNotesHide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Masquer $count notes à propos de cette importation',
      one: 'Masquer 1 note à propos de cette importation',
    );
    return '$_temp0';
  }

  @override
  String importWizardNothingBody(int count, String file) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Les $count compétitions de $file sont toutes ignorées ou refusées. La raison de chacune est énumérée ci-dessous. Rien n\'a été écrit.',
      one:
          'La seule compétition de $file est ignorée ou refusée. La raison est indiquée ci-dessous. Rien n\'a été écrit.',
      zero: 'Il n\'y a aucune compétition dans $file. Rien n\'a été écrit.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardNothingKept =>
      'Rien de cette compétition n’a été conservé.';

  @override
  String get importWizardNothingNewBody =>
      'Votre liste de participants contient déjà tout le monde, avec les mêmes informations.';

  @override
  String get importWizardNothingSince =>
      'Rien n\'y a été modifié depuis la dernière importation.';

  @override
  String get importWizardNothingTitle =>
      'Rien dans ce fichier ne peut être importé';

  @override
  String get importWizardNothingToDoBody =>
      'Chaque compétition que vous avez choisie est inchangée depuis votre dernière importation, et aucun détail de pilote n’est nouveau, donc rien ne serait écrit. Revenez en arrière pour choisir d’autres compétitions, ou fermez l’importation.';

  @override
  String get importWizardNothingToDoPilots =>
      'Aucun pilote n’est nouveau et aucun détail n’a changé, donc rien ne serait écrit. Revenez en arrière pour modifier vos choix, ou fermez l’importation.';

  @override
  String get importWizardNothingToDoTitle => 'Rien à importer';

  @override
  String importWizardNumberMatch(int number, String name, String date) {
    return 'Un concours importé depuis la compétition numéro $number existe déjà : « $name », $date. S\'agit-il de la même compétition ?';
  }

  @override
  String importWizardOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count autres compétitions dans le fichier. Elles restent dans GliderScore.',
      one: '1 autre compétition dans le fichier. Elle reste dans GliderScore.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardOthersFine =>
      'Les autres compétitions ne sont pas touchées.';

  @override
  String get importWizardOthersTitle => 'Non sélectionnées ou non importables';

  @override
  String get importWizardOutcome => 'Résultat';

  @override
  String get importWizardOutcomeImported => 'Importée';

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
  String get importWizardPickerNone =>
      'Aucun participant de votre liste ne correspond.';

  @override
  String get importWizardPickerSearch => 'Recherchez dans vos participants';

  @override
  String importWizardPickerTitle(String name) {
    return 'Qui est $name ?';
  }

  @override
  String get importWizardPilotAdded => 'Ajouté';

  @override
  String get importWizardPilotNotes => 'Notes de la liste des pilotes';

  @override
  String importWizardPilotNumber(int number) {
    return 'Pilote GliderScore $number';
  }

  @override
  String get importWizardPilotResult => 'Résultat';

  @override
  String importWizardPilotRow(int row) {
    return 'Ligne $row';
  }

  @override
  String get importWizardPilotSame => 'Aucune modification';

  @override
  String get importWizardPilotTotals => 'Totaux des pilotes';

  @override
  String get importWizardPilotUpdated => 'Mis à jour';

  @override
  String importWizardPilotUpdates(String name) {
    return 'Met $name à jour';
  }

  @override
  String get importWizardPilotsFailedBody =>
      'Votre liste de participants n\'a pas pu être lue. Réessayez Continuer. Rien n\'a été écrit.';

  @override
  String get importWizardPilotsFailedTitle =>
      'Impossible de vérifier les pilotes';

  @override
  String get importWizardPilotsTitle => 'Importer des pilotes';

  @override
  String importWizardProgress(int index, int total) {
    return 'Importation de $index sur $total';
  }

  @override
  String get importWizardProgressNote =>
      'Cette opération ne peut pas être annulée une fois qu’elle a commencé. Chaque compétition est écrite en entier ou pas du tout, donc si l’une échoue, les autres restent importées.';

  @override
  String get importWizardProgressNotePilots =>
      'Cette opération ne peut pas être annulée une fois qu’elle a commencé. Les pilotes sont enregistrés ensemble ou pas du tout.';

  @override
  String get importWizardRailNote =>
      'Rien n\'est écrit tant que vous ne choisissez pas Importer. Votre fichier GliderScore n\'est que lu.';

  @override
  String get importWizardRailNoteDone =>
      'Cette importation est terminée. Pour importer à nouveau, lancez une nouvelle importation depuis Compétitions.';

  @override
  String get importWizardRailNoteDonePilots =>
      'Cette importation est terminée. Pour importer à nouveau, lancez une nouvelle importation depuis Participants.';

  @override
  String get importWizardReadChecking =>
      'Vérification de ce que vous avez déjà importé…';

  @override
  String get importWizardReadMapping => 'Identification des compétitions…';

  @override
  String get importWizardReadNote =>
      'Les gros fichiers peuvent prendre une minute. Rien n\'est écrit pendant la lecture. Annuler abandonne ce qui a été lu jusqu\'ici.';

  @override
  String get importWizardReadOpening => 'Ouverture de la base de données…';

  @override
  String get importWizardReadPilots => 'Lecture des pilotes…';

  @override
  String get importWizardReadStopped =>
      'Lecture interrompue. Rien n\'a été écrit.';

  @override
  String get importWizardReadWait => 'Lecture du fichier…';

  @override
  String get importWizardReaderMissingBody =>
      'Soar Score lit les bases de données GliderScore au moyen d\'un programme auxiliaire qui n\'est pas disponible ici. Réinstallez Soar Score pour Windows pour l\'ajouter, puis réessayez. Rien n\'a été lu ni modifié.';

  @override
  String get importWizardReaderMissingCard =>
      'Aucun lecteur GliderScore sur cet ordinateur';

  @override
  String get importWizardReaderMissingHint =>
      'Le choix d\'un fichier est désactivé tant que le lecteur n\'est pas disponible.';

  @override
  String get importWizardReaderMissingReason =>
      'Les fichiers GliderScore ne peuvent pas être lus ici.';

  @override
  String get importWizardReaderMissingTitle =>
      'Les fichiers GliderScore ne peuvent pas être lus sur cet ordinateur';

  @override
  String importWizardRefusedPublished(String name) {
    return 'Impossible de remplacer « $name » : ses résultats sont publiés. Dépubliez-les sur la page Publication du concours, puis choisissez à nouveau ce fichier.';
  }

  @override
  String importWizardRefusedSynced(String name) {
    return 'Impossible de remplacer « $name » : il a déjà été synchronisé avec le serveur, et un concours synchronisé ne peut pas encore être remplacé. Une version future vous permettra de supprimer le concours, afin qu\'il puisse être importé à nouveau.';
  }

  @override
  String get importWizardRepeat => 'Listé plusieurs fois';

  @override
  String importWizardReplacesLine(String name, String state) {
    return 'Remplace « $name » sur place, en conservant sa place dans votre liste · $state';
  }

  @override
  String get importWizardRequired => '(obligatoire)';

  @override
  String get importWizardRestoreNote =>
      'Une importation est une restauration à un instant donné. Chaque compétition est importée exactement telle que le fichier la contient actuellement, en entier ou pas du tout. Lorsque vous êtes connecté, les compétitions sont ensuite synchronisées avec votre compte, et une compétition synchronisée ne peut pas être remplacée en l’important de nouveau.';

  @override
  String get importWizardResultNew => 'Nouveau concours';

  @override
  String get importWizardResultRefused => 'Refusé';

  @override
  String get importWizardResultReplaces => 'Remplace un concours';

  @override
  String get importWizardResultSkipped => 'Ignoré';

  @override
  String get importWizardResultUnchanged => 'Inchangé';

  @override
  String importWizardRowDrops(String name, String competitions, int number) {
    return 'Tant que $name est ignoré, ceci ne peut pas être importé : $competitions. Le pilote GliderScore $number y a volé ou a été tiré au sort. Ajoutez ou mettez à jour ce pilote pour le conserver.';
  }

  @override
  String importWizardSame(String name) {
    return 'C\'est la même compétition : remplacer « $name »';
  }

  @override
  String importWizardSameAs(String name) {
    return 'Identique à « $name ». Rien n’est écrit.';
  }

  @override
  String get importWizardSameOff =>
      'Désactivé : importé comme un nouveau concours à côté.';

  @override
  String get importWizardSameOn =>
      'Il est remplacé sur place et garde sa place dans votre liste.';

  @override
  String get importWizardSaveFailedAfter =>
      'Vos participants ont été enregistrés, mais aucune compétition n’a été importée. Vous pouvez réessayer.';

  @override
  String get importWizardSaveFailedBody =>
      'Vos participants n’ont pas pu être enregistrés, donc rien n’a été écrit. Vous pouvez réessayer.';

  @override
  String get importWizardSaveFailedTitle => 'L’importation n’a pas abouti';

  @override
  String importWizardSelectAll(int count) {
    return 'Tout sélectionner ($count)';
  }

  @override
  String get importWizardShow => 'Afficher';

  @override
  String importWizardShowName(String name) {
    return 'Afficher $name';
  }

  @override
  String get importWizardStatusApplied => 'Appliqué';

  @override
  String get importWizardStatusFinished => 'Terminé';

  @override
  String get importWizardStatusImporting => 'Importation…';

  @override
  String get importWizardStatusReading => 'Lecture…';

  @override
  String importWizardStaysColumns(String columns) {
    return 'Détails des pilotes que Soar Score ne peut pas accueillir : $columns';
  }

  @override
  String get importWizardStaysHint =>
      'Soar Score ne conserve pas ces éléments, ils ne sont donc pas importés :';

  @override
  String get importWizardStaysSeeds => 'Graines du tirage';

  @override
  String get importWizardStaysTeams =>
      'Noms d’équipes (les équipes s’appellent Équipe 1, Équipe 2, etc.)';

  @override
  String get importWizardStaysTest =>
      'Pilotes de test (nom de famille commençant par ZZ)';

  @override
  String get importWizardStaysTitle => 'Reste dans GliderScore';

  @override
  String get importWizardStepCompetitions => 'Compétitions';

  @override
  String get importWizardStepFile => 'Choisir le fichier';

  @override
  String get importWizardStepPilots => 'Pilotes';

  @override
  String get importWizardStepReview => 'Vérifier et importer';

  @override
  String get importWizardStepSummary => 'Résumé de l\'importation';

  @override
  String importWizardSummaryDropped(String competition, String pilots) {
    return '$competition, en raison de pilotes ignorés dans la revue : $pilots';
  }

  @override
  String importWizardSummarySkipped(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count compétitions qui ne peuvent pas être importées : $names',
      one: '1 compétition qui ne peut pas être importée : $names',
    );
    return '$_temp0';
  }

  @override
  String get importWizardTileAdded => 'Participants ajoutés';

  @override
  String get importWizardTileAddedSub => 'Nouveaux dans votre liste';

  @override
  String get importWizardTileCompleted => 'Marqué comme terminé';

  @override
  String get importWizardTileCompletedSub => 'Manches verrouillées';

  @override
  String get importWizardTileCreated => 'Concours créés';

  @override
  String get importWizardTileCreatedShort => 'Créée';

  @override
  String get importWizardTileCreatedSub => 'Nouveaux dans votre liste';

  @override
  String get importWizardTileFailed => 'Échec';

  @override
  String get importWizardTileFlightsLong => 'Vols notés restaurés';

  @override
  String get importWizardTileFlightsSub => 'Restaurés depuis GliderScore';

  @override
  String get importWizardTileLeftOut => 'Exclu';

  @override
  String get importWizardTileLeftOutLong => 'Participants exclus';

  @override
  String get importWizardTileLeftOutSub =>
      'Ignorés, pilotes test et lignes inutilisables';

  @override
  String get importWizardTileReplaced => 'Concours remplacés';

  @override
  String get importWizardTileReplacedShort => 'Remplacée';

  @override
  String get importWizardTileReplacedSub => 'Conservés en place';

  @override
  String get importWizardTileUnchangedSub => 'Rien n\'a été écrit';

  @override
  String get importWizardTileUpdated => 'Participants mis à jour';

  @override
  String get importWizardTileUpdatedSub => 'Les noms ne changent jamais';

  @override
  String get importWizardTilesContests => 'Concours';

  @override
  String get importWizardTilesPeople => 'Participants et scores';

  @override
  String get importWizardTilesPilots => 'Participants';

  @override
  String get importWizardTitle => 'Importer depuis GliderScore';

  @override
  String importWizardTotalLeftOut(int count) {
    return '$count exclu';
  }

  @override
  String importWizardTotalNew(int count) {
    return '$count nouveau';
  }

  @override
  String importWizardTotalSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sans modification',
      one: '1 sans modification',
    );
    return '$_temp0';
  }

  @override
  String importWizardTotalSkipped(int count) {
    return '$count ignoré';
  }

  @override
  String importWizardTotalUpdated(int count) {
    return '$count mis à jour';
  }

  @override
  String get importWizardTruncatedTitle =>
      'Seule une partie du tableau des pilotes a pu être lue';

  @override
  String get importWizardTrust =>
      'Le fichier est en lecture seule · rien n\'a encore été écrit';

  @override
  String importWizardTrustDone(String time) {
    return 'Importation terminée · $time';
  }

  @override
  String get importWizardTrustShort => 'Rien n\'a encore été écrit';

  @override
  String get importWizardTrustWriting => 'Écriture sur cet ordinateur…';

  @override
  String importWizardUnchangedReason(String name) {
    return 'Inchangé depuis que vous l\'avez importé en tant que « $name ». Rien ne sera écrit.';
  }

  @override
  String importWizardUnusable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilotes de test ou lignes inutilisables',
      one: '1 pilote de test ou ligne inutilisable',
    );
    return '$_temp0';
  }

  @override
  String get importWizardWaiting => 'En attente';

  @override
  String get importWizardWillCreate => 'Seront créés';

  @override
  String importWizardWillReplace(String name) {
    return 'Remplacera « $name », en gardant sa place dans votre liste.';
  }

  @override
  String get importWizardWillReplaceTitle => 'Seront remplacés';

  @override
  String get importWizardWithoutLinksTitle =>
      'Importation sans les liens mémorisés';

  @override
  String get importWizardWontImport => 'Ne seront pas importés';

  @override
  String importWizardWontPilot(String pilots) {
    return 'Non importée, en raison des pilotes ignorés à l’étape Pilotes : $pilots.';
  }

  @override
  String get importWizardWordCompetition => 'Compétition';

  @override
  String get importWizardWordContest => 'Concours';

  @override
  String importWizardWriting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Écriture de $count vols…',
      one: 'Écriture de 1 vol…',
      zero: 'Écriture…',
    );
    return '$_temp0';
  }

  @override
  String get importWizardWritten => 'Écrit';

  @override
  String get importedChipLabel => 'Importé depuis GliderScore';

  @override
  String importedChipTooltip(String date) {
    return 'Importé depuis GliderScore le $date';
  }

  @override
  String get importedContestNoteBody =>
      'Le tirage, les scores, les re-vols et les retraits sont tels que GliderScore les a conservés lorsque le fichier a été créé. Importer la compétition à nouveau les remplace.';

  @override
  String get importedContestNoteNoLanes =>
      'GliderScore n\'a utilisé aucune voie, donc aucune n\'est définie.';

  @override
  String importedContestNoteTitle(String date) {
    return 'Importé depuis GliderScore le $date';
  }

  @override
  String get inspectionChipLabel => 'Copie importée, non synchronisée';

  @override
  String get inspectionNotice =>
      'Cette compétition a été importée pour inspection. Elle reste sur cet ordinateur : rien n\'est envoyé au service, quel que soit le compte connecté.';

  @override
  String get invitationsCopyFailed => 'Le lien n\'a pas pu être copié.';

  @override
  String invitationsCoverage(int have, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total pilotes ont',
      one: '1 pilote a',
    );
    return '$have de $_temp0 un code QR. L\'envoi crée le reste et envoie le lien par e-mail aux pilotes qui ont une adresse.';
  }

  @override
  String invitationsCoverageAll(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Tous les $total pilotes ont',
      one: 'Le pilote a',
    );
    return '$_temp0 un code QR. Imprimez les cartes des pilotes pour les distribuer, ou envoyez à nouveau pour envoyer le lien par e-mail à nouveau.';
  }

  @override
  String get invitationsHelperNeedsTeam =>
      'Ajoutez cet assistant à une équipe pour lui envoyer une invitation.';

  @override
  String get invitationsHelperTeamsOff =>
      'Activez les équipes pour inviter des assistants.';

  @override
  String get invitationsLinkCopied => 'Lien copié.';

  @override
  String get invitationsLinkStale =>
      'Le lien de ce pilote a été modifié par quelqu’un d’autre. Rechargez la page pour voir le lien actuel.';

  @override
  String get invitationsLinkUnavailable =>
      'Le lien de ce pilote ne peut pas être affiché pour l’instant. Régénérez-le pour en obtenir un nouveau.';

  @override
  String get invitationsLinkUncertain =>
      'Le lien de ce pilote vient peut-être d’être remplacé. Régénérez-le pour obtenir le lien actuel.';

  @override
  String get invitationsLoadFailed =>
      'Les invitations n\'ont pas pu être chargées. Vérifiez la connexion et réessayez.';

  @override
  String get invitationsLoading => 'Chargement des invitations…';

  @override
  String get invitationsMenu => 'Invitations';

  @override
  String get invitationsMenuSend => 'Envoyer des invitations';

  @override
  String invitationsMenuSendCount(int count) {
    return 'Envoyer des invitations ($count)';
  }

  @override
  String get invitationsNoLinkYet =>
      'Ce pilote n\'a pas encore d\'invitation. Envoyez-en une d\'abord.';

  @override
  String get invitationsNoPilots =>
      'Ajoutez des pilotes à la compétition pour envoyer des invitations.';

  @override
  String get invitationsNotReady =>
      'Les invitations sont toujours en cours de chargement.';

  @override
  String get invitationsOffline =>
      'Vous êtes hors ligne, donc les invitations ne peuvent pas être envoyées maintenant.';

  @override
  String get invitationsOnlyPilots =>
      'Seuls les pilotes et les assistants reçoivent des invitations.';

  @override
  String get invitationsOpenCards => 'Ouvrir les cartes des pilotes';

  @override
  String get invitationsRegenerateBody =>
      'L’ancien lien cesse de fonctionner immédiatement, de même que tout code QR ou e-mail qui le contient, et quiconque l’utilise est déconnecté de l’auto-notation. Un nouveau lien est créé, mais il n’est pas envoyé par e-mail. Utilisez « Envoyer les invitations » pour l’envoyer et réimprimez la carte du pilote si vous l’aviez imprimée.';

  @override
  String get invitationsRegenerateConfirm => 'Régénérer';

  @override
  String invitationsRegenerateConflictNotLoadedSnack(String name) {
    return 'Le lien de $name vient d’être modifié par quelqu’un d’autre, rien n’a donc été remplacé ici. La liste n’a pas pu être rechargée ; rechargez la page pour voir le lien actuel.';
  }

  @override
  String invitationsRegenerateConflictSnack(String name) {
    return 'Le lien de $name vient d’être modifié par quelqu’un d’autre, rien n’a donc été remplacé ici. La liste affiche maintenant le lien actuel.';
  }

  @override
  String get invitationsRegenerateFailedSnack =>
      'Le lien n’a pas pu être régénéré. L’ancien lien fonctionne toujours. Réessayez.';

  @override
  String invitationsRegenerateTitle(String name) {
    return 'Régénérer le lien de $name ?';
  }

  @override
  String invitationsRegenerateUncertainSnack(String name) {
    return 'Aucune réponse pour $name. Le lien a peut-être déjà été remplacé, l’ancien ne fonctionne donc peut-être plus. Choisissez à nouveau Régénérer pour obtenir le lien actuel.';
  }

  @override
  String invitationsRegeneratedNotLoadedSnack(String name) {
    return 'Nouveau lien créé pour $name, mais la liste n’a pas pu être rechargée. Rechargez la page pour le voir. L’ancien lien ne fonctionne plus.';
  }

  @override
  String invitationsRegeneratedSnack(String name) {
    return 'Nouveau lien créé pour $name. L’ancien lien ne fonctionne plus. Utilisez « Envoyer les invitations » pour envoyer le nouveau.';
  }

  @override
  String get invitationsResultClose => 'Fermer';

  @override
  String get invitationsResultLead =>
      'Les liens et les codes QR sont prêts. Copiez les liens de ces pilotes ou imprimez leurs cartes pour les leur remettre.';

  @override
  String get invitationsResultLimit =>
      'Limite horaire d\'e-mails atteinte. Envoyez à nouveau plus tard';

  @override
  String get invitationsResultNoAddress => 'Aucune adresse e-mail enregistrée';

  @override
  String get invitationsResultNotSent => 'E-mail non envoyé';

  @override
  String get invitationsResultServiceDown =>
      'L\'e-mail n\'a pas pu être envoyé pour le moment, donc personne n\'a été e-mailed. Les liens et les codes QR sont prêts : copiez-les ou imprimez les cartes, ou envoyez à nouveau plus tard.';

  @override
  String get invitationsResultTitle =>
      'Certains pilotes n\'ont pas été e-mailed';

  @override
  String get invitationsResultUnknown => 'Peut-être ou non envoyé';

  @override
  String invitationsResultUnnamed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilotes dont les noms n\'ont pas pu être chargés',
      one: '1 pilote dont le nom n\'a pas pu être chargé',
    );
    return '$_temp0';
  }

  @override
  String get invitationsSectionTitle => 'Invitations des pilotes';

  @override
  String get invitationsSelectOne =>
      'Sélectionnez un pilote pour copier un lien.';

  @override
  String get invitationsSelectPilots =>
      'Sélectionnez des pilotes pour envoyer des invitations.';

  @override
  String invitationsSendAgainNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count de ces pilotes ont été e-mailed précédemment et seront e-mailed à nouveau.',
      one: '1 de ces pilotes a été e-mailed précédemment et sera e-mailed à nouveau.',
    );
    return '$_temp0';
  }

  @override
  String get invitationsSendEmailNote =>
      'Les pilotes ayant une adresse e-mail enregistrée reçoivent leur lien par e-mail depuis l\'adresse de notifications. Les réponses à cette adresse ne sont pas lues. Le lien et le code QR fonctionnent quoi qu\'il arrive à l\'e-mail.';

  @override
  String get invitationsSendFailedSnack =>
      'Les invitations n\'ont pas pu être créées. Rien n\'a été envoyé. Réessayez.';

  @override
  String invitationsSendMissing(int count) {
    return 'Envoyer des invitations ($count)';
  }

  @override
  String get invitationsSendNamesTitle => 'Envoi à';

  @override
  String invitationsSentNoAddressNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilotes n\'ont pas d\'adresse e-mail enregistrée.',
      one: '1 pilote n\'a pas d\'adresse e-mail enregistrée.',
    );
    return ' $_temp0';
  }

  @override
  String get invitationsSentNotLoadedSnack =>
      'Les invitations ont été créées, mais n\'ont pas pu être rechargées. Rechargez la page pour les voir.';

  @override
  String invitationsSentSnack(int count, int emailed) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invitations envoyées',
      one: '1 invitation envoyée',
    );
    String _temp1 = intl.Intl.pluralLogic(
      emailed,
      locale: localeName,
      other: '$emailed pilotes e-mailed.',
      one: '1 pilote e-mailed.',
      zero: 'Personne n\'a été e-mailed.',
    );
    return '$_temp0. $_temp1';
  }

  @override
  String invitationsSentUnconfirmedSnack(int count, int emailed, int unknown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invitations envoyées',
      one: '1 invitation envoyée',
    );
    return '$_temp0. $emailed confirmés e-mailed, $unknown non confirmés : ils peuvent ou non avoir été e-mailed, donc vérifiez avant d\'envoyer à nouveau.';
  }

  @override
  String get invitationsServerUnreachable =>
      'Le serveur est inaccessible, les invitations ne peuvent donc pas être envoyées pour le moment.';

  @override
  String get landingCheckingSignIn => 'Vérification de la connexion…';

  @override
  String get landingContinue => 'Continuer';

  @override
  String get landingContinueOffline => 'Continuer hors ligne';

  @override
  String get landingCreateAccount => 'Créer un compte';

  @override
  String get landingEditorAddEntry => 'Ajouter une entrée';

  @override
  String get landingEditorCancel => 'Annuler';

  @override
  String get landingEditorEntries => 'Entrées';

  @override
  String get landingEditorEntryLabel => 'Étiquette';

  @override
  String get landingEditorEntryPoints => 'Points';

  @override
  String get landingEditorName => 'Nom';

  @override
  String landingEditorRemoveEntry(int n) {
    return 'Supprimer l\'entrée $n';
  }

  @override
  String get landingEditorSave => 'Enregistrer';

  @override
  String get landingEditorUnitLabel => 'Ce que signifient les clés';

  @override
  String get landingHelp => 'Aide';

  @override
  String get landingOfflineNote =>
      'Les concours hors ligne restent sur cet appareil à moins que vous ne les publiez ou que vous ne vous connectiez pour activer la synchronisation.';

  @override
  String get landingOpenExternalCancel => 'Annuler';

  @override
  String landingOpenExternalContent(String label) {
    return 'Vous êtes sur le point de quitter Soar Score et d\'ouvrir « $label » dans un nouvel onglet du navigateur. Tout travail local non enregistré n\'est pas affecté.';
  }

  @override
  String landingOpenExternalFailed(String label) {
    return 'Impossible d\'ouvrir « $label ».';
  }

  @override
  String get landingOpenExternalOpen => 'Ouvrir';

  @override
  String get landingOpenExternalTitle => 'Ouverture du site externe';

  @override
  String get landingPickerCreateTable => 'Créer un tableau dans Atterrissages';

  @override
  String get landingPickerCurrent => 'Actuel';

  @override
  String get landingPickerNote =>
      'Tout tableau convient à toute discipline. Vérifiez que l\'unité correspond à la méthode de mesure de vos scoreurs.';

  @override
  String get landingPickerPreview => 'Aperçu';

  @override
  String get landingPickerProfileDefault => 'Par défaut du profil';

  @override
  String get landingPickerTitle => 'Choisir un tableau d\'atterrissage';

  @override
  String get landingPickerUse => 'Utiliser ce tableau';

  @override
  String get landingPublicSite => 'Site public du concours';

  @override
  String get landingRetry => 'Réessayer';

  @override
  String get landingSignIn => 'Se connecter';

  @override
  String get landingSignInUnavailable => 'Connexion indisponible';

  @override
  String landingSignInUnavailableDetail(String error) {
    return 'Le fournisseur d\'identité est actuellement inaccessible : $error.';
  }

  @override
  String get landingSignOut => 'Se déconnecter';

  @override
  String landingSignedInAs(String name) {
    return 'Connecté en tant que $name';
  }

  @override
  String get landingTagline =>
      'Gérez et notez les concours de planeur télécommandé.';

  @override
  String get landingsBackToLandings => 'Retour aux atterrissages';

  @override
  String landingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tableaux',
      one: '1 tableau',
    );
    return '$_temp0';
  }

  @override
  String get landingsCreateCopy => 'Créer une copie';

  @override
  String get landingsDeleteCancel => 'Annuler';

  @override
  String get landingsDeleteConfirm => 'Supprimer';

  @override
  String landingsDeleteConfirmContent(String name) {
    return '$name sera supprimé.';
  }

  @override
  String get landingsDeleteConfirmTitle =>
      'Supprimer le tableau d\'atterrissage ?';

  @override
  String landingsDeleteTooltip(String name) {
    return 'Supprimer $name';
  }

  @override
  String get landingsEmpty => 'Aucun tableau d\'atterrissage pour le moment.';

  @override
  String landingsEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées',
      one: '1 entrée',
    );
    return '$_temp0';
  }

  @override
  String get landingsLabelHeading => 'Étiquette';

  @override
  String get landingsLoadFailed =>
      'Impossible de charger les tableaux d\'atterrissage.';

  @override
  String get landingsLoading => 'Chargement des tableaux d\'atterrissage';

  @override
  String get landingsLockedInUse =>
      'Verrouillé : un concours utilise ce tableau, il ne peut donc pas être supprimé.';

  @override
  String landingsLockedNote(String reason) {
    return '$reason Un tableau ne change jamais ; créez une copie pour en créer un différent.';
  }

  @override
  String get landingsLockedSystem =>
      'Les tableaux système sont en lecture seule et ne peuvent pas être supprimés.';

  @override
  String get landingsPointsHeading => 'Points';

  @override
  String get landingsSystem => 'Système';

  @override
  String get landingsTitle => 'Atterrissages';

  @override
  String get landingsUnitFeet => 'Pieds';

  @override
  String get landingsUnitMeters => 'Mètres';

  @override
  String get landingsUnitPoints => 'Points';

  @override
  String get landingsYours => 'Vos';

  @override
  String get lifecycleCompleted => 'Terminé';

  @override
  String get lifecycleConfiguring => 'Configuration';

  @override
  String get lifecycleCreated => 'Créé';

  @override
  String get lifecycleReady => 'Prêt';

  @override
  String get lifecycleRunning => 'En cours';

  @override
  String get localeDe => 'Allemand';

  @override
  String get localeDescription =>
      'Définit la langue et la façon dont les dates et les nombres sont écrits pour vous. Cela suit votre compte.';

  @override
  String get localeDevice => 'Utiliser la langue de cet appareil';

  @override
  String get localeEnUs => 'Anglais (États-Unis)';

  @override
  String get localeEs => 'Espagnol';

  @override
  String get localeFr => 'Français';

  @override
  String get localeHeading => 'Langue et formats';

  @override
  String get localeIt => 'Italien';

  @override
  String get localeLabel => 'Langue et format';

  @override
  String get localeSaveFailed =>
      'La langue n\'a pas pu être enregistrée. Elle s\'applique jusqu\'à la fermeture de l\'application.';

  @override
  String get matrixActionLocked =>
      'L’administration est verrouillée. Déverrouillez la compétition pour ajouter ou retirer des manches.';

  @override
  String get matrixActionNotEditable =>
      'Les manches peuvent être ajoutées ou retirées depuis le premier tirage jusqu’à la fin de la compétition.';

  @override
  String get matrixActionReload => 'Rechargez la compétition avant de tirer.';

  @override
  String get matrixAddAction => 'Ajouter des manches';

  @override
  String get matrixAddActionBusy => 'Ajout des manches…';

  @override
  String get matrixAddConfirmTitle => 'Ajouter des manches ?';

  @override
  String matrixAddIntro(int last) {
    return 'Les nouvelles manches continuent après la manche $last. Les pilotes qui se sont déjà rencontrés sont maintenus séparés comme au premier tirage, et le résumé d’équité compte toutes les manches. Les pilotes retirés ne sont pas tirés.';
  }

  @override
  String get matrixAddRoundsButton => 'Ajouter des manches';

  @override
  String matrixAddRoundsNote(String span) {
    return 'Tire $span.';
  }

  @override
  String get matrixAddTitle => 'Ajouter des manches';

  @override
  String get matrixAdditionalChosenHelp =>
      'Ajoute une colonne pour chaque élément coché';

  @override
  String get matrixAdditionalDefaultHelp =>
      'Colonnes Club, ID FAI et ID national';

  @override
  String get matrixAdditionalInfo =>
      'Informations supplémentaires sur les pilotes';

  @override
  String get matrixAdditionalKept =>
      'Conservées telles quelles. Elles s\'appliqueront à nouveau lorsque le mode compact sera désactivé.';

  @override
  String get matrixAdditionalUnavailable => 'Non disponible en mode compact';

  @override
  String get matrixAdvancedSaveFailed =>
      'Le choix de la section n’a pas pu être enregistré. Il s’applique jusqu’à ce que vous fermiez l’application.';

  @override
  String get matrixAdvancedSubtitle =>
      'Graine aléatoire, tentatives par manche, nombre de graines';

  @override
  String get matrixAdvancedTitle => 'Avancé';

  @override
  String get matrixAllTeams => 'Toutes les équipes';

  @override
  String get matrixAttemptsHelp =>
      'Groupements que le serveur essaie pour chaque manche. Plus de tentatives peuvent améliorer l’équité.';

  @override
  String get matrixAttemptsLabel => 'Tentatives par manche';

  @override
  String get matrixBackToBackLabel => 'Vols consécutifs';

  @override
  String get matrixBackToBackOffNote =>
      'Aucun pilote ne vole le dernier groupe d’une manche et le premier groupe de la suivante.';

  @override
  String get matrixBackToMatrix => 'Retour à la matrice';

  @override
  String get matrixChange => 'Modifier';

  @override
  String matrixChangeInConfig(String label) {
    return 'Modifier $label dans Configuration';
  }

  @override
  String get matrixClearHighlight => 'Effacer la mise en surbrillance (Échap)';

  @override
  String get matrixClearSearch => 'Effacer la recherche';

  @override
  String get matrixClearTeamFilter => 'Effacer le filtre d’équipe';

  @override
  String get matrixClub => 'Club';

  @override
  String get matrixColumns => 'Colonnes';

  @override
  String get matrixCompactHelp => 'Deux colonnes par page, texte de 9 pt';

  @override
  String get matrixCompactMode => 'Mode compact';

  @override
  String get matrixConfigChangedBanner =>
      'Configuration modifiée depuis ce tirage';

  @override
  String get matrixConfigFromTitle =>
      'Depuis la configuration de la compétition';

  @override
  String get matrixConfigReadOnlyNote =>
      'Lecture seule ici. Modifiez-les dans Configuration.';

  @override
  String get matrixConfigRevisionLabel => 'Révision de configuration';

  @override
  String get matrixConfirmAddNote =>
      'Des manches peuvent être ajoutées à nouveau plus tard. Les nouvelles manches peuvent être retirées tant qu’elles n’ont pas de scores.';

  @override
  String matrixConfirmAdds(String span) {
    return 'Ajoute $span';
  }

  @override
  String get matrixConfirmCancel => 'Annuler';

  @override
  String matrixConfirmConfiguration(String revision) {
    return 'Révision de configuration $revision';
  }

  @override
  String matrixConfirmGroups(int groups, String sizes) {
    return '$groups groupes par manche ($sizes pilotes)';
  }

  @override
  String matrixConfirmPilots(int count) {
    return '$count pilotes notés';
  }

  @override
  String get matrixConfirmRedrawNote =>
      'Les manches remplacées ne peuvent pas être restaurées. Les manches avec scores ne sont pas modifiées.';

  @override
  String matrixConfirmReplaces(String span) {
    return 'Retire $span';
  }

  @override
  String matrixConfirmRevision(int revision) {
    return 'Révision actuelle de la matrice $revision';
  }

  @override
  String get matrixConflictFirstBody =>
      'Une matrice a déjà été tirée pour cette compétition, ou la compétition ne peut plus être tirée. Rechargez pour voir l’état actuel. Vos valeurs restent jusqu’à ce que vous rechargiez.';

  @override
  String get matrixConflictTitle => 'Cette compétition a changé sur le serveur';

  @override
  String get matrixContestSavedBody =>
      'La matrice n’est pas encore tirée. Vérifiez les valeurs ci-dessous et tirez-la ici.';

  @override
  String get matrixContestSavedTitle => 'Votre concours est enregistré';

  @override
  String get matrixContinued => ' (suite)';

  @override
  String get matrixCopySeedTooltip => 'Copier la graine aléatoire';

  @override
  String get matrixDetailAlgorithm => 'Algorithme';

  @override
  String get matrixDetailConfigurationRevision => 'Révision de configuration';

  @override
  String get matrixDetailDrawn => 'Tiré';

  @override
  String get matrixDetailMatrixRevision => 'Révision de la matrice';

  @override
  String get matrixDetailRandomSeed => 'Graine aléatoire';

  @override
  String matrixDistinctOf(int distinct, int total) {
    return '$distinct sur $total';
  }

  @override
  String get matrixDrawAction => 'Tirer la matrice';

  @override
  String get matrixDrawActionBusy => 'Tirage de la matrice…';

  @override
  String get matrixDrawConfirmAction => 'Tirer la matrice';

  @override
  String matrixDrawConfirmGroups(int groups, String sizes) {
    return '$groups groupes par manche ($sizes pilotes)';
  }

  @override
  String get matrixDrawConfirmNumbers =>
      'Les numéros de pilote de la compétition sont attribués par ce tirage.';

  @override
  String matrixDrawConfirmRounds(int count, String rounds) {
    return '$count$rounds';
  }

  @override
  String get matrixDrawConfirmRoundsWord => 'manches';

  @override
  String get matrixDrawConfirmSeededRounds =>
      'manches préliminaires avec graine';

  @override
  String get matrixDrawConfirmTitle => 'Tirer la matrice ?';

  @override
  String get matrixDrawConfirmWarning =>
      'La matrice ne peut pas être annulée. Les manches non notées peuvent être retirées ensuite.';

  @override
  String get matrixDrawDetails => 'Détails du tirage';

  @override
  String get matrixDrawFirstTitle => 'Tirer la première matrice';

  @override
  String get matrixDrawn => 'Matrice tirée.';

  @override
  String matrixDriftBanner(String differences) {
    return '$differences La matrice n’a pas changé. Retirez les manches non notées pour appliquer ces modifications ; les manches avec scores conservent leur tirage.';
  }

  @override
  String matrixDriftBannerBlocked(String differences, String reason) {
    return '$differences La matrice n’a pas changé. $reason';
  }

  @override
  String matrixDropSemantics(int dropNumber) {
    return 'L’abandon $dropNumber commence après cette manche';
  }

  @override
  String matrixDropTooltip(int dropNumber) {
    return 'Abandonner $dropNumber : le score le plus bas de la manche est abandonné une fois cette manche terminée';
  }

  @override
  String get matrixEdited => 'Modifié';

  @override
  String get matrixErrorsKept =>
      'Vos valeurs sont conservées. Rien n’a été tiré.';

  @override
  String get matrixExactlyOnce =>
      'Chaque pilote noté apparaît exactement une fois dans cette manche';

  @override
  String get matrixFaiId => 'ID FAI';

  @override
  String matrixFairnessCompact(String score) {
    return 'Équité $score';
  }

  @override
  String matrixFairnessCompactStats(
    String unmet,
    String maxRepeats,
    String mad,
  ) {
    return '$unmet paires non rencontrées · max $maxRepeats× · MAD $mad';
  }

  @override
  String get matrixFairnessPairsTitle =>
      'Paires de pilotes par nombre de rencontres';

  @override
  String get matrixFairnessScale =>
      '0 % est la moyenne des tirages aléatoires, 100 % est le meilleur possible.';

  @override
  String get matrixFairnessScore => 'SCORE D’ÉQUITÉ';

  @override
  String get matrixFindName => 'Rechercher un pilote par nom';

  @override
  String get matrixFindNameOrNumber => 'Rechercher un pilote par nom ou numéro';

  @override
  String matrixFixFields(int count, String plural) {
    return 'Corriger $count champ$plural avant de tirer';
  }

  @override
  String matrixGridCellSemantics(int round, String group, int count) {
    return 'Manche $round, groupe $group, $count pilotes';
  }

  @override
  String get matrixGridGroups => 'Groupes';

  @override
  String get matrixGridLabel =>
      'Grille de la matrice, défilement dans les deux directions';

  @override
  String matrixGridPilots(int count) {
    return '$count pilotes';
  }

  @override
  String matrixGridUpToPilots(int count) {
    return 'jusqu’à $count pilotes';
  }

  @override
  String matrixGroupLabel(String letter) {
    return 'Groupe $letter';
  }

  @override
  String matrixGroupMinimum(int min, String team) {
    return 'Minimum $min groupes. La protection d’équipe maintient les coéquipiers séparés, et la plus grande équipe$team a $min pilotes notés.';
  }

  @override
  String matrixGroupPilots(int count, String plural) {
    return '$count pilote$plural';
  }

  @override
  String matrixGroupRow(String label) {
    return 'Groupe $label';
  }

  @override
  String matrixGroupSeeded(int rounds) {
    return 'Têtes de série homme contre homme : seules les $rounds manches préliminaires sont tirées pour l\'instant. Les manches de têtes de série seront tirées plus tard à partir des résultats préliminaires.';
  }

  @override
  String matrixGroupSize(int size, String word) {
    return '$size$word';
  }

  @override
  String get matrixGroupSizesEnter =>
      'Saisissez les groupes par manche pour voir les tailles des groupes.';

  @override
  String get matrixGroupSizesMore => 'Plus de groupes que de pilotes notés';

  @override
  String matrixGroupSizesTitle(
    int groups,
    String groupsPlural,
    String sizes,
    String pilotsPlural,
  ) {
    return '$groups groupe$groupsPlural : $sizes pilote$pilotsPlural';
  }

  @override
  String matrixGroupsErrorLabel(String error) {
    return 'Groupes par manche : $error';
  }

  @override
  String matrixGroupsFromRound(int round) {
    return 'Depuis la manche $round de la matrice actuelle.';
  }

  @override
  String get matrixGroupsLabel => 'Groupes par manche';

  @override
  String matrixGroupsText(int count) {
    return '$count groupes par manche';
  }

  @override
  String get matrixHideSummary => 'Masquer le résumé';

  @override
  String get matrixJumpFirst => 'Aller au premier';

  @override
  String get matrixLaneModeLabel => 'Mode de voie';

  @override
  String get matrixLaneNone => 'Aucune';

  @override
  String get matrixLaneNoneNote => 'Les pilotes ne reçoivent pas de voies.';

  @override
  String get matrixLaneRandom => 'Aléatoire';

  @override
  String get matrixLaneRandomNote =>
      'Chaque pilote obtient une voie dans chaque groupe.';

  @override
  String get matrixLaneUniformityLabel => 'Uniformité des voies';

  @override
  String get matrixLaneUniformitySub =>
      'répartition de l’utilisation des voies, plus bas est plus uniforme ; les voies sont aléatoires dans chaque groupe';

  @override
  String matrixLiveMatches(int count) {
    return '$count pilotes correspondent.';
  }

  @override
  String get matrixLiveNoMatches => 'Aucun pilote ne correspond.';

  @override
  String matrixLiveSelected(String name, int rounds) {
    return '$name mis en surbrillance dans $rounds manches. Panneau des adversaires ouvert.';
  }

  @override
  String matrixLiveTeamFilter(String name, int count) {
    return 'Affichage de $name uniquement : $count pilotes dans chaque manche.';
  }

  @override
  String get matrixLoadFailed => 'La matrice n’a pas pu être chargée.';

  @override
  String get matrixLoading => 'Chargement de la matrice…';

  @override
  String get matrixLoadingLabel => 'Chargement de la matrice';

  @override
  String get matrixMaxRepeatsLabel => 'Répétitions max';

  @override
  String get matrixMaxRepeatsSub => 'rencontres maximales d’une paire';

  @override
  String matrixMeanAbsDeviation(String value) {
    return 'Écart absolu moyen $value';
  }

  @override
  String get matrixMeetsAll =>
      'Rencontre tous les autres pilotes au moins une fois.';

  @override
  String matrixMoveBlockAlready(int round) {
    return 'Le pilote vole déjà dans ce groupe à la manche $round.';
  }

  @override
  String get matrixMoveBlockCurrent =>
      'Le pilote vole actuellement dans ce groupe.';

  @override
  String get matrixMoveBlockGroupLocked =>
      'Ce groupe est verrouillé. Déverrouillez d’abord le groupe.';

  @override
  String get matrixMoveBlockRoundLocked =>
      'Cette manche est verrouillée. Déverrouillez d’abord la manche.';

  @override
  String get matrixMoveBlockTeam =>
      'La protection d’équipe est activée et un coéquipier vole dans ce groupe.';

  @override
  String get matrixMoveCancel => 'Annuler';

  @override
  String get matrixMoveChanged =>
      'La matrice ou la compétition a changé depuis le chargement de cette page. Rien n’a été déplacé. Rechargez pour voir la matrice actuelle.';

  @override
  String get matrixMoveChecking => 'Vérification des scores…';

  @override
  String get matrixMoveConfirm => 'Déplacer le pilote';

  @override
  String get matrixMoveConfirmDiscard => 'Abandonner le score et déplacer';

  @override
  String matrixMoveFrom(int round, String group) {
    return 'Vole actuellement la manche $round, groupe $group.';
  }

  @override
  String matrixMoveFromLane(int round, String group, int lane) {
    return 'Vole actuellement la manche $round, groupe $group, voie $lane.';
  }

  @override
  String get matrixMoveGroupHeading => 'Déplacer vers le groupe';

  @override
  String matrixMoveGroupLabel(String group) {
    return 'Groupe $group';
  }

  @override
  String get matrixMoveGroupRequired =>
      'Choisissez un groupe vers lequel déplacer le pilote.';

  @override
  String get matrixMoveLane => 'Voie';

  @override
  String matrixMoveLaneFree(int lane) {
    return 'Voie $lane';
  }

  @override
  String get matrixMoveLaneRequired => 'Choisissez une voie.';

  @override
  String matrixMoveLaneTaken(int lane, String name) {
    return 'Voie $lane, occupée par $name';
  }

  @override
  String get matrixMoveLocked =>
      'L’administration est verrouillée. Déverrouillez la compétition pour déplacer un pilote.';

  @override
  String get matrixMoveMenu => 'Déplacer';

  @override
  String get matrixMoveNetwork =>
      'Soar Score ne peut pas atteindre le serveur. Rien n’a été déplacé. Réessayez.';

  @override
  String get matrixMoveNotEditable =>
      'Les pilotes peuvent être déplacés une fois la matrice tirée et jusqu’à la fin de la compétition.';

  @override
  String get matrixMoveNotIdeal => 'Pas idéal';

  @override
  String get matrixMoveReasonHasScores =>
      'Les pilotes de ce groupe ont déjà des scores.';

  @override
  String get matrixMoveReasonHelp =>
      'Requis. Conservé avec le déplacement dans l’historique.';

  @override
  String get matrixMoveReasonLabel => 'Raison';

  @override
  String get matrixMoveReasonRequired => 'Saisissez une raison.';

  @override
  String get matrixMoveReasonRoundCompleted =>
      'Cette manche semble être terminée.';

  @override
  String get matrixMoveReasonTeammate => 'Un coéquipier vole dans ce groupe.';

  @override
  String get matrixMoveRecommended => 'Recommandé';

  @override
  String get matrixMoveReload => 'Recharger';

  @override
  String get matrixMoveRound => 'Manche';

  @override
  String matrixMoveRoundOption(int round) {
    return 'Manche $round';
  }

  @override
  String get matrixMoveScoredWarning =>
      'Ce vol a un score. Déplacer le pilote l’abandonne : le score reste dans l’historique comme un réinitialisation et ne compte plus. Ce n’est pas la méthode standard pour corriger un vol, donc vérifiez que vous voulez cela avant de continuer.';

  @override
  String matrixMoveScoresFailed(String error) {
    return 'Les scores n’ont pas pu être vérifiés, le pilote n’a donc pas été déplacé. $error';
  }

  @override
  String get matrixMoveSourceGroupLocked =>
      'Le groupe du pilote est verrouillé. Déverrouillez le groupe avant de déplacer le pilote.';

  @override
  String get matrixMoveSourceRetired =>
      'Ce pilote est retiré et ne peut pas être déplacé.';

  @override
  String get matrixMoveSourceScoreLocked =>
      'Le score du pilote est verrouillé. Déverrouillez le score avant de déplacer le pilote.';

  @override
  String matrixMoveTitle(String name) {
    return 'Déplacer $name';
  }

  @override
  String get matrixMoveWorking => 'Déplacement…';

  @override
  String get matrixMovedHeading => 'Déplacements';

  @override
  String get matrixMovedLabel => 'Déplacé';

  @override
  String matrixMovedLine(int round, String reason) {
    return 'Manche $round : $reason';
  }

  @override
  String get matrixNationalId => 'ID national';

  @override
  String get matrixNeedsAttention => 'Nécessite une attention';

  @override
  String get matrixNetworkFirstBody =>
      'La matrice n’a pas été tirée et la page n’a pas changé. Vos valeurs sont conservées.';

  @override
  String get matrixNetworkTitle => 'Impossible d’atteindre le serveur';

  @override
  String matrixNeverMeets(int count) {
    return 'Ne rencontre jamais ($count)';
  }

  @override
  String matrixNoGroupWith(String name) {
    return 'Pilotes dans aucun groupe avec $name.';
  }

  @override
  String get matrixNoMatrixIntro =>
      'Aucune matrice de vol n’a été tirée pour cette compétition. Tirez la première matrice ici ; ensuite, vous pouvez ajouter des manches et retirer les manches sans scores.';

  @override
  String get matrixNoMatrixTitle => 'Aucune matrice tirée pour l’instant';

  @override
  String matrixNoPilotMatches(String query) {
    return 'Aucun pilote ne correspond à « $query »';
  }

  @override
  String get matrixNoTeam => 'Aucune équipe';

  @override
  String matrixNonFlyingExcluded(int count, String plural) {
    return '$count participant$plural non volant exclu.';
  }

  @override
  String matrixNoteEdited(int configured) {
    return 'Diffère de la valeur suggérée ($configured). La modifier ici ne modifie pas la configuration de la compétition.';
  }

  @override
  String matrixNoteFrom(String source, String text) {
    return 'Depuis $source : $text';
  }

  @override
  String get matrixNoteNoValue =>
      'La configuration de la compétition n’a pas de valeur. Saisissez-en une ici, ou définissez-la dans Configuration.';

  @override
  String get matrixOpen => 'Ouvrir';

  @override
  String get matrixOpenConfiguration => 'Ouvrir Configuration';

  @override
  String get matrixOpponentOnce => 'une fois';

  @override
  String matrixOpponentTimes(int count) {
    return '$count fois';
  }

  @override
  String matrixOpponentsCount(int met, int total) {
    return 'Adversaires ($met sur $total)';
  }

  @override
  String matrixOpponentsOf(String name) {
    return 'Adversaires de $name';
  }

  @override
  String get matrixOpponentsSub =>
      'Rencontres les plus fréquentes d’abord. Les répétitions sont marquées.';

  @override
  String get matrixPilotActions => 'Actions du pilote';

  @override
  String matrixPilotMoved(String name) {
    return '$name déplacé.';
  }

  @override
  String matrixPilotNo(String number) {
    return 'N° $number';
  }

  @override
  String get matrixPilotsInDrawLabel => 'Pilotes dans le tirage';

  @override
  String matrixPilotsInDrawValue(int count, String plural) {
    return '$count pilote$plural noté';
  }

  @override
  String matrixPilotsMatch(int count, String plural, String es) {
    return '$count pilote$plural correspond$es';
  }

  @override
  String matrixPilotsOnce(int count) {
    return '$count pilotes, chacun une fois';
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
    return 'Groupe $letter, vol $number';
  }

  @override
  String matrixReFlightGroupName(String letter, int number) {
    return '$letter, vol $number';
  }

  @override
  String get matrixReasonHint => 'Conservé dans l’historique de la matrice';

  @override
  String get matrixReasonLabel => 'Raison (facultatif)';

  @override
  String get matrixRedrawAction => 'Retirer les manches';

  @override
  String get matrixRedrawActionBusy => 'Retrait des manches…';

  @override
  String get matrixRedrawAllScored =>
      'Toutes les manches ont des scores, il n’y a donc rien à retirer.';

  @override
  String get matrixRedrawButton => 'Retirer les manches non notées';

  @override
  String get matrixRedrawConfirmTitle => 'Retirer les manches non notées ?';

  @override
  String matrixRedrawGroupLocked(int round) {
    return 'Un groupe de la manche $round est verrouillé. Déverrouillez-le avant de le retirer.';
  }

  @override
  String matrixRedrawIntro(String span) {
    return 'Remplace les $span non notées. Les manches précédentes restent telles quelles et comptent pour savoir qui a rencontré qui. Les pilotes retirés ne sont pas tirés. Chaque retrait utilise une nouvelle graine aléatoire, sauf si vous en définissez une dans Avancé.';
  }

  @override
  String matrixRedrawRoundLocked(int round) {
    return 'La manche $round est verrouillée. Déverrouillez-la avant de la retirer.';
  }

  @override
  String matrixRedrawRoundsNote(String span) {
    return 'Tire $span à la place des manches non notées.';
  }

  @override
  String matrixRedrawRoundsRemoved(String span, String removed) {
    return 'Tire $span. $removed sera supprimé.';
  }

  @override
  String get matrixRedrawTitle => 'Retirer les manches non notées';

  @override
  String get matrixReload => 'Recharger';

  @override
  String get matrixReset => 'Réinitialiser';

  @override
  String matrixResetTo(String value) {
    return 'Réinitialiser à $value';
  }

  @override
  String matrixRoundLabel(int round) {
    return 'Manche $round';
  }

  @override
  String matrixRoundLabelNotDrawn(int round) {
    return 'Manche $round · non tirée';
  }

  @override
  String get matrixRoundLocked => 'Manche verrouillée';

  @override
  String matrixRoundRow(int ordinal) {
    return 'Manche $ordinal';
  }

  @override
  String matrixRoundSpan(int count, int first, int last) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'manches $first à $last',
      one: 'manche $first',
    );
    return '$_temp0';
  }

  @override
  String matrixRoundTitle(int round) {
    return 'Manche $round';
  }

  @override
  String get matrixRoundsAdded => 'Manches ajoutées.';

  @override
  String get matrixRoundsConflict =>
      'La matrice a changé sur le serveur. Rechargez pour voir l’état actuel. Vos valeurs restent jusqu’à ce que vous rechargiez.';

  @override
  String get matrixRoundsLabel => 'Nombre de manches';

  @override
  String get matrixRoundsNetworkFailure =>
      'La matrice n’a pas été modifiée et la page n’a pas changé. Vos valeurs sont conservées.';

  @override
  String get matrixRoundsRedrawn => 'Manches retirées.';

  @override
  String get matrixRoundsRejected => 'Le serveur n’a pas modifié la matrice';

  @override
  String matrixRoundsText(int count) {
    return '$count manches';
  }

  @override
  String get matrixRoundsToAdd => 'Manches à ajouter';

  @override
  String get matrixRoundsToDraw => 'Manches à tirer';

  @override
  String get matrixRowHighlighted => ', mis en surbrillance';

  @override
  String matrixRowLane(int lane) {
    return ', voie $lane';
  }

  @override
  String matrixRowLaneShort(int lane) {
    return 'L$lane';
  }

  @override
  String get matrixRowMatched => ', correspondance de recherche';

  @override
  String get matrixRowNoTeam => 'aucune équipe';

  @override
  String matrixRowPilot(String number, String name) {
    return 'Pilote $number, $name';
  }

  @override
  String matrixRowRoundGroup(int round, String group) {
    return ', manche $round, groupe $group';
  }

  @override
  String get matrixSeedCopied => 'Graine aléatoire copiée.';

  @override
  String get matrixSeedCountHelp =>
      'Démarrages indépendants exécutés par le serveur. Le résultat le plus équitable est conservé.';

  @override
  String get matrixSeedCountLabel => 'Nombre de graines';

  @override
  String get matrixSeedHelp =>
      'La même graine et les mêmes paramètres donnent la même matrice. Laissez vide et le serveur en choisira une.';

  @override
  String get matrixSeedHint => 'Choisissez-en une pour moi';

  @override
  String get matrixSeedLabel => 'Graine aléatoire';

  @override
  String get matrixSeededOneRound =>
      'Les manches avec graine sont tirées une par une.';

  @override
  String matrixSeededPrelimNote(int count) {
    return 'Seules les $count manches préliminaires sont tirées maintenant.';
  }

  @override
  String get matrixSeededRoundsLabel => 'Manches préliminaires avec graine';

  @override
  String matrixSeededRoundsText(int count) {
    return '$count manches préliminaires avec graine';
  }

  @override
  String matrixSeededStatusDone(int rounds) {
    return 'Hommes contre hommes avec graine : $rounds manches préliminaires, toutes notées. Une manche avec graine nécessite également des scores officiels et un classement à jour ; le serveur vérifie cela lors du tirage.';
  }

  @override
  String matrixSeededStatusWaiting(int rounds, int missing) {
    return 'Hommes contre hommes avec graine : $rounds manches préliminaires, $missing vols ont encore besoin d’un score. Une manche avec graine peut être tirée une fois qu’ils sont officiels.';
  }

  @override
  String get matrixSelectAgain =>
      'Sélectionnez à nouveau le pilote ou appuyez sur Échap pour effacer.';

  @override
  String get matrixServerPrefix => 'Serveur : ';

  @override
  String get matrixServerRejected => 'Le serveur a rejeté le tirage';

  @override
  String get matrixShowAllDrawn => 'Afficher toutes les manches tirées';

  @override
  String get matrixShowAllRounds => 'Afficher toutes les manches';

  @override
  String get matrixShowSummary => 'Afficher le résumé';

  @override
  String get matrixSourceConfiguration => 'configuration de la compétition';

  @override
  String get matrixSourceWizard => 'l’assistant Nouvelle compétition';

  @override
  String get matrixSummarySaveFailed =>
      'Le choix du résumé n’a pas pu être enregistré. Il s’applique jusqu’à ce que vous fermiez l’application.';

  @override
  String matrixTableLabel(int page) {
    return 'Page $page';
  }

  @override
  String matrixTableLabelColumn(int page, int column) {
    return 'Page $page, colonne $column';
  }

  @override
  String get matrixTasksConfirmList => 'Tâches, enregistrées avant le tirage';

  @override
  String get matrixTasksConfirmStay => 'Ces tâches restent';

  @override
  String get matrixTasksContestSaved =>
      'Votre concours et ses tâches sont enregistrés';

  @override
  String matrixTasksGoToRound(int round) {
    return 'Aller à la manche $round';
  }

  @override
  String get matrixTasksIntroAdd =>
      'Les suggestions et les avertissements tiennent aussi compte des manches déjà dans la matrice.';

  @override
  String get matrixTasksIntroDraw =>
      'Le tirage décide qui vole avec qui. Les tâches décident ce que vole chaque manche. Lors du tirage, vos tâches sont d’abord enregistrées.';

  @override
  String get matrixTasksIntroRedraw =>
      'Les groupes sont tirés de nouveau. Les tâches restent, et vous pouvez encore les modifier ici.';

  @override
  String get matrixTasksKeptAdd =>
      'Vos tâches sont enregistrées. Les manches n’ont pas été ajoutées.';

  @override
  String get matrixTasksKeptCancelled =>
      'Vous avez annulé le tirage. Tout ci-dessous est comme vous l’avez laissé.';

  @override
  String get matrixTasksKeptDraw =>
      'Vos tâches sont enregistrées. La matrice n’a pas été tirée.';

  @override
  String get matrixTasksKeptFailed =>
      'Tout ci-dessous est comme vous l’avez laissé, vous pouvez donc réessayer.';

  @override
  String get matrixTasksKeptNoAnswer =>
      'Le serveur n’a pas répondu. Tout ci-dessous est comme vous l’avez laissé, vous pouvez donc réessayer.';

  @override
  String get matrixTasksKeptRedraw =>
      'Vos tâches sont enregistrées. Les manches n’ont pas été tirées de nouveau.';

  @override
  String get matrixTasksLeaveBody =>
      'Les tâches que vous avez modifiées ne sont pas enregistrées et seront perdues.';

  @override
  String get matrixTasksLeaveDiscard => 'Quitter sans enregistrer';

  @override
  String get matrixTasksLeaveKeep => 'Continuer la modification';

  @override
  String get matrixTasksLeaveTitle => 'Quitter sans enregistrer les tâches ?';

  @override
  String get matrixTasksNeedRounds =>
      'Saisissez un nombre de manches valide pour choisir leurs tâches.';

  @override
  String matrixTasksNeeded(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les manches $rounds ont besoin d’une tâche.',
      one: 'La manche $rounds a besoin d’une tâche.',
    );
    return '$_temp0';
  }

  @override
  String get matrixTasksNotSaved => 'Vos tâches n’ont pas été enregistrées';

  @override
  String matrixTasksNotSavedBody(String reason) {
    return '$reason Les tâches que vous avez choisies sont conservées ici.';
  }

  @override
  String get matrixTasksNotSavedChanged =>
      'Le concours a changé sur le serveur. Rechargez pour obtenir la dernière version. Les tâches que vous avez choisies sont conservées ici.';

  @override
  String get matrixTasksNotSavedDraw =>
      'Vos tâches n’ont pas été enregistrées, donc rien n’a été tiré';

  @override
  String get matrixTasksRemovalFailed =>
      'Les manches ont été tirées de nouveau, mais les tâches des manches supprimées n’ont pas pu être supprimées. Elles seront proposées quand vous ajouterez des manches.';

  @override
  String matrixTasksRemovedDraw(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'L’enregistrement ou le tirage supprime ces tâches :',
      one: 'L’enregistrement ou le tirage supprime cette tâche :',
    );
    return '$_temp0';
  }

  @override
  String get matrixTasksRemovedHint =>
      'Augmentez de nouveau le nombre de manches pour annuler cela.';

  @override
  String matrixTasksRemovedRedraw(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Le nouveau tirage supprime ces manches et leurs tâches :',
      one: 'Le nouveau tirage supprime cette manche et sa tâche :',
    );
    return '$_temp0';
  }

  @override
  String matrixTasksRoundsEdited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les tâches enregistrées concernent $count manches.',
      one: 'Les tâches enregistrées concernent 1 manche.',
    );
    return '$_temp0';
  }

  @override
  String get matrixTasksRoundsEmpty =>
      'Chaque manche reçoit une tâche ci-dessous.';

  @override
  String matrixTasksRoundsFromTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count manches',
      one: '1 manche',
    );
    return 'À partir des tâches enregistrées : $_temp0';
  }

  @override
  String matrixTasksRoundsFull(int max) {
    return 'Ce concours a déjà $max manches, le maximum possible.';
  }

  @override
  String get matrixTasksSave => 'Enregistrer les tâches';

  @override
  String get matrixTasksSavedOnly =>
      'Tâches enregistrées. La matrice n’est pas encore tirée.';

  @override
  String get matrixTasksSaving => 'Enregistrement des tâches…';

  @override
  String get matrixTasksStored => 'Les tâches sont enregistrées';

  @override
  String get matrixTasksUnsaved =>
      'Vos modifications des tâches ne sont pas encore enregistrées';

  @override
  String matrixTeamFilterLabel(String name) {
    return 'Équipe : $name';
  }

  @override
  String get matrixTeamProtectionNote =>
      'Les coéquipiers ne volent jamais dans le même groupe.';

  @override
  String get matrixTeamProtectionSeededOffNote =>
      'Désactivé car l’ordre avec graine est activé.';

  @override
  String get matrixTeamsOutlinedNote =>
      'Les équipes 13 et plus utilisent des marqueurs en contour. Leurs lettres restent uniques.';

  @override
  String get matrixTryAgain => 'Réessayer';

  @override
  String get matrixUnavailableBody =>
      'Soar Score ne peut pas atteindre le serveur, la matrice ne peut donc pas être affichée. Rien dans cette compétition n’a changé.';

  @override
  String get matrixUnavailableTitle => 'Matrice indisponible';

  @override
  String get matrixUnmetLabel => 'Adversaires non rencontrés';

  @override
  String get matrixUnmetSub => 'paires qui ne se rencontrent jamais';

  @override
  String get matrixValueOff => 'Désactivé';

  @override
  String get matrixValueOn => 'Activé';

  @override
  String get modelsAddButton => 'Ajouter un modèle';

  @override
  String modelsCellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modèles',
      one: '1 modèle',
    );
    return '$_temp0';
  }

  @override
  String get modelsCellNone => 'Aucun modèle saisi';

  @override
  String get modelsCellNoneTooltip =>
      'Un pilote sans modèle est tout à fait acceptable. Vous pouvez ajouter des modèles à tout moment.';

  @override
  String modelsDetailContestId(String value) {
    return 'Concours $value';
  }

  @override
  String modelsDetailModelId(String value) {
    return 'ID $value';
  }

  @override
  String get modelsDialogEmpty =>
      'Aucun modèle pour le moment. Le concours peut se dérouner sans eux.';

  @override
  String modelsDialogTitle(String name) {
    return 'Modèles pour $name';
  }

  @override
  String get modelsDone => 'Terminé';

  @override
  String get modelsDuplicate =>
      'Ce pilote possède déjà un modèle avec le même nom, le même fabricant et le même ID.';

  @override
  String modelsEditEntry(String model) {
    return 'Modifier $model';
  }

  @override
  String modelsEditTooltip(String name) {
    return 'Modifier les modèles de $name';
  }

  @override
  String get modelsFieldContestId => 'Identifiant du concours';

  @override
  String get modelsFieldContestIdHelper =>
      'Attribué par vous pour ce concours, tel qu\'un numéro de série';

  @override
  String get modelsFieldManufacturer => 'Fabricant';

  @override
  String get modelsFieldModelId => 'ID du modèle';

  @override
  String get modelsFieldModelIdHelper =>
      'La marque apposée par le pilote sur le modèle';

  @override
  String get modelsFieldName => 'Nom du modèle *';

  @override
  String get modelsFormCancel => 'Annuler';

  @override
  String get modelsNameRequired => 'Saisissez un nom de modèle.';

  @override
  String get modelsPickHint => 'Ou saisissez-en un nouveau ci-dessous';

  @override
  String get modelsPickLabel => 'Choisissez l\'un de leurs modèles';

  @override
  String get modelsProfileRetry => 'Réessayer';

  @override
  String get modelsProfileUnavailable =>
      'Impossible de charger les modèles enregistrés. Vous pouvez toujours saisir un modèle.';

  @override
  String modelsRemoveEntry(String model) {
    return 'Supprimer $model';
  }

  @override
  String get modelsSaveAdd => 'Ajouter le modèle';

  @override
  String get modelsSaveEdit => 'Enregistrer le modèle';

  @override
  String modelsSaveFailed(String error) {
    return 'Le modèle n\'a pas pu être enregistré. $error';
  }

  @override
  String get modelsStale =>
      'Les modèles de ce pilote ont été modifiés ailleurs. Fermez cette fenêtre pour les actualiser, puis réessayez.';

  @override
  String get panelsDescription =>
      'Les panneaux que vous masquez ou minimisez, tels que le résumé de la matrice, restent ainsi sur cet appareil pour votre compte, dans toutes les compétitions.';

  @override
  String get panelsHeading => 'Panneaux';

  @override
  String get panelsResetButton =>
      'Réinitialiser les panneaux aux valeurs par défaut';

  @override
  String get panelsResetDone =>
      'Les panneaux sont revenus à leurs valeurs par défaut.';

  @override
  String get panelsResetSaveFailed =>
      'La réinitialisation n\'a pas pu être enregistrée. Elle s\'applique jusqu\'à la fermeture de l\'application.';

  @override
  String get participantActionCopy => 'Copier l\'URL d\'invitation';

  @override
  String get participantActionRegenerate => 'Régénérer l’URL d’invitation';

  @override
  String get participantActionRemove => 'Supprimer';

  @override
  String get participantActionSend => 'Envoyer l\'invitation';

  @override
  String get participantActions => 'Actions du participant';

  @override
  String get participantBulkNothing => 'Rien saisi pour le moment';

  @override
  String get participantBulkSelectionHasFlights =>
      'La sélection contient un pilote avec des vols.';

  @override
  String get participantClassNone => 'Aucune classe';

  @override
  String get participantClassNotScored => 'Non noté';

  @override
  String get participantClassRequired => 'Requis';

  @override
  String participantClassSemantics(String name) {
    return 'Classe pour $name';
  }

  @override
  String get participantColumnClass => 'Classe *';

  @override
  String get participantColumnEmail => 'E-mail';

  @override
  String get participantColumnModels => 'Modèles';

  @override
  String get participantColumnName => 'Nom';

  @override
  String get participantColumnPilotNo => 'N° pilote';

  @override
  String get participantColumnRole => 'Rôle';

  @override
  String get participantColumnStatus => 'Statut';

  @override
  String get participantColumnTeam => 'Équipe';

  @override
  String get participantDiscardAndLeave => 'Abandonner et quitter';

  @override
  String get participantEditorAddTitle => 'Ajouter un participant';

  @override
  String get participantEditorAddToContest => 'Ajouter au concours';

  @override
  String participantEditorAddedSnack(String name) {
    return '$name ajouté';
  }

  @override
  String get participantEditorBackToWizard =>
      'Retour à la configuration du concours';

  @override
  String get participantEditorCancel => 'Annuler';

  @override
  String get participantEditorChangeEmail => 'Modifier l\'adresse e-mail';

  @override
  String get participantEditorChooseOption =>
      'Choisissez une option ci-dessus pour continuer.';

  @override
  String get participantEditorClearKept => 'Les effacer';

  @override
  String get participantEditorCountry => 'Pays';

  @override
  String get participantEditorDiscard => 'Abandonner';

  @override
  String get participantEditorDiscardAndClose => 'Fermer et abandonner';

  @override
  String get participantEditorDiscardBody =>
      'Vos modifications non enregistrées seront perdues.';

  @override
  String get participantEditorDiscardClosing =>
      'La fermeture de l\'application entraînera la perte de vos modifications non enregistrées pour ce participant.';

  @override
  String get participantEditorDiscardTitle => 'Abandonner les modifications ?';

  @override
  String participantEditorDuplicateAdds(String name) {
    return 'Ajoute $name à ce concours. Rien de nouveau n\'est créé et ce que vous avez saisi ici n\'est pas enregistré.';
  }

  @override
  String get participantEditorDuplicateCompare =>
      'Comparez les deux et choisissez. La correspondance ignore la casse.';

  @override
  String get participantEditorDuplicateEntered => 'Ce que vous avez saisi';

  @override
  String get participantEditorDuplicateExisting => 'Participant existant';

  @override
  String get participantEditorDuplicateLead =>
      'Décision requise. Rien n\'a été enregistré.';

  @override
  String participantEditorDuplicateNote(String name) {
    return 'Deux participants ne peuvent pas partager la même adresse e-mail. Retournez en arrière et saisissez-en une différente pour $name.';
  }

  @override
  String participantEditorDuplicateOpens(String name) {
    return 'Ouvre $name. Rien de nouveau n\'est créé et ce que vous avez saisi ici n\'est pas enregistré.';
  }

  @override
  String get participantEditorDuplicateTitle =>
      'Une personne avec cette adresse e-mail existe déjà';

  @override
  String participantEditorEmailPrefix(String letter) {
    return 'E-mail masqué, commence par $letter';
  }

  @override
  String get participantEditorKeepClubLocation =>
      'Conserver le club et l\'emplacement pour le participant suivant';

  @override
  String get participantEditorKeepClubLocationSub =>
      'Utilisé par « Enregistrer et en ajouter un autre », afin qu\'une ligne de pilotes d\'un même club n\'ait besoin de les saisir qu\'une fois.';

  @override
  String get participantEditorKeepEditing => 'Continuer à modifier';

  @override
  String participantEditorKeptTitle(String name) {
    return 'Club et emplacement conservés depuis $name.';
  }

  @override
  String get participantEditorLoadFailedTitle =>
      'Impossible de charger ce participant';

  @override
  String get participantEditorLoading => 'Chargement du participant';

  @override
  String get participantEditorLoadingText => 'Chargement du participant…';

  @override
  String get participantEditorNoClub => 'Aucun club';

  @override
  String get participantEditorNoLocation => 'Aucun emplacement';

  @override
  String get participantEditorNoName => 'Aucun nom';

  @override
  String get participantEditorReloadLatest => 'Recharger leur version';

  @override
  String get participantEditorResolveConflict =>
      'Résolvez le conflit ci-dessus pour enregistrer.';

  @override
  String get participantEditorReuseDetails =>
      'Les détails sont réutilisés dans chaque concours auquel vous les ajoutez.';

  @override
  String get participantEditorReviewApply => 'Enregistrer avec ces choix';

  @override
  String get participantEditorReviewBlank => '(vide)';

  @override
  String get participantEditorReviewBody =>
      'Choisissez la valeur à conserver pour chaque champ qui diffère. Les champs que vous avez modifiés commencent par votre version ; les champs modifiés uniquement par l\'autre commencent par la leur.';

  @override
  String get participantEditorReviewReload => 'Recharger leur version';

  @override
  String get participantEditorReviewStart => 'Vérifier les différences';

  @override
  String get participantEditorReviewTheirVersion => 'Leur version';

  @override
  String get participantEditorReviewTitle => 'Vérifier les différences';

  @override
  String get participantEditorReviewYourVersion => 'Votre version';

  @override
  String get participantEditorSaveAnother =>
      'Enregistrer et en ajouter un autre';

  @override
  String get participantEditorSaveChanges => 'Enregistrer les modifications';

  @override
  String get participantEditorSaveFailedKept =>
      'Rien n\'a été enregistré et vos saisies sont conservées, il est donc sûr de réessayer.';

  @override
  String get participantEditorSaveFailedTitle => 'Échec de l\'enregistrement';

  @override
  String get participantEditorSaveFailedTry => 'Réessayer';

  @override
  String get participantEditorSaving => 'Enregistrement…';

  @override
  String participantEditorStaleBody(String fields, String verb) {
    return '$fields$verb a été modifié ailleurs. Rien n\'a été enregistré et vos modifications sont conservées.';
  }

  @override
  String get participantEditorStaleTitle =>
      'Ce participant a été modifié ailleurs depuis que vous l\'avez ouvert.';

  @override
  String participantEditorStorage(String storage) {
    return 'Stockage : $storage';
  }

  @override
  String get participantEditorThisPerson => 'cette personne';

  @override
  String get participantEditorUnsaved => 'Modifications non enregistrées';

  @override
  String get participantEditorUseExisting => 'Utiliser le participant existant';

  @override
  String get participantEditorWas => 'était';

  @override
  String get participantEditorWere => 'étaient';

  @override
  String get participantEmailHas => 'A un e-mail';

  @override
  String get participantEmailHasExplanation => 'E-mail sur le profil';

  @override
  String get participantEmailNone => 'Aucun';

  @override
  String get participantEmailNoneExplanation => 'Aucun e-mail sur le profil';

  @override
  String get participantEmailPrivate => 'Privé';

  @override
  String get participantEmailPrivateExplanation =>
      'Cette personne n\'a pas autorisé l\'affichage de son adresse e-mail.';

  @override
  String participantLeaveBody(int count, String plural, String action) {
    return 'Vous avez des modifications non enregistrées pour $count participant$plural. $action les supprimera.';
  }

  @override
  String get participantLeaveClosing => 'Fermeture de l\'application';

  @override
  String get participantLeaveLeaving => 'Quitter';

  @override
  String get participantLeaveTitle =>
      'Quitter avec des modifications non enregistrées ?';

  @override
  String get participantLoadFailed =>
      'Les participants n\'ont pas pu être chargés.';

  @override
  String get participantLoading => 'Chargement des participants';

  @override
  String get participantNameFlights => 'A des vols';

  @override
  String participantNeeds(String issues) {
    return 'Besoin de $issues';
  }

  @override
  String get participantNoApi => 'Aucun client API n\'est disponible.';

  @override
  String get participantReady => 'Prêt';

  @override
  String get participantRemoveHasFlights =>
      'Les pilotes avec des vols ne peuvent pas être supprimés.';

  @override
  String get participantRemoveUnavailable =>
      'Les participants ne peuvent pas être supprimés de cette compétition pour le moment.';

  @override
  String participantRoleNotAvailable(String role) {
    return '$role (non disponible : a des vols)';
  }

  @override
  String participantRoleSemantics(String name) {
    return 'Rôle pour $name';
  }

  @override
  String participantSelect(String name) {
    return 'Sélectionner $name';
  }

  @override
  String get participantSelectAll => 'Tout sélectionner';

  @override
  String get participantStatusNonFlying => 'Non volant';

  @override
  String get participantStay => 'Rester';

  @override
  String get participantTeamNone => 'Aucune équipe';

  @override
  String participantTeamSemantics(String name) {
    return 'Équipe pour $name';
  }

  @override
  String get participantThisContest => 'cette compétition';

  @override
  String get participantsBackToParticipants => 'Retour aux participants';

  @override
  String get participantsCity => 'Ville';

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
    return '$shown sur $total';
  }

  @override
  String get participantsCountry => 'Pays';

  @override
  String get participantsDeleteCancel => 'Annuler';

  @override
  String get participantsDeleteConfirm => 'Supprimer';

  @override
  String participantsDeleteContent(String name) {
    return '$name sera retiré de votre liste de participants.';
  }

  @override
  String get participantsDeleteTitle => 'Supprimer le participant ?';

  @override
  String participantsDeleteTooltip(String name) {
    return 'Supprimer $name';
  }

  @override
  String get participantsEdit => 'Modifier';

  @override
  String get participantsEmailPrivate =>
      'E-mail (privé, utilisé uniquement pour l\'association)';

  @override
  String get participantsEmpty => 'Aucun participant pour le moment.';

  @override
  String get participantsEmptyImportHint =>
      'Vous avez une liste de pilotes ? Importez-la depuis un fichier CSV.';

  @override
  String get participantsEmptyText =>
      'Ajoutez des personnes que vous avez enregistrées auparavant ou créez-en une nouvelle.';

  @override
  String get participantsEmptyTitle => 'Aucun participant pour le moment';

  @override
  String get participantsFaiNumber => 'Numéro FAI';

  @override
  String get participantsLabelLocal => 'Local';

  @override
  String get participantsLabelRemote => 'À distance';

  @override
  String get participantsLoadFailed =>
      'Impossible de charger les participants.';

  @override
  String get participantsLoading => 'Chargement des participants';

  @override
  String get participantsNationalOrgId =>
      'Identifiant de l\'organisation nationale';

  @override
  String get participantsNoMatch => 'Aucun participant ne correspond.';

  @override
  String get participantsRefreshDetails => 'Actualiser';

  @override
  String participantsRefreshDetailsTooltip(String name) {
    return 'Vérifier les détails de $name dans l\'annuaire des pilotes';
  }

  @override
  String get participantsSearchHint =>
      'Rechercher par nom, e-mail, numéro FAI ou identifiant national';

  @override
  String get participantsSectionContact => 'Contact';

  @override
  String get participantsSectionIdentification => 'Identification';

  @override
  String get participantsSectionLocation => 'Localisation';

  @override
  String get participantsState => 'État/Province';

  @override
  String get participantsTableLabel => 'Participants au concours';

  @override
  String get participantsTitle => 'Participants';

  @override
  String get pilotAccountsCheckRest => 'Vérifier le reste';

  @override
  String get pilotAccountsFindButton => 'Chercher des comptes de pilotes';

  @override
  String pilotAccountsFoundHeading(int count) {
    return 'Comptes de pilotes trouvés : $count';
  }

  @override
  String get pilotAccountsFoundHint =>
      'La liaison relie le compte du pilote à votre fiche de pilote. Les informations de votre pilote ne sont pas modifiées.';

  @override
  String pilotAccountsLinkButton(int count) {
    return 'Lier $count sélectionnés';
  }

  @override
  String pilotAccountsLinkFailed(int count) {
    return 'Liaison impossible : $count. Ils ne sont peut-être plus répertoriés. Vous pouvez réessayer.';
  }

  @override
  String pilotAccountsLinked(int count) {
    return 'Liés : $count.';
  }

  @override
  String get pilotAccountsLinking => 'Liaison des comptes de pilotes…';

  @override
  String get pilotAccountsNoneFound =>
      'Aucun compte de pilote répertorié ne correspond.';

  @override
  String pilotAccountsNotChecked(int count) {
    return 'Pas encore vérifiés : $count.';
  }

  @override
  String get pilotAccountsOffer =>
      'Certains de ces pilotes ont peut-être déjà un compte RC Soar Score. Vous pouvez les chercher dans l’annuaire des pilotes et les lier. Seuls les pilotes qui ont choisi d’y figurer sont trouvés.';

  @override
  String pilotAccountsRateLimited(int count) {
    return 'Trop de requêtes pour le moment. Restants : $count. Réessayez dans quelques minutes.';
  }

  @override
  String get pilotAccountsSearching => 'Recherche dans l’annuaire des pilotes…';

  @override
  String pilotAccountsSkipped(int count) {
    return 'Non recherchés : $count (sans e-mail, numéro FAI ni identifiant national, ou déjà liés).';
  }

  @override
  String get pilotAccountsUnavailable =>
      'L’annuaire des pilotes est inaccessible. Réessayez plus tard.';

  @override
  String get pilotCardsCancel => 'Annuler';

  @override
  String get pilotCardsDismiss => 'Ignorer';

  @override
  String get pilotCardsFailedLead => 'Les codes QR n\'ont pas pu être créés.';

  @override
  String get pilotCardsFailedText =>
      'Aucun code QR n\'a été ajouté. Vérifiez la connexion et réessayez, ou imprimez sans codes QR.';

  @override
  String get pilotCardsLoadCodes => 'Charger les codes QR';

  @override
  String get pilotCardsLoadFailedLead =>
      'Les codes QR n\'ont pas pu être chargés.';

  @override
  String get pilotCardsLoadFailedText =>
      'Les cartes s\'impriment sans codes QR jusqu\'à ce qu\'elles soient chargées. Vérifiez la connexion et réessayez.';

  @override
  String get pilotCardsMissingAll =>
      'Certaines cartes n\'ont pas de code QR. Envoyez des invitations pour les ajouter.';

  @override
  String pilotCardsMissingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartes ont',
      one: '1 carte a',
    );
    return '$_temp0 pas de code QR. Envoyez des invitations pour les ajouter.';
  }

  @override
  String get pilotCardsMissingLead => 'Pas de code QR.';

  @override
  String pilotCardsMissingReason(String reason) {
    return '$reason Vous pouvez toujours imprimer sans codes QR.';
  }

  @override
  String get pilotCardsNotLoadedLead => 'Les codes QR ont été créés.';

  @override
  String get pilotCardsNotLoadedText =>
      'Les codes QR n\'ont pas pu être chargés, donc les cartes ne les affichent pas encore. Pas besoin de les recréer : ils existent déjà.';

  @override
  String get pilotCardsOfflineLead => 'Hors ligne.';

  @override
  String get pilotCardsOfflineText =>
      'Connectez-vous pour envoyer des invitations. Les codes QR déjà émis s\'impriment toujours.';

  @override
  String pilotCardsQrCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count codes QR',
      one: '1 code QR',
    );
    return '$_temp0';
  }

  @override
  String pilotCardsReminderNone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aucune de ces $count cartes n\'a de code QR.',
      one: 'Cette carte n\'a pas encore de code QR.',
    );
    return '$_temp0 Les pilotes sans code QR ne peuvent pas scanner pour saisir les scores.';
  }

  @override
  String get pilotCardsReminderOffline =>
      'Vous êtes hors ligne, donc les invitations ne peuvent pas être envoyées maintenant. Les codes QR déjà émis s\'impriment toujours.';

  @override
  String get pilotCardsReminderSend => 'Envoyer les invitations et imprimer';

  @override
  String pilotCardsReminderSome(int missing, int selected) {
    String _temp0 = intl.Intl.pluralLogic(
      selected,
      locale: localeName,
      other: '$selected cartes',
      one: '1 carte',
    );
    String _temp1 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: 'n\'ont pas',
      one: 'n\'a pas',
    );
    return '$missing de $_temp0 $_temp1 encore de code QR. Les pilotes sans code QR ne peuvent pas scanner pour saisir les scores.';
  }

  @override
  String get pilotCardsReminderTitle =>
      'Certaines cartes seront imprimées sans codes QR.';

  @override
  String get pilotCardsReminderUnsynced =>
      'Cette compétition n\'a pas été synchronisée, donc les codes QR ne peuvent pas encore être créés.';

  @override
  String get pilotCardsReminderWithout => 'Imprimer sans codes QR';

  @override
  String get pilotCardsResendLead => 'Chaque carte a un code QR.';

  @override
  String get pilotCardsResendText =>
      'Pour envoyer à nouveau le lien à ces pilotes par e-mail, envoyez des invitations. Rien de nouveau n\'est créé.';

  @override
  String get pilotCardsRetry => 'Réessayer';

  @override
  String get pilotCardsSendAction => 'Envoyer les invitations';

  @override
  String get pilotCardsSendBody =>
      'Un lien et un code QR seront créés pour chacun de ces pilotes qui n\'en a pas, afin que les cartes puissent les porter. Les pilotes ayant une adresse e-mail enregistrée recevront également leur lien par e-mail.';

  @override
  String get pilotCardsSendConfirm => 'Envoyer les invitations';

  @override
  String get pilotCardsSendCountNote =>
      ' — un par pilote, le même à chaque réimpression.';

  @override
  String get pilotCardsSendTitle => 'Envoyer les invitations ?';

  @override
  String get pilotCardsSendingLead => 'Création des codes QR.';

  @override
  String pilotCardsSendingText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count codes QR',
      one: '1 code QR',
    );
    return 'Création de $_temp0. L\'impression est en pause jusqu\'à ce que les codes soient prêts ; vous pouvez continuer à modifier les options.';
  }

  @override
  String get pilotCardsSentLead => 'Codes QR créés.';

  @override
  String get pilotCardsSentText => 'Les cartes les portent maintenant.';

  @override
  String get pilotCardsUnavailableLinks =>
      'Certaines invitations ne peuvent pas être affichées en tant que codes QR car le secret d\'invitation du serveur a changé après leur émission.';

  @override
  String get pilotCardsUnavailableServer =>
      'Ce serveur n\'émet pas d\'invitations, donc les codes QR ne peuvent pas être créés.';

  @override
  String get pilotCardsUnavailableSignIn =>
      'Connectez-vous pour envoyer des invitations.';

  @override
  String get pilotCardsUnavailableVersion =>
      'L\'envoi d\'invitations n\'est pas encore disponible dans cette version de l\'application.';

  @override
  String get pilotCardsUnsyncedLead => 'Pas encore de codes QR.';

  @override
  String get pilotCardsUnsyncedText =>
      'Cette compétition a été organisée hors ligne et n\'a pas été synchronisée. Synchronisez-la d\'abord pour créer des codes QR. Les cartes s\'impriment sans eux.';

  @override
  String get pilotImportButton => 'Importer les pilotes depuis GliderScore…';

  @override
  String get pilotImportChangedDuringReview =>
      'Vos participants ont changé pendant que vous reviez. Revoyez avant d\'importer.';

  @override
  String get pilotImportChoiceAdd => 'Ajouter en tant que nouveau';

  @override
  String get pilotImportChoiceSkip => 'Passer';

  @override
  String pilotImportChoiceUpdate(String name) {
    return 'Mettre à jour $name';
  }

  @override
  String get pilotImportChooseAgain => 'Choisir un fichier à nouveau';

  @override
  String get pilotImportChooseButton => 'Choisir le fichier…';

  @override
  String get pilotImportConfirm => 'Importer';

  @override
  String get pilotImportConflict =>
      'Leurs adresses e-mail et numéros d\'enregistrement correspondent à des personnes différentes dans votre liste.';

  @override
  String pilotImportCountryNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilotes n\'ont pas de pays reconnu.',
      one: '1 pilote n\'a pas de pays reconnu.',
    );
    return '$_temp0';
  }

  @override
  String pilotImportCsvBadEmails(int count, String rows) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Les adresses e-mail des lignes $rows ne sont pas valides et ont été laissées vides.',
      one:
          'L’adresse e-mail de la ligne $rows n’est pas valide et a été laissée vide.',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportCsvButton => 'Importer des pilotes depuis un CSV…';

  @override
  String pilotImportCsvDuplicateOfRow(int row) {
    return 'Ressemble au pilote de la ligne $row.';
  }

  @override
  String get pilotImportCsvEmpty =>
      'Le fichier est vide. Ajoutez une ligne d’en-tête et un pilote par ligne.';

  @override
  String get pilotImportCsvIntro =>
      'Choisissez un fichier CSV avec un pilote par ligne. Le fichier est lu ici et vous vérifiez les pilotes avant que quoi que ce soit soit enregistré.';

  @override
  String get pilotImportCsvLinkFailed => 'Le lien n’a pas pu être ouvert.';

  @override
  String pilotImportCsvMissingColumn(String columns) {
    return 'Il manque dans la ligne d’en-tête : $columns.';
  }

  @override
  String get pilotImportCsvSchemaLink => 'Comment formater le fichier';

  @override
  String pilotImportCsvSkippedRows(int count, String rows) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Les lignes $rows n’ont pas de prénom ou de nom et ont été ignorées.',
      one: 'La ligne $rows n’a pas de prénom ou de nom et a été ignorée.',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportCsvTemplateLink => 'Télécharger le modèle';

  @override
  String get pilotImportCsvTitle => 'Importer des pilotes depuis un CSV';

  @override
  String pilotImportCsvTooLarge(int kb) {
    return 'Le fichier dépasse $kb Ko. Scindez le fichier et importez les parties.';
  }

  @override
  String pilotImportCsvTooManyRows(int count, int max) {
    return 'Le fichier contient $count pilotes, mais un import en accepte au plus $max. Scindez le fichier et importez les parties.';
  }

  @override
  String get pilotImportCsvUnreadable =>
      'Le fichier n’a pas pu être lu comme du texte UTF-8. Enregistrez-le en CSV (UTF-8) et réessayez.';

  @override
  String pilotImportCsvUnusedColumns(String columns) {
    return 'Colonnes non utilisées : $columns.';
  }

  @override
  String pilotImportDone(int added, int updated, int unchanged, int skipped) {
    return 'Ajoutés $added, mis à jour $updated, inchangés $unchanged, exclus $skipped.';
  }

  @override
  String get pilotImportDoneButton => 'Terminé';

  @override
  String pilotImportDroppedDetails(String columns) {
    return 'Non importés, car les participants n\'ont pas de place pour eux : $columns.';
  }

  @override
  String get pilotImportDuplicateInFile =>
      'Semble être un autre pilote plus tôt dans ce fichier.';

  @override
  String pilotImportFailed(String reason) {
    return 'L\'importation n\'a pas fonctionné. $reason';
  }

  @override
  String get pilotImportFieldCity => 'ville';

  @override
  String get pilotImportFieldClub => 'club';

  @override
  String get pilotImportFieldCountry => 'pays';

  @override
  String get pilotImportFieldEmail => 'e-mail';

  @override
  String get pilotImportFieldFai => 'numéro FAI';

  @override
  String get pilotImportFieldFirstName => 'prénom';

  @override
  String get pilotImportFieldLastName => 'nom';

  @override
  String get pilotImportFieldNationalId => 'identifiant national';

  @override
  String get pilotImportFieldState => 'état';

  @override
  String get pilotImportLinkReview =>
      'En attente de votre décision dans la synchronisation du compte : deux appareils ont lié ce pilote à des participants différents.';

  @override
  String get pilotImportLinkReviewPending =>
      'Un pilote dans cette importation a été lié à des participants différents sur deux appareils. Décidez du lien dans la synchronisation du compte, puis revoyez.';

  @override
  String get pilotImportManagedElsewhere =>
      'Un autre ordinateur gère les liens de pilotes GliderScore mémorisés pour ce compte, donc cette importation ne peut pas les réutiliser ou les modifier. Vous pouvez importer sans liens mémorisés : vous confirmez chaque correspondance vous-même et les liens enregistrés restent tels qu\'ils sont.';

  @override
  String get pilotImportManagedElsewhereNow =>
      'Un autre ordinateur gère désormais les liens de pilotes mémorisés, donc rien n\'a été enregistré. Revoyez, puis importez sans liens mémorisés.';

  @override
  String get pilotImportNoPilots =>
      'Aucun pilote n\'a été trouvé dans ce fichier.';

  @override
  String pilotImportReading(String file) {
    return 'Lecture de $file…';
  }

  @override
  String get pilotImportReviewAgain => 'Revoir';

  @override
  String get pilotImportSaving => 'Enregistrement des pilotes…';

  @override
  String pilotImportSkippedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count lignes n\'ont pas pu être utilisées (pas de nom ou de numéro de pilote).',
      one: '1 ligne n\'a pas pu être utilisée (pas de nom ou de numéro de pilote).',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportSourceChanged =>
      'Les détails GliderScore ont changé. Sélectionnez pour approuver cette importation.';

  @override
  String pilotImportSourceFieldChange(
    String field,
    String before,
    String after,
  ) {
    return '$field : $before → $after';
  }

  @override
  String pilotImportTestPilots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count pilotes de test GliderScore (nom commençant par ZZ) ont été exclus.',
      one: '1 pilote de test GliderScore (nom commençant par ZZ) a été exclu.',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportTitle => 'Importer les pilotes depuis GliderScore';

  @override
  String get pilotImportTruncated =>
      'Le fichier contient plus de pilotes que ce qui a pu être lu. Certains sont manquants.';

  @override
  String get pilotImportUnavailable =>
      'L\'importation depuis GliderScore n\'est pas disponible sur cet ordinateur.';

  @override
  String pilotImportWillUpdate(String fields) {
    return 'Mise à jour : $fields';
  }

  @override
  String get pilotImportWithoutLinks => 'Importer sans liens mémorisés';

  @override
  String get pilotImportWithoutLinksActive =>
      'Importation sans liens mémorisés : confirmez chaque correspondance ci-dessous. Les liens enregistrés restent tels qu\'ils sont.';

  @override
  String get pilotLinkReviewChanged =>
      'Le lien de ce pilote a changé pendant que vous reviez. La comparaison est actualisée ; décidez à nouveau.';

  @override
  String get pilotLinkReviewIntro =>
      'Deux appareils ont lié ce pilote à des participants différents. Choisissez le participant auquel ce pilote est lié sur tous les appareils.';

  @override
  String pilotLinkReviewKeep(String name) {
    return 'Garder $name';
  }

  @override
  String pilotLinkReviewKept(String name) {
    return 'Lien que le compte a maintenant : $name';
  }

  @override
  String get pilotLinkReviewNoParticipant =>
      'un participant qui n\'est pas dans votre liste';

  @override
  String pilotLinkReviewOther(String name) {
    return 'Lien depuis l\'autre appareil : $name';
  }

  @override
  String get pilotLinkReviewPick => 'Ou choisissez un autre participant';

  @override
  String get pilotLinkReviewPickRefused =>
      'Ce participant n\'est plus disponible. Choisissez un autre participant.';

  @override
  String pilotLinkReviewTitle(int number) {
    return 'Pilote GliderScore $number';
  }

  @override
  String pilotLinkReviewUse(String name) {
    return 'Utiliser $name';
  }

  @override
  String get pilotLinkReviewUsePicked => 'Utiliser ce participant';

  @override
  String get preferencesNeedSignIn =>
      'Connectez-vous pour conserver cela sur votre compte. Cela s\'applique jusqu\'à la fermeture de l\'application.';

  @override
  String get publicDialogBody =>
      'Les résultats seront répertoriés sur le site public, où tout le monde peut les trouver.';

  @override
  String get publicDialogConfirm => 'Rendre public';

  @override
  String get publicDialogTitle => 'Rendre les résultats publics ?';

  @override
  String get publicationActionMakePublic => 'Rendre public';

  @override
  String get publicationActionMakeUnlisted => 'Rendre non répertorié';

  @override
  String get publicationActionOpenPage => 'Ouvrir la page de publication';

  @override
  String get publicationActionPublish => 'Publier les résultats';

  @override
  String get publicationActionRequestDelisting => 'Demander la désindexation';

  @override
  String get publicationActionRetry => 'Réessayer';

  @override
  String get publicationActionUpdate => 'Publier la mise à jour';

  @override
  String get publicationActionWithdrawDelisting =>
      'Retirer la demande de désindexation';

  @override
  String get publicationCardTitle => 'Publication';

  @override
  String get publicationChangePolicy => 'Modifier la configuration';

  @override
  String get publicationDelistRequestedDone => 'Désindexation demandée.';

  @override
  String get publicationDelistWithdrawnDone =>
      'Demande de désindexation retirée.';

  @override
  String get publicationDialogCancel => 'Annuler';

  @override
  String get publicationFailDelisted =>
      'Cette publication a été désindexée et ne peut plus être modifiée.';

  @override
  String get publicationFailNetwork =>
      'Le serveur n\'a pas pu être atteint. Vérifiez votre connexion et réessayez.';

  @override
  String get publicationFailNotDirector =>
      'Seul le directeur du concours peut le publier.';

  @override
  String get publicationFailNotPublic =>
      'La désindexation ne peut être demandée que pour une publication Publique.';

  @override
  String get publicationFailNotReady =>
      'Le concours n\'est pas encore prêt à être publié.';

  @override
  String get publicationFailNotSynced =>
      'Le serveur ne dispose pas encore de ce concours. Attendez la synchronisation, puis publiez à nouveau.';

  @override
  String get publicationFailNothingPending =>
      'Il n\'y a plus de demande de désindexation en attente.';

  @override
  String get publicationFailOther => 'La publication a échoué. Réessayez.';

  @override
  String get publicationFailSignIn =>
      'Connectez-vous pour publier ce concours.';

  @override
  String get publicationFailSignInExpired =>
      'Votre session a expiré. Connectez-vous à nouveau pour publier ce concours.';

  @override
  String get publicationFailStaleContest =>
      'Le concours a changé depuis que vous avez ouvert cette page. Examinez-le et publiez à nouveau.';

  @override
  String get publicationFailStaleResults =>
      'Les résultats sont obsolètes. Recalculez-les et publiez à nouveau.';

  @override
  String get publicationFailUnavailable =>
      'Ce serveur ne publie pas de concours.';

  @override
  String get publicationNeedsConnection => 'Nécessite une connexion.';

  @override
  String get publicationNotCompletedHint =>
      'Vous pouvez publier à tout moment. La plupart des directeurs publient une fois le concours terminé.';

  @override
  String publicationPageCopyNumber(String number) {
    return 'Copie $number';
  }

  @override
  String publicationPageDelistPending(String time) {
    return 'Désindexation demandée $time. Un administrateur système décidera.';
  }

  @override
  String publicationPageFromRevision(String revision) {
    return 'Créé à partir de la révision du concours $revision';
  }

  @override
  String get publicationPageHistoryAutomatic => 'Mis à jour automatiquement';

  @override
  String get publicationPageHistoryByDirector => 'Publié par un directeur';

  @override
  String get publicationPageHistoryByYou => 'Publié par vous';

  @override
  String publicationPageHistoryEntry(
    String number,
    String revision,
    String time,
  ) {
    return 'Copie $number, de la révision du concours $revision, $time';
  }

  @override
  String get publicationPageHistoryFailed =>
      'L\'historique de publication n\'a pas pu être lu.';

  @override
  String get publicationPageHistoryTitle => 'Historique de publication';

  @override
  String get publicationPageLatestCopy => 'Dernière copie publiée';

  @override
  String get publicationPageLoadFailed =>
      'Le concours n\'a pas pu être chargé.';

  @override
  String get publicationPageNoCopy => 'Rien n\'a encore été publié.';

  @override
  String publicationPagePublishedAt(String time) {
    return 'Publié $time';
  }

  @override
  String get publicationPolicyAutomatic =>
      'Mises à jour publiques : automatiques après chaque score.';

  @override
  String get publicationPolicyManual =>
      'Mises à jour publiques : uniquement lors de la publication.';

  @override
  String get publicationPolicyRoundCompletion =>
      'Mises à jour publiques : après chaque manche terminée.';

  @override
  String get publicationPolicyUnknown =>
      'Mises à jour publiques : non définies.';

  @override
  String get publicationPolicyUnreadable =>
      'Mises à jour publiques : la politique n\'a pas pu être lue.';

  @override
  String get publicationPublishedDone => 'Résultats publiés.';

  @override
  String get publicationPublishedListingUnconfirmed =>
      'Résultats publiés, mais impossible de confirmer leur répertoriage public. Vérifiez la visibilité et utilisez « Rendre public » si elle est toujours Non répertorié.';

  @override
  String get publicationPublishedPublicDone =>
      'Résultats publiés et répertoriés publiquement.';

  @override
  String publicationScopePublished(String time) {
    return 'Dernière publication $time.';
  }

  @override
  String get publicationScopeUnpublished =>
      'La publication place une copie des résultats sur le site public. Vous choisissez de la répertorier publiquement ou de la partager uniquement par lien.';

  @override
  String get publicationSignInReason =>
      'Connectez-vous pour publier. La publication passe par le serveur hébergé.';

  @override
  String publicationStatePublished(String visibility) {
    return 'Publié, $visibility';
  }

  @override
  String publicationStatePublishedDelistPending(String visibility) {
    return 'Publié, $visibility. Désindexation demandée.';
  }

  @override
  String get publicationStateSignIn => 'Connexion requise';

  @override
  String get publicationStateUnavailable => 'Non disponible';

  @override
  String get publicationStateUnknown => 'Inconnu';

  @override
  String get publicationStateUnpublished => 'Non publié';

  @override
  String get publicationUnavailableReason =>
      'Ce serveur ne publie pas de concours.';

  @override
  String get publicationUnknownReason =>
      'La publication n\'a pas pu être lue, son état n\'est donc pas affiché.';

  @override
  String get publicationVisibilityDelisted => 'Désindexé';

  @override
  String publicationVisibilityDone(String visibility) {
    return 'La visibilité est maintenant $visibility.';
  }

  @override
  String get publicationVisibilityPublic => 'Public';

  @override
  String get publicationVisibilityUnlisted => 'Non répertorié';

  @override
  String get publishDialogBody =>
      'Ceci copie le concours tel qu\'il est actuellement sur le site public.';

  @override
  String get publishDialogConfirm => 'Publier';

  @override
  String get publishDialogListPublicly => 'Répertorier sur le site public';

  @override
  String get publishDialogListPubliclyHint =>
      'Tout le monde peut trouver les résultats.';

  @override
  String publishDialogRevision(String revision) {
    return 'Révision du concours : $revision';
  }

  @override
  String get publishDialogTitle => 'Publier les résultats ?';

  @override
  String publishDialogVisibility(String visibility) {
    return 'Visibilité : $visibility';
  }

  @override
  String get reFlightDetailClaimed => 'Vol de remplacement réclamé';

  @override
  String get reFlightDetailCounts => 'Compteurs du tour';

  @override
  String get reFlightDetailFlightsHeading => 'Vols de ce tour';

  @override
  String reFlightDetailLine(String source, int number) {
    return 'Groupe $source, Re-vol $number';
  }

  @override
  String get reFlightDetailNoFlights =>
      'Aucun vol de ce pilote n\'a encore de résultat.';

  @override
  String get reFlightDetailNotClaimed =>
      'N\'a pas réclamé le vol de remplacement';

  @override
  String get reFlightDetailNotCounted => 'Non compté';

  @override
  String reFlightDetailOriginalFlight(String group) {
    return 'Groupe $group, vol original';
  }

  @override
  String get reFlightDetailPilotClaimed =>
      'Ce pilote a été récompensé pour cela';

  @override
  String reFlightDetailReFlight(String group) {
    return 'Groupe $group, vol de reprise';
  }

  @override
  String get reFlightDetailReFlightsHeading => 'Re-vols de ce tour';

  @override
  String reFlightDetailScore(String score) {
    return '$score dans son propre groupe';
  }

  @override
  String reFlightDetailTitle(int round, String pilot) {
    return 'Résultat du tour $round, $pilot';
  }

  @override
  String reFlightGroupName(String source, int number) {
    return '$source, Re-vol $number';
  }

  @override
  String get reFlightStatusCancelled => 'annulé';

  @override
  String get reFlightStatusFinalized => 'volé';

  @override
  String get reFlightStatusPending => 'en cours d\'organisation';

  @override
  String get reFlightStatusReady => 'prêt à voler';

  @override
  String reFlightTypeMoveToGroup(String group) {
    return 'déplacé dans le groupe $group';
  }

  @override
  String reFlightTypeRandomDraw(String group) {
    return 'tirage au sort, vol en tant que groupe $group';
  }

  @override
  String reFlightTypeReflyGroup(String group) {
    return 'le groupe entier est rejoué en tant que groupe $group';
  }

  @override
  String get reFlyAlreadyNote => 'Déjà re-volé depuis ce groupe';

  @override
  String get reFlyBack => 'Retour à la notation';

  @override
  String reFlyBandBetterText(String pilot, String name, int round) {
    return '$pilot vole aussi dans $name. Le meilleur des deux scores donne le score de la manche $round.';
  }

  @override
  String get reFlyBandBetterTitle => 'Meilleur des deux vols';

  @override
  String get reFlyBandCounts => 'Compte';

  @override
  String reFlyBandFlightText(String pilot, int round, String other) {
    return 'Ce vol donne le score de $pilot pour la manche $round. Le vol de $other ne compte pas.';
  }

  @override
  String reFlyBandGo(String name) {
    return 'Aller à $name';
  }

  @override
  String get reFlyBandGrantedTitle => 'Re-vol accordé';

  @override
  String get reFlyBandNotCounted => 'Ne compte pas';

  @override
  String get reFlyBandNotFlown => 'Pas encore volé';

  @override
  String reFlyBandOriginalText(
    String pilot,
    String where,
    int round,
    String here,
  ) {
    return '$pilot vole de nouveau dans $where. Ce vol donne le score de la manche $round ; ce vol de $here ne compte pas.';
  }

  @override
  String get reFlyBandWaiting => 'En attente';

  @override
  String get reFlyBlockedNoGrant =>
      'Activez « Re-vol accordé » pour au moins un pilote.';

  @override
  String get reFlyBlockedNoReason => 'Saisissez une raison.';

  @override
  String get reFlyCancelConfirm => 'Annuler le re-vol';

  @override
  String reFlyCancelDone(String name) {
    return '$name annulé. Les scores d’origine comptent.';
  }

  @override
  String get reFlyCancelFailedTitle => 'Le re-vol n’a pas été annulé';

  @override
  String reFlyCancelGroupBody(String name) {
    return '$name est annulé et son groupe disparaît. Le score d’origine de chaque pilote compte de nouveau. L’annulation est conservée dans l’historique.';
  }

  @override
  String get reFlyCancelKeep => 'Conserver le re-vol';

  @override
  String get reFlyCancelMenu => 'Annuler le re-vol…';

  @override
  String reFlyCancelMoveBody(String pilot, String group) {
    return 'Le déplacement de $pilot vers le groupe $group est annulé et ce vol disparaît. Le vol d’origine compte de nouveau. L’annulation est conservée dans l’historique.';
  }

  @override
  String get reFlyCancelNoteFinalized =>
      'Les re-vols terminés ne peuvent pas être annulés ici';

  @override
  String get reFlyCancelNoteFollowUp =>
      'Un re-vol ultérieur suit. Annulez-le d’abord';

  @override
  String get reFlyCancelNoteScores => 'Des scores sont saisis dans ce re-vol';

  @override
  String get reFlyCancelPending => 'Annulation du re-vol en cours.';

  @override
  String get reFlyCancelReason => 'Re-vol annulé';

  @override
  String get reFlyCancelTitle => 'Annuler ce re-vol ?';

  @override
  String get reFlyChipFinalized => 'Terminé';

  @override
  String get reFlyChipPending => 'En préparation';

  @override
  String get reFlyChipReady => 'Prêt à voler';

  @override
  String get reFlyCountsSemantic => 'Compte comme score de la manche';

  @override
  String get reFlyCreate => 'Créer le groupe';

  @override
  String reFlyCreated(String group) {
    return '$group créé. Il est prêt à voler.';
  }

  @override
  String get reFlyDialogBody =>
      'Un re-vol de ce groupe, tel qu\'il se présente actuellement, peut être effectué. Les scores originaux sont conservés et le score final de la manche pour le pilote sera le meilleur des deux. Les scores non saisis seront comptés comme zéro. Sélectionnez « Non » si un re-vol par tirage au sort doit être effectué. Sélectionnez le bouton « Annuler » et utilisez le menu d\'actions sur la ligne d\'un pilote pour déplacer des pilotes individuels vers un groupe ultérieur.';

  @override
  String get reFlyDialogNo => 'Non';

  @override
  String get reFlyDialogTitle => 'Re-voler tout le groupe ?';

  @override
  String get reFlyDialogYes => 'Oui';

  @override
  String get reFlyDrawAccepts => 'Accepte';

  @override
  String reFlyDrawAddedRandom(String name) {
    return '$name ajouté aléatoirement. Choisissez « Accepte » ou « Refuse ».';
  }

  @override
  String reFlyDrawAddedSearch(String name) {
    return '$name ajouté, Re-vol accordé.';
  }

  @override
  String reFlyDrawBlockedChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilotes doivent faire un choix.',
      one: '1 pilote doit faire un choix.',
    );
    return '$_temp0';
  }

  @override
  String get reFlyDrawBlockedDeviation => 'Cochez d\'abord « Je comprends ».';

  @override
  String get reFlyDrawBlockedGrant =>
      'Marquez au moins un pilote « Re-vol accordé ».';

  @override
  String reFlyDrawBlockedPilot(String name, String reason) {
    return '$name : $reason';
  }

  @override
  String get reFlyDrawBlockedSmall => 'Confirmez le groupe plus petit.';

  @override
  String get reFlyDrawBlockedTwo => 'Ajoutez au moins 2 pilotes.';

  @override
  String get reFlyDrawCannotGrant => 'Impossible d’accorder un re-vol';

  @override
  String reFlyDrawChoiceFor(String name) {
    return 'Choix pour $name';
  }

  @override
  String reFlyDrawCount(int count, int size) {
    return '$count sur $size places remplies';
  }

  @override
  String reFlyDrawDeclinedCount(int count) {
    return '$count refusés, non comptés';
  }

  @override
  String get reFlyDrawDeclines => 'Refuse';

  @override
  String reFlyDrawDevBody(String name, String group) {
    return 'Déplacer $name dans le groupe $group donnerait aussi un re-vol dans ce tour, sans tirer de pilotes supplémentaires.';
  }

  @override
  String get reFlyDrawDevConfirm =>
      'Je comprends, créer plutôt un groupe de re-vol';

  @override
  String get reFlyDrawDevTitle => 'Déplacer le pilote était l\'option préférée';

  @override
  String get reFlyDrawEmptyBody =>
      'Trouvez-les ci-dessus. Utilisez ensuite « Ajouter aléatoirement » pour compléter le groupe avec des pilotes tirés au sort.';

  @override
  String get reFlyDrawEmptyTitle =>
      'Ajoutez les pilotes qui ont un re-vol accordé';

  @override
  String reFlyDrawEyebrow(int round) {
    return 'Tour $round · Re-vol par tirage au sort';
  }

  @override
  String reFlyDrawFailedBody(String reason) {
    return '$reason Rien n\'a été enregistré et votre groupe est conservé ici. Vérifiez-le et réessayez.';
  }

  @override
  String get reFlyDrawFull => 'Le groupe est complet';

  @override
  String get reFlyDrawHowRandom => 'Ajouté aléatoirement';

  @override
  String get reFlyDrawHowRow => 'Depuis le menu de la ligne';

  @override
  String get reFlyDrawHowSearch => 'Ajouté par recherche';

  @override
  String reFlyDrawIntro(int round) {
    return 'Ajoutez les pilotes qui ont un re-vol accordé, puis complétez le groupe avec des pilotes tirés au sort. Les pilotes avec un re-vol accordé obtiennent le résultat du re-vol ; les autres gardent le meilleur de leurs deux scores. Le groupe est ajouté à la fin du tour $round.';
  }

  @override
  String get reFlyDrawLarger => 'Groupe plus grand';

  @override
  String get reFlyDrawListTitle => 'Pilotes de ce re-vol';

  @override
  String get reFlyDrawListed => 'Déjà listé';

  @override
  String get reFlyDrawMinNone =>
      'Un groupe de re-vol nécessite au moins 2 pilotes.';

  @override
  String get reFlyDrawMinOne =>
      'Un groupe de re-vol nécessite au moins 2 pilotes. Ajoutez-en un ou utilisez « Ajouter aléatoirement ».';

  @override
  String get reFlyDrawMixed =>
      'Vole dans un autre re-vol que les pilotes déjà retenus';

  @override
  String reFlyDrawNoMatch(String query) {
    return 'Aucun pilote ne correspond à « $query ».';
  }

  @override
  String get reFlyDrawNotFlying => 'Ne vole pas cette manche';

  @override
  String get reFlyDrawNoteChoose =>
      'Choisissez « Accepte » ou « Refuse » pour ce pilote.';

  @override
  String get reFlyDrawNoteDeclined =>
      'Refusé. Reste listé, ne compte pas dans la taille du groupe, et « Ajouter aléatoirement » ne choisira plus ce pilote.';

  @override
  String get reFlyDrawOfflineBody =>
      'Vous pouvez toujours créer le groupe. Il est enregistré sur cet appareil et synchronisé lorsque vous serez de nouveau en ligne.';

  @override
  String get reFlyDrawOfflineTitle => 'Vous êtes hors ligne';

  @override
  String reFlyDrawOriginal(String group) {
    return 'Groupe d\'origine : Groupe $group';
  }

  @override
  String get reFlyDrawOtherDraw =>
      'Un autre tirage au sort pour ce pilote est en cours';

  @override
  String get reFlyDrawOverBody =>
      'Les autres pilotes sont retirés, déjà listés ou coéquipiers de pilotes déjà listés.';

  @override
  String reFlyDrawOverTitle(int count) {
    return 'Seuls $count pilotes peuvent voler dans ce groupe.';
  }

  @override
  String get reFlyDrawRandom => 'Ajouter aléatoirement';

  @override
  String get reFlyDrawRandomFull =>
      'Le groupe est complet. Retirez un pilote ou agrandissez le groupe pour en ajouter.';

  @override
  String get reFlyDrawRandomHelp =>
      'Ajoute un pilote à la fois, tiré parmi les pilotes non présents dans ce groupe. Ne choisit jamais les pilotes retirés, les coéquipiers de pilotes déjà listés, ou ceux qui ont refusé.';

  @override
  String get reFlyDrawRandomNone => 'Il ne reste aucun pilote à tirer.';

  @override
  String get reFlyDrawRedrawBody =>
      'Les pilotes pouvant être tirés au sort ont changé. Ceux ajoutés au hasard ont été retirés, sauf s’ils ont un re-vol accordé ou ont refusé. Utilisez à nouveau « Ajouter aléatoirement ».';

  @override
  String get reFlyDrawRedrawTitle =>
      'Les pilotes tirés au hasard ont été retirés';

  @override
  String reFlyDrawRemove(String name) {
    return 'Retirer $name';
  }

  @override
  String reFlyDrawRemoved(String name) {
    return '$name retiré.';
  }

  @override
  String get reFlyDrawRetired => 'Retiré';

  @override
  String get reFlyDrawSearchHint => 'Trouver un pilote par nom ou numéro';

  @override
  String get reFlyDrawSearchLabel =>
      'Trouver un pilote pour lui accorder un re-vol';

  @override
  String reFlyDrawShortTitle(int count, int size) {
    return '$count places sur $size sont remplies.';
  }

  @override
  String get reFlyDrawShow => 'Afficher';

  @override
  String reFlyDrawSizeHelp(int round, int median, int max) {
    return 'Médiane de la manche $round : $median · la compétition autorise jusqu\'à $max';
  }

  @override
  String get reFlyDrawSizeLabel => 'Taille du groupe';

  @override
  String reFlyDrawSizeNote(int recommended, int size) {
    return 'La taille de groupe de la discipline est $recommended. Ce groupe de re-vol aura $size places.';
  }

  @override
  String reFlyDrawSmallConfirm(int count, int size) {
    return 'Créer un groupe de $count au lieu de $size';
  }

  @override
  String reFlyDrawSmallTitle(int count, int recommended) {
    return 'Ce groupe aura $count pilotes, moins que la taille du groupe de $recommended.';
  }

  @override
  String get reFlyDrawSmaller => 'Groupe plus petit';

  @override
  String reFlyDrawTeammate(String names) {
    return 'Coéquipier de $names';
  }

  @override
  String get reFlyEarlierBody =>
      'Une tentative précédente a atteint le serveur. Vos modifications ultérieures n’ont pas été enregistrées. Vérifiez le groupe sur la page de saisie des scores.';

  @override
  String get reFlyEarlierOpen => 'Ouvrir le groupe';

  @override
  String get reFlyEarlierTitle => 'Le groupe a déjà été créé';

  @override
  String get reFlyEarlierUnreadBody =>
      'Une tentative précédente a atteint le serveur et vos modifications ultérieures n’ont pas été enregistrées. Le groupe n’a pas encore pu être lu. Réessayez.';

  @override
  String get reFlyExistingBody =>
      'Ce pilote doit-il avoir un re-vol dans un groupe à venir ? Choisissez « Non » s’il doit avoir un re-vol dans un groupe complété par tirage au sort.';

  @override
  String get reFlyExistingTitle => 'Re-voler dans un groupe existant ?';

  @override
  String reFlyFailedBody(String reason) {
    return '$reason Rien n\'a été enregistré. Rechargez la page de notation pour voir les derniers scores, puis réessayez.';
  }

  @override
  String get reFlyFailedTitle => 'Le groupe de re-vol n\'a pas été créé';

  @override
  String reFlyGrantedCount(int granted, int total) {
    return '$granted sur $total Re-vol accordé';
  }

  @override
  String get reFlyGrantedLabel => 'Re-vol accordé';

  @override
  String reFlyGrantedSemantic(String pilot) {
    return 'Re-vol accordé à $pilot';
  }

  @override
  String get reFlyGroupMenu => 'Re-voler le groupe…';

  @override
  String get reFlyKeepEditing => 'Continuer à modifier';

  @override
  String get reFlyLeave => 'Quitter';

  @override
  String get reFlyLeaveBody => 'Vos choix sur cette page seront perdus.';

  @override
  String get reFlyLeaveTitle => 'Quitter sans créer le groupe ?';

  @override
  String get reFlyLoadFailed => 'Le groupe n\'a pas pu être chargé';

  @override
  String get reFlyLoading => 'Chargement du groupe…';

  @override
  String get reFlyMarkAccepted => 'Accepté · meilleur des 2';

  @override
  String get reFlyMarkGranted => 'Re-vol accordé';

  @override
  String reFlyMoveBody(String name, int round) {
    return '$name volera à nouveau dans le groupe de votre choix, au sein du tour $round. Seuls les groupes qui n\'ont pas encore volé sont listés.';
  }

  @override
  String get reFlyMoveConfirm => 'Déplacer le pilote';

  @override
  String reFlyMoveDone(String name, String group) {
    return '$name a été déplacé vers le groupe $group pour un re-vol.';
  }

  @override
  String get reFlyMoveEarlierTitle => 'Le pilote a déjà été déplacé';

  @override
  String get reFlyMoveFailedTitle => 'Le pilote n\'a pas été déplacé';

  @override
  String reFlyMoveFull(int count, int max) {
    return 'Complet : $count sur $max places occupées';
  }

  @override
  String get reFlyMoveGroupLabel => 'Groupe';

  @override
  String reFlyMoveGroupOption(String group) {
    return 'Groupe $group';
  }

  @override
  String get reFlyMoveHelp =>
      'Les groupes marqués « Pas idéal » peuvent tout de même être choisis.';

  @override
  String get reFlyMoveLaneLabel => 'Couloir';

  @override
  String get reFlyMoveLoadFailed => 'Les groupes n\'ont pas pu être chargés';

  @override
  String get reFlyMoveLoading => 'Recherche des groupes';

  @override
  String reFlyMoveNone(String name) {
    return 'Aucun groupe dans ce tour ne peut accueillir $name pour un re-vol.';
  }

  @override
  String get reFlyMoveNotIdeal => 'Pas idéal';

  @override
  String reFlyMovePlaces(int count, int max) {
    return '$count sur $max places occupées · n\'a pas volé';
  }

  @override
  String get reFlyMoveReason => 'Re-vol accordé';

  @override
  String reFlyMoveTeammate(String names) {
    return 'Coéquipier dans ce groupe : $names';
  }

  @override
  String get reFlyMoveTitle => 'Sélectionner le groupe';

  @override
  String reFlyMoveWhy(String reason) {
    return 'Pas idéal : $reason';
  }

  @override
  String reFlyMovedMark(String group) {
    return 'Re-vol depuis le groupe $group';
  }

  @override
  String get reFlyNoteAdminLocked => 'Déverrouillez d\'abord l\'administration';

  @override
  String get reFlyNoteAllReFlown =>
      'Tous les pilotes de ce groupe ont déjà effectué un re-vol';

  @override
  String get reFlyNoteCompleted => 'Cette compétition est terminée';

  @override
  String get reFlyNoteLocked => 'Déverrouillez d\'abord le groupe ou la manche';

  @override
  String get reFlyNoteNotFlown => 'Ce groupe n\'a pas encore volé';

  @override
  String get reFlyNoteScoresLocked =>
      'Déverrouillez d\'abord les scores des pilotes';

  @override
  String reFlyPilotNumberSub(int number, String group) {
    return '#$number · Groupe d\'origine : Groupe $group';
  }

  @override
  String reFlyPilotSub(String group) {
    return 'Groupe d\'origine : Groupe $group';
  }

  @override
  String reFlyPilotsHeading(String group) {
    return 'Pilotes du Groupe $group';
  }

  @override
  String get reFlyReasonHelp =>
      'Conservé avec le re-vol dans l\'historique des scores. Vous pouvez le laisser tel quel.';

  @override
  String get reFlyReasonLabel => 'Raison';

  @override
  String get reFlyReload => 'Recharger la page de notation';

  @override
  String get reFlyRetiredNote =>
      'Retiré, donc aucun re-vol ne peut être accordé';

  @override
  String reFlyRowFliesIn(String name) {
    return 'Vole dans $name';
  }

  @override
  String reFlyRowFliesInRound(String group) {
    return 'Vole dans le groupe $group pendant cette manche';
  }

  @override
  String get reFlyRowMenu => 'Sélectionner pour un re-vol…';

  @override
  String get reFlyRowNotEditable => 'Non modifiable ici';

  @override
  String get reFlyRowNoteGranted => 'Re-vol déjà accordé';

  @override
  String get reFlyRowNoteScoreLocked =>
      'Déverrouiller d\'abord le score du pilote';

  @override
  String get reFlyScoreLockedNote =>
      'Score verrouillé. Déverrouillez-le pour accorder un re-vol';

  @override
  String get reFlySelectionTitle => 'Sélection du groupe de re-vol';

  @override
  String get reFlyStillCreating =>
      'Le groupe est toujours en cours de création. Attendez qu\'il soit terminé.';

  @override
  String get reFlyStillMoving =>
      'Le déplacement du pilote est toujours en cours. Attendez qu\'il se termine.';

  @override
  String reFlyStripDraw(String group) {
    return 'Re-vol tiré au sort pour le groupe $group';
  }

  @override
  String reFlyStripIncludes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Comprend $count re-vols',
      one: 'Comprend 1 re-vol',
    );
    return '$_temp0';
  }

  @override
  String reFlyStripReason(String reason) {
    return 'Motif : $reason';
  }

  @override
  String reFlyStripWhole(String group) {
    return 'Re-vol de tout le groupe $group';
  }

  @override
  String get reFlyTryAgain => 'Réessayer';

  @override
  String get reFlyUnavailableTitle => 'Ce groupe ne peut pas être re-volé';

  @override
  String reFlyUnreachableBody(String reason) {
    return '$reason Vos choix sont conservés. Réessayez.';
  }

  @override
  String reFlyWholeEyebrow(int round, String group) {
    return 'Manche $round · Re-vol du groupe entier du Groupe $group';
  }

  @override
  String reFlyWholeIntro(String group) {
    return 'Tous les membres du Groupe $group volent à nouveau dans un nouveau groupe juste après celui-ci. Activez « Re-vol accordé » pour chaque pilote qui en a bénéficié : ils obtiendront le résultat du re-vol. Tous les autres conservent le meilleur de leurs deux scores.';
  }

  @override
  String get reFlyWholeReason => 'Re-vol du groupe entier';

  @override
  String refreshSemanticsLabel(String status) {
    return 'Actualiser : $status';
  }

  @override
  String get refreshStatusFailed => 'Échec de l\'actualisation';

  @override
  String get refreshStatusReady => 'Actualiser';

  @override
  String get refreshStatusRefreshing => 'Actualisation en cours';

  @override
  String get refreshTooltipAction =>
      'Cliquez pour actualiser maintenant. La page s\'actualise également automatiquement toutes les quelques minutes si quelque chose a changé.';

  @override
  String refreshTooltipLast(String time) {
    return 'Dernière actualisation $time';
  }

  @override
  String get reportCardBlocked =>
      'Votre navigateur a bloqué le nouvel onglet. Autorisez les fenêtres pop-up pour Soar Score, ou ouvrez le rapport ici et utilisez Retour pour revenir.';

  @override
  String get reportCardNeedsMatrix => 'Nécessite une matrice';

  @override
  String get reportCardNeedsScores => 'Nécessite des scores';

  @override
  String get reportCardNoScoresNeeded => 'Aucun score nécessaire';

  @override
  String get reportCardOpen => 'Ouvrir';

  @override
  String get reportCardOpenHere => 'Ouvrir ici';

  @override
  String get reportCardOpened => 'Ouvert dans un nouvel onglet';

  @override
  String get reportOptionsDescription =>
      'Les options de rapport sont mémorisées à chaque modification. Vous pouvez tout réinitialiser aux valeurs par défaut.';

  @override
  String get reportOptionsHeading => 'Options de rapport';

  @override
  String get reportOptionsResetButton => 'Réinitialiser les options de rapport';

  @override
  String get reportOptionsResetDone =>
      'Les options de rapport sont revenues à leurs valeurs par défaut.';

  @override
  String get reportOptionsResetSaveFailed =>
      'La réinitialisation n\'a pas pu être enregistrée.';

  @override
  String get reportsBuiltFrom => 'Les rapports sont générés à partir de';

  @override
  String get reportsFactCompleted => 'Terminé · Les résultats sont définitifs';

  @override
  String get reportsFactConfiguration => 'Configuration';

  @override
  String get reportsFactLifecycle => 'Cycle de vie';

  @override
  String get reportsFactMatrix => 'Matrice';

  @override
  String get reportsFactNoMatrix => 'Aucune matrice dessinée';

  @override
  String get reportsFactNoneSaved => 'Aucun élément enregistré';

  @override
  String get reportsFactScoringProgress => 'Progression de la notation';

  @override
  String get reportsLoadingLabel => 'Chargement des rapports';

  @override
  String get reportsLoadingText => 'Chargement des rapports…';

  @override
  String get reportsOfflineLocalOnly => 'Basé sur les données locales.';

  @override
  String reportsOfflinePending(int count, String change) {
    return 'Basé sur les données locales, $count$change non encore synchronisés.';
  }

  @override
  String get reportsOfflineSuffix =>
      'Les rapports affichent ce que cet appareil possède.';

  @override
  String get reportsOpenSync => 'Ouvrir la synchronisation';

  @override
  String reportsResultStatusLabel(String status) {
    return 'Statut du résultat : $status';
  }

  @override
  String get reportsResultStatusLead =>
      'Les classements générés maintenant seraient';

  @override
  String get reportsUnavailableBody =>
      'La liste des rapports nécessite la matrice et les scores de la compétition, et ils n\'ont pas pu être chargés depuis cet appareil ou le serveur. Rien n\'a changé.';

  @override
  String get reportsUnavailableRetry => 'Réessayer';

  @override
  String get reportsUnavailableTitle =>
      'Impossible de lire les données de cette compétition';

  @override
  String get resultStatusHelpButton => 'Que signifient-ils ?';

  @override
  String get resultStatusHelpFooter =>
      'Chaque page imprimée répète le statut dans son pied de page.';

  @override
  String get resultStatusHelpTitle => 'Statut du résultat';

  @override
  String get resultStatusOfficial =>
      'Chaque manche jusqu\'à la dernière manche affichée est terminée : chaque pilote a un score officiel et aucune révision n\'est ouverte. Les pages imprimées ne portent aucun tampon.';

  @override
  String get resultStatusPreliminary =>
      'Une manche jusqu\'à la dernière manche affichée a un score manquant, un score non encore marqué officiel, ou une révision ouverte. Chaque page est tamponnée PROVISOIRE.';

  @override
  String resultsCardHidden(int round, String time) {
    return 'Masqué jusqu\'à la manche $round, se termine à $time';
  }

  @override
  String get resultsCardHiddenMessage =>
      'Résultats masqués. Ils seront affichés à nouveau après 24 heures, ou lorsque vous les affichez ou que le concours se termine.';

  @override
  String get resultsCardHide => 'Masquer les résultats';

  @override
  String get resultsCardHideBusy => 'Masquage…';

  @override
  String get resultsCardNeedsConnection => 'Une connexion est requise.';

  @override
  String get resultsCardNoApi => 'Aucun client API n\'est disponible.';

  @override
  String get resultsCardNotRunning =>
      'Les résultats ne peuvent être masqués que lorsque le concours est en cours.';

  @override
  String resultsCardRemaining(String time) {
    return '$time avant l\'affichage des résultats.';
  }

  @override
  String resultsCardRemainingHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours heures',
      one: '1 heure',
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
      'Les scores globaux et le classement sont masqués du site public et des vues des participants. Le masquage se termine automatiquement 24 heures après son activation, ou lorsque le concours se termine. L\'affichage des résultats le met fin immédiatement.';

  @override
  String get resultsCardScopeVisible =>
      'Le masquage supprime les scores globaux et le classement du site public et des vues des participants. Les scores par manche restent visibles.';

  @override
  String get resultsCardShow => 'Afficher les résultats';

  @override
  String get resultsCardShowBusy => 'Affichage…';

  @override
  String get resultsCardShownMessage =>
      'Les résultats sont à nouveau visibles.';

  @override
  String get resultsCardVisible => 'Visible';

  @override
  String get resultsCardWhat => 'masquage des résultats';

  @override
  String get reviewAlreadyDecided =>
      'Cette demande a déjà été tranchée autrement. La liste est actualisée.';

  @override
  String get reviewApprove => 'Approuver';

  @override
  String get reviewApproveTooltip => 'Rendre officiel le score proposé.';

  @override
  String get reviewApproved =>
      'Révision approuvée. Le score proposé est officiel.';

  @override
  String reviewBaseRevision(int base, int current) {
    return 'Basée sur la version $base du score ; le score est maintenant à la version $current.';
  }

  @override
  String get reviewChipTooltip =>
      'Une demande de révision est en attente. Sélectionnez pour statuer.';

  @override
  String get reviewChipTooltipLocked =>
      'Ce score est verrouillé. Sélectionnez pour ouvrir la demande de révision.';

  @override
  String get reviewClose => 'Fermer la demande';

  @override
  String get reviewCloseTooltip => 'Fermer la demande sans modifier le score.';

  @override
  String get reviewClosedSnack => 'Demande de révision fermée.';

  @override
  String get reviewCurrentLabel => 'Score actuel';

  @override
  String get reviewDecisionMessageHelper =>
      'Le pilote le lit si vous rejetez la demande.';

  @override
  String get reviewDecisionMessageLabel =>
      'Votre message au pilote (facultatif)';

  @override
  String reviewDialogTitle(String pilot) {
    return 'Demande de révision · $pilot';
  }

  @override
  String reviewDialogWhere(int round, String group) {
    return 'Manche $round, $group';
  }

  @override
  String get reviewLoadFailed =>
      'Les demandes de révision n\'ont pas pu être lues.';

  @override
  String get reviewLockedNote =>
      'Ce score est verrouillé. Pour approuver cette demande, choisissez « Déverrouiller le score » dans le menu de sa ligne, approuvez-la, puis verrouillez-le de nouveau. Vous pouvez toujours rejeter la demande.';

  @override
  String get reviewLockedNoteBoth =>
      'Ce score et son groupe ou sa manche sont verrouillés. Pour approuver cette demande, levez tous les verrous applicables : « Déverrouiller le score » dans le menu de sa ligne, et « Déverrouiller le groupe » et « Déverrouiller la manche » dans le menu « Plus d\'actions de groupe ». Approuvez, puis rétablissez chaque verrou. Vous pouvez toujours rejeter la demande.';

  @override
  String get reviewLockedNoteGroup =>
      'Ce score se trouve dans un groupe ou une manche verrouillés. Pour approuver cette demande, levez tous les verrous applicables avec « Déverrouiller le groupe » et « Déverrouiller la manche » dans le menu « Plus d\'actions de groupe », approuvez-la, puis rétablissez chaque verrou. Vous pouvez toujours rejeter la demande.';

  @override
  String get reviewLockedNoteStale =>
      'Ce score est verrouillé. Vous pouvez toujours fermer la demande.';

  @override
  String get reviewMessageHeading => 'Message du demandeur';

  @override
  String get reviewNeedsHostedService =>
      'Les demandes de révision sont tranchées sur le service hébergé. Connectez-vous-y et réessayez.';

  @override
  String get reviewNoCurrentScore => 'Rien n\'est encore officiel.';

  @override
  String get reviewNoLongerOpen =>
      'Cette demande de révision n\'est plus ouverte. La liste est actualisée.';

  @override
  String get reviewNowStale =>
      'Le score a changé entre-temps. Fermez la demande pour conserver le score actuel.';

  @override
  String get reviewProposedLabel => 'Score proposé';

  @override
  String get reviewPublicUpdatePending =>
      'La mise à jour publique a échoué et sera retentée ; les résultats publics peuvent avoir un peu de retard.';

  @override
  String get reviewReject => 'Rejeter';

  @override
  String get reviewRejectTooltip =>
      'Conserver le score actuel et en informer le pilote.';

  @override
  String get reviewRejected => 'Révision rejetée. Le score est maintenu.';

  @override
  String reviewRequestedByHelper(String time) {
    return 'Demandée par l\'assistant du pilote · $time';
  }

  @override
  String reviewRequestedByPilot(String time) {
    return 'Demandée par le pilote · $time';
  }

  @override
  String get reviewRetiredNote =>
      'Ce pilote a abandonné. La décision s\'applique toujours à ce vol.';

  @override
  String get reviewStaleNote =>
      'Le score a changé après cette demande ; elle ne peut plus être approuvée ni rejetée. Fermez la demande pour conserver le score actuel.';

  @override
  String get rolesBackToRoles => 'Retour aux rôles';

  @override
  String rolesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rôles',
      one: '1 rôle',
    );
    return '$_temp0';
  }

  @override
  String get rolesCreate => 'Créer';

  @override
  String get rolesDelete => 'Supprimer';

  @override
  String rolesDeleteBody(String name) {
    return '$name sera supprimé de vos rôles. Les concours ne sont pas affectés.';
  }

  @override
  String get rolesDeleteTitle => 'Supprimer le rôle ?';

  @override
  String rolesDeleteTooltip(String name) {
    return 'Supprimer $name';
  }

  @override
  String get rolesInUseExplanation =>
      'Un rôle attribué à des participants ne peut pas être supprimé. Modifiez d\'abord ces participants vers un autre rôle.';

  @override
  String get rolesInUseTooltip =>
      'En cours d\'utilisation, impossible de supprimer';

  @override
  String get rolesLoadFailed => 'Impossible de charger les rôles.';

  @override
  String get rolesLoading => 'Chargement des rôles';

  @override
  String get rolesNameError => 'Saisissez un nom pour le rôle.';

  @override
  String get rolesNameLabel => 'Nom du rôle';

  @override
  String get rolesNew => 'Nouveau rôle';

  @override
  String get rolesNoScores => 'Aucun score';

  @override
  String get rolesNonFlier => 'Non-volant';

  @override
  String get rolesOwner => 'Propriétaire';

  @override
  String get rolesOwnerSystem => 'Système';

  @override
  String get rolesOwnerYou => 'Vous';

  @override
  String get rolesPilot => 'Pilote';

  @override
  String get rolesPilotExplanation =>
      'Le rôle Pilote est fixe. Chaque participant commence en tant que pilote, et seuls les pilotes volent et reçoivent des scores, il ne peut donc pas être renommé ou supprimé.';

  @override
  String get rolesReceivesScores => 'Reçoit des scores';

  @override
  String get rolesRename => 'Renommer le rôle';

  @override
  String get rolesRenameButton => 'Renommer';

  @override
  String get rolesScores => 'Scores';

  @override
  String get rolesSystemExplanation =>
      'Il s\'agit d\'un rôle système partagé par tous les directeurs, il ne peut donc pas être renommé ou supprimé.';

  @override
  String get rolesSystemRole => 'Rôle système';

  @override
  String get rolesTitle => 'Rôles';

  @override
  String get rolesType => 'Type';

  @override
  String get rolesUsageEmpty => 'Aucun concours n\'utilise encore ce rôle.';

  @override
  String rolesUsageItem(String contest, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return '$contest : $_temp0';
  }

  @override
  String rolesUsageLoadFailed(String error) {
    return 'Impossible de charger l\'utilisation. $error';
  }

  @override
  String get rolesUsageTitle => 'Lieu d\'utilisation';

  @override
  String get rolesYourRole => 'Votre rôle';

  @override
  String get roundTaskChangeButton => 'Modifier la tâche';

  @override
  String get roundTaskChangeNote =>
      'Une modification est enregistrée immédiatement. Les groupes restent tels quels.';

  @override
  String roundTaskChanged(int round, String task) {
    return 'La manche $round vole maintenant $task';
  }

  @override
  String roundTaskChangedBody(String task) {
    return 'Les groupes sont inchangés. Les cartes de score et les feuilles imprimées plus tôt affichent encore $task pour cette manche.';
  }

  @override
  String roundTaskChangedMeanwhile(String task) {
    return 'Cette manche est passée à $task pendant votre choix. Choisissez de nouveau si vous voulez toujours une autre tâche.';
  }

  @override
  String get roundTaskChosenBody =>
      'Les groupes sont inchangés. Les cartes de score et les feuilles imprimées plus tôt n’affichent aucune tâche pour cette manche.';

  @override
  String get roundTaskClose => 'Fermer';

  @override
  String get roundTaskCompleted =>
      'Le concours est terminé, donc ses tâches ne peuvent pas changer.';

  @override
  String get roundTaskDismiss => 'Fermer';

  @override
  String roundTaskFixedBody(int round) {
    return 'La tâche pourra de nouveau changer quand tous les scores de la manche $round seront supprimés.';
  }

  @override
  String get roundTaskLocked =>
      'Le concours est verrouillé, donc ses tâches ne peuvent pas changer. Déverrouillez-le dans Configuration.';

  @override
  String get roundTaskMissingBody =>
      'Une manche sans tâche ne peut pas recevoir de scores. Choisir une tâche laisse les groupes tels quels.';

  @override
  String roundTaskMissingTitle(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les manches $rounds ont besoin d’une tâche',
      one: 'La manche $rounds a besoin d’une tâche',
    );
    return '$_temp0';
  }

  @override
  String get roundTaskNeeded => 'A besoin d’une tâche';

  @override
  String roundTaskNotChanged(int round) {
    return 'La tâche de la manche $round n’a pas été modifiée';
  }

  @override
  String roundTaskOpen(int round, String task, String time) {
    return 'Tâche de la manche $round : $task, $time. Afficher les détails';
  }

  @override
  String roundTaskOpenFixed(int round, String task, String time) {
    return 'Tâche de la manche $round : $task, $time. Ne peut pas être modifiée. Afficher les détails';
  }

  @override
  String roundTaskOpenMissing(int round) {
    return 'La manche $round a besoin d’une tâche. Choisir une tâche';
  }

  @override
  String get roundTaskRefused =>
      'Le concours a changé depuis l’ouverture de cette page, par exemple parce qu’un score est arrivé. La page affiche maintenant la dernière version.';

  @override
  String get scoreAcceptedAutomatically => 'Officiel · auto';

  @override
  String get scoreAdoptionWaiting =>
      'Le marquage officiel est en file d\'attente';

  @override
  String get scoreAttemptAnyOrder => 'peu importe l\'ordre';

  @override
  String scoreAttemptCounts(String time) {
    return 'retenu $time';
  }

  @override
  String scoreAttemptCredited(int number) {
    return 'Temps crédité $number';
  }

  @override
  String get scoreAttemptFormat => 'm:ss.t';

  @override
  String get scoreAttemptFormatWhole => 'm:ss';

  @override
  String get scoreAttemptGap =>
      'Vide avant un essai ultérieur. Déplacez les temps vers la gauche.';

  @override
  String scoreAttemptLabel(int number) {
    return 'Essai $number';
  }

  @override
  String scoreAttemptMatched(String target) {
    return 'Associé à $target';
  }

  @override
  String scoreAttemptMatchedCounts(String target, String counted) {
    return 'Associé à $target · retenu $counted';
  }

  @override
  String scoreAttemptNotFlownAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count essais',
      one: '$count essai',
    );
    return 'Non volé ? Appuyer de nouveau sur Entrée enregistre $_temp0.';
  }

  @override
  String scoreAttemptReads(String time) {
    return 'Lu comme $time';
  }

  @override
  String scoreAttemptReadsCounts(String time, String counted) {
    return 'Lu comme $time, retenu $counted';
  }

  @override
  String get scoreAttemptScoredZero => 'Score nul';

  @override
  String get scoreAttemptSecondsTooHigh =>
      'Les secondes ne peuvent pas dépasser 59.';

  @override
  String get scoreAttemptSemEmpty => 'non volé';

  @override
  String get scoreAttemptSemZero => 'score nul';

  @override
  String scoreAttemptSemantics(String attempt, String pilot, String state) {
    return '$attempt, $pilot, $state';
  }

  @override
  String scoreAttemptTarget(String time) {
    return 'cible $time';
  }

  @override
  String scoreAttemptTooLong(String time) {
    return 'Plus long que le temps de travail de $time.';
  }

  @override
  String scoreAttemptTooLongWindow(String time) {
    return 'Plus long que $time, du signal de lancement à la fin de la fenêtre d\'atterrissage.';
  }

  @override
  String scoreAttemptTooPrecise(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count décimales',
      one: '$count décimale',
    );
    return 'Au plus $_temp0.';
  }

  @override
  String get scoreAttemptUnreadable =>
      'Saisissez les minutes et les secondes, par exemple 158.2 pour 1:58.2.';

  @override
  String get scoreAttemptWholeSeconds =>
      'Cette compétition utilise des secondes entières.';

  @override
  String get scoreAttemptZeroRefused =>
      'Le poker n\'admet pas 0. Laissez vide une cible qui n\'a pas été atteinte.';

  @override
  String get scoreAttemptsEnterHint =>
      'Entrée passe à l\'essai suivant et enregistre après le dernier. Sur un essai vide, appuyer deux fois sur Entrée enregistre les essais jusqu\'ici.';

  @override
  String get scoreAttemptsEnterHintOne =>
      'Entrée enregistre et ouvre le pilote suivant.';

  @override
  String scoreAttemptsEntered(int count, int total) {
    return '$count essais sur $total';
  }

  @override
  String get scoreAttemptsHeading => 'Essais';

  @override
  String get scoreAttemptsHeadingNoTask => 'défini par la tâche';

  @override
  String scoreAttemptsTotalTooLong(String total, String limit) {
    return 'Les essais totalisent $total, plus que le temps de travail de $limit. Vérifiez la fiche.';
  }

  @override
  String scoreAttemptsZeroAll(String pilot) {
    return 'Enregistrer un score de 0 pour $pilot ? Tous les essais sont nuls. Entrée confirme.';
  }

  @override
  String scoreAttemptsZeroCredited(String pilot) {
    return 'Enregistrer un score de 0 pour $pilot ? Aucun temps crédité n\'est saisi. Entrée confirme.';
  }

  @override
  String scoreAttemptsZeroNone(String pilot) {
    return 'Enregistrer un score de 0 pour $pilot ? Aucun essai n\'est saisi. Entrée confirme.';
  }

  @override
  String get scoreAutomaticLocked =>
      'Officiel (auto). Ce score est verrouillé.';

  @override
  String get scoreAutomaticNote => 'Confirmez-le pour le fermer à l\'examen.';

  @override
  String scoreCheckClean(int count) {
    return 'Tous les $count pilotes ont saisi, rien n\'est hors limites.';
  }

  @override
  String get scoreCheckClose => 'Fermer';

  @override
  String scoreCheckCount(int count) {
    return 'Vérification : $count';
  }

  @override
  String scoreCheckFewerAttempts(int count, int total) {
    return '$count essais sur $total saisis';
  }

  @override
  String scoreCheckFindings(int findings, int pilots, int checked) {
    return '$findings à examiner pour $pilots sur $checked pilotes.';
  }

  @override
  String get scoreCheckInformation => 'Information';

  @override
  String get scoreCheckInformationNote =>
      'L\'information ne bloque jamais l\'enregistrement, la validation officielle ni le verrouillage.';

  @override
  String get scoreCheckNoCredited => 'Aucun temps crédité';

  @override
  String scoreCheckSummary(int resolve, int information) {
    return 'Vérification du score · $resolve à résoudre, $information à titre d\'information';
  }

  @override
  String get scoreCheckZeroNoAttempts => 'Score nul, aucun essai saisi';

  @override
  String get scoreClearAttempts => 'Effacer les essais';

  @override
  String get scoreConfirm => 'Confirmer';

  @override
  String get scoreConfirmChanged =>
      'Non confirmé : le score a changé depuis que vous avez ouvert cette ligne. Vérifiez les valeurs affichées et confirmez à nouveau.';

  @override
  String scoreConfirmQueued(String pilot) {
    return 'La confirmation pour $pilot est en file d\'attente et sera décidée lorsque cet appareil se synchronisera.';
  }

  @override
  String get scoreConfirmQueuedNote =>
      'La confirmation est en file d\'attente ; le service le décidera lorsque cet appareil se synchronisera.';

  @override
  String scoreConfirmRefused(String message) {
    return 'Non confirmé : $message';
  }

  @override
  String get scoreConfirmReloadFailed =>
      'Non confirmé : le score a changé, et les valeurs plus récentes n\'ont pas pu être lues. Actualisez pour les voir.';

  @override
  String scoreConfirmTooltip(String pilot) {
    return 'Confirmer le score automatiquement accepté de $pilot comme décision du directeur.';
  }

  @override
  String get scoreConfirmTryAgain =>
      'Impossible de confirmer. Le serveur était occupé ou inaccessible, donc la confirmation a peut-être ou non été enregistrée. Vérifiez la ligne, puis réessayez.';

  @override
  String get scoreConfirmWaiting => 'La confirmation est en file d\'attente';

  @override
  String get scoreConfirmZero => 'Confirmer le zéro';

  @override
  String get scoreConfirming => 'Confirmation…';

  @override
  String get scoreConflictChip => 'Conflit';

  @override
  String get scoreConflictTooltip =>
      'Un pilote ou un assistant a saisi un autre score pour ce vol. Le vôtre prévaut. Vérifiez-le dans Conflits de saisies.';

  @override
  String scoreCrumbRound(int round) {
    return 'Tour $round';
  }

  @override
  String scoreCumulativePenalty(int count) {
    return '$count total';
  }

  @override
  String get scoreCumulativePenaltyTitle => 'Pénalité cumulative';

  @override
  String get scoreDiscardAuditReason =>
      'Supprimé par le directeur de la compétition.';

  @override
  String scoreDiscardDone(String pilot) {
    return 'Score supprimé pour $pilot.';
  }

  @override
  String get scoreDiscardFailed =>
      'Le score n\'a pas pu être supprimé. Actualisez et réessayez.';

  @override
  String get scoreDiscardMenu => 'Supprimer le score';

  @override
  String scoreDiscardMessage(String pilot, int round, int group) {
    return 'Effacer le score de $pilot dans la manche $round, groupe $group ? Le vol apparaîtra comme non noté.';
  }

  @override
  String get scoreDiscardOfficial => 'Ce score a été marqué officiel.';

  @override
  String scoreDiscardQueued(String pilot) {
    return 'Suppression demandée pour $pilot. Le score sera effacé lorsque le service de compétition l\'acceptera.';
  }

  @override
  String get scoreDiscardTitle => 'Supprimer le score ?';

  @override
  String get scoreEnterHint =>
      'Entrée passe à la suite. Entrée sur la pénalité enregistre et ouvre le pilote suivant.';

  @override
  String scoreEnteredAt(String time) {
    return 'Saisi $time';
  }

  @override
  String scoreEnteredBy(String name, String time) {
    return 'Saisi par $name · $time';
  }

  @override
  String get scoreFixToSave => 'Corriger pour enregistrer';

  @override
  String get scoreFlagLateLanding => 'Atterrissage tardif';

  @override
  String get scoreFlagLimiterInvalid => 'Limiteur non valide';

  @override
  String get scoreFlagMotorRestart => 'Redémarrage moteur';

  @override
  String get scoreFlagNoAltitude => 'Pas d\'altitude';

  @override
  String get scoreFlagNoLandingBonus => 'Pas de bonus d\'atterrissage';

  @override
  String get scoreFlagOutOfBounds => 'Hors limites';

  @override
  String get scoreFlagOverThirty => 'Plus de 30 s de retard';

  @override
  String get scoreFlagOverflight => 'Survol';

  @override
  String scoreFlightPenalty(int count) {
    return '$count vol';
  }

  @override
  String get scoreFlightPenaltyTitle => 'Pénalité de vol';

  @override
  String get scoreGroupLabel => 'Score du groupe';

  @override
  String get scoreHeightLabel => 'Hauteur de lancement (m)';

  @override
  String scoreHighLaunch(int height) {
    return '$height m est un lancement élevé. Est-ce correct ? Vous pouvez toujours enregistrer.';
  }

  @override
  String get scoreHistoryAuthorityAdmin => 'Administrateur';

  @override
  String get scoreHistoryAuthorityDirector => 'Directeur';

  @override
  String get scoreHistoryAuthorityHelper => 'Assistant';

  @override
  String get scoreHistoryAuthorityParticipant => 'Participant';

  @override
  String get scoreHistoryAuthoritySystem => 'Système';

  @override
  String get scoreHistoryAutomatic => 'Système (automatique)';

  @override
  String get scoreHistoryConfirmed => 'Confirmé par le directeur';

  @override
  String get scoreHistoryCurrent => 'Actuel';

  @override
  String get scoreHistoryDirector => 'Directeur';

  @override
  String get scoreHistoryDiscarded => 'Supprimé';

  @override
  String scoreHistoryDiscardedBy(String actor, String time) {
    return 'Supprimé par $actor · $time';
  }

  @override
  String get scoreHistoryEmpty => 'Aucun score n\'a encore été saisi.';

  @override
  String get scoreHistoryGroupTitle => 'Historique du groupe';

  @override
  String scoreHistoryMadeOfficialBy(String who) {
    return 'Rendu officiel par $who';
  }

  @override
  String get scoreHistoryMenu => 'Historique des scores';

  @override
  String get scoreHistoryNotAdopted => 'Non adopté';

  @override
  String get scoreHistoryPending => 'En attente de décision';

  @override
  String scoreHistoryReason(String reason) {
    return 'Raison : $reason';
  }

  @override
  String get scoreHistoryReplaced => 'Remplacé';

  @override
  String scoreHistoryRevision(int revision) {
    return 'Révision $revision';
  }

  @override
  String get scoreHistorySubmission => 'Soumission';

  @override
  String scoreHistorySubmittedBy(String who) {
    return 'Soumis par $who';
  }

  @override
  String scoreHistoryTimesZone(String zone) {
    return 'Les heures sont dans le fuseau horaire de la compétition ($zone).';
  }

  @override
  String scoreHistoryTitle(String pilot) {
    return 'Historique des scores · $pilot';
  }

  @override
  String get scoreIncomplete => 'Incomplet';

  @override
  String get scoreIndicatorsLabel => 'Indicateurs';

  @override
  String scoreLandingBad(String value, String hint) {
    return '$value n\'est pas dans le tableau d\'atterrissage. Utilisez $hint';
  }

  @override
  String scoreLandingBand(String display, int points) {
    return '$display · $points';
  }

  @override
  String get scoreLandingFollows =>
      'Suit le champ Atterrissage · saisir les points du tableau, ↑↓ pour incrémenter';

  @override
  String get scoreLandingHeading => 'Atterrissage';

  @override
  String get scoreLandingLabel => 'Atterrissage (pts)';

  @override
  String get scoreLandingLate => '0 · tardif';

  @override
  String get scoreLandingNoBonus => '0 · pas de bonus';

  @override
  String get scoreLandingOffNoBonus =>
      'Pas de bonus d\'atterrissage : aucun atterrissage n\'est saisi';

  @override
  String scoreLandingSelected(String display, int points) {
    return '$display · $points pts';
  }

  @override
  String scoreLandingTypeHint(String hint) {
    return 'Saisir les points du tableau : $hint';
  }

  @override
  String get scoreLateLanding => 'Atterrissage tardif';

  @override
  String get scoreLateLandingNote =>
      'Le bonus d\'atterrissage n\'est pas accordé.';

  @override
  String get scoreLimiterInvalid => 'Limiteur de lancement non valide';

  @override
  String get scoreLimiterInvalidNote =>
      'Les réglages de l\'enregistreur différaient de ceux exigés. Score : 0.';

  @override
  String get scoreLoadFailed => 'Les scores n\'ont pas pu être chargés.';

  @override
  String get scoreLoading => 'Chargement des scores';

  @override
  String scoreLockAlready(String lock) {
    String _temp0 = intl.Intl.selectLogic(lock, {
      'lock': 'C’est déjà verrouillé.',
      'other': 'C’est déjà déverrouillé.',
    });
    return '$_temp0 Rien ne change.';
  }

  @override
  String scoreLockBodyGroup(int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: 'Verrouille les $scores scores de ce groupe.',
      one: 'Verrouille le 1 score de ce groupe.',
    );
    return '$_temp0 Tant que le groupe n’est pas déverrouillé, personne ne peut les saisir, les corriger, les déplacer ni les examiner.';
  }

  @override
  String scoreLockBodyRound(int groups, int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups groupes',
      one: '1 groupe',
    );
    String _temp1 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores scores',
      one: '1 score',
    );
    return 'Verrouille $_temp0 et $_temp1 de cette manche. Tant qu’elle n’est pas déverrouillée, personne ne peut les saisir, les corriger, les déplacer ni les examiner.';
  }

  @override
  String scoreLockBodyScore(int round, String group) {
    return 'Tant qu’il n’est pas déverrouillé, personne ne peut saisir, corriger, déplacer ni examiner ce score dans la manche $round, groupe $group.';
  }

  @override
  String get scoreLockClose => 'Fermer';

  @override
  String get scoreLockConfirm => 'Verrouiller';

  @override
  String get scoreLockCoverageChanged =>
      'Ce que cela couvre a changé pendant que la boîte de dialogue était ouverte. Les chiffres ci-dessus sont à jour ; vérifiez-les et confirmez à nouveau.';

  @override
  String get scoreLockDoneGroup => 'Groupe verrouillé.';

  @override
  String get scoreLockDoneRound => 'Manche verrouillée.';

  @override
  String get scoreLockDoneScore => 'Score verrouillé.';

  @override
  String get scoreLockFailed => 'Le verrouillage n’a pas pu être modifié.';

  @override
  String get scoreLockFollowUpFailed =>
      'Déverrouillé, mais les résultats n’ont pas pu être mis à jour. Réessayez pour terminer.';

  @override
  String get scoreLockMenuGroup => 'Verrouiller le groupe';

  @override
  String get scoreLockMenuRound => 'Verrouiller la manche';

  @override
  String get scoreLockMenuScore => 'Verrouiller le score';

  @override
  String get scoreLockNoteAdmin =>
      'Administration verrouillée : déverrouillez-la d’abord';

  @override
  String get scoreLockNoteHelp =>
      'Seuls les directeurs peuvent voir cette note.';

  @override
  String get scoreLockNoteLabel => 'Note (facultative)';

  @override
  String get scoreLockNoteUnsavedRow =>
      'Enregistrez ou abandonnez d’abord les modifications de cette ligne';

  @override
  String get scoreLockNoteUnsavedRows =>
      'Enregistrez ou abandonnez d’abord les lignes non enregistrées';

  @override
  String get scoreLockRetry => 'Réessayer';

  @override
  String get scoreLockStale =>
      'Cela a changé pendant que la boîte de dialogue était ouverte. La page affiche maintenant ce qui est enregistré ; réessayez.';

  @override
  String scoreLockTitleGroup(String group, int round) {
    return 'Verrouiller le groupe $group de la manche $round ?';
  }

  @override
  String scoreLockTitleRound(int round) {
    return 'Verrouiller la manche $round ?';
  }

  @override
  String scoreLockTitleScore(String pilot) {
    return 'Verrouiller le score de $pilot ?';
  }

  @override
  String get scoreLockToolbarHint =>
      'Verrouille ce groupe pour que rien n’y soit modifié.';

  @override
  String get scoreLockedLater =>
      'Corriger un score verrouillé · Version ultérieure';

  @override
  String scoreLockedScoresChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scores verrouillés',
      one: '1 score verrouillé',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count lignes ont été modifiées depuis que vous les avez ouvertes.',
      one: '1 ligne a été modifiée depuis que vous l\'avez ouverte.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes marquées officielles.',
      one: '1 ligne marquée officielle.',
    );
    return '$_temp0';
  }

  @override
  String get scoreMarkAllNoneValid =>
      'Aucune ligne n\'est prête à être marquée officielle. Enregistrez ou annulez les lignes modifiées, attendez l\'enregistrement en cours, ou ouvrez d\'abord un examen.';

  @override
  String get scoreMarkAllNothing => 'Rien n\'a été marqué officiel.';

  @override
  String get scoreMarkAllOfficial =>
      'Marquer toutes les lignes valides comme officielles';

  @override
  String scoreMarkAllQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes sont en attente de synchronisation.',
      one: '1 ligne est en attente de synchronisation.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllRefused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes ont été refusées.',
      one: '1 ligne a été refusée.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllRetry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes n\'ont pas été marquées ; réessayez-les.',
      one: '1 ligne n\'a pas été marquée ; réessayez.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipClosed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes verrouillées sont exclues.',
      one: '1 ligne verrouillée est exclue.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipEdited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count lignes avec des modifications non enregistrées sont exclues.',
      one: '1 ligne avec des modifications non enregistrées est exclue.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipRetired(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilotes retirés sont exclus.',
      one: '1 pilote retiré est exclu.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes avec un examen ouvert sont exclues.',
      one: '1 ligne avec un examen ouvert est exclue.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes déjà en attente de synchronisation sont exclues.',
      one: '1 ligne déjà en attente de synchronisation est exclue.',
    );
    return '$_temp0';
  }

  @override
  String get scoreMarkOfficial => 'Marquer officiel';

  @override
  String get scoreMarkOfficialChanged =>
      'Non marqué officiel : la saisie du pilote ou le score a changé depuis que vous avez ouvert cette ligne. Vérifiez les valeurs affichées et marquez-la à nouveau comme officielle.';

  @override
  String get scoreMarkOfficialClosed =>
      'La saisie est fermée pour cette ligne.';

  @override
  String get scoreMarkOfficialEdited =>
      'Enregistrez ou annulez d\'abord vos modifications.';

  @override
  String scoreMarkOfficialFailed(String message) {
    return 'Non marqué officiel. $message';
  }

  @override
  String get scoreMarkOfficialMarking => 'Marquage…';

  @override
  String scoreMarkOfficialQueued(String pilot) {
    return 'Le marquage officiel de $pilot est en file d\'attente et sera examiné lorsque cet appareil se synchronisera.';
  }

  @override
  String get scoreMarkOfficialRefresh => 'Actualiser';

  @override
  String scoreMarkOfficialRefused(String message) {
    return 'Non marqué officiel : $message';
  }

  @override
  String get scoreMarkOfficialRefusedNoReason =>
      'Non marqué officiel : le serveur l\'a refusé.';

  @override
  String get scoreMarkOfficialReloadFailed =>
      'Non marqué officiel : la saisie du pilote ou le score a changé, et les valeurs plus récentes n\'ont pas pu être lues. Actualisez pour les voir.';

  @override
  String get scoreMarkOfficialRetry => 'Réessayer';

  @override
  String scoreMarkOfficialTooltip(String pilot) {
    return 'Accepter la saisie de $pilot comme score officiel.';
  }

  @override
  String get scoreMarkOfficialTryAgain =>
      'Non marqué officiel. Le serveur est occupé ou inaccessible. Rien n\'a été modifié ; réessayez.';

  @override
  String get scoreMarkOfficialWaiting =>
      'En file d\'attente ; le service le décidera lorsque cet appareil se synchronisera.';

  @override
  String scoreMoreTooltip(String pilot) {
    return 'Plus pour $pilot';
  }

  @override
  String get scoreMotorRestart => 'Redémarrage moteur';

  @override
  String get scoreMotorRestartNonDroppable =>
      'Score 0, et le zéro ne peut pas être annulé.';

  @override
  String get scoreMotorRestartZero => 'Score 0.';

  @override
  String get scoreNoAltitude => 'Pas d\'altitude enregistrée';

  @override
  String get scoreNoAltitudeNote => 'Score 0.';

  @override
  String get scoreNoApiClient => 'Aucun client API n\'est disponible.';

  @override
  String get scoreNoAttempts => 'Score nul, aucun essai';

  @override
  String get scoreNoLandingBonus => 'Pas de bonus d\'atterrissage';

  @override
  String get scoreNoLandingBonusNote =>
      'Le règlement n\'accorde pas de bonus à cet atterrissage. Le temps de vol compte.';

  @override
  String get scoreNoLandingTable => 'Aucun tableau d\'atterrissage';

  @override
  String get scoreNoLandingTableBand =>
      'La compétition n\'a pas de tableau d\'atterrissage. Choisissez-en un sur la page Configuration.';

  @override
  String get scoreNoMatrixBody =>
      'Tracez d\'abord la matrice. Puis les scores peuvent être saisis ici.';

  @override
  String get scoreNoMatrixTitle =>
      'Cette compétition n\'a pas encore de matrice.';

  @override
  String get scoreNoPilotsBody =>
      'Chaque pilote assigné ici est absent ou retiré.';

  @override
  String get scoreNoPilotsTitle => 'Aucun pilote dans ce groupe.';

  @override
  String get scoreNoTaskAction => 'Choisir une tâche sur la page Matrice';

  @override
  String get scoreNoTaskBody =>
      'La tâche détermine quels essais sont saisis et comment ils comptent, ce tour ne peut donc pas encore recevoir de scores. Les pilotes sont listés ci-dessous, fermés à la saisie.';

  @override
  String scoreNoTaskRow(int round) {
    return 'Fermé à la saisie tant que le tour $round n\'a pas de tâche';
  }

  @override
  String scoreNoTaskTitle(int round) {
    return 'Le tour $round n\'a pas de tâche';
  }

  @override
  String get scoreNoTeam => 'Aucune équipe';

  @override
  String scoreNotCountedSemantic(String score) {
    return '$score, ne compte pas pour le tour';
  }

  @override
  String get scoreNotSavedNote => 'non enregistré';

  @override
  String get scoreOffLateLanding =>
      'Désactivé tant que « Atterrissage tardif » est actif';

  @override
  String get scoreOffLimiterInvalid =>
      'Désactivé tant que « Limiteur de lancement non valide » est actif';

  @override
  String get scoreOffOverThirty =>
      'Désactivé tant que « Plus de 30 secondes de retard » est actif';

  @override
  String get scoreOpenForEntry => 'Ouvert à la saisie';

  @override
  String get scoreOpenMatrix => 'Ouvrir la matrice';

  @override
  String get scoreOutOfBounds => 'Hors limites';

  @override
  String get scoreOutOfBoundsNote =>
      'Atterri à plus de 75 m du repère. Score 0.';

  @override
  String get scoreOutOfBoundsZoneNote =>
      'Atterri hors de la zone d\'atterrissage fixée par le directeur du concours. Score : 0.';

  @override
  String get scoreOverThirty => 'Plus de 30 secondes de retard';

  @override
  String get scoreOverThirtyNote =>
      'Atterri plus de 30 secondes après la fin du temps de travail. Score : 0.';

  @override
  String get scoreOverflight => 'Survol > 1 min';

  @override
  String get scoreOverflightHint =>
      'Le temps dépasse l\'heure cible de plus d\'une minute. Si le vol a dépassé de tant, marquez-le comme survol, ce qui vaut 0.';

  @override
  String get scoreOverflightNote =>
      'Plus d\'une minute après l\'heure cible. Score : 0.';

  @override
  String get scorePenaltiesLabel => 'Pénalités';

  @override
  String scorePenaltyCumulativeApplied(String count) {
    return 'Appliqué : $count points du total de la compétition.';
  }

  @override
  String get scorePenaltyCumulativeContestTotal => 'total de la compétition';

  @override
  String get scorePenaltyCumulativeHelp1 => 'Déduit du ';

  @override
  String get scorePenaltyCumulativeHelp2 => '. ';

  @override
  String get scorePenaltyCumulativeHelp3 =>
      ', et compte toujours si ce vol est refait.';

  @override
  String get scorePenaltyCumulativeInvalid =>
      'Un nombre entier de points, 0 ou plus.';

  @override
  String get scorePenaltyCumulativeNeverDropped => 'Jamais annulé';

  @override
  String get scorePenaltyCumulativeNone => 'Aucune pénalité cumulative.';

  @override
  String get scorePenaltyCumulativeOnly =>
      'Déduite du score final. Conservée si ce tour est éliminé. Cette discipline n\'a pas de pénalité de vol.';

  @override
  String get scorePenaltyCumulativeRemoved =>
      'Supprimée. La suppression est enregistrée comme une correction officielle.';

  @override
  String get scorePenaltyFlightDropped => 'Annulé';

  @override
  String get scorePenaltyFlightHelp1 => 'Déduit de ';

  @override
  String get scorePenaltyFlightHelp2 => ' (jamais en dessous de 0). ';

  @override
  String get scorePenaltyFlightHelp3 => ' si cette manche est annulée.';

  @override
  String get scorePenaltyFlightThisFlight => 'ce vol';

  @override
  String get scorePenaltyGuidance =>
      'Guide des pénalités (référence uniquement)';

  @override
  String get scorePenaltyGuideLastLaunch =>
      'Atterrissage après la fenêtre du dernier lancement de la tâche C';

  @override
  String get scorePenaltyGuideNote =>
      'Seule la pénalité de sécurité la plus élevée compte pour un essai. Toucher le sol dans une zone de sécurité n\'est pas un zéro : l\'essai conserve son temps.';

  @override
  String get scorePenaltyGuideObject =>
      'Un modèle touche un objet ou le sol à l\'intérieur d\'une zone de sécurité';

  @override
  String get scorePenaltyGuideOutside =>
      'Un modèle en vol touche une personne, autre que son pilote, à l\'extérieur d\'une zone de sécurité';

  @override
  String get scorePenaltyGuidePerson =>
      'Un modèle en vol touche une personne à l\'intérieur d\'une zone de sécurité';

  @override
  String get scorePenaltyGuideRetrieve =>
      'Lancement hors du terrain pendant la récupération d\'un modèle';

  @override
  String get scorePenaltyGuideTime =>
      'Vol en dehors du temps d\'essai, du temps de travail ou de la fenêtre d\'atterrissage';

  @override
  String get scorePenaltyNone => 'Aucune';

  @override
  String get scorePenaltyRemoveBody =>
      'La suppression est une correction officielle du score. Saisissez la raison pour l\'enregistrer.';

  @override
  String get scorePenaltyRemoveButton => 'Supprimer la pénalité';

  @override
  String get scorePenaltyRemoveReason => 'Raison de la correction';

  @override
  String scorePenaltyRemoveTitleMany(int count) {
    return 'Supprimer les pénalités de $count ?';
  }

  @override
  String scorePenaltyRemoveTitleOne(String pilot) {
    return 'Supprimer la pénalité de $pilot ?';
  }

  @override
  String get scorePenaltyRemoved => 'Supprimée';

  @override
  String get scorePickerCanChange => 'la tâche peut encore changer';

  @override
  String get scorePickerGoTo => 'Aller à…';

  @override
  String get scorePickerNoTask => 'Aucune tâche';

  @override
  String get scorePickerNoTaskNote =>
      'Aucune tâche définie : ne peut pas recevoir de scores';

  @override
  String get scorePilotEntryChip => 'Saisie pilote';

  @override
  String get scorePilotEntryTooltip => 'Saisi par un pilote ou un assistant.';

  @override
  String scorePilotNo(int number) {
    return 'N° $number';
  }

  @override
  String scorePointsNote(String points) {
    return '$points pts';
  }

  @override
  String get scorePreviewTooltip =>
      'Aperçu. Enregistré lorsque vous enregistrez la ligne.';

  @override
  String scoreRawFrom(String sum) {
    return 'de $sum';
  }

  @override
  String get scoreRawLabel => 'Score brut';

  @override
  String get scoreReFlightDetailsMenu => 'Détails du vol de reprise';

  @override
  String get scoreReFlightGranted => 'Re-vol autorisé au pilote';

  @override
  String scoreReenterForTask(String task) {
    return 'Saisir à nouveau pour la tâche $task';
  }

  @override
  String get scoreRefresh => 'Actualiser';

  @override
  String scoreReinstateBody(String pilot, int round) {
    return '$pilot volera à nouveau à partir de la manche $round. Ses vols non notés compteront à nouveau comme manquants.';
  }

  @override
  String get scoreReinstateButton => 'Réintégrer le pilote';

  @override
  String scoreReinstateMenu(int round) {
    return 'Réintégrer le pilote (retiré de la manche $round)';
  }

  @override
  String scoreReinstateTitle(String pilot) {
    return 'Réintégrer $pilot ?';
  }

  @override
  String scoreReinstated(String pilot) {
    return '$pilot réintégré.';
  }

  @override
  String scoreRetireAnyway(int round) {
    return 'Retirer quand même à partir du tour $round';
  }

  @override
  String scoreRetireBody(String pilot, int round) {
    return '$pilot est retiré à partir de la manche $round. Ses vols non notés à partir de là ne sont pas manquants, et la saisie des scores est fermée pour lui.';
  }

  @override
  String get scoreRetireButton => 'Retirer le pilote';

  @override
  String scoreRetireChoiceHeading(int round) {
    return 'Retrait à partir du tour $round :';
  }

  @override
  String scoreRetireInstead(int round) {
    return 'Retirer plutôt à partir du tour $round';
  }

  @override
  String scoreRetireKeptScores(int count, int round) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count scores déjà saisis à partir de la manche $round restent et comptent toujours.',
      one:
          '1 score déjà saisi à partir de la manche $round reste et compte toujours.',
    );
    return '$_temp0';
  }

  @override
  String get scoreRetireMenu => 'Retirer le pilote à partir de cette manche';

  @override
  String get scoreRetireNoChanges => 'Aucun changement de nombre de manches.';

  @override
  String scoreRetireStranded(String pilot, int round) {
    return '$pilot a déjà des saisies à partir du tour $round et serait donc retiré avant elles :';
  }

  @override
  String scoreRetireStrandedEntry(int round, int group, String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'waiting': 'en attente de votre décision',
      'other': 'officiel',
    });
    return 'Tour $round, groupe $group : $_temp0';
  }

  @override
  String scoreRetireStrandedHint(int round) {
    return 'Un retrait à partir du tour $round conserve toutes les saisies des tours que le pilote a volés.';
  }

  @override
  String scoreRetireTitle(String pilot) {
    return 'Retirer $pilot ?';
  }

  @override
  String scoreRetiredFromRound(String pilot, int round) {
    return '$pilot retiré de la manche $round.';
  }

  @override
  String scoreRetiredNote(int round) {
    return 'Retiré de la manche $round';
  }

  @override
  String get scoreRevert => 'Annuler';

  @override
  String get scoreReviewChip => 'Examen';

  @override
  String get scoreReviewChipLocked => 'Examen · verrouillé';

  @override
  String get scoreRoundInProgress => 'Manche en cours';

  @override
  String get scoreRoundNotFlown => 'Manche non volée';

  @override
  String get scoreRoundScored => 'Manche notée';

  @override
  String scoreRowNotCounted(String pilot) {
    return '$pilot : ce vol ne compte pas pour le tour';
  }

  @override
  String scoreSaveAllZeroBody(int count, String pilots) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ces $count lignes seront enregistrées comme des zéros : $pilots.',
      one: 'Cette ligne sera enregistrée comme un zéro : $pilots.',
    );
    return '$_temp0';
  }

  @override
  String get scoreSaveAllZeroCancel => 'Retour';

  @override
  String get scoreSaveAllZeroConfirm => 'Confirmer et enregistrer';

  @override
  String get scoreSaveAllZeroTitle => 'Confirmer les scores nuls';

  @override
  String get scoreSaveKeepMine => 'Garder la mienne';

  @override
  String get scoreSaveNeedsZeroConfirm =>
      'Confirmez le zéro ci-dessus pour activer Enregistrer la ligne.';

  @override
  String scoreSaveNotSaved(String message) {
    return 'Non enregistré. $message Vos valeurs sont conservées.';
  }

  @override
  String get scoreSaveNothingEntered => 'rien saisi';

  @override
  String get scoreSaveRefresh => 'Actualiser';

  @override
  String scoreSaveRefused(String reason) {
    return 'Refusé : $reason. Vos valeurs sont conservées.';
  }

  @override
  String get scoreSaveRefusedNoReason => 'la saisie n\'a pas été acceptée';

  @override
  String get scoreSaveRetry => 'Réessayer';

  @override
  String get scoreSaveRow => 'Enregistrer la ligne';

  @override
  String scoreSaveStaleText(String mine, String newer) {
    return 'Cette ligne a changé depuis que vous l\'avez ouverte. La vôtre : $mine. Plus récente : $newer.';
  }

  @override
  String get scoreSaveTakeNewer => 'Prendre le plus récent';

  @override
  String scoreSavedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'lignes',
      one: 'ligne',
    );
    return 'Enregistré $count $_temp0.';
  }

  @override
  String get scoreSaving => 'Enregistrement…';

  @override
  String scoreSavingRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enregistrement de $count lignes…',
      one: 'Enregistrement de 1 ligne…',
    );
    return '$_temp0';
  }

  @override
  String get scoreSemAcceptedAuto => 'accepté automatiquement';

  @override
  String get scoreSemLocked => 'verrouillé';

  @override
  String get scoreSemNotEntered => 'non saisi';

  @override
  String get scoreSemOfficial => 'officiel';

  @override
  String get scoreSemRetired => 'retiré';

  @override
  String get scoreSemSubmitted => 'soumis par un participant';

  @override
  String get scoreSemUnsaved => 'modifications non enregistrées';

  @override
  String get scoreStaleAnyOrder =>
      'Les temps sont comparés du plus long au plus court, car cette tâche les prend dans n\'importe quel ordre.';

  @override
  String get scoreStaleAttempt => 'Essai';

  @override
  String scoreStaleDiffers(String value) {
    return '$value · différent';
  }

  @override
  String get scoreStaleKeep => 'Garder les miens et enregistrer';

  @override
  String get scoreStalePenalty => 'Pénalité cumulative';

  @override
  String get scoreStaleTake => 'Utiliser les essais enregistrés';

  @override
  String get scoreStaleTheirs => 'Enregistré sur l\'autre appareil';

  @override
  String scoreStaleTime(int number) {
    return 'Temps $number';
  }

  @override
  String get scoreStaleTitle =>
      'Cette ligne a été enregistrée sur un autre appareil pendant que vous saisissiez.';

  @override
  String get scoreStaleYours => 'Les vôtres (non enregistré)';

  @override
  String get scoreStatusLocked => 'Verrouillé';

  @override
  String get scoreStatusNotEntered => 'Non saisi';

  @override
  String get scoreStatusOfficial => 'Officiel';

  @override
  String get scoreStatusRetired => 'Retiré';

  @override
  String get scoreStatusSubmitted => 'Soumis';

  @override
  String get scoreStatusUnsaved => 'Non enregistré';

  @override
  String get scoreSumAttempt => 'Essai';

  @override
  String get scoreSumCounts => 'Retenu';

  @override
  String scoreSumLimited(String time, int count) {
    return 'Limité au temps de travail moins 1 s par essai comptant : $time − $count s';
  }

  @override
  String scoreSumMatched(String time) {
    return '$time (associé)';
  }

  @override
  String get scoreSumMost => 'Maximum';

  @override
  String get scoreSumNotFlown => 'Non volé';

  @override
  String scoreSumPoints(String points) {
    return '$points points';
  }

  @override
  String get scoreSumRaw => 'Score brut';

  @override
  String scoreSumTarget(String time) {
    return '$time (cible)';
  }

  @override
  String get scoreSumTitlePreview => 'Calcul du score · aperçu, non enregistré';

  @override
  String get scoreSumTitleSaved => 'Calcul du score · enregistré';

  @override
  String get scoreSumTotal => 'Total retenu';

  @override
  String get scoreSumTyped => 'Tel que saisi';

  @override
  String get scoreSumZero => '0 (score nul)';

  @override
  String get scoreTaskChange => 'Modifier la tâche sur la page Matrice';

  @override
  String scoreTaskChanged(int round, String now, String was) {
    return 'La tâche du tour $round a changé sur un autre appareil : maintenant la tâche $now (c\'était la tâche $was).';
  }

  @override
  String get scoreTaskChangedCleared =>
      'Ces temps non enregistrés ont été saisis pour l\'ancienne tâche et ont été effacés. Saisissez-les à nouveau à partir des fiches :';

  @override
  String scoreTaskChangedEnter(String pilot) {
    return 'Saisir les temps de $pilot';
  }

  @override
  String scoreTaskChangedFromNone(int round, String now) {
    return 'Le tour $round a maintenant une tâche : la tâche $now.';
  }

  @override
  String scoreTaskChangedRow(String pilot, String times) {
    return '$pilot : $times';
  }

  @override
  String scoreTaskChangedToNone(int round, String was) {
    return 'La tâche du tour $round a été supprimée sur un autre appareil (c\'était la tâche $was). Il ne peut pas recevoir de scores tant qu\'une tâche n\'est pas choisie.';
  }

  @override
  String scoreTaskEnterAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saisir les $count essais, dans l\'ordre de vol',
      one: 'Saisir l\'essai',
    );
    return '$_temp0';
  }

  @override
  String scoreTaskEnterLast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saisir les $count derniers essais, dans l\'ordre de vol',
      one: 'Saisir le dernier essai',
    );
    return '$_temp0';
  }

  @override
  String scoreTaskEnterLongest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Saisir les $count essais les plus longs, dans n\'importe quel ordre',
      one: 'Saisir l\'essai le plus long',
    );
    return '$_temp0';
  }

  @override
  String get scoreTaskEnterOnly => 'Saisir l\'essai unique';

  @override
  String get scoreTaskEnterTargets =>
      'Saisir un temps crédité pour chaque cible atteinte';

  @override
  String scoreTaskEyebrow(int round, String task) {
    return 'Tâche du tour $round · Tâche $task';
  }

  @override
  String get scoreTaskFixed => 'Fixe : ce tour a des scores';

  @override
  String get scoreTaskLongest => 'Temps le plus long accepté';

  @override
  String get scoreTaskMost => 'Maximum par essai';

  @override
  String scoreTaskMostRising(String first, String last) {
    return '$first croissant jusqu\'à $last';
  }

  @override
  String get scoreTaskMostTarget => 'La cible';

  @override
  String get scoreTaskPokerHint =>
      'Saisissez le temps crédité : la cible que le pilote a annoncée et atteinte, pas le temps de vol. Pour un appel final de « fin du temps de travail », saisissez le temps de vol jusqu\'à la fin. Une cible non atteinte reste vide ; 0 n\'est pas accepté.';

  @override
  String get scoreTaskTotal => 'Total';

  @override
  String scoreTaskTotalLimit(String time) {
    return 'au plus $time − 1 s par essai comptant';
  }

  @override
  String get scoreTaskTotalNone => 'aucune limite';

  @override
  String get scoreTaskWorking => 'Temps de travail';

  @override
  String get scoreTaskWorkingNone =>
      'Aucun · chaque lancement a sa propre fenêtre';

  @override
  String get scoreTimeLabel => 'Temps de vol (m:ss)';

  @override
  String get scoreToolbarFirstGroup => 'Premier groupe';

  @override
  String get scoreToolbarFirstRound => 'Première manche';

  @override
  String scoreToolbarGroupChoice(String letter) {
    return 'Groupe $letter';
  }

  @override
  String get scoreToolbarGroupHistory => 'Historique du groupe';

  @override
  String scoreToolbarGroupTitle(String letter, int count) {
    return 'Groupe $letter sur $count';
  }

  @override
  String scoreToolbarGroups(int count) {
    return '$count groupes';
  }

  @override
  String get scoreToolbarLastGroup => 'Dernier groupe';

  @override
  String get scoreToolbarLastRound => 'Dernière manche';

  @override
  String get scoreToolbarLock => 'Verrouiller…';

  @override
  String get scoreToolbarLockHint =>
      'Le verrouillage n\'est pas encore disponible dans cette version.';

  @override
  String get scoreToolbarMoreTooltip => 'Plus d\'actions de groupe';

  @override
  String get scoreToolbarNextGroup => 'Groupe suivant';

  @override
  String get scoreToolbarNextRound => 'Manche suivante';

  @override
  String scoreToolbarPilots(int count) {
    return '$count pilotes';
  }

  @override
  String get scoreToolbarPrevGroup => 'Groupe précédent';

  @override
  String get scoreToolbarPrevRound => 'Manche précédente';

  @override
  String scoreToolbarRoundChoice(int ordinal) {
    return 'Manche $ordinal';
  }

  @override
  String scoreToolbarRoundTitle(int current, int total) {
    return 'Manche $current sur $total';
  }

  @override
  String get scoreToolbarSave => 'Enregistrer';

  @override
  String scoreToolbarSaveRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'lignes',
      one: 'ligne',
    );
    return 'Enregistrer $count $_temp0';
  }

  @override
  String get scoreToolbarScoreCheck => 'Vérification des scores';

  @override
  String get scoreToolbarShowFocusOrder => 'Afficher l\'ordre du clavier';

  @override
  String get scoreTurnOnNoAltitude => 'Activer Pas d\'altitude enregistrée';

  @override
  String get scoreTurnOnOverflight => 'Activer « Survol > 1 min »';

  @override
  String scoreUnlockBodyGroup(int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other:
          'Supprime le verrouillage propre de ce groupe sur ses $scores scores.',
      one: 'Supprime le verrouillage propre de ce groupe sur son 1 score.',
    );
    return '$_temp0 Les scores verrouillés séparément restent verrouillés, et la saisie dépend toujours de la manche et du concours.';
  }

  @override
  String scoreUnlockBodyRound(int groups, int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups groupes',
      one: '1 groupe',
    );
    String _temp1 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores scores',
      one: '1 score',
    );
    return 'Supprime le verrouillage de cette manche sur $_temp0 et $_temp1. Les groupes et scores verrouillés séparément restent verrouillés, et la saisie dépend toujours du concours.';
  }

  @override
  String scoreUnlockBodyScore(int round, String group) {
    return 'Supprime le verrouillage propre de ce score dans la manche $round, groupe $group. La saisie dépend aussi du groupe, de la manche et du concours : si l’un est verrouillé ou si le concours est terminé, la saisie reste fermée.';
  }

  @override
  String get scoreUnlockConfirm => 'Déverrouiller';

  @override
  String get scoreUnlockDoneGroup => 'Groupe déverrouillé.';

  @override
  String get scoreUnlockDoneRound => 'Manche déverrouillée.';

  @override
  String get scoreUnlockDoneScore => 'Score déverrouillé.';

  @override
  String get scoreUnlockMenuGroup => 'Déverrouiller le groupe';

  @override
  String get scoreUnlockMenuRound => 'Déverrouiller la manche';

  @override
  String get scoreUnlockMenuScore => 'Déverrouiller le score';

  @override
  String scoreUnlockTitleGroup(String group, int round) {
    return 'Déverrouiller le groupe $group de la manche $round ?';
  }

  @override
  String scoreUnlockTitleRound(int round) {
    return 'Déverrouiller la manche $round ?';
  }

  @override
  String scoreUnlockTitleScore(String pilot) {
    return 'Déverrouiller le score de $pilot ?';
  }

  @override
  String get scoreUnsavedActionClose => 'fermer l\'application';

  @override
  String get scoreUnsavedActionLeave => 'quitter ce groupe';

  @override
  String scoreUnsavedBody(int count, String action) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count lignes ont des scores non enregistrés. Voulez-vous les enregistrer avant de $action ?',
      one:
          '1 ligne a des scores non enregistrés. Voulez-vous les enregistrer avant de $action ?',
    );
    return '$_temp0';
  }

  @override
  String get scoreUnsavedCloseTitle => 'Fermer RC Soar Score ?';

  @override
  String get scoreUnsavedDiscard => 'Supprimer';

  @override
  String scoreUnsavedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes non enregistrées',
      one: '1 ligne non enregistrée',
    );
    return '$_temp0';
  }

  @override
  String get scoreUnsavedStay => 'Rester';

  @override
  String get scoreUnsavedTitle => 'Scores non enregistrés';

  @override
  String get scoreZeroConfirmed =>
      'Zéro confirmé. Enregistrez la ligne pour le noter.';

  @override
  String get scoreZeroHeight =>
      '0 m n\'est pas une hauteur de lancement. L\'enregistrer comme Pas d\'altitude enregistrée donne un score de 0.';

  @override
  String get scoreZeroLimiterInvalid =>
      'Score 0 : limiteur de lancement non valide';

  @override
  String get scoreZeroOverThirty => 'Score 0 : plus de 30 secondes de retard';

  @override
  String get scoreZeroStatusConfirmed => 'Score 0 · confirmé';

  @override
  String get scoreZeroStatusCredited => 'Score 0 · aucun temps crédité';

  @override
  String get scoreZeroWhy =>
      'L\'enregistrement donne un score de 0 pour ce pilote.';

  @override
  String get scoreZeroWhyBlank =>
      'Rien n\'est saisi. L\'enregistrement note Vol nul, un zéro.';

  @override
  String get scoreZeroWhyLandingNoTime =>
      'L\'atterrissage obtient un score de 0 sans temps de vol. Saisissez l\'heure, ou confirmez le zéro.';

  @override
  String get scoreZeroWhyLateNoTime =>
      'Un atterrissage tardif obtient un score de 0 sans heure de vol. Saisissez l\'heure, ou confirmez le zéro.';

  @override
  String get scoreZeroWhyNoBonusNoTime =>
      '« Pas de bonus d\'atterrissage » donne un score de 0 sans temps de vol. Saisissez le temps ou confirmez le zéro.';

  @override
  String get scoresBecomeOfficialEndOfGroup => 'À la fin du groupe de vols';

  @override
  String get scoresBecomeOfficialEndOfGroupHelp =>
      'Lorsque tous les scores d\'un groupe de vols ont été soumis, la compétition les accepte.';

  @override
  String get scoresBecomeOfficialEndOfRound => 'À la fin de la manche';

  @override
  String get scoresBecomeOfficialEndOfRoundHelp =>
      'Lorsque tous les scores d\'une manche ont été soumis, la compétition les accepte. C\'est le paramètre par défaut pour une nouvelle compétition.';

  @override
  String get scoresBecomeOfficialHelp =>
      'Les scores soumis sont provisoires jusqu\'à ce qu\'ils deviennent officiels. Cela ne change pas lorsque les résultats sont publiés.';

  @override
  String get scoresBecomeOfficialLabel => 'Les scores deviennent officiels';

  @override
  String get scoresBecomeOfficialManual => 'Manuellement';

  @override
  String get scoresBecomeOfficialManualHelp =>
      'Seul vous pouvez rendre les scores officiels, un pilote ou un groupe à la fois.';

  @override
  String scoringEnteredOfficialCount(int entered, int total, int official) {
    return '$entered sur $total saisis · $official officiels';
  }

  @override
  String get searchAlready => 'Déjà dans cette compétition';

  @override
  String get searchClear => 'Effacer la recherche';

  @override
  String get searchDirectoryFailed =>
      'Impossible de rechercher dans l\'annuaire. Réessayez.';

  @override
  String searchDirectoryId(String id) {
    return 'ID $id';
  }

  @override
  String get searchDirectoryLookup =>
      'Rechercher dans l\'annuaire par e-mail exact, numéro FAI ou identifiant national';

  @override
  String searchDirectoryNone(String text) {
    return 'Aucune personne listée ne correspond exactement à « $text ».';
  }

  @override
  String get searchDirectoryOffline =>
      'L\'annuaire ne peut être consulté qu\'en ligne';

  @override
  String get searchDirectoryRateLimited =>
      'Trop de recherches dans l\'annuaire pour le moment. Attendez quelques minutes et réessayez.';

  @override
  String searchDirectoryResults(String text) {
    return 'Résultats de l\'annuaire pour « $text »';
  }

  @override
  String searchDirectorySharedId(String id) {
    return 'Partage l\'ID $id avec un autre pilote';
  }

  @override
  String searchEmailPrefix(String status) {
    return 'E-mail : $status';
  }

  @override
  String get searchHeaderProfiles => 'Ajouter depuis les profils enregistrés';

  @override
  String get searchHeaderRemote => 'Ajouter depuis l\'annuaire et vos profils';

  @override
  String get searchHint =>
      'Saisissez un nom ou un e-mail pour rechercher ou filtrer';

  @override
  String get searchLoading => 'Chargement des profils…';

  @override
  String get searchNoClub => 'Aucun club';

  @override
  String get searchOffline =>
      'Hors ligne : recherche uniquement dans vos profils';

  @override
  String get searchOnline =>
      'En ligne : trouve également les pilotes listés par e-mail exact, numéro FAI ou identifiant national';

  @override
  String get searchProfiles => 'Recherche dans vos profils de participants';

  @override
  String get searchRemote => 'Annuaire';

  @override
  String get searchYourProfiles => 'Vos profils';

  @override
  String get sheetClubHelp =>
      'Désactivé par défaut. Masqué : sa largeur est attribuée aux cellules de saisie.';

  @override
  String sheetColumnsContinue(int across, int more) {
    String _temp0 = intl.Intl.pluralLogic(
      more,
      locale: localeName,
      other: 'pages',
      one: 'page',
    );
    String _temp1 = intl.Intl.pluralLogic(
      more,
      locale: localeName,
      other: 's',
      one: '',
    );
    return 'Les colonnes nécessitent plus que les $across mm de largeur de cette page : elles continuent sur $more $_temp0 supplémentaire$_temp1 pour les mêmes lignes.';
  }

  @override
  String get sheetContinued => ' (Suite)';

  @override
  String get sheetIncludeRetiredHelp =>
      'Les pilotes retraités restent dans chaque manche, marqués (R).';

  @override
  String get sheetPrefillOff =>
      'Imprime les scores déjà saisis, afin que la feuille puisse être vérifiée à leur égard.';

  @override
  String get sheetPrefillOn =>
      'Imprime les scores déjà saisis. * marque les valeurs non encore officielles.';

  @override
  String sheetRetiredLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' sont',
      one: ' est',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 's',
      one: '',
    );
    return '$count pilote$_temp0 exclu$_temp1 des manches après leur retraite.';
  }

  @override
  String sheetTableBlank(String label) {
    return '$label. Les cellules de score sont vides pour que les officiels puissent les remplir.';
  }

  @override
  String sheetTablePrefilled(String label) {
    return '$label. Les scores déjà saisis sont imprimés dans les cellules de score ; les autres cellules de score sont vides pour que les officiels puissent les remplir.';
  }

  @override
  String sheetTargetTime(String time) {
    return 'Temps cible $time';
  }

  @override
  String get sheetValidated => 'Validé';

  @override
  String get sheetValidatedHelp =>
      'Un espace vide pour les initiales ou les notes des officiels.';

  @override
  String sheetWorkingTime(String time) {
    return 'Temps de travail $time';
  }

  @override
  String sheetWritingCells(int writing, int across) {
    return 'Cellules de saisie $writing mm sur $across mm de largeur de page';
  }

  @override
  String get shellAccountMenu => 'Menu du compte';

  @override
  String get shellAccountSettingsAndSignIn => 'Paramètres et connexion';

  @override
  String shellAccountTooltip(String name) {
    return 'Compte : $name';
  }

  @override
  String get shellAddParticipant => 'Ajouter un participant';

  @override
  String get shellAdminLocked => 'Verrouillé';

  @override
  String get shellAdminUnlocked => 'Déverrouillé';

  @override
  String get shellCollapseNav => 'Replier la navigation';

  @override
  String get shellContestFallback => 'Compétition';

  @override
  String get shellCrumbEdit => 'Modifier';

  @override
  String get shellCrumbNew => 'Nouveau';

  @override
  String get shellCrumbNewContest => 'Nouvelle compétition';

  @override
  String get shellCrumbReFlight => 'Re-vol';

  @override
  String get shellExpandNav => 'Déplier la navigation';

  @override
  String get shellNavAccountSync => 'Synchronisation du compte';

  @override
  String get shellNavActivity => 'Activité';

  @override
  String get shellNavConfiguration => 'Configuration';

  @override
  String get shellNavContests => 'Compétitions';

  @override
  String get shellNavLandings => 'Atterrissages';

  @override
  String get shellNavMatrix => 'Matrice';

  @override
  String get shellNavParticipants => 'Participants';

  @override
  String get shellNavPublication => 'Publication';

  @override
  String get shellNavReports => 'Rapports';

  @override
  String get shellNavRoles => 'Rôles';

  @override
  String get shellNavScoring => 'Notation';

  @override
  String get shellNavSettings => 'Paramètres';

  @override
  String get shellNavSync => 'Synchronisation';

  @override
  String get shellNavWorkspace => 'Espace de travail';

  @override
  String get shellNewLanding => 'Nouvel atterrissage';

  @override
  String get shellNewRole => 'Nouveau rôle';

  @override
  String get shellNotBuiltDetail =>
      'Cette page n\'a pas encore été créée. Veuillez revenir bientôt.';

  @override
  String get shellRoundFinished => 'Terminé';

  @override
  String shellRoundGroupValue(int round, int total, String group) {
    return '$round sur $total, groupe $group';
  }

  @override
  String get shellRoundLabel => 'Manche';

  @override
  String get shellRoundNotStarted => 'Non commencé';

  @override
  String shellRoundSemantics(String label, String value) {
    return '$label : $value. Aller à la notation';
  }

  @override
  String shellRoundValue(int round, int total) {
    return '$round sur $total';
  }

  @override
  String get shellScoringClosed => 'Fermé';

  @override
  String get shellScoringOpen => 'Ouvert';

  @override
  String get shellSignIn => 'Se connecter';

  @override
  String get shellSignOut => 'Se déconnecter';

  @override
  String get shellSignedIn => 'Connecté';

  @override
  String get shellStatusAdministration => 'Administration';

  @override
  String get shellStatusLifecycle => 'Statut';

  @override
  String get shellStatusPanelLabel => 'Statut de la compétition';

  @override
  String get shellStatusScoring => 'Notation des participants';

  @override
  String shellStatusSemantics(String label, String value, String target) {
    String _temp0 = intl.Intl.selectLogic(target, {
      'lifecycle': 'Aller au contrôle de statut',
      'scoring': 'Aller au contrôle de notation des participants',
      'administration': 'Aller au contrôle d\'administration',
      'other': 'Aller au contrôle',
    });
    return '$label : $value. $_temp0';
  }

  @override
  String get standingsClaimantSemantic =>
      'score en tant que demandeur d\'un vol de remplacement';

  @override
  String get standingsColClass => 'Classe';

  @override
  String get standingsColLineSemantic => 'Ligne';

  @override
  String get standingsColNo => 'N°';

  @override
  String get standingsColNoSemantic => 'Numéro du pilote';

  @override
  String get standingsColPct => 'Pct';

  @override
  String get standingsColPctSemantic => 'Pourcentage du gagnant';

  @override
  String get standingsColPenalty => 'Pénalité';

  @override
  String get standingsColPilot => 'Pilote';

  @override
  String get standingsColRank => 'Rang';

  @override
  String get standingsColRaw => 'Brut';

  @override
  String get standingsColRawSemantic => 'Score brut';

  @override
  String get standingsColTeam => 'Équipe';

  @override
  String get standingsColTotal => 'Total';

  @override
  String standingsContinuePage(String text, int page) {
    return '$text continue sur la page $page';
  }

  @override
  String standingsContinuesPage(String text, int page) {
    return '$text continue sur la page $page';
  }

  @override
  String get standingsDetail => 'Détail';

  @override
  String get standingsDetailHeight => 'Hauteur';

  @override
  String get standingsDetailLanding => 'Atterrissage';

  @override
  String get standingsDetailTime => 'Temps';

  @override
  String standingsDroppedLabel(String score) {
    return 'Manche abandonnée, $score';
  }

  @override
  String get standingsFilter => 'Filtre';

  @override
  String get standingsFlightDetails => 'Détails du vol';

  @override
  String get standingsFlightDetailsF3J =>
      'Ajoute le temps de vol et les points d\'atterrissage sous chaque score de manche.';

  @override
  String get standingsFlightDetailsF5J =>
      'Ajoute le temps de vol, les points d\'atterrissage et la hauteur de lancement sous chaque score de manche.';

  @override
  String get standingsFromRound => 'Depuis la manche';

  @override
  String get standingsImprovedSemantic =>
      'amélioré car le vol de remplacement a été comptabilisé';

  @override
  String standingsIndicator(int start, int end, String rounds) {
    return 'Pilotes $start à $end · $rounds';
  }

  @override
  String get standingsIndicatorPenalty => ' + Pénalité';

  @override
  String get standingsKeyClaimant =>
      '† = score en tant que demandeur d\'un vol de remplacement';

  @override
  String get standingsKeyDropped => '* = manche abandonnée (ombrée)';

  @override
  String get standingsKeyFlightDetails =>
      'Détails du vol : temps m:ss, points d\'atterrissage ; — = non enregistré';

  @override
  String get standingsKeyFlightDetailsHeight =>
      'Détails du vol : temps m:ss, points d\'atterrissage, hauteur de lancement ; — = non enregistré';

  @override
  String get standingsKeyHeading => 'Légende';

  @override
  String get standingsKeyImproved =>
      '‡ = score amélioré car le vol de remplacement a été comptabilisé';

  @override
  String get standingsKeyNoScore => '— = pas de score';

  @override
  String standingsKeyPartial(int round, String partial) {
    return 'M$round partiel : $partial';
  }

  @override
  String get standingsKeyPct => 'Pct = total en % du gagnant';

  @override
  String get standingsKeyPenalty =>
      'Pénalité : déduite du total, non abandonnée';

  @override
  String get standingsKeyRaw => 'Brut = total plus les manches abandonnées';

  @override
  String get standingsKeyRetired =>
      'R = retiré : compte pour 0, aucun vol attendu';

  @override
  String get standingsKeyRoundsNone => 'Aucune manche';

  @override
  String get standingsKeyRoundsPenalty => 'Pénalité';

  @override
  String standingsKeyRoundsRange(int from, int to) {
    return 'Manches $from à $to';
  }

  @override
  String get standingsKeyTied => 'Les pilotes à égalité partagent un rang';

  @override
  String get standingsNoRounds =>
      'Aucune manche ne peut être affichée pour le moment.';

  @override
  String get standingsNoScore => 'pas de score';

  @override
  String get standingsOptions => 'Options';

  @override
  String get standingsPenaltySub => 'Déduit du total ; non abandonné';

  @override
  String get standingsPercentage => 'Pourcentage du total';

  @override
  String get standingsPercentageHelp =>
      'Chaque total en pourcentage de celui du gagnant';

  @override
  String get standingsPilotClass => 'Classe du pilote';

  @override
  String get standingsPilotNumber => 'Numéro du pilote';

  @override
  String standingsProvHelpFull(int full) {
    return 'Seules les manches entièrement notées (1 à $full) sont officielles.';
  }

  @override
  String get standingsProvHelpNoFull =>
      'Aucune manche n\'est entièrement notée pour le moment.';

  @override
  String get standingsProvHelpNone =>
      'Affiche les manches jusqu\'à la dernière avec un score.';

  @override
  String standingsProvHelpPartial(int partial) {
    return 'La manche $partial est partiellement notée. Affiche les manches jusqu\'à la dernière avec un score.';
  }

  @override
  String get standingsProvisional => 'Provisoire';

  @override
  String standingsRangeText(int to) {
    return 'Le classement et le total sont ceux de la manche $to. Seules les manches avec des scores sont listées.';
  }

  @override
  String standingsRankCell(int place) {
    return 'Rang $place';
  }

  @override
  String get standingsRaw => 'Score brut';

  @override
  String get standingsRawHelp =>
      'Total plus les manches abandonnées. Ce n\'est pas le score de chaque manche.';

  @override
  String get standingsRetiredSemantic => 'retiré, compte pour 0';

  @override
  String get standingsReviewChip => 'Revue';

  @override
  String get standingsReviewChipSemantic => 'Écran uniquement. Revue ouverte.';

  @override
  String standingsRoundColumn(int round) {
    return 'M$round';
  }

  @override
  String standingsRoundColumnPartial(int round) {
    return 'M$round partiel';
  }

  @override
  String standingsRoundLabel(int round) {
    return 'Manche $round';
  }

  @override
  String standingsRoundLabelPartial(int round) {
    return 'Manche $round (partiellement notée)';
  }

  @override
  String standingsRoundSemantic(int round) {
    return 'Manche $round';
  }

  @override
  String get standingsScoreCell => 'Score';

  @override
  String standingsStatusMoreRounds(int count) {
    return '$count manches supplémentaires manquent de scores';
  }

  @override
  String get standingsStatusNotFinal =>
      'certains scores ne sont pas encore définitifs.';

  @override
  String get standingsStatusOpenScoring => 'Ouvrir la notation';

  @override
  String standingsStatusProvisionalHint(int round) {
    return ' Désactivez Provisoire pour imprimer les manches 1 à $round comme Officielles.';
  }

  @override
  String standingsStatusReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pilotes ont',
      one: 'pilote a',
    );
    return '$count $_temp0 un score en revue';
  }

  @override
  String standingsStatusRoundMissing(int round, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'scores manquants',
      one: 'score manquant',
    );
    return 'la manche $round a $count $_temp0';
  }

  @override
  String get standingsStatusStale =>
      'ces résultats ont été calculés avant la dernière modification des scores, de la configuration ou de la matrice.';

  @override
  String standingsTableSemantics(int page) {
    return 'Résultats généraux, page $page';
  }

  @override
  String get standingsTeam => 'Équipe';

  @override
  String get standingsToRound => 'Jusqu\'à la manche';

  @override
  String get startupInitializing => 'Initialisation du système...';

  @override
  String get startupSplashDescription =>
      'Prend effet au prochain démarrage de l\'application.';

  @override
  String get startupSplashHeading => 'Écran de démarrage';

  @override
  String get startupSplashSaveFailed =>
      'Le paramètre n\'a pas pu être enregistré. Il reste tel quel.';

  @override
  String get startupSplashSwitch => 'Afficher l\'écran de démarrage';

  @override
  String get startupStarting => 'Démarrage...';

  @override
  String get startupUpdating => 'Mise à jour du système...';

  @override
  String get storageDetailClose => 'OK';

  @override
  String storageDetailError(String error) {
    return 'Erreur : $error';
  }

  @override
  String storageDetailLastObserved(String time) {
    return 'Dernière observation : $time';
  }

  @override
  String get storageDetailNote =>
      'L\'endroit où cet appareil conserve les concours et les scores. S\'il est indisponible, les modifications ne peuvent pas être enregistrées.';

  @override
  String storageDetailStatus(String status) {
    return 'Statut : $status';
  }

  @override
  String get storageIndicatorName => 'Stockage local';

  @override
  String storageIndicatorTooltip(String name, String status) {
    return '$name : $status';
  }

  @override
  String get storageNeverObserved => 'Jamais';

  @override
  String get storageRetry => 'Réessayer maintenant';

  @override
  String get storageStatusAvailable => 'Disponible';

  @override
  String get storageStatusChecking => 'Vérification';

  @override
  String get storageStatusUnavailable => 'Indisponible';

  @override
  String get submissionConflictAcknowledge => 'Confirmer';

  @override
  String get submissionConflictAcknowledgeTooltip =>
      'Marquer comme examiné. L\'entrée reste conservée dans l\'historique.';

  @override
  String submissionConflictTheirs(String name, String time, String values) {
    return 'Saisi par $name · $time : $values';
  }

  @override
  String submissionConflictTheirsUnknown(String time, String values) {
    return 'Saisie du pilote ou de l\'assistant · $time : $values';
  }

  @override
  String submissionConflictWhere(String pilot, int round, String group) {
    return '$pilot · Manche $round, groupe $group';
  }

  @override
  String submissionConflictYours(String values) {
    return 'Votre score : $values';
  }

  @override
  String get submissionConflictsIntro =>
      'Un pilote ou un assistant a saisi pour ces vols un score différent du vôtre. Le vôtre prévaut. Confirmez chaque entrée une fois examinée ; elle reste conservée dans l\'historique.';

  @override
  String get submissionConflictsLoadFailed =>
      'Les conflits de saisies n\'ont pas pu être lus.';

  @override
  String submissionConflictsTitle(int count) {
    return 'Conflits de saisies ($count)';
  }

  @override
  String get syncBack => 'Retour';

  @override
  String get syncChecking => 'Vérification…';

  @override
  String get syncConflictsLoading => 'Chargement…';

  @override
  String get syncConflictsNone => 'Aucun. Rien n\'attend votre décision.';

  @override
  String get syncConflictsToDecide => 'Conflits à trancher';

  @override
  String get syncDecideLater => 'Décider plus tard';

  @override
  String syncDecisionFailed(String problem) {
    return 'Décision envoyée. La synchronisation qui suit a échoué ($problem), donc cet écran se met à jour après la prochaine synchronisation réussie.';
  }

  @override
  String get syncDecisionSaved => 'Décision enregistrée.';

  @override
  String get syncEdit => 'Modifier';

  @override
  String get syncKeepAccepted => 'Conserver la valeur acceptée';

  @override
  String get syncKeepEdited => 'Conserver la valeur modifiée';

  @override
  String get syncLastSynced => 'Dernière synchronisation';

  @override
  String get syncLocalOnlyText =>
      'Ce concours est local uniquement. Il n\'a pas de sauvegarde distante et ne se synchronise pas tant qu\'il n\'est pas lié à un compte.';

  @override
  String get syncNotSyncedYet => 'Pas encore synchronisé';

  @override
  String get syncNow => 'Synchroniser maintenant';

  @override
  String get syncRefusedByService => 'Refusé par le service';

  @override
  String get syncRefusedDismiss => 'Ignorer';

  @override
  String get syncRefusedDismissAll => 'Tout ignorer';

  @override
  String syncRefusedDismissedAt(String time) {
    return 'Ignoré $time';
  }

  @override
  String syncRefusedDismissedTitle(int count) {
    return 'Ignorés ($count)';
  }

  @override
  String get syncRefusedFinalExplain =>
      'Le service ne les acceptera jamais. Elles ne comptent pas parmi les éléments à traiter.';

  @override
  String get syncRefusedFinalHeading => 'Impossible à corriger';

  @override
  String get syncRefusedFinalRow => 'Refusées, non corrigibles';

  @override
  String get syncRefusedLoading => 'Chargement…';

  @override
  String get syncRefusedNone =>
      'Aucun. Le service a accepté toutes les modifications auxquelles il a répondu.';

  @override
  String get syncRefusedReplaced =>
      'Remplacé par une modification ultérieure acceptée';

  @override
  String get syncRefusedScorePromotion => 'Marquer officiel';

  @override
  String get syncRefusedTitle => 'Modifications refusées par le service';

  @override
  String syncResolveTitle(String entityType) {
    return 'Résoudre le conflit $entityType';
  }

  @override
  String get syncReview => 'Examiner';

  @override
  String syncSemanticsLabel(String status) {
    return 'Synchronisation : $status';
  }

  @override
  String get syncStatusChecking => 'Vérification…';

  @override
  String get syncStatusConflicts => 'Conflits de synchronisation';

  @override
  String get syncStatusFailed => 'Échec de la synchronisation';

  @override
  String get syncStatusLocalOnly => 'Local uniquement';

  @override
  String get syncStatusNotSynced => 'Pas encore synchronisé';

  @override
  String get syncStatusPending => 'Modifications en attente';

  @override
  String get syncStatusRefused => 'Modifications refusées';

  @override
  String get syncStatusSuccessful => 'Synchronisation réussie';

  @override
  String get syncStatusSyncing => 'Synchronisation…';

  @override
  String get syncSyncing => 'Synchronisation…';

  @override
  String get syncTitle => 'Synchronisation';

  @override
  String get syncTooltipAction => 'Cliquez pour synchroniser maintenant';

  @override
  String syncTooltipAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications nécessitent votre attention',
      one: '1 modification nécessite votre attention',
    );
    return '$_temp0';
  }

  @override
  String syncTooltipLastSynced(String time) {
    return 'Dernière synchronisation $time';
  }

  @override
  String get syncTooltipLocalOnly =>
      'Ces données sont uniquement sur cet appareil et ne sont pas sauvegardées.';

  @override
  String syncTooltipPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications en attente d\'envoi',
      one: '1 modification en attente d\'envoi',
    );
    return '$_temp0';
  }

  @override
  String syncTooltipRefusedFinal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications refusées sont impossibles à corriger',
      one: '1 modification refusée est impossible à corriger',
    );
    return '$_temp0';
  }

  @override
  String get syncUnrecoverableWarning =>
      'Les modifications effectuées après la dernière synchronisation réussie ne peuvent pas être récupérées si cette installation est perdue.';

  @override
  String get syncUseCompeting => 'Utiliser la modification concurrente';

  @override
  String get syncWaitingForNewerService =>
      'En attente d\'un service plus récent';

  @override
  String get syncWaitingToSend => 'En attente d\'envoi';

  @override
  String get syncWindowsOnly =>
      'La synchronisation n\'est utilisée que dans l\'application Windows.';

  @override
  String get taskChange => 'Modifier';

  @override
  String taskChangeLabel(int round) {
    return 'Modifier la tâche de la manche $round';
  }

  @override
  String get taskChoose => 'Choisir une tâche';

  @override
  String taskChooseLabel(int round) {
    return 'Choisir une tâche pour la manche $round';
  }

  @override
  String taskEach(String time) {
    return '$time chacun';
  }

  @override
  String get taskFixed => 'Fixe : cette manche a des scores';

  @override
  String get taskFlyOffWarning =>
      'Les règles F3K définissent la tâche M pour les fly-offs. Vous pouvez quand même l’utiliser.';

  @override
  String get taskForFlyOffs => 'Pour les fly-offs';

  @override
  String taskHideDescription(int round) {
    return 'Masquer la description de la tâche de la manche $round';
  }

  @override
  String taskLaunches(String launches) {
    return '$launches lancers';
  }

  @override
  String taskListAnd(String first, String last) {
    return '$first et $last';
  }

  @override
  String taskListBefore(int round, String task) {
    return 'Avant celles-ci, la manche $round vole $task';
  }

  @override
  String get taskListComplete => 'Chaque manche a une tâche';

  @override
  String get taskListEmptyHint =>
      'Choisissez une tâche pour chaque manche, ou laissez « Suggérer des tâches » les remplir au hasard. Dans les deux cas, vous pourrez ensuite modifier chaque manche.';

  @override
  String taskListFixedCount(int count) {
    return '$count fixes';
  }

  @override
  String taskListOr(String first, String last) {
    return '$first ou $last';
  }

  @override
  String taskListRange(int count, int first, int last) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tâches des manches $first à $last',
      one: 'Tâche de la manche $first',
    );
    return '$_temp0';
  }

  @override
  String get taskListRangeComplete =>
      'Chaque manche de cette liste a une tâche';

  @override
  String taskListStatus(int done, int rounds, int missing) {
    return '$done manches sur $rounds ont une tâche · $missing à choisir';
  }

  @override
  String taskListTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tâches · $count manches',
      one: 'Tâches · 1 manche',
    );
    return '$_temp0';
  }

  @override
  String get taskMissing => 'Aucune tâche pour l\'instant';

  @override
  String taskMissingError(int round) {
    return 'Choisissez une tâche pour la manche $round';
  }

  @override
  String taskPickerIntro(int round) {
    return 'Chaque groupe de la manche $round vole cette tâche. La choisir ne change pas la composition des groupes.';
  }

  @override
  String taskPickerTitle(int round) {
    return 'Tâche pour la manche $round';
  }

  @override
  String taskReplaceBody(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les manches $rounds auront de nouvelles tâches aléatoires.',
      one: 'La manche $rounds aura une nouvelle tâche aléatoire.',
    );
    return '$_temp0';
  }

  @override
  String get taskReplaceCancel => 'Garder mes tâches';

  @override
  String get taskReplaceConfirm => 'Remplacer les tâches';

  @override
  String taskReplaceKeepsFixed(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les manches $rounds ont des scores et gardent leurs tâches.',
      one: 'La manche $rounds a des scores et garde sa tâche.',
    );
    return '$_temp0';
  }

  @override
  String taskReplaceKeepsFlyOff(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les manches $rounds gardent la tâche M.',
      one: 'La manche $rounds garde la tâche M.',
    );
    return '$_temp0';
  }

  @override
  String taskReplaceTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Remplacer $count tâches ?',
      one: 'Remplacer 1 tâche ?',
    );
    return '$_temp0';
  }

  @override
  String taskRound(int round) {
    return 'Manche $round';
  }

  @override
  String taskSameAs(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Même tâche que les manches voisines $rounds',
      one: 'Même tâche que la manche voisine $rounds',
    );
    return '$_temp0';
  }

  @override
  String taskShowDescription(int round) {
    return 'Afficher la description de la tâche de la manche $round';
  }

  @override
  String get taskSuggest => 'Suggérer des tâches';

  @override
  String get taskSuggestAgain => 'Suggérer à nouveau';

  @override
  String taskSuggested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tâches suggérées. Vous pouvez modifier n\'importe quelle manche.',
      one: '1 tâche suggérée. Vous pouvez modifier n\'importe quelle manche.',
    );
    return '$_temp0';
  }

  @override
  String taskTooFewDifferent(int count, int rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Seulement $count tâches différentes en $rounds manches',
      one: 'Une seule tâche en $rounds manches',
    );
    return '$_temp0';
  }

  @override
  String get taskTooFewDifferentBody =>
      'Les règles F3K exigent au moins cinq tâches différentes dans une compétition préliminaire. Vous pouvez quand même continuer, par exemple pour une compétition de club.';

  @override
  String get taskTooFewRounds => 'Moins de 5 manches';

  @override
  String get taskTooFewRoundsBody =>
      'Une compétition préliminaire F3K devrait comporter 5 manches ou plus. Un fly-off peut en comporter moins. Vous pouvez quand même continuer.';

  @override
  String taskUpTo(String time) {
    return 'jusqu\'à $time';
  }

  @override
  String get taskUse => 'Utiliser cette tâche';

  @override
  String taskUsedIn(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Utilisée dans les manches $rounds',
      one: 'Utilisée dans la manche $rounds',
    );
    return '$_temp0';
  }

  @override
  String get taskVariant => 'Variante';

  @override
  String taskWorkingTime(String time) {
    return 'Temps de travail $time';
  }

  @override
  String get teamCaseIgnored => ' · équipe existante, insensible à la casse';

  @override
  String get teamClearSubtitle =>
      'Effacer le nom. Le pilote reste non assigné.';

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
    return 'Créer l\'équipe « $name »';
  }

  @override
  String get teamNew => 'Nouvelle équipe';

  @override
  String get teamUnassigned => 'Non assigné';

  @override
  String get textSizeDefault => 'Par défaut';

  @override
  String get textSizeDescription =>
      'Agrandissez le texte sur cet appareil. Cela est enregistré pour votre compte et n\'est pas partagé avec d\'autres appareils. Le paramètre de taille du texte de votre appareil s\'applique toujours par-dessus.';

  @override
  String get textSizeExtraLarge => 'Très grand';

  @override
  String get textSizeHeading => 'Taille du texte';

  @override
  String get textSizeLarge => 'Grand';

  @override
  String get textSizePreview => 'Exemple : Manche 3, Groupe B, Pilote 12';

  @override
  String get textSizeSaveFailed =>
      'La taille du texte n\'a pas pu être enregistrée. Elle s\'applique jusqu\'à la fermeture de l\'application.';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeSaveFailed =>
      'Le thème n\'a pas pu être enregistré. Il s\'applique jusqu\'à la fermeture de l\'application.';

  @override
  String get themeSystem => 'Système';

  @override
  String get timeZoneDescription =>
      'Les heures affichées dans l\'application, telles que la dernière sauvegarde ou synchronisation, utilisent cette zone horaire. Les heures vues par les pilotes utilisent toujours la zone horaire propre à la compétition. Cela suit votre compte.';

  @override
  String get timeZoneDeviceButton => 'Utiliser la zone horaire de cet appareil';

  @override
  String get timeZoneFollowsDevice => 'Suivi de cet appareil.';

  @override
  String get timeZoneHeading => 'Zone horaire';

  @override
  String get timeZoneSaveFailed =>
      'La zone horaire n\'a pas pu être enregistrée. Elle s\'applique jusqu\'à la fermeture de l\'application.';

  @override
  String unsyncedWarningBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications ont',
      one: '1 modification a',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'elles',
      one: 'elle',
    );
    return '$_temp0 été envoyées au service. Si vous continuez, $_temp1 ne peuvent pas être récupérées.';
  }

  @override
  String get unsyncedWarningCancel => 'Annuler';

  @override
  String get unsyncedWarningContinue => 'Continuer quand même';

  @override
  String get unsyncedWarningTitle =>
      'Les modifications n\'ont pas été synchronisées';

  @override
  String get viewerBackToContests => 'Retour aux compétitions';

  @override
  String get viewerBackToReports => 'Retour aux rapports';

  @override
  String get viewerBuildingPages => 'Construction des pages…';

  @override
  String get viewerClearFilters => 'Réinitialiser les filtres';

  @override
  String get viewerCloseReport => 'Fermer le rapport';

  @override
  String get viewerCopyLink => 'Copier le lien';

  @override
  String get viewerCrowdedLead => 'Encombré.';

  @override
  String get viewerDataLoadFailedLead =>
      'Impossible de charger les scores de ces manches.';

  @override
  String get viewerDataLoadFailedText =>
      'La feuille affiche toujours les dernières manches chargées.';

  @override
  String get viewerDataUnavailableBody =>
      'Ils n\'ont pas pu être chargés depuis cet appareil ou le serveur. Vos filtres sont conservés.';

  @override
  String get viewerDataUnavailableTitle =>
      'Impossible de lire les scores de ce rapport';

  @override
  String get viewerDone => 'Terminé';

  @override
  String get viewerFilterOptions => 'Filtres et options';

  @override
  String get viewerFiltersButton => 'Filtres';

  @override
  String viewerFiltersSummary(String summary) {
    return 'Filtres · $summary';
  }

  @override
  String viewerGenerated(String time) {
    return 'Généré le $time';
  }

  @override
  String get viewerHideScreenMarks =>
      'Masquer les marques exclusives à l\'écran et les étiquettes de saut de page';

  @override
  String get viewerLoadingLabel => 'Chargement des données de la compétition…';

  @override
  String get viewerNoPages => 'Aucune page';

  @override
  String get viewerNotFoundBody =>
      'Il a peut-être été supprimé, ou le lien pointe vers une compétition à laquelle vous n\'avez plus accès. Il n\'y a rien à imprimer.';

  @override
  String get viewerNotFoundTitle =>
      'Cette compétition ne peut pas être trouvée';

  @override
  String get viewerNothingToPrint => 'Rien à imprimer';

  @override
  String get viewerNothingToShow => 'Rien à afficher';

  @override
  String get viewerOfficialDefault =>
      'Tous les scores sont officiels, aucune révision n\'est ouverte et les classements sont à jour. Les pages imprimées ne portent aucun tampon.';

  @override
  String get viewerOfficialLead => 'Officiel.';

  @override
  String get viewerOffline => 'Hors ligne.';

  @override
  String get viewerOfflineLocalOnly =>
      'Généré à partir des données de cet appareil.';

  @override
  String viewerOfflinePending(int count, String change) {
    return 'Généré à partir des données de cet appareil. $count$change non encore synchronisés.';
  }

  @override
  String get viewerOpenSync => 'Ouvrir la synchronisation';

  @override
  String get viewerOrientation => 'Orientation';

  @override
  String viewerOrientationDefault(String orientation) {
    return 'La valeur par défaut de ce rapport est $orientation.';
  }

  @override
  String get viewerOutdatedLead => 'Obsolète.';

  @override
  String get viewerOutdatedText =>
      'Les scores, la matrice ou la configuration ont changé après la génération de ce rapport. La feuille n\'a pas changé.';

  @override
  String get viewerOverflowTooltip => 'Mise en page et plus';

  @override
  String viewerPageBreak(int page) {
    return 'Saut de page · Page $page';
  }

  @override
  String get viewerPageGroup => 'Page';

  @override
  String viewerPageIndicator(int page, int count) {
    return 'Page $page sur $count';
  }

  @override
  String viewerPageOf(int page, int count) {
    return 'Page $page sur $count';
  }

  @override
  String get viewerPageSetup => 'Mise en page…';

  @override
  String viewerPageWindow(String title, String name) {
    return '$title — $name';
  }

  @override
  String get viewerPagesToPrint => 'Pages à imprimer';

  @override
  String viewerPagesToPrintAll(int count, String word) {
    return 'Tous les $count$word. Tapez 1 ou 2-4 pour n\'imprimer qu\'une partie.';
  }

  @override
  String viewerPagesToPrintHint(int count) {
    return 'Tous les $count';
  }

  @override
  String viewerPagesToPrintSome(int count, int total, String word) {
    return '$count sur $total$word seront imprimés.';
  }

  @override
  String get viewerPanelSubtitle =>
      'Les modifications mettent à jour la feuille immédiatement.';

  @override
  String get viewerPanelSummarySeparator => ' · ';

  @override
  String get viewerPaper => 'Papier';

  @override
  String get viewerPdfUnavailableLead =>
      'Ce navigateur ne peut pas imprimer ni enregistrer des PDF.';

  @override
  String get viewerPdfUnavailableText =>
      'Copiez le lien et ouvrez-le dans un navigateur capable d\'imprimer.';

  @override
  String get viewerPreliminaryDefault =>
      'Certains scores ne sont pas définitifs.';

  @override
  String get viewerPreliminaryLead => 'Provisoire :';

  @override
  String get viewerPrint => 'Imprimer';

  @override
  String get viewerPrintAsShown =>
      'Les pages blanches s\'impriment exactement comme affiché. Tout ce qui les entoure est exclusif à l\'écran.';

  @override
  String get viewerPrintAsShownCompact =>
      'Les pages blanches s\'impriment comme affiché';

  @override
  String get viewerPrintFailedLead => 'Échec de l\'impression.';

  @override
  String get viewerPrintFailedText =>
      'Le système a signalé une erreur d\'imprimante. Vos filtres et options n\'ont pas changé.';

  @override
  String get viewerPrintPreview => 'Aperçu avant impression';

  @override
  String get viewerPrintPreviewLegend =>
      'Aperçu avant impression : les pages blanches sont exactement ce qui sera imprimé.';

  @override
  String viewerPrintTitle(String title, String name) {
    return '$title – $name';
  }

  @override
  String get viewerPrintingUnavailableLead =>
      'L\'impression n\'est pas disponible ici.';

  @override
  String get viewerPrintingUnavailableText =>
      'Enregistrez en PDF, puis imprimez ou envoyez le fichier par e-mail depuis un autre appareil.';

  @override
  String get viewerRefresh => 'Actualiser';

  @override
  String get viewerReportPages => 'Pages du rapport';

  @override
  String get viewerReportWord => 'Rapport';

  @override
  String get viewerResetFilters => 'Réinitialiser les filtres et les options';

  @override
  String viewerResultStampSemantics(String text) {
    return 'Résultat $text';
  }

  @override
  String get viewerSaveAsPdf => 'Enregistrer en PDF';

  @override
  String get viewerSetupPrintingUnavailable => 'Impression indisponible';

  @override
  String viewerSetupSummary(String setup, int count, String word) {
    return '$setup · $count$word';
  }

  @override
  String viewerSheetPageLabel(String reportName, int page, int count) {
    return '$reportName, page $page sur $count';
  }

  @override
  String get viewerShortcutPrint => 'Ctrl+P';

  @override
  String get viewerStampNotFinal => 'Non définitif · scores incomplets';

  @override
  String get viewerStatusOfficial => 'OFFICIEL';

  @override
  String get viewerStatusPreliminary => 'PROVISOIRE';

  @override
  String get viewerTryAgain => 'Réessayer';

  @override
  String get viewerUnavailableBody =>
      'Les scores de ce rapport n\'ont pas pu être chargés depuis cet appareil ou le serveur. Vos filtres sont conservés.';

  @override
  String get viewerUnavailableTitle =>
      'Impossible de lire les données de la compétition';

  @override
  String get viewerUnknownReportBody =>
      'Le lien ne correspond à aucun des rapports de la compétition. Il n\'y a rien à imprimer.';

  @override
  String get viewerUnknownReportTitle => 'Ce rapport n\'existe pas';

  @override
  String get viewerZoom => 'Zoom';

  @override
  String viewerZoomFitPrefix(String percent) {
    return 'Ajuster · $percent';
  }

  @override
  String get viewerZoomFitSwitchTo =>
      'Zoom : ajuster la largeur. Passer à 100 pour cent.';

  @override
  String viewerZoomFixedSwitchTo(String percent) {
    return 'Zoom $percent. Passer à l\'ajustement de la largeur.';
  }

  @override
  String get viewerZoomIn => 'Zoom avant';

  @override
  String get viewerZoomOut => 'Zoom arrière';

  @override
  String get welcomeNoticeAcknowledge =>
      'Je comprends qu’il n’y a aucune garantie et que les développeurs ne sont pas responsables des problèmes lors des concours.';

  @override
  String get welcomeNoticeContinue => 'Commencer';

  @override
  String get welcomeNoticeDisclaimer =>
      'RC Soar Score est fourni « en l’état », sans garantie d’aucune sorte. Les développeurs ne peuvent être tenus responsables des problèmes survenant lors d’un concours, y compris la perte de données ou des scores incorrects.';

  @override
  String get welcomeNoticeIntro =>
      'Merci d’essayer RC Soar Score. L’application est encore très récente et vos retours sont les bienvenus : dites-nous ce qui fonctionne bien et ce qui ne fonctionne pas.';

  @override
  String get welcomeNoticeTitle => 'Bienvenue dans RC Soar Score';

  @override
  String windowTitleContest(String app, String contest) {
    return '$app : $contest';
  }

  @override
  String get wizardAddParticipant => 'Ajouter un participant';

  @override
  String get wizardAddParticipantTitle => 'Ajouter un participant';

  @override
  String get wizardAddScoringPilots => 'ajoutez au moins 2 pilotes notés.';

  @override
  String wizardAddedAsPilot(String name) {
    return '$name est ajouté en tant que Pilote.';
  }

  @override
  String wizardAddedAsPilotShort(String name) {
    return '$name ajouté en tant que Pilote.';
  }

  @override
  String get wizardAfterCreate => 'Après la création';

  @override
  String get wizardAfterCreateDraw =>
      '« Créer le concours et tirer la matrice » tire aussi la matrice de vol, puis ouvre l’espace de travail.';

  @override
  String get wizardAfterCreatePage =>
      '« Créer le concours » ouvre la page de configuration du concours.';

  @override
  String get wizardAfterCreatePrivate =>
      'Il reste non publié et privé jusqu\'à ce que vous le publiez.';

  @override
  String wizardAfterCreateReview(String discipline) {
    return 'Vérifiez les remplacements de discipline $discipline et les paramètres restants là-bas.';
  }

  @override
  String get wizardAllPilots => 'Tous les pilotes';

  @override
  String get wizardAllowed => 'Autorisé';

  @override
  String wizardAlreadyInContest(String name) {
    return '$name est déjà dans le concours.';
  }

  @override
  String wizardAndMore(int count) {
    return ' et $count de plus';
  }

  @override
  String get wizardAvoided => 'Évités';

  @override
  String get wizardBack => 'Retour';

  @override
  String get wizardBackToBack => 'Autoriser les vols consécutifs';

  @override
  String get wizardBackToBackDesc =>
      'Un pilote peut voler le dernier groupe d\'une manche et le premier groupe de la suivante.';

  @override
  String get wizardBackToBackFairness => 'Équité du tirage réduite';

  @override
  String get wizardBackToBackFairnessBody =>
      'Garder les pilotes hors des vols consécutifs limite la façon dont le tirage peut mélanger les pilotes, donc certaines confrontations se répètent plus souvent.';

  @override
  String get wizardBackToBackTooSmall =>
      'Ce concours est trop petit pour la contrainte';

  @override
  String wizardBackToBackTooSmallBody(int groups, String plural) {
    return 'Avec $groups groupe$plural, un pilote dans le dernier groupe d\'une manche volerait aussi dans le premier groupe de la suivante. Utilisez au moins 3 groupes ou autorisez les vols consécutifs.';
  }

  @override
  String get wizardBulkClear => 'Effacer la sélection';

  @override
  String get wizardBulkEditLabel =>
      'Modifier en masse les participants sélectionnés';

  @override
  String get wizardBulkRemove => 'Supprimer';

  @override
  String get wizardBulkSetClass => 'Définir la classe';

  @override
  String wizardBulkSetClassTitle(int count) {
    return 'Définir la classe pour $count';
  }

  @override
  String get wizardBulkSetRole => 'Définir le rôle';

  @override
  String wizardBulkSetRoleTitle(int count) {
    return 'Définir le rôle pour $count';
  }

  @override
  String get wizardBulkSetTeam => 'Définir l\'équipe';

  @override
  String wizardBulkSetTeamTitle(int count) {
    return 'Définir l\'équipe pour $count';
  }

  @override
  String get wizardCancel => 'Annuler';

  @override
  String wizardCannotCreate(String reason) {
    return 'Impossible de créer pour l\'instant : $reason';
  }

  @override
  String wizardChangeDisciplineBody(String current, String target) {
    return 'Certaines valeurs définies pour $current ne s\'appliquent pas à $target et seront effacées :';
  }

  @override
  String wizardChangeDisciplineCancel(String discipline) {
    return 'Garder $discipline';
  }

  @override
  String get wizardChangeDisciplineConfirm => 'Modifier et effacer';

  @override
  String get wizardChangeDisciplineFootnote =>
      'Les détails, les participants et les options de tirage restent inchangés.';

  @override
  String get wizardChangeDisciplineFootnoteDraw =>
      'Les détails, les participants et les autres options de tirage restent inchangées.';

  @override
  String get wizardChangeDisciplineGroupScore =>
      'Mode de score d\'équipe et précision, réinitialisés aux nouvelles valeurs par défaut';

  @override
  String wizardChangeDisciplineLanding(String discipline) {
    return 'Tableau des primes d\'atterrissage $discipline';
  }

  @override
  String wizardChangeDisciplineLanes(String discipline) {
    return 'Voies aléatoires : $discipline se vole sans voies de lancement';
  }

  @override
  String wizardChangeDisciplineRules(String discipline, String rules) {
    return 'Règles spécifiques à $discipline ($rules)';
  }

  @override
  String wizardChangeDisciplineSeeded(String discipline) {
    return 'Tirage qualifié : $discipline est toujours tiré en Man on Man';
  }

  @override
  String wizardChangeDisciplineTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les tâches que vous avez choisies pour $count manches',
      one: 'La tâche que vous avez choisie pour 1 manche',
    );
    return '$_temp0';
  }

  @override
  String wizardChangeDisciplineTasksStep(String discipline) {
    return 'L\'étape Tâches, que $discipline n\'a pas';
  }

  @override
  String wizardChangeDisciplineTitle(String discipline) {
    return 'Changer de discipline pour $discipline ?';
  }

  @override
  String wizardChangedFrom(String value) {
    return 'Modifié depuis $value';
  }

  @override
  String get wizardChooseEndDate => 'Choisir la date de fin';

  @override
  String get wizardChoosePilots => 'Choisir les pilotes';

  @override
  String wizardChoosePilotsBody(int selected, int total) {
    return 'Chaque pilote est copié avec sa classe. $selected sur $total sélectionnés.';
  }

  @override
  String get wizardChoosePilotsTitle => 'Choisir les pilotes à copier';

  @override
  String get wizardChooseStartDate => 'Choisir la date de début';

  @override
  String get wizardCityLabel => 'Ville';

  @override
  String wizardClassSet(String value, int count) {
    return 'Classe définie sur $value pour $count participants.';
  }

  @override
  String get wizardClasses => 'Classes';

  @override
  String get wizardColumnClass => 'Classe';

  @override
  String get wizardColumnEmail => 'E-mail';

  @override
  String get wizardColumnModels => 'Modèles';

  @override
  String get wizardColumnName => 'Nom';

  @override
  String get wizardColumnOptional => 'facultatif';

  @override
  String get wizardColumnPilotNo => 'N° de pilote';

  @override
  String get wizardColumnProvisional => 'provisoire';

  @override
  String get wizardColumnRequired => 'requis';

  @override
  String get wizardColumnRole => 'Rôle';

  @override
  String get wizardColumnTeam => 'Équipe';

  @override
  String get wizardColumnsPreview => 'Colonnes de l\'étape Participants';

  @override
  String get wizardConstraints => 'Contraintes';

  @override
  String get wizardContestDetails => 'Détails du concours';

  @override
  String get wizardContestNameLabel => 'Nom du concours *';

  @override
  String get wizardContestParticipantsLabel => 'Participants au concours';

  @override
  String get wizardContestsLoadFailed =>
      'Les concours n\'ont pas pu être chargés.';

  @override
  String get wizardContinueDraft => 'Continuer votre brouillon ?';

  @override
  String wizardContinueDraftBody(String when) {
    return 'Vous avez commencé un concours qui n\'a pas encore été créé$when. Continuez-le, ou commencez à neuf et supprimez-le.';
  }

  @override
  String get wizardContinueDraftButton => 'Continuer le brouillon';

  @override
  String wizardCopyAllPilots(int count) {
    return 'Tous les $count';
  }

  @override
  String get wizardCopyCopiesLabel => 'Copies';

  @override
  String get wizardCopyFromContest => 'Copier depuis un concours existant';

  @override
  String get wizardCopyModeAllPilots => 'Configuration + tous les pilotes';

  @override
  String get wizardCopyModeAllPilotsDesc =>
      'Chaque pilote du concours source, avec sa classe.';

  @override
  String get wizardCopyModeConfiguration => 'Configuration uniquement';

  @override
  String get wizardCopyModeConfigurationDesc =>
      'Discipline, options, notation et paramètres de tirage.';

  @override
  String get wizardCopyModeLabel => 'Mode de copie';

  @override
  String get wizardCopyModeNone => 'Ne pas copier';

  @override
  String get wizardCopyModeNoneDesc =>
      'Commencez avec une configuration vierge et sans pilotes.';

  @override
  String get wizardCopyModeSelectedPilots =>
      'Configuration + pilotes sélectionnés';

  @override
  String get wizardCopyModeSelectedPilotsDesc =>
      'Choisissez certains pilotes, avec leur classe, par exemple pour un fly-off.';

  @override
  String get wizardCopyNeverBrings =>
      'La copie n\'apporte jamais les scores, la matrice de vol, l\'historique de publication, les invitations ou l\'historique d\'audit.';

  @override
  String get wizardCopyNone => 'Aucun';

  @override
  String get wizardCopyNotCopied => 'Non copié';

  @override
  String get wizardCopyNotCopiedValue =>
      'Équipes, modèles, participants non volants, scores, matrice, historique de publication, invitations, historique d\'audit';

  @override
  String get wizardCopyPerPilot => 'Par pilote';

  @override
  String get wizardCopyPerPilotValue => 'Participation et classe';

  @override
  String get wizardCopyPilotsLabel => 'Pilotes';

  @override
  String get wizardCopySourceLabel => 'Source';

  @override
  String get wizardCopySourceSection => 'Source de copie';

  @override
  String get wizardCopySummaryLabel => 'Résumé de la copie';

  @override
  String get wizardCopySummaryTitle => 'RÉSUMÉ DE LA COPIE';

  @override
  String get wizardCountryLabel => 'Pays';

  @override
  String get wizardCreateContest => 'Créer le concours';

  @override
  String get wizardCreateContestAndDraw =>
      'Créer le concours et tirer la matrice';

  @override
  String get wizardCreatedAnnouncement => 'Concours créé.';

  @override
  String get wizardCreatedUnpublished => 'Créé non publié et privé';

  @override
  String get wizardCreatedUnpublishedBody =>
      'Personne en dehors de l\'équipe du concours ne peut le voir. Vous le publiez plus tard depuis la page de configuration du concours.';

  @override
  String get wizardCreating => 'Création du concours…';

  @override
  String get wizardCreatingAnnouncement => 'Création du concours.';

  @override
  String get wizardCreatingContest =>
      'Le concours est en cours de création. Attendez qu\'il se termine.';

  @override
  String get wizardDateHint => 'MMM J, AAAA';

  @override
  String get wizardDates => 'Dates';

  @override
  String get wizardDetails => 'Détails';

  @override
  String get wizardDetailsFieldContestName => 'Nom du concours';

  @override
  String get wizardDetailsFieldEndDate => 'Date de fin';

  @override
  String get wizardDetailsFieldStartDate => 'Date de début';

  @override
  String get wizardDetailsFieldVenue => 'Lieu / hôte';

  @override
  String get wizardDiscardDraft => 'Abandonner votre brouillon ?';

  @override
  String wizardDiscardDraftBody(String when) {
    return 'Un brouillon enregistré$when ne peut pas être ouvert par cette version de l\'application. Abandonnez-le pour démarrer un nouveau concours.';
  }

  @override
  String get wizardDiscardDraftButton => 'Abandonner le brouillon';

  @override
  String wizardDisciplineChanged(String discipline) {
    return 'Discipline modifiée en $discipline. Les valeurs incompatibles ont été effacées.';
  }

  @override
  String get wizardDisciplineDefault => 'par défaut';

  @override
  String get wizardDisciplineNote =>
      'Ce sont des valeurs par défaut de départ. Vous pouvez modifier les durées des tâches, les primes d\'atterrissage et les règles après la création du concours, sur la page de configuration du concours.';

  @override
  String get wizardDisciplineSection => 'Discipline';

  @override
  String get wizardDisciplineUnsupported => 'Pas encore pris en charge';

  @override
  String get wizardDraftExplanation =>
      'Un brouillon à la fois. Il est conservé sur cet appareil et n\'est pas répertorié avec les concours.';

  @override
  String get wizardDraftKeptNote =>
      'La configuration en cours est conservée jusqu\'à la fermeture de l\'application ou la création du concours.';

  @override
  String get wizardDraftNotDeleted =>
      'Concours créé, mais son brouillon enregistré n\'a pas pu être supprimé. Il peut vous être proposé à nouveau ; choisissez « Repartir de zéro ».';

  @override
  String get wizardDraftNotSaved => 'Brouillon non enregistré';

  @override
  String get wizardDraftNotSavedBody =>
      'Vos dernières modifications n\'ont pas été enregistrées. Tout ce que vous avez saisi est toujours à l\'écran.';

  @override
  String get wizardDraftSaved => 'Brouillon enregistré.';

  @override
  String wizardDraftSavedAt(String time) {
    return 'Brouillon enregistré $time';
  }

  @override
  String wizardDraftSavedDot(String time) {
    return 'Brouillon enregistré · $time';
  }

  @override
  String get wizardDrawMode => 'Mode de tirage';

  @override
  String wizardDrawModeFixed(String discipline) {
    return '$discipline est toujours tiré en Man on Man.';
  }

  @override
  String get wizardDrawModeManOnMan => 'Man on Man';

  @override
  String get wizardDrawModeManOnManDesc =>
      'Groupes aléatoires à chaque manche, mélangés pour que les pilotes rencontrent le plus d\'autres pilotes possible.';

  @override
  String get wizardDrawModeSeeded => 'Man on Man qualifié';

  @override
  String get wizardDrawModeSeededDesc =>
      'Après les manches de qualification, les pilotes avec des scores similaires volent ensemble.';

  @override
  String wizardDrawModeUnavailable(String reason) {
    return 'Indisponible lorsque la protection d\'équipe est activée. $reason Désactivez la protection d\'équipe pour le choisir.';
  }

  @override
  String get wizardDrawModeWhyExclusive =>
      'Les tirages qualifiés classent les pilotes par classement, ils ne peuvent donc pas non plus garder les coéquipiers dans des groupes séparés.';

  @override
  String get wizardDropAfterRound => 'Abandon après la manche';

  @override
  String get wizardDropAfterRoundDesc =>
      'Une fois ce nombre de manches terminé, la pire manche de chaque pilote est exclue.';

  @override
  String get wizardDropDisabled => 'Désactivé';

  @override
  String get wizardDropOne => 'Un abandon';

  @override
  String get wizardDropTwo => 'Deux abandons';

  @override
  String get wizardDroppedRoundsDesc =>
      'Pires manches exclues du total de chaque pilote.';

  @override
  String get wizardDroppedRoundsLabel => 'Manches abandonnées';

  @override
  String get wizardDroppedRoundsNeedFixing =>
      'Les manches supprimées nécessitent des corrections';

  @override
  String get wizardEdit => 'Modifier';

  @override
  String get wizardEnabledOptions => 'Options activées';

  @override
  String get wizardEndDateHelp => 'Date de fin';

  @override
  String get wizardEndDateLabel => 'Date de fin *';

  @override
  String get wizardF3kRuleGroups => 'Au moins 5 pilotes par groupe';

  @override
  String get wizardF3kRuleTasks =>
      '14 tâches au choix, de A à N ; une par manche';

  @override
  String get wizardF3kRuleTimes =>
      'Les temps sont enregistrés à 0,1 s et jamais arrondis vers le haut';

  @override
  String get wizardF3kTask =>
      'Planeurs lancés à la main. Chaque manche se vole sur une tâche différente, comme dernier vol ou cinq vols les plus longs.';

  @override
  String get wizardF3kTime =>
      '10:00 Temps de travail dans la plupart des tâches · 1 décimale';

  @override
  String wizardFewPilotsBanner(int count) {
    return 'Seulement $count pilotes notés';
  }

  @override
  String get wizardFewPilotsBannerBody =>
      'Vous pouvez continuer. Avec moins de 3 pilotes, utilisez 1 groupe par manche.';

  @override
  String get wizardFewer => 'Moins';

  @override
  String wizardFieldsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count champs nécessitent une attention avant de continuer',
      one: '1 champ nécessite une attention avant de continuer',
    );
    return '$_temp0';
  }

  @override
  String wizardFieldsNeedAttentionSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count champs nécessitent une attention',
      one: '1 champ nécessite une attention',
    );
    return '$_temp0';
  }

  @override
  String get wizardFirstDropLabel => 'Premier abandon après la manche';

  @override
  String get wizardFromSource => 'Depuis la source';

  @override
  String wizardGoToStep(String title) {
    return 'Aller à $title';
  }

  @override
  String get wizardGroupScoreLabel => 'Score d\'équipe';

  @override
  String get wizardGroupScoreNormalized => 'Normalisé';

  @override
  String get wizardGroupScoreNormalizedDesc =>
      'Normalisé : points de vol plus prime d\'atterrissage, normalisé à 1000 dans chaque groupe.';

  @override
  String get wizardGroupScoreRaw => 'Brut';

  @override
  String get wizardGroupScoreRawDesc =>
      'Brut : points de vol plus prime d\'atterrissage, non normalisé.';

  @override
  String get wizardGroupScoreTime => 'Temps';

  @override
  String get wizardGroupScoreTimeDesc =>
      'Temps : le temps de vol est normalisé à 1000 dans chaque groupe, puis la prime d\'atterrissage est ajoutée.';

  @override
  String wizardGroupScoreTraditional(String discipline) {
    return 'Plus un concours $discipline traditionnel';
  }

  @override
  String wizardGroupScoreTraditionalBody(String discipline, String mode) {
    return '$discipline utilise la notation d\'équipe $mode par défaut.';
  }

  @override
  String get wizardGroupSettingsBlocked =>
      'Les paramètres de groupe sont bloqués';

  @override
  String get wizardGroupsAndRounds => 'Groupes et manches';

  @override
  String get wizardGroupsPerRound => 'Groupes par manche';

  @override
  String wizardGroupsRange(int min, int max, int scoring) {
    return 'Entre $min et $max pour $scoring pilotes notés.';
  }

  @override
  String get wizardIfOn => 'Si activé : ';

  @override
  String get wizardInParticipants => 'Dans Participants : ';

  @override
  String get wizardIntroDetailsCopySource =>
      'Nommez le concours et indiquez où il se déroule. Vous pouvez également partir d\'un concours antérieur.';

  @override
  String get wizardIntroDiscipline =>
      'Choisissez une discipline. Elle définit la tâche par défaut, la prime d\'atterrissage et les règles de notation.';

  @override
  String get wizardIntroDrawOptions =>
      'Définissez comment les pilotes sont regroupés. Vous tirez la matrice après la création du concours.';

  @override
  String get wizardIntroParticipantOptions =>
      'Activez uniquement ce dont ce concours a besoin. Chaque option ajoute des colonnes à l\'étape Participants.';

  @override
  String get wizardIntroParticipants =>
      'Ajoutez des pilotes et des assistants. Chaque pilote noté a besoin des colonnes marquées d\'un *.';

  @override
  String get wizardIntroScoringPublication =>
      'Vérifiez les valeurs par défaut de cette discipline et modifiez tout ce qui diffère pour ce concours.';

  @override
  String get wizardIntroSummaryCreate =>
      'Vérifiez chaque section, puis créez le concours.';

  @override
  String get wizardIntroTasks =>
      'Choisissez la tâche de chaque manche. Tous les groupes d’une manche volent la même tâche. La tâche ne change jamais qui vole avec qui.';

  @override
  String get wizardKeepEditing => 'Continuer l\'édition';

  @override
  String get wizardKeepTeams => 'Garder les équipes';

  @override
  String get wizardKeyboardHelp =>
      'Tab se déplace entre les cellules · Entrée confirme et descend · Espace sélectionne une ligne · Échap ferme un menu';

  @override
  String get wizardLanding => 'Atterrissage';

  @override
  String get wizardLandingLabel => 'Atterrissage';

  @override
  String get wizardLaneMode => 'Mode de voie';

  @override
  String get wizardLaneModeDesc =>
      'Si les pilotes obtiennent une voie de lancement dans leur groupe.';

  @override
  String wizardLaneModeFixed(String discipline) {
    return '$discipline se vole sans voies de lancement.';
  }

  @override
  String get wizardLaneNone => 'Aucun';

  @override
  String get wizardLaneRandom => 'Aléatoire';

  @override
  String get wizardLanes => 'Couloirs';

  @override
  String get wizardLeave => 'Quitter';

  @override
  String get wizardLeaveBody =>
      'Votre brouillon est conservé sur cet appareil. Vous pouvez le terminer plus tard depuis les Concours.';

  @override
  String get wizardLeaveErrors =>
      'Les champs avec des erreurs à cette étape doivent être corrigés avant que le concours puisse être créé.';

  @override
  String get wizardLeaveSaveFailed =>
      'Vos dernières modifications n\'ont pas pu être enregistrées et seront perdues.';

  @override
  String get wizardLeaveTitle => 'Quitter le nouveau concours ?';

  @override
  String get wizardLeftMessage =>
      'Vous avez quitté l\'assistant. Votre brouillon est conservé.';

  @override
  String get wizardLoadingSource =>
      'Chargement de la configuration et de la liste des pilotes…';

  @override
  String get wizardLocation => 'Lieu';

  @override
  String get wizardMatrixNotDrawn => 'La matrice n\'est pas tirée ici';

  @override
  String get wizardMatrixNotDrawnBody =>
      'Après la création du concours, tirez la matrice depuis la configuration du concours. Elle utilisera ces paramètres.';

  @override
  String get wizardMinPilotsBanner => 'Ajoutez au moins 2 pilotes notés';

  @override
  String get wizardMinPilotsBannerBody =>
      'Un concours nécessite 2 pilotes notés ou plus. Les rôles non volants ne comptent pas.';

  @override
  String wizardMinimumGroups(int min, int team) {
    return 'Minimum $min : la protection d\'équipe garde les $team pilotes de votre plus grande équipe dans des groupes séparés.';
  }

  @override
  String get wizardModels => 'Modèles';

  @override
  String wizardModelsEntered(int count) {
    return '$count saisis ; les pilotes sans modèle sont valides';
  }

  @override
  String wizardModelsEnteredSimple(int count) {
    return '$count saisis';
  }

  @override
  String get wizardMore => 'Plus';

  @override
  String get wizardName => 'Nom';

  @override
  String get wizardNeedsAtLeast2 => 'Nécessite au moins 2 pilotes notés';

  @override
  String wizardNeedsAttention(String title) {
    return '$title nécessite une attention.';
  }

  @override
  String wizardNeedsFixing(int count) {
    return 'Nécessite des corrections ($count)';
  }

  @override
  String wizardNeedsFixingFilter(int count) {
    return 'Nécessite des corrections ($count)';
  }

  @override
  String get wizardNewContest => 'Nouveau concours';

  @override
  String wizardNext(String title) {
    return 'Suivant : $title';
  }

  @override
  String get wizardNoContests => 'Il n\'y a pas encore de concours à copier.';

  @override
  String get wizardNoLaneAssignment => 'Aucune affectation de couloir';

  @override
  String wizardNoMatch(String query) {
    return 'Personne dans ce concours ne correspond à « $query ».';
  }

  @override
  String get wizardNoParticipants => 'Aucun participant pour le moment';

  @override
  String get wizardNoParticipantsBody =>
      'Recherchez des personnes par nom ou par e-mail ci-dessus, ou ajoutez une nouvelle personne. Le concours nécessite au moins 2 pilotes notés.';

  @override
  String get wizardNoParticipantsHelp =>
      'Recherchez des personnes par nom ou par e-mail ci-dessus, ou ajoutez une nouvelle personne. Le concours nécessite au moins 2 pilotes notés.';

  @override
  String get wizardNoPilotsChosen => 'Aucun pilote sélectionné pour le moment';

  @override
  String get wizardNonFlying => 'Non volants';

  @override
  String wizardNonFlyingCount(int count) {
    return '$count non volants';
  }

  @override
  String get wizardNoneAssigned => 'Aucun assigné pour le moment';

  @override
  String get wizardNotCopying => 'Non copié';

  @override
  String get wizardNotCreated => 'Le concours n\'a pas été créé';

  @override
  String wizardNotCreatedBody(String error) {
    return '$error Tout ce que vous avez saisi est conservé dans le brouillon.';
  }

  @override
  String get wizardOff => 'Désactivé';

  @override
  String wizardOfflineNote(String local) {
    return 'Vous êtes hors ligne. Les concours publics peuvent être recherchés lorsque vous serez de nouveau en ligne. $local sont toujours disponibles.';
  }

  @override
  String get wizardOn => 'Activé';

  @override
  String get wizardOnThisDevice => 'Sur cet appareil';

  @override
  String get wizardOptionClassesDesc =>
      'Notez les pilotes dans des classes telles qu\'Open ou Sportsman.';

  @override
  String get wizardOptionClassesEffect =>
      'Ajoute une colonne Classe obligatoire pour chaque pilote noté.';

  @override
  String get wizardOptionClassesTitle => 'Classes';

  @override
  String get wizardOptionModelsDesc =>
      'Enregistrez les modèles que chaque pilote vole.';

  @override
  String get wizardOptionModelsEffect =>
      'Ajoute une colonne Modèles pour les pilotes notés.';

  @override
  String get wizardOptionModelsNote =>
      'Ajoutez des modèles à tout moment. Un pilote sans modèle ne retarde jamais le concours.';

  @override
  String get wizardOptionModelsTitle => 'Modèles des pilotes';

  @override
  String get wizardOptionPilotNumbersDesc =>
      'Donnez à chaque pilote un numéro pour ce concours.';

  @override
  String get wizardOptionPilotNumbersEffect =>
      'Ajoute une colonne N° pilote. Les numéros sont attribués au premier tirage.';

  @override
  String get wizardOptionPilotNumbersNote =>
      'Tout numéro affiché avant le premier tirage est étiqueté provisoire.';

  @override
  String get wizardOptionPilotNumbersTitle => 'Numéros de pilote du concours';

  @override
  String get wizardOptionRolesDesc =>
      'Inclut les personnes non volantes telles que les chronométreurs et le directeur de concours.';

  @override
  String get wizardOptionRolesEffect =>
      'Ajoute une colonne Rôle. Les nouvelles personnes commencent comme Pilote. Les rôles non volants n\'ont pas de lignes de score.';

  @override
  String get wizardOptionRolesTitle => 'Rôles du concours';

  @override
  String get wizardOptionTeamsDesc =>
      'Regroupez les pilotes en équipes pour un score d\'équipe.';

  @override
  String get wizardOptionTeamsEffect =>
      'Ajoute une colonne Équipe. Tapez un nom pour créer une équipe. Les pilotes sans équipe sont non affectés. La protection d\'équipe devient disponible dans les options de tirage.';

  @override
  String get wizardOptionTeamsTitle => 'Équipes';

  @override
  String get wizardOptional => 'Facultatif';

  @override
  String get wizardParticipantsLabel => 'Participants au concours';

  @override
  String wizardParticipantsNeedFixing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants doivent être corrigés.',
      one: '1 participant doit être corrigé.',
    );
    return '$_temp0';
  }

  @override
  String wizardParticipantsNeedFixingBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count participants nécessitent des corrections avant de continuer',
      one: '1 participant nécessite des corrections avant de continuer',
    );
    return '$_temp0';
  }

  @override
  String get wizardParticipantsPublication => 'Participants et publication';

  @override
  String wizardParticipantsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants retirés de ce concours.',
      one: '1 participant retiré de ce concours.',
    );
    return '$_temp0';
  }

  @override
  String get wizardParticipantsSection => 'Participants';

  @override
  String get wizardParticipantsStepLabel => 'Options des participants';

  @override
  String get wizardPeople => 'Personnes';

  @override
  String wizardPeopleCount(int count) {
    return '$count personnes';
  }

  @override
  String get wizardPilots => 'Pilotes';

  @override
  String wizardPilotsCount(int count) {
    return '$count pilotes';
  }

  @override
  String wizardPilotsCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilotes',
      one: '1 pilote',
    );
    return '$_temp0';
  }

  @override
  String get wizardPilotsPerGroup => 'Pilotes par groupe';

  @override
  String wizardPilotsPerGroupBlocked(int groups, int max) {
    return 'avec $groups groupes, certains auraient moins de 2 pilotes notés. Utilisez $max ou moins.';
  }

  @override
  String wizardPilotsPerGroupCount(
    int scoring,
    int groups,
    String plural,
    int min,
    int max,
  ) {
    return '$scoring pilotes notés dans $groups groupe$plural · plus petit groupe $min, plus grand $max';
  }

  @override
  String wizardPilotsPerGroupCountNoGroups(int scoring) {
    return '$scoring pilotes notés';
  }

  @override
  String get wizardPilotsPerGroupEnter1 => 'saisissez au moins 1 groupe.';

  @override
  String get wizardPilotsPerGroupOk =>
      'chaque groupe a au moins 2 pilotes notés.';

  @override
  String wizardPilotsPerGroupProtection(int min, int team) {
    return 'la protection d\'équipe nécessite au moins $min groupes. Votre plus grande équipe a $team pilotes notés.';
  }

  @override
  String get wizardPilotsPerGroupProtectionOff =>
      'La protection d\'équipe est désactivée, les coéquipiers peuvent donc partager un groupe.';

  @override
  String get wizardPilotsPerGroupTitle =>
      'PILOTES PAR GROUPE · MISE À JOUR PENDANT L\'ÉDITION';

  @override
  String wizardPilotsSelected(int chosen, int total) {
    return '$chosen pilotes sélectionnés sur $total';
  }

  @override
  String get wizardPlatformDefault => 'Valeur par défaut de la plateforme';

  @override
  String get wizardPrecisionDesc =>
      'Chiffres affichés et stockés après la virgule.';

  @override
  String wizardPrecisionExample(String result) {
    return 'Exemple : 987,4567 → $result';
  }

  @override
  String get wizardPrecisionLabel => 'Précision décimale du score total';

  @override
  String get wizardProtectionImpossible =>
      'La protection d’équipe est impossible avec ces équipes';

  @override
  String wizardProtectionImpossibleBody(int team, int pilots, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max groupes',
      one: '1 groupe',
    );
    return 'Votre plus grande équipe compte $team pilotes notés, il lui faut donc $team groupes. $pilots pilotes notés remplissent au plus $_temp0 de 2 ou plus. Désactivez la protection d’équipe, modifiez les équipes ou ajoutez des pilotes.';
  }

  @override
  String get wizardPublic => 'Public';

  @override
  String get wizardPublicNeedsConnection => 'Public (nécessite une connexion)';

  @override
  String wizardPublicUnavailable(String local) {
    return 'La recherche de concours publics n\'est pas encore disponible. Copiez depuis $local pour l\'instant.';
  }

  @override
  String get wizardPublicUpdateAutomatic => 'Automatique';

  @override
  String get wizardPublicUpdateAutomaticDesc =>
      'Les résultats publics sont mis à jour au fur et à mesure de la saisie des scores.';

  @override
  String get wizardPublicUpdateDesc =>
      'Quand les résultats publics se rafraîchissent une fois le concours publié.';

  @override
  String get wizardPublicUpdateLabel => 'Politique de mise à jour publique';

  @override
  String get wizardPublicUpdateManual => 'Manuel';

  @override
  String get wizardPublicUpdateManualDesc =>
      'Les résultats publics ne sont mis à jour que lorsque vous publiez.';

  @override
  String get wizardPublicUpdateRoundCompletion => 'À la fin de la manche';

  @override
  String get wizardPublicUpdateRoundCompletionDesc =>
      'Les résultats publics sont mis à jour lorsqu\'une manche est terminée.';

  @override
  String get wizardRegionLabel => 'État / province';

  @override
  String get wizardRemoveSource => 'Supprimer la source';

  @override
  String get wizardRequired => '* Obligatoire';

  @override
  String get wizardResetToDefault => 'Réinitialiser par défaut';

  @override
  String get wizardRetry => 'Réessayer';

  @override
  String get wizardRetrySave => 'Réessayer l\'enregistrement';

  @override
  String get wizardReviewRequestsDesc =>
      'Permet aux pilotes de demander au directeur de concours de revoir un score.';

  @override
  String get wizardReviewRequestsLabel => 'Demandes de révision de score';

  @override
  String wizardRoleSet(String value, int count) {
    return 'Rôle défini sur $value pour $count participants.';
  }

  @override
  String get wizardRoundingDesc =>
      'Ce qui arrive aux chiffres au-delà de la précision choisie.';

  @override
  String get wizardRoundingLabel => 'Arrondi';

  @override
  String get wizardRoundingRound => 'Arrondir';

  @override
  String get wizardRoundingTruncate => 'Tronquer';

  @override
  String get wizardRounds => 'Manches';

  @override
  String get wizardRoundsAppendNote =>
      'Des manches peuvent être ajoutées après le début du concours.';

  @override
  String get wizardRoundsGroups => 'Manches et groupes';

  @override
  String get wizardRoundsTasksNote =>
      'Chaque manche aura une tâche à l\'étape suivante.';

  @override
  String wizardRowsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélectionnés',
      one: '1 sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get wizardScoringCard => 'Notation';

  @override
  String get wizardScoringPilots => 'Pilotes notés';

  @override
  String wizardScoringPilotsCount(int count) {
    return '$count pilotes notés';
  }

  @override
  String get wizardSecondDropAfterRound => 'Deuxième abandon après la manche';

  @override
  String get wizardSecondDropDesc =>
      'Une fois ce nombre de manches terminé, la deuxième pire manche est également exclue. Doit être plus tard que la première.';

  @override
  String get wizardSecondDropLater =>
      'Le deuxième abandon doit venir après le premier.';

  @override
  String get wizardSeededRounds => 'Manches de qualification';

  @override
  String get wizardSeededRoundsAtLeast1 => 'Au moins 1 manche de qualification';

  @override
  String get wizardSeededRoundsDesc =>
      'Manches Man-on-man volées avant le début de la qualification. Minimum 1.';

  @override
  String get wizardSeededUnavailableNote =>
      'Indisponible avec Man on Man qualifié';

  @override
  String get wizardSeededUnavailableNote2 =>
      'Man on Man qualifié n\'est plus disponible';

  @override
  String get wizardSeededUnavailableNote2Body =>
      'Les deux ne peuvent pas être combinés. Désactivez ceci si vous voulez un tirage qualifié.';

  @override
  String wizardSeededUnavailableNoteBody(String reason) {
    return '$reason Choisissez Man on Man pour utiliser la protection d\'équipe.';
  }

  @override
  String get wizardSelected => 'Sélectionné';

  @override
  String wizardShowing(int shown, int total, String query) {
    return 'Affichage de $shown sur $total correspondant à « $query »';
  }

  @override
  String wizardShowingMatching(int shown, int total, String query) {
    return 'Affichage de $shown sur $total correspondant à « $query »';
  }

  @override
  String wizardSmallGroups(int count, int size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groupes comptent moins de $size pilotes',
      one: '1 groupe compte moins de $size pilotes',
    );
    return '$_temp0';
  }

  @override
  String wizardSmallGroupsPilots(String discipline, int size, int pilots) {
    return 'Les règles $discipline demandent au moins $size pilotes par groupe, et ce concours compte $pilots pilotes notés. Vous pouvez quand même continuer.';
  }

  @override
  String wizardSmallGroupsProtection(int minimum, String discipline, int size) {
    return 'La protection des équipes est la cause : elle exige au moins $minimum groupes. Les règles $discipline exigent au moins $size pilotes par groupe. Vous pouvez quand même continuer, ou désactiver la protection des équipes.';
  }

  @override
  String wizardSmallGroupsTooMany(String discipline, int size, int groups) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: 'Avec $groups groupes',
      one: 'Avec 1 groupe',
    );
    return 'Les règles $discipline demandent au moins $size pilotes par groupe. $_temp0, chaque groupe en a assez. Vous pouvez quand même continuer.';
  }

  @override
  String get wizardSourceContest => 'Concours source';

  @override
  String wizardSourceFailed(String name) {
    return 'Impossible de charger « $name »';
  }

  @override
  String get wizardSourceFailedBody =>
      'Le concours n\'a pas été chargé. Réessayez, ou supprimez la source et continuez sans copier.';

  @override
  String get wizardSourceRemoved =>
      'Source supprimée. Vous pouvez continuer sans copier.';

  @override
  String get wizardStartDateHelp => 'Date de début';

  @override
  String get wizardStartDateLabel => 'Date de début *';

  @override
  String get wizardStartFresh => 'Commencer à neuf';

  @override
  String get wizardStepComplete => 'Terminé';

  @override
  String get wizardStepCurrent => 'Étape actuelle';

  @override
  String get wizardStepCurrentNeedsAttention =>
      'Actuel · nécessite une attention';

  @override
  String get wizardStepDetailsCopySource => 'Détails et source de copie';

  @override
  String get wizardStepDiscipline => 'Discipline';

  @override
  String get wizardStepDrawOptions => 'Options de tirage';

  @override
  String wizardStepHeader(int step, int total) {
    return 'ÉTAPE $step SUR $total';
  }

  @override
  String get wizardStepListLabel => 'Étapes de l\'assistant';

  @override
  String get wizardStepNeedsAttention => 'Nécessite une attention';

  @override
  String get wizardStepNotStarted => 'Non commencé';

  @override
  String wizardStepOf(int step, int total, String title) {
    return 'Étape $step sur $total, $title.';
  }

  @override
  String get wizardStepParticipantOptions => 'Options des participants';

  @override
  String get wizardStepParticipants => 'Participants';

  @override
  String get wizardStepScoringPublication => 'Notation et publication';

  @override
  String get wizardStepSummaryCreate => 'Résumé et création';

  @override
  String get wizardStepTasks => 'Tâches';

  @override
  String get wizardStepVisited => 'Visité';

  @override
  String wizardStepsComplete(int complete, int total) {
    return '$complete sur $total étapes terminées';
  }

  @override
  String get wizardTask => 'Tâche';

  @override
  String wizardTasksAdded(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les manches $rounds ont besoin d\'une tâche',
      one: 'La manche $rounds a besoin d\'une tâche',
    );
    return '$_temp0';
  }

  @override
  String get wizardTasksAddedBody =>
      'Vous avez augmenté le nombre de manches dans « Options de tirage ».';

  @override
  String get wizardTasksClear => 'Effacer toutes les tâches';

  @override
  String get wizardTasksCleared => 'Toutes les tâches ont été effacées.';

  @override
  String wizardTasksCopied(String contest) {
    return 'Tâches copiées de $contest';
  }

  @override
  String get wizardTasksCopiedBody =>
      'Vérifiez qu’elles conviennent à ce concours. Pour un fly-off, vous en voudrez peut-être d’autres.';

  @override
  String get wizardTasksNeedRounds =>
      'Saisissez d’abord un nombre de manches valide dans « Options de tirage ».';

  @override
  String wizardTasksRestored(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vos tâches pour les manches $rounds sont restaurées',
      one: 'Votre tâche pour la manche $rounds est restaurée',
    );
    return '$_temp0';
  }

  @override
  String get wizardTasksStepAdded =>
      'Ajoute une étape « Tâches » après « Options de tirage »';

  @override
  String get wizardTasksUndo => 'Annuler';

  @override
  String wizardTeamCount(String count) {
    return '$count comptés pour le score d\'équipe';
  }

  @override
  String get wizardTeamPilotCountHelper =>
      'Les N meilleurs pilotes par équipe composent le score d\'équipe.';

  @override
  String get wizardTeamPilotCountLabel =>
      'Pilotes comptés pour le score d\'équipe *';

  @override
  String get wizardTeamProtection => 'Protection d\'équipe';

  @override
  String get wizardTeamProtectionAvailable =>
      'La protection d\'équipe est maintenant disponible dans les options de tirage. Elle garde les coéquipiers hors du même groupe.';

  @override
  String wizardTeamProtectionDesc(int count) {
    return 'Garde les coéquipiers hors du même groupe. Nécessite au moins autant de groupes que votre plus grande équipe n\'a de pilotes ($count).';
  }

  @override
  String get wizardTeamProtectionDescOff =>
      'Garde les coéquipiers hors du même groupe.';

  @override
  String wizardTeamSet(int count) {
    return 'Équipe définie pour $count participants.';
  }

  @override
  String get wizardTeams => 'Équipes';

  @override
  String get wizardTeamsClasses => 'Équipes et classes';

  @override
  String get wizardTeamsOffNote => 'Équipes désactivées';

  @override
  String get wizardTeamsOffNoteBody =>
      'Activez Équipes dans les options des participants pour utiliser la protection d\'équipe.';

  @override
  String get wizardTeamsTurnedOff =>
      'Équipes désactivées. Les affectations d\'équipe et les non-pilotes ont été supprimés.';

  @override
  String get wizardTimeLabel => 'Temps';

  @override
  String get wizardTimeZoneDefault =>
      'Valeurs par défaut du pays, sinon le fuseau horaire de cet appareil.';

  @override
  String get wizardTimeZoneLabel => 'Fuseau horaire';

  @override
  String get wizardTurnOffAndRemove => 'Désactiver et supprimer';

  @override
  String get wizardTurnOffTeams => 'Désactiver les équipes ?';

  @override
  String wizardTurnOffTeamsAssignments(
    int count,
    String plural,
    int teams,
    String teamPlural,
  ) {
    return 'Les affectations d\'équipe sont supprimées de $count participant$plural ($teams équipe$teamPlural).';
  }

  @override
  String get wizardTurnOffTeamsGroupSize =>
      'Vérifiez la taille des groupes dans les options de tirage. La protection d\'équipe ne définit plus un minimum.';

  @override
  String wizardTurnOffTeamsNonPilots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count participants qui ne sont pas pilotes sont supprimés du concours.',
      one: '1 participant qui n\'est pas pilote est supprimé du concours.',
    );
    return '$_temp0';
  }

  @override
  String get wizardUse => 'Utiliser';

  @override
  String get wizardUseThesePilots => 'Utiliser ces pilotes';

  @override
  String get wizardValidationChooseDiscipline => 'Choisissez une discipline.';

  @override
  String wizardValidationEndDateBeforeStart(String start) {
    return 'La date de fin ne peut pas être avant la date de début ($start).';
  }

  @override
  String get wizardValidationEndDateFormat =>
      'Utilisez une date comme le 15 nov. 2026.';

  @override
  String get wizardValidationEnterEndDate => 'Saisissez une date de fin.';

  @override
  String get wizardValidationEnterName => 'Saisissez un nom de concours.';

  @override
  String get wizardValidationEnterStartDate => 'Saisissez une date de début.';

  @override
  String get wizardValidationEnterVenue => 'Saisissez le lieu ou le club hôte.';

  @override
  String wizardValidationGroupsMax(int max) {
    return 'Utilisez $max ou moins pour que chaque groupe ait au moins 2 pilotes notés.';
  }

  @override
  String wizardValidationGroupsMin(int min) {
    return 'La protection d\'équipe nécessite au moins $min groupes.';
  }

  @override
  String wizardValidationMustBeAfterRound(int round) {
    return 'Doit être après la manche $round.';
  }

  @override
  String get wizardValidationProtectionImpossible =>
      'Aucun nombre de groupes ne convient avec la protection d’équipe. Désactivez-la, modifiez les équipes ou ajoutez des pilotes.';

  @override
  String wizardValidationRoundsMax(int max) {
    return 'Saisissez $max manches ou moins.';
  }

  @override
  String get wizardValidationSeededRounds => 'Saisissez 1 ou plus.';

  @override
  String get wizardValidationStartDateFormat =>
      'Utilisez une date comme le 14 nov. 2026.';

  @override
  String get wizardValidationWholeNumber =>
      'Saisissez un nombre entier supérieur à 0.';

  @override
  String get wizardVenueHelper =>
      'Nom du lieu ou du club hôte tel qu\'il doit apparaître dans les résultats.';

  @override
  String get wizardVenueHost => 'Lieu / hôte';

  @override
  String get wizardVenueLabel => 'Lieu / hôte *';

  @override
  String get wizardVisibility => 'Visibilité';

  @override
  String get wizardYourContests => 'Vos concours';

  @override
  String get workspaceActionRefresh => 'Actualiser';

  @override
  String get workspaceActionUndo => 'Annuler';

  @override
  String get workspaceAdminLockScope =>
      'Le verrouillage bloque les modifications de la configuration, des participants, de la matrice et des scores.';

  @override
  String get workspaceAdminLocked => 'Verrouillé';

  @override
  String get workspaceAdminUnlockScope =>
      'Le déverrouillage permet à nouveau les modifications de la configuration, des participants, de la matrice et des scores.';

  @override
  String get workspaceAdminUnlocked => 'Déverrouillé';

  @override
  String get workspaceArchiveArchived => 'Archivé';

  @override
  String get workspaceArchiveButton => 'Archiver la compétition';

  @override
  String get workspaceArchiveNotArchived => 'Non archivé';

  @override
  String get workspaceArchiveScope =>
      'L\'archivage déplace une compétition de côté sur cette installation.';

  @override
  String get workspaceArchiveUnavailable =>
      'L\'archivage n\'est pas encore disponible : le serveur n\'a pas d\'action d\'archivage.';

  @override
  String get workspaceAttentionEmptySynced =>
      'Chaque manche terminée a tous ses scores, aucune demande de révision n\'est en attente, et tout est synchronisé.';

  @override
  String get workspaceAttentionEmptyText =>
      'Chaque manche terminée a tous ses scores, aucune demande de révision n\'est en attente.';

  @override
  String get workspaceAttentionIncomplete => 'Cette liste peut être incomplète';

  @override
  String get workspaceAttentionLoading =>
      'Vérification de ce qui nécessite une attention…';

  @override
  String get workspaceAttentionTitle => 'Nécessite une attention';

  @override
  String get workspaceAttentionUnknown =>
      'Impossible de déterminer ce qui nécessite une attention';

  @override
  String get workspaceBannerOfflineLocal =>
      'Hors ligne. La notation et les autres contrôles continuent de fonctionner sur cet appareil et se synchroniseront lorsque vous serez de nouveau en ligne. La publication, la visibilité et le retrait nécessitent une connexion.';

  @override
  String get workspaceBannerOfflineNoLocal =>
      'Hors ligne. Les modifications ne peuvent pas être enregistrées tant que vous n\'êtes pas de nouveau en ligne ; ce qui s\'affiche à l\'écran peut être obsolète.';

  @override
  String workspaceBannerStaleChange(String change) {
    return 'Votre modification de $change n\'a pas été appliquée. Cette page est obsolète.';
  }

  @override
  String get workspaceBannerStaleRefresh => 'Actualiser';

  @override
  String get workspaceBannerTryAgain => 'Réessayer';

  @override
  String workspaceBannerUnreachable(String copyTime) {
    return 'Impossible de joindre le serveur Soar Score. Affichage de la copie de cet appareil datant de $copyTime. La notation fonctionne toujours ici et se synchronisera ; la publication, la visibilité et le retrait sont désactivés tant que le serveur n\'est pas de retour.';
  }

  @override
  String get workspaceChecklistLoadFailed =>
      'La liste de configuration n\'a pas pu être chargée.';

  @override
  String get workspaceChecklistLoading =>
      'Chargement de la liste de configuration…';

  @override
  String get workspaceChecklistOptional => 'Facultatif';

  @override
  String get workspaceChecklistOptionalNote =>
      'Non nécessaire pour lancer la compétition';

  @override
  String get workspaceChecklistTitle => 'Liste de configuration';

  @override
  String get workspaceCompleteAllClear =>
      'Chaque vol a un score et chaque tour a été volé.';

  @override
  String get workspaceCompleteBody =>
      'La finalisation ferme la notation des participants et met fin au masquage des résultats. Il n\'y a pas de retour possible à l\'état En cours. Les corrections de scores autorisées restent possibles.';

  @override
  String get workspaceCompleteButton => 'Finaliser la compétition';

  @override
  String workspaceCompleteFewRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Seulement $count manches ont été volées',
      one: 'Seulement 1 manche a été volée',
      zero: 'Aucune manche n’a été volée',
    );
    return '$_temp0';
  }

  @override
  String get workspaceCompleteLifecycle => 'Cycle de vie : En cours → Finalisé';

  @override
  String workspaceCompleteMissingScores(int count, String word) {
    return '• $count$word sans score';
  }

  @override
  String get workspaceCompleteScope =>
      'La finalisation met fin à la compétition : la notation est fermée et les résultats sont définitifs.';

  @override
  String get workspaceCompleteScoresUnknown =>
      'Les scores n\'ont pas pu être chargés, les scores manquants et les tours non volés ne sont donc pas listés.';

  @override
  String get workspaceCompleteStillOpen => 'Encore ouvert :';

  @override
  String get workspaceCompleteTitle => 'Finaliser la compétition ?';

  @override
  String workspaceCompleteUnflownRounds(String word, String rounds) {
    return '• $word$rounds non volés';
  }

  @override
  String get workspaceControlAdministration => 'Administration';

  @override
  String get workspaceControlArchive => 'Archiver';

  @override
  String workspaceControlGoesHere(String label) {
    return '$label va ici';
  }

  @override
  String get workspaceControlLifecycle => 'Cycle de vie';

  @override
  String get workspaceControlNow => 'Actuellement : ';

  @override
  String get workspaceControlPublication => 'Publication';

  @override
  String get workspaceControlResults => 'Résultats globaux';

  @override
  String get workspaceControlScoring => 'Notation des participants';

  @override
  String get workspaceFactsDates => 'Dates';

  @override
  String get workspaceFactsHost => 'Hôte';

  @override
  String get workspaceFactsLocation => 'Lieu';

  @override
  String get workspaceFactsTimezone => 'Fuseau horaire';

  @override
  String get workspaceFactsTitle => 'Compétition';

  @override
  String workspaceLoadFailedBody(String message) {
    return '$message Rien n\'a changé.';
  }

  @override
  String get workspaceLoadFailedRetry => 'Réessayer';

  @override
  String get workspaceLoadFailedTitle =>
      'Impossible de charger cette compétition';

  @override
  String get workspaceLoadingLabel => 'Chargement de la compétition';

  @override
  String get workspaceLockBody =>
      'La compétition peut toujours être consultée et publiée. Le verrouillage ne la finalise pas et ne ferme pas la notation des participants.';

  @override
  String get workspaceLockButton => 'Verrouiller l\'administration';

  @override
  String get workspaceLockConfigItem => '• Configuration de la compétition';

  @override
  String get workspaceLockLifecycle =>
      'Administration : Déverrouillé → Verrouillé';

  @override
  String get workspaceLockMatrixItem => '• La matrice et ses affectations';

  @override
  String get workspaceLockParticipantsItem => '• Participants et leurs rôles';

  @override
  String get workspaceLockRejected =>
      'Tant que verrouillé, ces modifications sont rejetées :';

  @override
  String get workspaceLockScoresItem => '• Scores';

  @override
  String get workspaceLockTitle => 'Verrouiller l\'administration ?';

  @override
  String get workspaceNextStepFailed =>
      'L\'étape suivante n\'a pas pu être déterminée.';

  @override
  String get workspaceNextStepLoading => 'Détermination de l\'étape suivante…';

  @override
  String get workspaceNextStepUnavailable =>
      'Certaines informations n\'ont pas pu être chargées.';

  @override
  String get workspaceNoApiClient => 'Aucun client API n\'est disponible.';

  @override
  String get workspaceNotFoundBack => 'Retour aux compétitions';

  @override
  String get workspaceNotFoundBody =>
      'Ce lien ne correspond à aucune compétition sur cet appareil ou sur le serveur. Elle a peut-être été supprimée, ou le lien est incomplet.';

  @override
  String get workspaceNotFoundTitle => 'Compétition introuvable';

  @override
  String get workspaceRetry => 'Réessayer';

  @override
  String get workspaceScoringCloseScope =>
      'La fermeture empêche les pilotes et les assistants de saisir leurs propres scores.';

  @override
  String get workspaceScoringClosed => 'Fermé';

  @override
  String get workspaceScoringOpen => 'Ouvert';

  @override
  String get workspaceScoringOpenScope =>
      'L\'ouverture permet aux pilotes et aux assistants de saisir leurs propres scores.';

  @override
  String get workspaceSectionActivity => 'Activité récente';

  @override
  String get workspaceSectionAttention => 'Nécessite une attention';

  @override
  String get workspaceSectionChecklist => 'Liste de configuration';

  @override
  String get workspaceSectionControls => 'Contrôles de la compétition';

  @override
  String get workspaceSectionFacts => 'Informations sur la compétition';

  @override
  String workspaceSectionGoesHere(String label) {
    return '$label va ici';
  }

  @override
  String get workspaceSectionInvitations => 'Invitations pilotes';

  @override
  String get workspaceSectionNextStep => 'Étape suivante';

  @override
  String get workspaceSectionProgress => 'Progression du tour';

  @override
  String get workspaceStatusTitle => 'Statut';

  @override
  String get workspaceSuggestionDismissed =>
      'Suggestion ignorée. Elle réapparaîtra si 48 heures supplémentaires passent sans scores.';

  @override
  String get workspaceTasksChoose => 'Choisir les tâches';

  @override
  String get workspaceTasksLocked =>
      'L’administration est verrouillée : les tâches ne peuvent pas changer tant que vous ne la déverrouillez pas.';

  @override
  String get workspaceTasksNeeded =>
      'Chaque manche a besoin d’une tâche avant le tirage de la matrice. Choisissez-les sur la page Matrice.';

  @override
  String workspaceTasksReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count manches, toutes avec une tâche.',
      one: '1 manche, avec une tâche.',
    );
    return '$_temp0';
  }

  @override
  String workspaceTasksRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count manches',
      one: '1 manche',
    );
    return '$_temp0';
  }

  @override
  String get workspaceTasksThen => 'Choisissez ensuite les tâches.';
}
