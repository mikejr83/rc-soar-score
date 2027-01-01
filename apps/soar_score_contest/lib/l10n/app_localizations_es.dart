// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get aboutHeading => 'Acerca de';

  @override
  String get aboutLicencesOnThisDevice => 'Licencias en este dispositivo';

  @override
  String get aboutLicencesOnThisDeviceHint => 'Funciona sin conexión a la red';

  @override
  String get aboutLinkFailed =>
      'No se pudo abrir el enlace. Comprueba tu conexión a la red e inténtalo de nuevo.';

  @override
  String get aboutOpenSourceLicences => 'Licencias de código abierto';

  @override
  String get aboutOpenSourceLicencesHint =>
      'Abre la lista en el sitio web de RC Soar Score';

  @override
  String get aboutPrivacyPolicy => 'Política de privacidad';

  @override
  String get aboutSourceCode => 'Código fuente (AGPL-3.0)';

  @override
  String get aboutSupport => 'Obtener soporte';

  @override
  String get aboutTermsOfService => 'Términos del servicio';

  @override
  String get accountSyncIntro =>
      'Las decisiones que sus dispositivos no pudieron tomar por sí mismos esperan aquí.';

  @override
  String activityActorAccount(String id) {
    return 'Cuenta $id';
  }

  @override
  String get activityActorSystem => 'Sistema';

  @override
  String get activityActorYou => 'Tú';

  @override
  String activityCloseScoring(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Cerraste la puntuación de participantes',
      'other': 'Se cerró la puntuación de participantes',
    });
    return '$_temp0';
  }

  @override
  String activityComplete(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you':
          'Completaste el concurso. Se cerró la puntuación de participantes.',
      'other':
          'Se completó el concurso. Se cerró la puntuación de participantes.',
    });
    return '$_temp0';
  }

  @override
  String activityConfigurationSaved(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Guardaste la configuración del concurso',
      'other': 'Se guardó la configuración del concurso',
    });
    return '$_temp0';
  }

  @override
  String get activityEmpty => 'Aún no ha ocurrido nada';

  @override
  String get activityFailed => 'No se pudo cargar la actividad reciente.';

  @override
  String get activityFilterAll => 'Todo';

  @override
  String get activityFilterConfiguration => 'Configuración';

  @override
  String get activityFilterContest => 'Concurso y pilotos';

  @override
  String get activityFilterLabel => 'Mostrar';

  @override
  String get activityFilterMatrix => 'Matriz';

  @override
  String get activityFilterPublication => 'Publicación';

  @override
  String get activityFilterScores => 'Correcciones de puntuación';

  @override
  String get activityHeading => 'Actividad reciente';

  @override
  String get activityLoading => 'Cargando actividad reciente…';

  @override
  String activityLock(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Bloqueaste la administración',
      'other': 'Se bloqueó la administración',
    });
    return '$_temp0';
  }

  @override
  String activityMatrixDrawn(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Sorteaste la matriz',
      'other': 'Se sorteó la matriz',
    });
    return '$_temp0';
  }

  @override
  String activityOpenScoring(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Abriste la puntuación de participantes',
      'other': 'Se abrió la puntuación de participantes',
    });
    return '$_temp0';
  }

  @override
  String get activityPageEmpty => 'Aún no ha ocurrido nada';

  @override
  String get activityPageEmptyFiltered => 'No hay actividad de este tipo';

  @override
  String get activityPageEmptyFilteredBody => 'Elige otro tipo o muestra todo.';

  @override
  String get activityPageEnd => 'Eso es todo';

  @override
  String get activityPageFailed => 'No se pudo cargar la actividad';

  @override
  String get activityPageIncomplete =>
      'No se pudieron cargar los resultados publicados, por lo que es posible que falten publicaciones en esta lista.';

  @override
  String get activityPageIntro =>
      'Todo lo que hicieron los directores del concurso, lo más reciente primero. Las horas están en la zona horaria del concurso.';

  @override
  String get activityPageLoadMore => 'Cargar más';

  @override
  String get activityPageLoading => 'Cargando actividad…';

  @override
  String get activityPageMoreFailed => 'No se pudo cargar más actividad.';

  @override
  String get activityPageNotFound => 'No se encontró este concurso';

  @override
  String get activityPageOffline =>
      'Estás sin conexión. Mostrando lo que se cargó; Reintentar funcionará cuando vuelvas a estar en línea.';

  @override
  String get activityPageShowEverything => 'Mostrar todo';

  @override
  String activityPilotReinstated(String actor, String pilot) {
    String _temp0 = intl.Intl.selectLogic(pilot, {
      'none': 'un piloto',
      'other': 'al piloto $pilot',
    });
    String _temp1 = intl.Intl.selectLogic(pilot, {
      'none': 'Un piloto',
      'other': 'El piloto $pilot',
    });
    String _temp2 = intl.Intl.selectLogic(actor, {
      'you': 'Rehabilitaste $_temp0',
      'other': '$_temp1 fue rehabilitado',
    });
    return '$_temp2';
  }

  @override
  String activityPilotRetired(String actor, String pilot, int round) {
    String _temp0 = intl.Intl.selectLogic(pilot, {
      'none': 'un piloto',
      'other': 'al piloto $pilot',
    });
    String _temp1 = intl.Intl.selectLogic(pilot, {
      'none': 'Un piloto',
      'other': 'El piloto $pilot',
    });
    String _temp2 = intl.Intl.selectLogic(actor, {
      'you': 'Retiraste $_temp0 de la ronda $round',
      'other': '$_temp1 fue retirado de la ronda $round',
    });
    return '$_temp2';
  }

  @override
  String activityPublication(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Actualizaste los resultados publicados',
      'other': 'Se actualizaron los resultados publicados',
    });
    return '$_temp0';
  }

  @override
  String get activityRetry => 'Reintentar';

  @override
  String activityScoreCorrected(String actor, String pilot, int round) {
    String _temp0 = intl.Intl.selectLogic(pilot, {
      'none': 'un piloto',
      'other': 'el piloto $pilot',
    });
    String _temp1 = intl.Intl.selectLogic(pilot, {
      'none': 'un piloto',
      'other': 'el piloto $pilot',
    });
    String _temp2 = intl.Intl.selectLogic(actor, {
      'you': 'Corregiste una puntuación de $_temp0 en la ronda $round',
      'other': 'Se corrigió una puntuación de $_temp1 en la ronda $round',
    });
    return '$_temp2';
  }

  @override
  String activityUnlock(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Desbloqueaste la administración',
      'other': 'Se desbloqueó la administración',
    });
    return '$_temp0';
  }

  @override
  String get activityViewAll => 'Ver todo';

  @override
  String get appearanceDescription =>
      'Elige un aspecto claro u oscuro, o sigue a tu dispositivo. Esto se guarda en este dispositivo para tu cuenta y no se comparte con otros dispositivos.';

  @override
  String get appearanceHeading => 'Apariencia';

  @override
  String get cancelButton => 'Cancelar';

  @override
  String get cardsAddTeam => 'Añadir un equipo';

  @override
  String get cardsAddTeamHint =>
      'Añadir los pilotos de un equipo a la selección';

  @override
  String get cardsAutomatic => 'Automático';

  @override
  String cardsCardSemantics(String pilot) {
    return 'Tarjeta de puntuación, $pilot';
  }

  @override
  String get cardsClearShown => 'Borrar seleccionados';

  @override
  String get cardsFourPerPage => 'Cuatro por página';

  @override
  String get cardsGroup => 'Tarjetas';

  @override
  String get cardsHalfPage => 'Tarjetas de media página';

  @override
  String get cardsIncludeRetired => 'Incluir pilotos retirados';

  @override
  String get cardsIncludeRetiredHelp =>
      'Los pilotos retirados están marcados como «Retirado» en sus tarjetas.';

  @override
  String cardsMarginLabel(String label) {
    return 'Margen $label';
  }

  @override
  String get cardsMarginStandard => 'Estándar';

  @override
  String get cardsMarginStandardHelp =>
      '6,35 mm (¼ in) desde el borde del papel.';

  @override
  String get cardsMarginWide => 'Ancho';

  @override
  String get cardsMarginWideHelp =>
      '10 mm desde el borde del papel, para una impresora que recorta las tarjetas.';

  @override
  String get cardsNoCards => 'Sin tarjetas';

  @override
  String cardsNoPilotMatches(String query) {
    return 'Ningún piloto coincide con «$query».';
  }

  @override
  String get cardsNoPilotsYet => 'Aún no hay pilotos en este concurso.';

  @override
  String get cardsNoRoundsInRange => 'No hay rondas en el rango.';

  @override
  String get cardsOptions => 'Opciones';

  @override
  String cardsPageLabel(int page, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tarjetas',
      one: 'tarjeta',
    );
    return 'Página $page, $count $_temp0';
  }

  @override
  String cardsPilotCount(int count, int total) {
    return '$count de $total seleccionados';
  }

  @override
  String get cardsPilotList => 'Lista de pilotos';

  @override
  String get cardsPilotsHeading => 'Pilotos';

  @override
  String get cardsPrefill => 'Precargar';

  @override
  String get cardsPrefillHelp =>
      'Imprime las puntuaciones ya introducidas para que los pilotos puedan verificarlas.';

  @override
  String get cardsPrefillUnavailable =>
      'Aún no se han introducido puntuaciones.';

  @override
  String get cardsQrLabel => 'Código QR, escanear para introducir puntuaciones';

  @override
  String get cardsQuarterPage => 'Tarjetas de cuarto de página';

  @override
  String get cardsRetired => 'Retirado';

  @override
  String cardsRetiredLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pilotos retirados están',
      one: 'piloto retirado está',
    );
    return '$count $_temp0 excluido(s).';
  }

  @override
  String cardsRoundsFitFour(int rounds, int max) {
    return '$rounds rondas caben cuatro por página (hasta $max con filas de 8 mm).';
  }

  @override
  String cardsRoundsHalfPage(int rounds, int max) {
    return '$rounds rondas en tarjetas de media página. Hasta $max caben.';
  }

  @override
  String cardsRoundsNotFour(int rounds, int max) {
    return '$rounds rondas no caben cuatro por página; usando dos. Cuatro admite hasta $max.';
  }

  @override
  String get cardsRowsUnderEight => 'Las filas serían de menos de 8 mm';

  @override
  String get cardsScanToEnter => 'Escanear para introducir puntuaciones';

  @override
  String cardsScoresNotPrintedLead(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Puntuaciones no impresas para las rondas $rounds.',
      one: 'Puntuaciones no impresas para la ronda $rounds.',
    );
    return '$_temp0';
  }

  @override
  String get cardsScoresNotPrintedText =>
      'Allí cuenta un re-vuelo y no se pudo confirmar qué vuelo cuenta (los resultados se están recalculando o no se pudieron leer). Vuelva a abrir el informe en un momento; las tarjetas en blanco no se ven afectadas.';

  @override
  String get cardsSearchPilots => 'Buscar pilotos';

  @override
  String get cardsSelectAll => 'Seleccionar todos';

  @override
  String get cardsSelectNone => 'Seleccionar ninguno';

  @override
  String cardsSelectShown(int count) {
    return 'Seleccionar $count mostrados';
  }

  @override
  String cardsSummary(int cards, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: 'cards',
      one: 'tarjeta',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'pages',
      one: 'página',
    );
    return '$cards $_temp0 · $pages $_temp1';
  }

  @override
  String get cardsTooManyRounds => 'Demasiadas rondas';

  @override
  String cardsTooManyRoundsMessage(int max) {
    return 'Este concurso tiene demasiadas rondas para una tarjeta de puntuación. Una tarjeta de media página admite hasta $max rondas con la altura mínima de fila de 8 mm.';
  }

  @override
  String get cardsTwoPerPage => 'Dos por página';

  @override
  String get cardsUsingFourPerPage => 'Usando cuatro por página';

  @override
  String get cardsUsingTwoPerPage => 'Usando dos por página';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get commonKeepOpen => 'Mantener abierto';

  @override
  String get commonOk => 'Aceptar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonUndo => 'Deshacer';

  @override
  String get competitionImportCancelReading => 'Cancelar';

  @override
  String competitionImportChosenCount(int count) {
    return '$count elegidas';
  }

  @override
  String get competitionImportCompleted =>
      'Marcar la competición como Completada';

  @override
  String get competitionImportConfirm => 'Importar';

  @override
  String get competitionImportContinue => 'Continuar';

  @override
  String get competitionImportFailConfigInvalid =>
      'Sus ajustes no son válidos para las reglas de puntuación.';

  @override
  String competitionImportFailDrawParticipant(String pilots) {
    return 'Los pilotos que volaron o fueron sorteados no se eligieron en el paso de pilotos (números de piloto de GliderScore $pilots). Importe de nuevo y agréguelos.';
  }

  @override
  String get competitionImportFailNoAccount =>
      'No hay una cuenta que posea la competición.';

  @override
  String get competitionImportFailNotImportable =>
      'Esta competición no se puede importar.';

  @override
  String get competitionImportFailOther =>
      'Algo salió mal y no se conservó nada de esta competición.';

  @override
  String get competitionImportFailProfileMissing =>
      'Un participante que eligió ya no está en su lista.';

  @override
  String get competitionImportFailProfileUnavailable =>
      'No hay reglas de puntuación disponibles para esta clase.';

  @override
  String get competitionImportNothingImportable =>
      'Este archivo no tiene ninguna competición que se pueda importar.';

  @override
  String competitionImportReading(String file) {
    return 'Leyendo $file…';
  }

  @override
  String get competitionImportReasonClassNotSupportedYet =>
      'Esta clase aún no se importa.';

  @override
  String get competitionImportReasonClassOutOfScope =>
      'Soar Score no admite esta clase.';

  @override
  String get competitionImportReasonClassUnknown =>
      'Esta clase no es conocida.';

  @override
  String get competitionImportReasonConfigInvalid =>
      'Los ajustes de esta competición no son válidos.';

  @override
  String get competitionImportReasonConfigMissing =>
      'Los ajustes de esta competición faltan en el archivo.';

  @override
  String get competitionImportReasonDateMissing =>
      'Esta competición no tiene fecha.';

  @override
  String competitionImportReasonFlights(String detail) {
    return 'Algunas puntuaciones no se pueden convertir en puntuaciones de Soar Score: $detail';
  }

  @override
  String get competitionImportReasonMoved =>
      'Un vuelo se movió a otra ronda en GliderScore. Los vuelos movidos no se pueden importar.';

  @override
  String get competitionImportReasonNoParticipants =>
      'Nadie en esta competición se puede importar.';

  @override
  String get competitionImportReasonNoScores =>
      'Las puntuaciones de esta competición no están en el archivo.';

  @override
  String get competitionImportReasonOther =>
      'Esta competición no se puede importar.';

  @override
  String get competitionImportReasonReflights =>
      'Esta competición tiene un re-vuelo que no cubre un grupo completo. Esos no se pueden importar.';

  @override
  String get competitionImportReasonRounds =>
      'Las rondas o vuelos de esta competición no están en un formato que se pueda importar.';

  @override
  String get competitionImportRefuseConfirm =>
      'La competición se cambió en Soar Score. Confirme el reemplazo e inténtelo de nuevo.';

  @override
  String get competitionImportRefuseNotRestorable =>
      'La competición a reemplazar no es una creada por una importación.';

  @override
  String competitionImportRowFlights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vuelos puntuados',
      one: '1 vuelo puntuado',
      zero: 'sin vuelos puntuados',
    );
    return '$_temp0';
  }

  @override
  String get competitionImportSelectNone => 'Seleccionar ninguno';

  @override
  String get competitionImportSummaryCheck =>
      'Soar Score recalcula cada vuelo y lo compara con la puntuación de GliderScore. Si uno difiere, no se conserva nada de esa competición.';

  @override
  String get competitionImportWarningDrops =>
      'Las rondas descartadas de esta competición difieren de la regla FAI para la clase. El concurso conserva el ajuste de GliderScore.';

  @override
  String competitionImportWarningLanding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count valores de aterrizaje no están en la tabla de aterrizajes y se excluyen.',
      one: '1 valor de aterrizaje no está en la tabla de aterrizajes y se excluye.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningReflights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count re-vuelos se importan como grupos adicionales después de los grupos regulares de sus rondas.',
      one: '1 re-vuelo se importa como un grupo adicional después de los grupos regulares de su ronda.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningRestart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count vuelos tienen un reinicio del motor que GliderScore no contó. Sus puntuaciones se conservan.',
      one: '1 vuelo tiene un reinicio del motor que GliderScore no contó. Su puntuación se conserva.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningRetirement(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count pilotos están marcados como retirados. La ronda de la que se retiraron se toma de su última puntuación.',
      one: '1 piloto está marcado como retirado. La ronda de la que se retiró se toma de su última puntuación.',
    );
    return '$_temp0';
  }

  @override
  String get competitionImportWarningTeamNames =>
      'Los equipos se nombran Equipo 1, Equipo 2, etc., porque GliderScore no tiene nombres de equipos. Puede renombrarlos después.';

  @override
  String competitionImportWarningUnflown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rondas tienen vuelos sin puntuación.',
      one: '1 ronda tiene vuelos sin puntuación.',
    );
    return '$_temp0';
  }

  @override
  String get competitionImportWarningWorkingTime =>
      'GliderScore no registra un tiempo de trabajo para esta clase. El concurso usa el tiempo de trabajo FAI de 9:00.';

  @override
  String competitionImportWarningZero(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count vuelos no tienen tiempo, aterrizaje ni penalización y se importan como ceros.',
      one: '1 vuelo no tiene tiempo, aterrizaje ni penalización y se importa como un cero.',
    );
    return '$_temp0';
  }

  @override
  String get configActionClosing => 'Cerrando la aplicación';

  @override
  String get configActionLeaving => 'Saliendo';

  @override
  String get configAdminLockedBody =>
      'La configuración es de solo lectura mientras la administración esté bloqueada. Desbloquéela desde Workspace.';

  @override
  String get configAdminLockedTitle => 'La administración está bloqueada';

  @override
  String configBarErrorItem(String label, String value) {
    return '$label: $value';
  }

  @override
  String configBarFixErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errores',
      one: '1 error',
    );
    return 'Corrija $_temp0 para guardar';
  }

  @override
  String get configBarMatrixChip =>
      'Hace que la matriz dibujada quede desactualizada';

  @override
  String get configBarNoEffectChip => 'Sin efecto en la matriz o resultados';

  @override
  String get configBarRecalcChip => 'Recalcula todos los resultados';

  @override
  String get configBarRetry => 'Reintentar';

  @override
  String get configBarSaveFailed => 'No se pudo guardar la configuración';

  @override
  String configBarSaveFailedSub(String error) {
    return '$error Se conserva cada valor que ingresó.';
  }

  @override
  String get configBarSaveShort => 'Guardando…';

  @override
  String get configBarSaving => 'Guardando configuración…';

  @override
  String get configBarSavingLocked =>
      'La página está bloqueada hasta que termine el guardado.';

  @override
  String get configBarSavingProgress => 'Guardando configuración';

  @override
  String configBarSettingsNeedFixing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ajustes necesitan',
      one: '1 ajuste necesita',
    );
    return '$_temp0 corrección antes de poder guardar';
  }

  @override
  String configBarUnsaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios sin guardar',
      one: '1 cambio sin guardar',
    );
    return '$_temp0';
  }

  @override
  String get configBarUnsavedLabel => 'Cambios sin guardar';

  @override
  String get configBlockedTeamProtection =>
      'No disponible mientras la protección de equipo esté activada. Los grupos sembrados se forman por puntuación, por lo que los compañeros de equipo pueden tener que volar juntos.';

  @override
  String get configChangeInWorkspace => 'Cambiar en Workspace';

  @override
  String get configChangesDiscarded => 'Cambios descartados.';

  @override
  String get configChipError => 'Error';

  @override
  String get configChipHouseRule => 'Regla de la casa';

  @override
  String get configChipUnsaved => 'Sin guardar';

  @override
  String get configCloseAndDiscard => 'Cerrar y descartar';

  @override
  String get configCompletedBody =>
      'La configuración es de solo lectura. Solo quedan correcciones de puntuación, y estas se realizan en la página Puntuación.';

  @override
  String get configCompletedTitle => 'Concurso completado';

  @override
  String configDefaultMatches(String label) {
    return 'Cada opción coincide con $label';
  }

  @override
  String get configDetailsSaved => 'Detalles del concurso guardados.';

  @override
  String get configDiscardAndLeave => 'Descartar y salir';

  @override
  String get configDrawPurposeTasks =>
      'Cómo la página Matriz reparte a los pilotos en grupos, y la tarea de cada ronda.';

  @override
  String get configFixTurnOffTeamProtection =>
      'Desactivar protección de equipo';

  @override
  String get configFixedChip => 'Fijo';

  @override
  String configFixedChipSemantics(String reason) {
    return 'Fijo: $reason';
  }

  @override
  String get configGoToMatrix => 'Ir a la matriz';

  @override
  String get configGoToWorkspace => 'Ir a Workspace';

  @override
  String configHouseRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reglas de la casa',
      one: '1 regla de la casa',
    );
    return '$_temp0';
  }

  @override
  String get configKeepEditing => 'Seguir editando';

  @override
  String get configLandingChange => 'Cambiar tabla';

  @override
  String get configLandingChoose => 'Elegir tabla';

  @override
  String get configLandingEntries => 'Entradas';

  @override
  String configLandingEntriesCount(int count) {
    return '$count entradas';
  }

  @override
  String configLandingEntriesLabel(String name) {
    return '$name entradas';
  }

  @override
  String get configLandingHideEntries => 'Ocultar entradas';

  @override
  String get configLandingKeyHeaderFeet => 'Distancia (ft)';

  @override
  String get configLandingKeyHeaderMeters => 'Distancia (m)';

  @override
  String get configLandingKeyHeaderPoints => 'Clave de aterrizaje';

  @override
  String get configLandingNoEntries => 'Sin entradas';

  @override
  String get configLandingNoTable =>
      'No se ha elegido ninguna tabla de aterrizaje. Los puntuadores no pueden registrar bonificaciones de aterrizaje hasta que se configure una.';

  @override
  String get configLandingNone => 'Ninguna';

  @override
  String configLandingNotDefault(
    String defaultLabel,
    String name,
    String unit,
  ) {
    return 'No es $defaultLabel ($name). No hay problema; cualquier tabla funciona para cualquier disciplina. La unidad es $unit.';
  }

  @override
  String get configLandingOutdatesMatrix =>
      'Guardar hace que la matriz dibujada quede desactualizada.';

  @override
  String get configLandingPointsRange => 'Rango de puntos';

  @override
  String configLandingPointsRangeValue(int low, int high) {
    return '$low–$high puntos';
  }

  @override
  String configLandingSaved(String name) {
    return 'Guardado: $name';
  }

  @override
  String get configLandingShowEntries => 'Mostrar entradas';

  @override
  String get configLandingUnit => 'Unidad';

  @override
  String configLeaveBody(
    int count,
    String changes,
    String sections,
    String action,
  ) {
    return 'Tienes $count$changes sin guardar en $sections. $action los descarta.';
  }

  @override
  String get configLeaveTitle => '¿Salir sin guardar?';

  @override
  String get configLoadFailed => 'No se pudo cargar la configuración.';

  @override
  String get configLoading => 'Cargando la configuración';

  @override
  String get configMatrixReadiness => 'Preparación de la matriz';

  @override
  String get configNotSavedBody =>
      'Este concurso no tiene una configuración guardada, y su disciplina no puede elegirse en esta página. Cree el concurso nuevamente con el asistente de nuevo concurso para configurar una.';

  @override
  String get configNotSavedTitle => 'Configuración aún no guardada';

  @override
  String configNoteCleared(String label, String saved) {
    return '$label ($saved) está oculto y se borrará al guardar.';
  }

  @override
  String configNoteDropOne(String round1) {
    return 'Descarte la peor ronda después de la ronda $round1.';
  }

  @override
  String configNoteDropTwo(String round1, String round2) {
    return 'Descarte la peor ronda después de la ronda $round1, y una segunda después de la ronda $round2.';
  }

  @override
  String get configNoteDropsChecked =>
      'Verificado contra las rondas dibujadas en la página Matriz.';

  @override
  String configNoteDuration(String display, int seconds) {
    return 'Ingresado como minutos:segundos. $display = $seconds s.';
  }

  @override
  String configNoteExample(String result, String mode) {
    return 'Ejemplo: 987.654 → $result$mode';
  }

  @override
  String configNoteHouseRule(String label, String official, String seconds) {
    return '$label: $official$seconds.';
  }

  @override
  String get configNoteMotorRestart =>
      'Una ronda con reinicio de motor no se puede descartar (Modo de reinicio de motor: Permitido, no descartado).';

  @override
  String get configNoteNoDrops => 'No se descartan rondas.';

  @override
  String get configNoteNumbersFixed =>
      'Los números asignados en el sorteo no cambian.';

  @override
  String get configNoteRecalculates =>
      'Guardar recalcula todos los resultados.';

  @override
  String configNoteResetTo(String label) {
    return 'Restablecer a $label';
  }

  @override
  String get configNoteRounded => '(redondeado)';

  @override
  String configNoteSaved(String value) {
    return 'Guardado: $value';
  }

  @override
  String get configNoteTeamProtectionSeeded =>
      'No disponible con Sembrado Hombre contra Hombre. Los grupos sembrados se forman por puntuación, por lo que los compañeros de equipo pueden tener que volar juntos.';

  @override
  String get configNoteTeamProtectionSize =>
      'Los grupos por ronda, configurados en la página Matriz, deben ser al menos del tamaño del equipo más grande.';

  @override
  String get configNoteTruncated => '(truncado)';

  @override
  String get configNoteUseManOnMan => 'Usar Hombre contra Hombre en su lugar';

  @override
  String get configOpenLandings => 'Abrir Aterrizajes';

  @override
  String get configOpenParticipants => 'Abrir Participantes';

  @override
  String get configParticipantsEditedThere =>
      'Los participantes se editan allí.';

  @override
  String configParticipantsMinPilotsNote(int count) {
    return 'Una matriz necesita al menos 2 pilotos de puntuación. Este concurso tiene $count.';
  }

  @override
  String get configParticipantsOther => 'Otros participantes';

  @override
  String get configParticipantsScoringPilots => 'Pilotos de puntuación';

  @override
  String get configParticipantsTeams => 'Equipos';

  @override
  String get configSaveConfirm => 'Guardar configuración';

  @override
  String get configSaveMatrixHead => 'La matriz dibujada queda desactualizada';

  @override
  String configSaveMatrixRevision(int revision) {
    return ' (revisión $revision)';
  }

  @override
  String configSaveMatrixText(String names, String revision) {
    return '$names cambiado. La matriz dibujada$revision ya no coincide; redibuje las rondas sin puntuar en la página Matriz.';
  }

  @override
  String configSaveOtherText(String names) {
    return 'También se guardará, sin efecto en la matriz o resultados: $names.';
  }

  @override
  String get configSaveTitle => '¿Guardar configuración?';

  @override
  String configSavedRevision(int revision, String warning) {
    return 'Configuración guardada como revisión $revision.$warning';
  }

  @override
  String get configScoringStartedBody =>
      'Los ajustes estructurales, las opciones de disciplina y la tabla de aterrizaje están fijos. Los ajustes de puntuación aún pueden cambiar; guardarlos recalcula todos los resultados.';

  @override
  String get configScoringStartedTitle => 'La puntuación ha comenzado';

  @override
  String get configStateAdminLockedDetail =>
      'La configuración, los participantes y la matriz son de solo lectura.';

  @override
  String get configStateAdminUnlockedDetail =>
      'El concurso puede ser administrado.';

  @override
  String get configStateScoringClosedDetail =>
      'Los participantes no pueden enviar puntuaciones.';

  @override
  String get configStateScoringOpenDetail =>
      'Los participantes pueden enviar puntuaciones.';

  @override
  String get configSummaryOnly => 'Solo resumen';

  @override
  String get configTasksChange => 'Cambiar en la página Matriz';

  @override
  String get configTasksHelp =>
      'Cada ronda se vuela con una tarea. Las tareas se eligen en la página Matriz.';

  @override
  String get configTasksNone => 'Aún no hay tareas elegidas';

  @override
  String get configTasksTitle => 'Tareas de las rondas';

  @override
  String configUpdatedRevision(int revision) {
    return 'La revisión $revision se guardó desde otro dispositivo. Esta página ahora muestra la última versión. Sus cambios sin guardar se conservan; verifíquelos antes de guardar de nuevo.';
  }

  @override
  String get configUpdatedText =>
      'Este concurso fue cambiado desde otro dispositivo. Esta página ahora muestra la última versión. Sus cambios sin guardar se conservan.';

  @override
  String get configUpdatedTitle => 'Configuración actualizada';

  @override
  String contestDateRange(String start, String end) {
    return 'de $start a $end';
  }

  @override
  String contestListCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count concursos',
      one: '1 concurso',
    );
    return '$_temp0';
  }

  @override
  String get contestListHeading => 'Concursos';

  @override
  String get contestParticipantsAddAfterDrawTitle =>
      '¿Añadir después del sorteo?';

  @override
  String contestParticipantsAddBody(String name, String asRole) {
    return '$name se añadirá al concurso$asRole.';
  }

  @override
  String contestParticipantsAddBodyLate(String name) {
    return 'El sorteo ya se ha realizado. $name se añadirá al concurso. Colócalos en un grupo desde la página de Matriz. También es posible un redibujado.';
  }

  @override
  String get contestParticipantsAddConfirm => 'Añadir participante';

  @override
  String contestParticipantsAddFailedRetry(String failure) {
    return '$failure No se añadió nada. Intentar de nuevo no los añadirá dos veces.';
  }

  @override
  String contestParticipantsAddFailedRoom(String failure) {
    return '$failure No se añadió nada. Añádelos de nuevo una vez que se cambien los grupos.';
  }

  @override
  String contestParticipantsAddFailedTitle(String name) {
    return 'No se pudo añadir $name';
  }

  @override
  String get contestParticipantsAddRoleLabel => 'Rol';

  @override
  String contestParticipantsAddTitle(String name) {
    return '¿Añadir $name?';
  }

  @override
  String get contestParticipantsChangeInConfiguration =>
      'Cambio en Configuración.';

  @override
  String contestParticipantsChangeRoleBody(
    String roleName,
    String name,
    String verb,
    String classCleared,
  ) {
    return '$roleName es un rol no volador, por lo que $name$verb filas de puntuación$classCleared.';
  }

  @override
  String get contestParticipantsChangeRoleConfirm => 'Cambiar rol';

  @override
  String get contestParticipantsChangeRoleDrawNote =>
      'Sus lugares en el sorteo se eliminarán al guardar, y el sorteo necesitará redibujarse.';

  @override
  String contestParticipantsChangeRoleTitle(String name, String roleName) {
    return '¿Cambiar $name a $roleName?';
  }

  @override
  String get contestParticipantsChangeRoleUndoNote =>
      'Aún puedes deshacer esto antes de guardar.';

  @override
  String contestParticipantsCountNonFlying(int count) {
    return ', $count no voladores';
  }

  @override
  String get contestParticipantsCountNone => 'Sin participantes';

  @override
  String contestParticipantsCountPilots(int count, String nonFlying) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilotos',
      one: '1 piloto',
    );
    return '$_temp0$nonFlying';
  }

  @override
  String get contestParticipantsDismiss => 'Descartar';

  @override
  String get contestParticipantsEachSaves =>
      'Cada participante se guarda por separado.';

  @override
  String get contestParticipantsFewPilots =>
      'Con menos de 3 pilotos, usa 1 grupo por ronda.';

  @override
  String contestParticipantsFixRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas',
      one: '1 fila',
    );
    return 'Corrige $_temp0 antes de guardar.';
  }

  @override
  String get contestParticipantsLockedText =>
      'El rol, la clase y el equipo alimentan la matriz, por lo que están desactivados mientras está bloqueado. Añadir y eliminar personas también están desactivados.';

  @override
  String get contestParticipantsLockedTitle =>
      'La administración está bloqueada. Desbloquea para cambiar.';

  @override
  String get contestParticipantsMinPilots =>
      'Añade al menos 2 pilotos puntuantes antes del sorteo.';

  @override
  String contestParticipantsMissingClass(String name) {
    return '$name: introduce una clase';
  }

  @override
  String get contestParticipantsMissingClassText =>
      'Los resultados se agrupan por clase. Esto no te impide guardar, dibujar o puntuar.';

  @override
  String contestParticipantsMissingClassTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participantes tienen',
      one: '1 participante tiene',
    );
    return '$_temp0 ninguna clase';
  }

  @override
  String get contestParticipantsNoChanges => 'No hay cambios que guardar.';

  @override
  String contestParticipantsNotPlacedEverywhere(String name) {
    return '$name no está en todas las rondas';
  }

  @override
  String get contestParticipantsNotRemoved => 'No eliminados';

  @override
  String get contestParticipantsOpenMatrix => 'Abrir Matriz';

  @override
  String get contestParticipantsOpenScoring => 'Abrir Puntuación';

  @override
  String get contestParticipantsOptionClasses => 'clases';

  @override
  String get contestParticipantsOptionPilotModels => 'modelos de piloto';

  @override
  String get contestParticipantsOptionPilotNumbers => 'números de piloto';

  @override
  String get contestParticipantsOptionRoles => 'roles';

  @override
  String get contestParticipantsOptionTeams => 'equipos';

  @override
  String get contestParticipantsOptionsNone =>
      'No hay opciones de participante activadas.';

  @override
  String contestParticipantsOptionsOn(String options, String verb) {
    return '$options$verb activadas.';
  }

  @override
  String contestParticipantsPartialRemoved(int removed, int total) {
    return '$removed de $total eliminados';
  }

  @override
  String get contestParticipantsPlaceAllRounds => 'Colocar en todas las rondas';

  @override
  String get contestParticipantsPlaceFromMatrix =>
      'Colócalos en esas rondas desde la página de Matriz.';

  @override
  String contestParticipantsPlacedEverywhere(String name) {
    return '$name está en todas las rondas';
  }

  @override
  String contestParticipantsPlacedInRounds(
    String name,
    int count,
    String roundWord,
  ) {
    return '$name se añadió al último grupo que podía aceptarlos en $count$roundWord.';
  }

  @override
  String get contestParticipantsReadOnlyText =>
      'Este concurso está completado. Los participantes no pueden ser cambiados.';

  @override
  String contestParticipantsRecalculatedText(String names) {
    return '$names cambió. Todos los resultados se recalcularán.';
  }

  @override
  String get contestParticipantsRecalculatedTitle =>
      'Los resultados se recalculan';

  @override
  String get contestParticipantsRedoDraw => 'Redibujar el sorteo';

  @override
  String contestParticipantsRedoDrawText(
    String names,
    String wasWere,
    String hasHave,
  ) {
    return '$names$wasWere en el sorteo y $hasHave sin puntuaciones, por lo que sus lugares fueron eliminados de él. Los grupos no están equilibrados para los pilotos que quedan hasta que la matriz se vuelva a sortear.';
  }

  @override
  String get contestParticipantsRedoDrawTitle =>
      'El sorteo necesita redibujarse';

  @override
  String contestParticipantsRedrawBody(String name) {
    return 'No se han introducido puntuaciones, por lo que la matriz puede redibujarse para incluir a $name de forma justa. O mantén la matriz como está: $name se añadirá entonces al último grupo de cada ronda, dentro de los tamaños de grupo y la protección de equipos del concurso.';
  }

  @override
  String get contestParticipantsRedrawDo => 'Redibujar';

  @override
  String get contestParticipantsRedrawKeep => 'Mantener la matriz';

  @override
  String contestParticipantsRedrawTitle(String name) {
    return '¿Redibujar la matriz con $name?';
  }

  @override
  String get contestParticipantsRefresh => 'Actualizar';

  @override
  String contestParticipantsRefused(String name, String reason) {
    return '$name no fue: $reason';
  }

  @override
  String contestParticipantsRemoveBody(String contestName) {
    return 'Esto los elimina solo de $contestName. Sus perfiles guardados permanecen, y puedes añadirlos de nuevo más tarde.';
  }

  @override
  String contestParticipantsRemoveButton(int count) {
    return 'Eliminar $count';
  }

  @override
  String contestParticipantsRemoveInDraw(String names, String verb) {
    return '$names$verb en el sorteo. Sus lugares en él también se eliminan, y el sorteo necesitará ser redoneado.';
  }

  @override
  String contestParticipantsRemoveTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '1 persona',
    );
    return '¿Eliminar $_temp0 de este concurso?';
  }

  @override
  String contestParticipantsRemovedFrom(String names, String verb) {
    return '$names$verb eliminados de este concurso.';
  }

  @override
  String get contestParticipantsRetireNote =>
      'Para sacar a un piloto con puntuaciones de los resultados, retíralo en Puntuación.';

  @override
  String contestParticipantsRound(String number) {
    return 'Ronda $number';
  }

  @override
  String contestParticipantsRoundReason(int round, String reason) {
    return 'Ronda $round: $reason.';
  }

  @override
  String contestParticipantsRounds(String numbers) {
    return 'Rondas $numbers';
  }

  @override
  String get contestParticipantsRowsLocked =>
      'Las filas están bloqueadas hasta que termine.';

  @override
  String get contestParticipantsSaveChanges => 'Guardar cambios';

  @override
  String get contestParticipantsSaveDiscard => 'Descartar cambios';

  @override
  String contestParticipantsSavedSummary(int saved, int failed) {
    return '$saved guardados. $failed no guardados. Sus valores introducidos se conservan.';
  }

  @override
  String get contestParticipantsSavingProgress => 'Guardando participantes';

  @override
  String contestParticipantsSavingRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participantes',
      one: '1 participante',
    );
    return 'Guardando $_temp0…';
  }

  @override
  String get contestParticipantsSavingShort => 'Guardando…';

  @override
  String get contestParticipantsShowRow => 'Mostrar fila';

  @override
  String get contestParticipantsStaleTitle =>
      'Alguien cambió este participante. Actualiza para continuar.';

  @override
  String get contestParticipantsTryAgain => 'Intentar de nuevo';

  @override
  String get contestParticipantsUnlock => 'Desbloquear';

  @override
  String get contestParticipantsUnplacedText =>
      'Colócalos en el último grupo de cada ronda, o colócalos desde la página de Matriz. También es posible un redibujado.';

  @override
  String contestParticipantsUnplacedTitle(String names, String isnt) {
    return '$names$isnt colocados aún';
  }

  @override
  String contestParticipantsUnsavedChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participantes',
      one: '1 participante',
    );
    return 'Cambios sin guardar en $_temp0';
  }

  @override
  String contestParticipantsZeroedRounds(
    String rounds,
    String wasWere,
    String where,
  ) {
    return '$rounds$wasWere ya puntuados, por lo que recibieron un cero $where. Corrija las puntuaciones en Puntuación si es necesario.';
  }

  @override
  String get contestsEmpty => 'Aún no hay concursos.';

  @override
  String get contestsLoadFailed => 'No se pudieron cargar los concursos.';

  @override
  String get contestsLoading => 'Cargando concursos';

  @override
  String get continueConfigurationLabel => 'Continuar configuración';

  @override
  String get createContestLabel => 'Crear competición';

  @override
  String get delistDialogBody =>
      'El no listado elimina la publicación de la vista pública. Un administrador del sistema aprueba o deniega la solicitud, y puedes retirarla mientras esté pendiente. Nada en el concurso se vuelve de solo lectura mientras haya una solicitud pendiente.';

  @override
  String get delistDialogConfirm => 'Solicitar no listado';

  @override
  String get delistDialogReasonLabel => 'Motivo (opcional)';

  @override
  String get delistDialogTitle => '¿Solicitar no listado?';

  @override
  String directoryCopyFailed(String name) {
    return 'No se pudo añadir $name desde el directorio. Inténtalo de nuevo.';
  }

  @override
  String get directoryKeepMyDetails => 'Mantener mis datos';

  @override
  String directoryListedNotice(String name) {
    return '$name está listado en el directorio de pilotos';
  }

  @override
  String get directoryUpdateBannerTitle =>
      'Datos más recientes en el directorio de pilotos';

  @override
  String directoryUpdateNotice(String name) {
    return '$name tiene datos más recientes en el directorio de pilotos';
  }

  @override
  String get directoryUsePilotDetails => 'Usar los datos del piloto';

  @override
  String directoryUsePilotDetailsOf(String name) {
    return 'Usar los datos de $name';
  }

  @override
  String get discardRecoveryConfirm => 'Cancelar entrada y descartar';

  @override
  String get discardRecoveryFailed =>
      'No se pudo solicitar la descarte. Actualice e inténtelo de nuevo.';

  @override
  String get discardRecoveryMessage =>
      'Una entrada de puntuación incompleta está impidiendo que esta puntuación se descarte. ¿Cancelar esa entrada y descartar la puntuación? Si el resto de la entrada llega más tarde, se registrará como un conflicto.';

  @override
  String get discardRecoveryQueued => 'Solicitud de descarte en cola.';

  @override
  String get discardRecoveryTitle => 'Entrada de puntuación incompleta';

  @override
  String get discardedScoreWriteExplanation =>
      'Esta entrada llegó después de que la puntuación se descartara. Mantenga el estado aceptado para preservar el descarte. Si se necesita una puntuación, introdúzcala en la página de puntuación.';

  @override
  String get drawCancelButton => 'Cancelar sorteo';

  @override
  String get drawCancelFailed =>
      'No se pudo contactar con el servidor para cancelar. El sorteo sigue en curso. Inténtalo de nuevo.';

  @override
  String get drawCancelled => 'Sorteo cancelado. No se ha cambiado nada.';

  @override
  String get drawCancelling => 'Cancelando…';

  @override
  String drawProgress(int percent, int seed, int seedCount) {
    return 'Sorteando la matriz: $percent% (semilla $seed de $seedCount)';
  }

  @override
  String get drawProgressStarting => 'Iniciando el sorteo…';

  @override
  String get drawRunningNote =>
      'Puedes cancelar el sorteo. Nada cambiará hasta que termine.';

  @override
  String get editorDirectoryRetry => 'Reintentar';

  @override
  String get editorDirectoryUnavailable =>
      'La coincidencia remota no está disponible en este momento';

  @override
  String get editorDirectoryUnavailableBody =>
      'Solo se verificaron tus perfiles locales. El guardado no se ve afectado.';

  @override
  String get exportContestButton => 'Exportar…';

  @override
  String get exportDialogDescription =>
      'Guarda la competición completa en un archivo .rcsoar, para soporte técnico o como copia de seguridad. No se envía nada a ningún lugar.';

  @override
  String exportDialogTitle(String name) {
    return 'Exportar $name';
  }

  @override
  String get exportFailed => 'No se pudo exportar la competición.';

  @override
  String exportFailedWithReason(String reason) {
    return 'No se pudo exportar la competición. $reason';
  }

  @override
  String exportFileSaveFailed(String reason) {
    return 'No se pudo guardar la competición en un archivo. $reason';
  }

  @override
  String get exportForSupportSubtitle =>
      'Para encontrar un problema. El archivo conserva las direcciones de correo electrónico y todos los demás datos de la competición e incluye el registro de la aplicación y los detalles de esta instalación.';

  @override
  String get exportForSupportTitle => 'Exportar para soporte técnico';

  @override
  String get exportNotice =>
      'El archivo no está cifrado. Cualquier persona que lo tenga puede leer la competición. Envíelo solo a personas de confianza.';

  @override
  String get exportRedactionSubtitle =>
      'Desactive esta opción para realizar una copia de seguridad completa. Los nombres, los clubes y las puntuaciones se conservan en cualquier caso.';

  @override
  String get exportRedactionTitle =>
      'Eliminar direcciones de correo electrónico';

  @override
  String get exportSaveButton => 'Guardar archivo…';

  @override
  String exportSaved(String name) {
    return 'Guardado $name';
  }

  @override
  String f3kTaskDescriptionA(String time) {
    return 'Cualquier número de lanzamientos en $time. Solo cuenta el último intento, hasta 5:00. Cada nuevo lanzamiento anula el tiempo anterior.';
  }

  @override
  String f3kTaskDescriptionB(String time, String max) {
    return 'Cualquier número de lanzamientos en $time. Solo cuentan los dos últimos intentos, hasta $max cada uno.';
  }

  @override
  String f3kTaskDescriptionC(String launches) {
    return 'Todo el grupo lanza a la vez, $launches veces. Cada lanzamiento debe hacerse en los 3 segundos siguientes al inicio de la señal; un lanzamiento anticipado o tardío puntúa cero. Cuentan todos los intentos, hasta 3:00.';
  }

  @override
  String get f3kTaskDescriptionD =>
      'Dos lanzamientos en 10:00. Cuentan los dos intentos, hasta 5:00 cada uno.';

  @override
  String f3kTaskDescriptionE(String time) {
    return 'Se anuncia un tiempo objetivo antes de lanzar. Si se alcanza, puntúa el tiempo objetivo y se puede anunciar el siguiente; un objetivo fallado debe intentarse de nuevo y no se puede cambiar. Cuentan hasta tres objetivos en $time. El último anuncio puede ser «fin del tiempo de trabajo»: un solo lanzamiento, que puntúa el tiempo volado si el modelo sigue volando al final.';
  }

  @override
  String get f3kTaskDescriptionF =>
      'Hasta seis lanzamientos en 10:00. Cuentan los tres intentos más largos, hasta 3:00 cada uno.';

  @override
  String get f3kTaskDescriptionG =>
      'Cualquier número de lanzamientos en 10:00. Cuentan los cinco intentos más largos, hasta 2:00 cada uno.';

  @override
  String get f3kTaskDescriptionH =>
      'Cualquier número de lanzamientos en 10:00, en cualquier orden. Cuentan los cuatro intentos más largos: el más largo hasta 4:00, el siguiente hasta 3:00, y luego 2:00 y 1:00.';

  @override
  String get f3kTaskDescriptionI =>
      'Cualquier número de lanzamientos en 10:00. Cuentan los tres intentos más largos, hasta 3:20 cada uno.';

  @override
  String get f3kTaskDescriptionJ =>
      'Cualquier número de lanzamientos en 10:00. Solo cuentan los tres últimos intentos, hasta 3:00 cada uno.';

  @override
  String get f3kTaskDescriptionK =>
      'Cinco lanzamientos en 10:00, con objetivos de 1:00, 1:30, 2:00, 2:30 y 3:00 en ese orden. Cada intento puntúa el tiempo volado, hasta su objetivo. No es necesario alcanzar el objetivo.';

  @override
  String f3kTaskDescriptionL(String time, String max) {
    return 'Un lanzamiento en $time. Cuenta hasta $max.';
  }

  @override
  String get f3kTaskDescriptionM =>
      'Tres lanzamientos en 15:00, con objetivos de 3:00, 5:00 y 7:00 en ese orden. Cada intento puntúa el tiempo volado, hasta su objetivo. No es necesario alcanzar el objetivo.';

  @override
  String get f3kTaskDescriptionN =>
      'Cualquier número de lanzamientos en 10:00. Solo cuenta el intento más largo, hasta 9:59.';

  @override
  String get f3kTaskNameA => 'Último vuelo';

  @override
  String get f3kTaskNameB => 'Dos últimos vuelos';

  @override
  String get f3kTaskNameC => 'All up, last down';

  @override
  String get f3kTaskNameD => 'Dos vuelos';

  @override
  String get f3kTaskNameE => 'Póker';

  @override
  String get f3kTaskNameF => 'Los tres más largos de seis';

  @override
  String get f3kTaskNameG => 'Cinco vuelos más largos';

  @override
  String get f3kTaskNameH => 'Uno, dos, tres, cuatro';

  @override
  String get f3kTaskNameI => 'Tres vuelos más largos';

  @override
  String get f3kTaskNameJ => 'Tres últimos vuelos';

  @override
  String get f3kTaskNameK => 'Escalera grande';

  @override
  String get f3kTaskNameL => 'Un vuelo';

  @override
  String get f3kTaskNameM => 'Escalera enorme';

  @override
  String get f3kTaskNameN => 'Mejor vuelo';

  @override
  String get fileOperationRetryHint => 'Elige otro lugar e inténtalo de nuevo.';

  @override
  String get importButton => 'Importar competición…';

  @override
  String get importConfirmButton => 'Importar';

  @override
  String importDialogTitle(String name) {
    return 'Importar $name';
  }

  @override
  String get importDoneEditable => 'Importado como copia editable.';

  @override
  String get importDoneInspection =>
      'Importado como copia local. No está sincronizado.';

  @override
  String importFailed(String reason) {
    return 'La competición no se importó. $reason';
  }

  @override
  String importFileRefused(String name, String reason) {
    return 'No se puede importar $name. $reason';
  }

  @override
  String get importModeEditableNotice =>
      'Pertenece a la cuenta en uso, como una competición creada aquí. La instalación original puede seguir ejecutando la competición hasta que se mueva aquí, y la sincronización puede ser rechazada hasta entonces.';

  @override
  String get importModeEditableTitle => 'Importar como copia editable';

  @override
  String get importModeInspectionNotice =>
      'Se conserva solo en este equipo. Nada de lo que haga con él se envía al servicio, sin importar quién esté iniciado en la sesión.';

  @override
  String get importModeInspectionTitle =>
      'Abrir como copia local para inspección';

  @override
  String importOpenFailed(String reason) {
    return 'No se pudo abrir el archivo. $reason';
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
      other: '$participants participantes',
      one: '1 participante',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds rondas',
      one: '1 ronda',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores puntuaciones',
      one: '1 puntuación',
    );
    return 'Exportado $exportedAt. $_temp0, $_temp1, $_temp2. Se incluyen las direcciones de correo electrónico.';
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
      other: '$participants participantes',
      one: '1 participante',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds rondas',
      one: '1 ronda',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores puntuaciones',
      one: '1 puntuación',
    );
    return 'Exportado $exportedAt desde $source. $_temp0, $_temp1, $_temp2. Se incluyen las direcciones de correo electrónico.';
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
      other: '$participants participantes',
      one: '1 participante',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds rondas',
      one: '1 ronda',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores puntuaciones',
      one: '1 puntuación',
    );
    return 'Exportado $exportedAt. $_temp0, $_temp1, $_temp2. Se han eliminado las direcciones de correo electrónico.';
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
      other: '$participants participantes',
      one: '1 participante',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds rondas',
      one: '1 ronda',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores puntuaciones',
      one: '1 puntuación',
    );
    return 'Exportado $exportedAt desde $source. $_temp0, $_temp1, $_temp2. Se han eliminado las direcciones de correo electrónico.';
  }

  @override
  String get importWizardAdjustClasses =>
      'Las clases de piloto no se importan porque las clases están desactivadas en la competición.';

  @override
  String get importWizardAdjustDropInvalid =>
      'Un ajuste de ronda descartada no es un número de ronda válido y se ignora.';

  @override
  String get importWizardAdjustDrops =>
      'Solo se conservan los dos primeros ajustes de rondas descartadas.';

  @override
  String get importWizardAdjustLanes =>
      'Los carriles se asignan al azar porque Soar Score no tiene número de carriles.';

  @override
  String get importWizardAdjustLock =>
      'El bloqueo de puntuación de GliderScore no se importa.';

  @override
  String get importWizardAdjustModels =>
      'Los nombres de modelos no se importan porque los modelos están desactivados en la competición.';

  @override
  String get importWizardAdjustMotorRestart =>
      'La regla de reinicio de motor no está definida en el archivo, así que se usa la predeterminada.';

  @override
  String get importWizardAdjustName =>
      'La competición no tiene nombre, así que se usa un marcador de posición.';

  @override
  String get importWizardAdjustOmitTeam =>
      'Dejar fuera a pilotos individuales de la puntuación del equipo no es compatible y no se importa.';

  @override
  String importWizardAdjustOther(String setting) {
    return 'Se adaptó otro ajuste ($setting).';
  }

  @override
  String importWizardAdjustOutOfRange(String setting) {
    return 'Un ajuste está fuera de lo que Soar Score permite, así que se usa el valor predeterminado ($setting).';
  }

  @override
  String get importWizardAdjustPrelim =>
      'Su enlace con una competición preliminar no se importa.';

  @override
  String get importWizardAdjustRoleComposite =>
      'Los participantes con una función combinada se importan como pilotos.';

  @override
  String get importWizardAdjustRoleConflict =>
      'Una función y el ajuste de piloto no coincidían, así que se usa el ajuste de piloto.';

  @override
  String get importWizardAdjustRoleUnknown =>
      'Se sustituyó una función desconocida.';

  @override
  String get importWizardAdjustRolesOff =>
      'Se definieron funciones aunque la competición las tenga desactivadas.';

  @override
  String importWizardAdjustRounded(String setting) {
    return 'Un ajuste se redondeó a un número entero ($setting).';
  }

  @override
  String get importWizardAdjustStartNumber =>
      'Un número de salida se usó dos veces, así que el participante posterior recibe uno nuevo.';

  @override
  String get importWizardAdjustTeamCount =>
      'No se definió el número de pilotos contado para un equipo, así que se usa 1.';

  @override
  String get importWizardAdjustTeamIgnored =>
      'Los números de equipo se ignoran porque los equipos están desactivados en la competición.';

  @override
  String get importWizardAdjustments => 'Ajustes aplicados';

  @override
  String get importWizardAllDropped =>
      'Todas las competiciones que elegiste necesitan a un piloto omitido.';

  @override
  String get importWizardAllScored =>
      'Todas las rondas voladas están puntuadas en GliderScore.';

  @override
  String get importWizardBusy => 'Importando. Puedes salir cuando termine.';

  @override
  String get importWizardChangeDraw => 'sorteo modificado';

  @override
  String get importWizardChangeParticipants => 'participantes modificados';

  @override
  String importWizardChangeScores(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count puntuaciones introducidas',
      one: '1 puntuación introducida',
    );
    return '$_temp0';
  }

  @override
  String get importWizardChangeSettings => 'ajustes modificados';

  @override
  String get importWizardChangedBody =>
      'Revisa los pilotos de nuevo para que la importación use tu lista actual. No se ha escrito nada.';

  @override
  String get importWizardChangedReason =>
      'Revisa los pilotos de nuevo primero.';

  @override
  String importWizardChangedSince(String changes) {
    return 'Modificado en Soar Score desde entonces: $changes. Importar los sustituye.';
  }

  @override
  String get importWizardChangedTitle =>
      'Tu lista de participantes cambió mientras la revisabas';

  @override
  String importWizardChoiceLabel(String name) {
    return 'Qué hacer con $name';
  }

  @override
  String get importWizardChoiceOther => 'Otra persona…';

  @override
  String importWizardChooseCompetition(String name) {
    return 'Importar $name';
  }

  @override
  String get importWizardChooseDifferent => 'Elegir otro archivo…';

  @override
  String get importWizardChooseOne => 'Elige al menos una competición.';

  @override
  String get importWizardClose => 'Cerrar';

  @override
  String get importWizardColumnCompetition => 'Competición';

  @override
  String get importWizardColumnFlights => 'Vuelos puntuados';

  @override
  String get importWizardColumnPilots => 'Pilotos';

  @override
  String get importWizardColumnResult => 'Resultado';

  @override
  String importWizardCompared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Verificado contra GliderScore: coinciden los $count vuelos puntuados.',
      one: 'Verificado contra GliderScore: su 1 vuelo puntuado coincide.',
      zero: 'Nada que comparar: no tiene vuelos puntuados.',
    );
    return '$_temp0';
  }

  @override
  String importWizardComparedDiffer(int count, int total) {
    return 'Comparado con GliderScore: difieren $count de $total vuelos puntuados.';
  }

  @override
  String importWizardCompetitionTotal(int count, String file) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count competiciones en $file',
      one: '1 competición en $file',
    );
    return '$_temp0';
  }

  @override
  String get importWizardCompletedOff =>
      'Si se deja sin marcar, queda en curso para que puedas seguir puntuando.';

  @override
  String get importWizardCompletedOn =>
      'Completada bloquea las rondas y cancela las que no se volaron.';

  @override
  String get importWizardConfirmReason =>
      'Marca la confirmación para importar.';

  @override
  String importWizardConfirmText(String contests, String changes) {
    return 'Entiendo que esto reemplaza $contests y descarta lo que cambió desde entonces: $changes.';
  }

  @override
  String get importWizardConfirmTitle =>
      'Se perderán los cambios realizados en Soar Score';

  @override
  String get importWizardCountryBlank =>
      'No se reconoce el país, así que se deja en blanco. Puedes definirlo más tarde.';

  @override
  String importWizardDiscards(String changes) {
    return 'Descarta lo que cambió en Soar Score desde la última importación: $changes.';
  }

  @override
  String get importWizardDoneAll =>
      'Todo lo que elegiste se importó y se guardó en este ordenador. Se sincroniza con tu cuenta cuando hayas iniciado sesión.';

  @override
  String importWizardDoneFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importación finalizada con $count errores',
      one: 'Importación finalizada con 1 error',
    );
    return '$_temp0';
  }

  @override
  String importWizardDoneFailedBody(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Estas no se importaron y no se conservó nada de ellas: $names.',
      one: '$names no se importó y no se conservó nada de ella.',
    );
    return '$_temp0';
  }

  @override
  String importWizardDoneOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Las otras $count competiciones se importaron y siguen importadas.',
      one: 'La otra competición se importó y sigue importada.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardDonePilots => 'Pilotos importados';

  @override
  String importWizardDonePilotsBody(int added, int updated) {
    return '$added añadidos y $updated actualizados en tu lista de participantes. La lista se sincroniza con tu cuenta cuando hayas iniciado sesión.';
  }

  @override
  String get importWizardDoneSome =>
      'Lo que se importó se guarda en este ordenador y se sincroniza con tu cuenta cuando hayas iniciado sesión. El resto se explica abajo.';

  @override
  String get importWizardDoneTitle => 'Importación finalizada';

  @override
  String importWizardDotCaption(
    int step,
    int total,
    String title,
    String status,
  ) {
    return 'Paso $step de $total · $title · $status';
  }

  @override
  String importWizardDrawnIn(String competitions) {
    return 'Fue sorteado en $competitions';
  }

  @override
  String importWizardDroppedLine(String competition, String pilots) {
    return '$competition: $pilots omitidos.';
  }

  @override
  String importWizardDroppedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count competiciones no se importarán',
      one: '1 competición no se importará',
    );
    return '$_temp0';
  }

  @override
  String get importWizardEach => 'Competición por competición';

  @override
  String get importWizardEmptyBody =>
      'Crea una competición, o trae competiciones finalizadas desde GliderScore para comparar Soar Score con resultados que ya conoces.';

  @override
  String get importWizardEmptyHint =>
      'Lee un archivo .mdb de GliderScore en este equipo. El archivo nunca se modifica.';

  @override
  String importWizardErrorDetail(String error) {
    return 'Detalles: $error';
  }

  @override
  String get importWizardFactAdded => 'Pilotos añadidos';

  @override
  String get importWizardFactClass => 'Clase';

  @override
  String get importWizardFactContest => 'Competición';

  @override
  String get importWizardFactDate => 'Fecha';

  @override
  String get importWizardFactInFile => 'En el archivo';

  @override
  String get importWizardFactLocalBody =>
      'El archivo se lee en este equipo y nunca se envía a ningún sitio. Lo que importes se sincroniza con tu cuenta cuando has iniciado sesión.';

  @override
  String get importWizardFactLocalTitle => 'El archivo se queda aquí';

  @override
  String get importWizardFactParticipants => 'Participantes';

  @override
  String get importWizardFactPilotsBody =>
      'Revisas cada piloto antes de que cambie tu lista. Los nombres nunca se modifican.';

  @override
  String get importWizardFactPilotsTitle => 'Tú decides';

  @override
  String get importWizardFactReadBody =>
      'Soar Score nunca modifica tu archivo de GliderScore.';

  @override
  String get importWizardFactReadTitle => 'Solo lectura';

  @override
  String get importWizardFactStatus => 'Estado';

  @override
  String get importWizardFactUpdated => 'Pilotos actualizados';

  @override
  String get importWizardFactWholeBody =>
      'Cada competición se importa completa, o no se importa en absoluto.';

  @override
  String get importWizardFactWholeTitle => 'Todo o nada';

  @override
  String get importWizardFactsTitle => 'Qué le pasa a tu archivo';

  @override
  String importWizardFileCompetitions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count competiciones',
      one: '1 competición',
    );
    return '$_temp0';
  }

  @override
  String get importWizardFileErrorBody =>
      'Puede que no sea una base de datos de GliderScore, o que esté dañada o abierta en GliderScore. GliderScore guarda las competiciones en un archivo que termina en .mdb. Cierra GliderScore e inténtalo de nuevo. No se ha escrito nada.';

  @override
  String importWizardFileErrorCard(String file) {
    return 'No se pudo leer $file';
  }

  @override
  String get importWizardFileErrorNoName => 'No se pudo abrir un archivo';

  @override
  String importWizardFileErrorTitle(String file) {
    return 'No se pudo leer «$file»';
  }

  @override
  String importWizardFilePilots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilotos',
      one: '1 piloto',
    );
    return '$_temp0';
  }

  @override
  String importWizardFileReadAt(String time) {
    return 'leído a las $time';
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
    return 'Todas ($count)';
  }

  @override
  String importWizardFilterBefore(int count) {
    return 'Importadas antes ($count)';
  }

  @override
  String importWizardFilterCant(int count) {
    return 'No se pueden importar ($count)';
  }

  @override
  String get importWizardFilterLabel => 'Mostrar competiciones';

  @override
  String importWizardFilterReady(int count) {
    return 'Listas ($count)';
  }

  @override
  String get importWizardFinish => 'Finalizar';

  @override
  String get importWizardFinished =>
      'Importación finalizada. Tus competiciones se listan aquí.';

  @override
  String get importWizardFinishedPilots =>
      'Importación finalizada. Tus participantes se listan aquí.';

  @override
  String importWizardFlewIn(String competitions) {
    return 'Voló en $competitions';
  }

  @override
  String importWizardFooterNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count competiciones nuevas',
      one: '1 competición nueva',
    );
    return '$_temp0';
  }

  @override
  String importWizardFooterReplace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sustituyen competiciones',
      one: '1 sustituye una competición',
    );
    return '$_temp0';
  }

  @override
  String importWizardFooterUnchanged(int count) {
    return '$count sin cambios';
  }

  @override
  String importWizardGlossary(String competition, String contest) {
    return '$competition: la que está en tu archivo. $contest: la que Soar Score crea a partir de ella. Cada competición del archivo que elijas se convierte en una de Soar Score.';
  }

  @override
  String get importWizardGroupBefore => 'Importadas antes';

  @override
  String get importWizardGroupBeforeHint =>
      'Importar de nuevo sustituye esa competición en su lugar. Mantiene su posición en tu lista.';

  @override
  String get importWizardGroupCant => 'No se pueden importar';

  @override
  String get importWizardGroupCantHint =>
      'Estas se quedan en GliderScore. Se indica el motivo de cada una.';

  @override
  String get importWizardGroupReady => 'Listas para importar';

  @override
  String get importWizardGroupReadyHint =>
      'Cada una que elijas se convierte en una nueva competición en tu lista.';

  @override
  String get importWizardIntroCompetitions =>
      'Elige qué competiciones quieres importar. Cada una que elijas se convierte en una competición en Soar Score. No se elige nada hasta que tú lo elijas.';

  @override
  String get importWizardIntroFile =>
      'Elige la base de datos de GliderScore que contiene tus competiciones. Soar Score la lee y te lo muestra todo antes de escribir nada.';

  @override
  String get importWizardIntroFilePilots =>
      'Elige la base de datos de GliderScore que contiene tus pilotos. Soar Score la lee y te lo muestra todo antes de escribir nada.';

  @override
  String get importWizardIntroPilots =>
      'Estos son los pilotos que usan las competiciones elegidas. Comprueba quién es nuevo, quién ya está en tu lista, y responde por cualquier persona que pueda ser la misma.';

  @override
  String get importWizardIntroPilotsOnly =>
      'Estos son los pilotos del archivo. Comprueba quién es nuevo, quién ya está en tu lista, y responde por cualquier persona que pueda ser la misma.';

  @override
  String get importWizardIntroReview =>
      'Esto es todo lo que hará la importación. Aún no se ha escrito nada.';

  @override
  String get importWizardIntroSummary =>
      'Lo que hizo la importación, competición por competición.';

  @override
  String get importWizardIntroSummaryPilots =>
      'Lo que la importación cambió en tu lista de participantes.';

  @override
  String get importWizardKeepReviewing => 'Seguir revisando';

  @override
  String get importWizardKnownHint =>
      'Se actualizan con los nuevos datos del archivo. Los nombres nunca cambian.';

  @override
  String get importWizardKnownTitle => 'Ya están en tu lista';

  @override
  String importWizardLeadComparison(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Las puntuaciones no coincidieron con GliderScore en $count vuelos, así que no se conservó nada de esta competición. Comprueba estos vuelos en GliderScore y luego vuelve a importar la competición.',
      one: 'Las puntuaciones no coincidieron con GliderScore en 1 vuelo, así que no se conservó nada de esta competición. Compruébala en GliderScore y luego vuelve a importar la competición.',
    );
    return '$_temp0';
  }

  @override
  String importWizardLeadDiscarded(String changes) {
    return 'Descartó lo que cambió desde la última importación: $changes.';
  }

  @override
  String importWizardLeadImported(String name) {
    return 'Importada como una competición nueva, «$name».';
  }

  @override
  String importWizardLeadReplaced(String name) {
    return 'Reemplazó «$name» en su lugar. Conserva su posición en tu lista.';
  }

  @override
  String importWizardLeadUnchanged(String name) {
    return 'Ya estaba actualizada como «$name». No se escribió nada.';
  }

  @override
  String get importWizardLeaveAnswers =>
      'Se perderán tus respuestas sobre los pilotos.';

  @override
  String get importWizardLeaveBody =>
      'No se ha escrito nada, y tu archivo de GliderScore no cambia.';

  @override
  String importWizardLeaveCompetitions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se perderá tu elección de $count competiciones.',
      one: 'Se perderá tu elección de 1 competición.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardLeaveTitle => '¿Salir de la importación?';

  @override
  String get importWizardLinked => 'Vinculado a';

  @override
  String get importWizardLinksOnly =>
      'No cambia ningún dato de los participantes. La importación guarda qué participante es cada piloto de GliderScore, para que la próxima importación los reconozca.';

  @override
  String get importWizardLinksReason =>
      'Elige cómo importar sin los enlaces recordados primero.';

  @override
  String get importWizardLinksTitle =>
      'Otro equipo gestiona los enlaces recordados';

  @override
  String importWizardMarkCompleted(String name) {
    return 'Marcar $name como completada';
  }

  @override
  String get importWizardMatchesDifferent => 'Coincide con personas diferentes';

  @override
  String get importWizardMaybeHint =>
      'Parecen personas que ya están en tu lista. Para cada uno, omítelos, añádelos como alguien nuevo o actualiza a la persona que ya tienes. Actualizar añade los datos que faltan; los nombres y los números de registro nunca se sobrescriben.';

  @override
  String get importWizardMaybeSame => 'Puede que sea la misma persona que';

  @override
  String get importWizardMaybeTitle => 'Puede que sea la misma persona';

  @override
  String get importWizardMismatchGroup => 'Grupo';

  @override
  String get importWizardMismatchNone => 'Sin puntuación';

  @override
  String get importWizardMismatchPilot => 'Piloto (n.º de GliderScore)';

  @override
  String importWizardMismatchReflight(String group, int reflight) {
    return '$group (re-vuelo $reflight)';
  }

  @override
  String get importWizardMismatchRound => 'Ronda';

  @override
  String get importWizardMismatchTitle =>
      'Vuelos que no coincidieron con GliderScore';

  @override
  String importWizardNamesMore(String names, int count) {
    return '$names y $count más';
  }

  @override
  String get importWizardNeedPilotsBody =>
      'Si omites a uno, la competición en la que voló no se puede importar. Cada fila indica a qué competición afecta.';

  @override
  String get importWizardNeedPilotsTitle =>
      'Los pilotos que volaron o fueron sorteados deben añadirse o emparejarse';

  @override
  String get importWizardNewHint =>
      'Se añaden a tu lista de participantes. Desmarca a cualquiera que quieras dejar fuera.';

  @override
  String get importWizardNewTitle => 'Nuevos';

  @override
  String get importWizardNoDate => 'Sin fecha';

  @override
  String get importWizardNoFile => 'Aún no se ha elegido ningún archivo';

  @override
  String get importWizardNoFileCard => 'Ningún archivo elegido';

  @override
  String get importWizardNoFileHint =>
      'GliderScore guarda todas tus competiciones en un solo archivo de base de datos que termina en .mdb.';

  @override
  String get importWizardNoNewDetails => 'Sin datos nuevos';

  @override
  String get importWizardNoPilotChosen => 'Elige al menos un piloto.';

  @override
  String get importWizardNone => 'Ninguno';

  @override
  String get importWizardNoneChosen => 'Ninguna elegida';

  @override
  String get importWizardNotAllScored =>
      'Algunas rondas voladas tienen vuelos sin puntuación en GliderScore.';

  @override
  String get importWizardNotComparedNothing =>
      'No comparado: no se escribió nada.';

  @override
  String get importWizardNotComparedStopped =>
      'No comparado: la importación de la competición se detuvo antes de comprobar sus puntuaciones.';

  @override
  String get importWizardNotImportedTitle => 'Lo que no se importó';

  @override
  String get importWizardNotWritten => 'No importado';

  @override
  String get importWizardNoteDrops =>
      'Las rondas descartadas no se ajustan a las reglas';

  @override
  String get importWizardNoteLanding =>
      'Valores de aterrizaje fuera de la tabla';

  @override
  String get importWizardNoteOther => 'Otros ajustes adaptados';

  @override
  String importWizardNoteOtherBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ajustes se adaptaron para que encajaran en Soar Score. El resumen enumera cada cambio.',
      one: '1 ajuste se adaptó para que encajara en Soar Score. El resumen lo indica.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardNotePartly => 'Rondas voladas parcialmente';

  @override
  String get importWizardNoteReflights =>
      'Los re-vuelos se convierten en grupos adicionales';

  @override
  String get importWizardNoteRestarts => 'Reinicios de motor conservados';

  @override
  String get importWizardNoteRetired => 'Pilotos retirados';

  @override
  String get importWizardNoteTeams => 'Nombres de equipos generados';

  @override
  String get importWizardNoteWorkingTime => 'Tiempo de trabajo supuesto';

  @override
  String get importWizardNoteZeros => 'Vuelos importados como ceros';

  @override
  String importWizardNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas sobre esta importación',
      one: '1 nota sobre esta importación',
    );
    return '$_temp0';
  }

  @override
  String importWizardNotesHide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ocultar $count notas sobre esta importación',
      one: 'Ocultar 1 nota sobre esta importación',
    );
    return '$_temp0';
  }

  @override
  String importWizardNothingBody(int count, String file) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Las $count competiciones de $file se omiten o se rechazan. El motivo de cada una se enumera abajo. No se ha escrito nada.',
      one:
          'La única competición de $file se omite o se rechaza. El motivo se indica abajo. No se ha escrito nada.',
      zero: 'No hay competiciones en $file. No se ha escrito nada.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardNothingKept =>
      'No se conservó nada de esta competición.';

  @override
  String get importWizardNothingNewBody =>
      'Tu lista de participantes ya tiene a todos, con los mismos datos.';

  @override
  String get importWizardNothingSince =>
      'No se ha modificado nada en ella desde la última importación.';

  @override
  String get importWizardNothingTitle =>
      'Nada de este archivo se puede importar';

  @override
  String get importWizardNothingToDoBody =>
      'Toda competición que elegiste sigue sin cambios desde la última vez que la importaste, y ningún detalle de los pilotos es nuevo, así que no se escribiría nada. Vuelve atrás para elegir otras competiciones, o cierra la importación.';

  @override
  String get importWizardNothingToDoPilots =>
      'Ningún piloto es nuevo y no ha cambiado ningún detalle, así que no se escribiría nada. Vuelve atrás para cambiar tus elecciones, o cierra la importación.';

  @override
  String get importWizardNothingToDoTitle => 'Nada que importar';

  @override
  String importWizardNumberMatch(int number, String name, String date) {
    return 'Ya existe una competición importada de la competición número $number: «$name», $date. ¿Es la misma competición?';
  }

  @override
  String importWizardOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count otras competiciones en el archivo. Permanecen en GliderScore.',
      one: '1 otra competición en el archivo. Permanece en GliderScore.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardOthersFine =>
      'Las otras competiciones no se ven afectadas.';

  @override
  String get importWizardOthersTitle =>
      'No elegidos o que no se pueden importar';

  @override
  String get importWizardOutcome => 'Resultado';

  @override
  String get importWizardOutcomeImported => 'Importada';

  @override
  String importWizardParticipants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participantes',
      one: '1 participante',
    );
    return '$_temp0';
  }

  @override
  String get importWizardPickerNone => 'Nadie de tu lista coincide.';

  @override
  String get importWizardPickerSearch => 'Busca en tus participantes';

  @override
  String importWizardPickerTitle(String name) {
    return '¿Quién es $name?';
  }

  @override
  String get importWizardPilotAdded => 'Añadido';

  @override
  String get importWizardPilotNotes => 'Notas de la lista de pilotos';

  @override
  String importWizardPilotNumber(int number) {
    return 'Piloto de GliderScore $number';
  }

  @override
  String get importWizardPilotResult => 'Resultado';

  @override
  String importWizardPilotRow(int row) {
    return 'Fila $row';
  }

  @override
  String get importWizardPilotSame => 'Sin cambios';

  @override
  String get importWizardPilotTotals => 'Totales de pilotos';

  @override
  String get importWizardPilotUpdated => 'Actualizado';

  @override
  String importWizardPilotUpdates(String name) {
    return 'Actualiza $name';
  }

  @override
  String get importWizardPilotsFailedBody =>
      'No se pudo leer tu lista de participantes. Inténtalo de nuevo con Continuar. No se ha escrito nada.';

  @override
  String get importWizardPilotsFailedTitle =>
      'No se pudieron comprobar los pilotos';

  @override
  String get importWizardPilotsTitle => 'Importar pilotos';

  @override
  String importWizardProgress(int index, int total) {
    return 'Importando $index de $total';
  }

  @override
  String get importWizardProgressNote =>
      'Esto no se puede cancelar una vez iniciado. Cada competición se escribe completa o nada, así que si una falla, las demás siguen importadas.';

  @override
  String get importWizardProgressNotePilots =>
      'Esto no se puede cancelar una vez iniciado. Los pilotos se guardan todos juntos o ninguno.';

  @override
  String get importWizardRailNote =>
      'No se escribe nada hasta que elijas Importar. Tu archivo de GliderScore solo se lee.';

  @override
  String get importWizardRailNoteDone =>
      'Esta importación ha finalizado. Para importar de nuevo, inicia una nueva importación desde Competiciones.';

  @override
  String get importWizardRailNoteDonePilots =>
      'Esta importación ha finalizado. Para importar de nuevo, inicia una nueva importación desde Participantes.';

  @override
  String get importWizardReadChecking => 'Comprobando lo que importaste antes…';

  @override
  String get importWizardReadMapping => 'Determinando las competiciones…';

  @override
  String get importWizardReadNote =>
      'Los archivos grandes pueden tardar un minuto. No se escribe nada mientras se lee. Cancelar descarta lo que se ha leído hasta ahora.';

  @override
  String get importWizardReadOpening => 'Abriendo la base de datos…';

  @override
  String get importWizardReadPilots => 'Leyendo los pilotos…';

  @override
  String get importWizardReadStopped =>
      'Lectura detenida. No se escribió nada.';

  @override
  String get importWizardReadWait => 'Leyendo el archivo…';

  @override
  String get importWizardReaderMissingBody =>
      'Soar Score lee bases de datos de GliderScore con un programa auxiliar que no está disponible aquí. Reinstala Soar Score para Windows para añadirlo y vuelve a intentarlo. No se ha leído ni modificado nada.';

  @override
  String get importWizardReaderMissingCard =>
      'No hay un lector de GliderScore en este equipo';

  @override
  String get importWizardReaderMissingHint =>
      'Elegir un archivo está desactivado hasta que el lector esté disponible.';

  @override
  String get importWizardReaderMissingReason =>
      'Los archivos de GliderScore no se pueden leer aquí.';

  @override
  String get importWizardReaderMissingTitle =>
      'Los archivos de GliderScore no se pueden leer en este equipo';

  @override
  String importWizardRefusedPublished(String name) {
    return 'No se puede sustituir «$name»: sus resultados están publicados. Despublica los resultados en la página Publicación de la competición y vuelve a elegir este archivo.';
  }

  @override
  String importWizardRefusedSynced(String name) {
    return 'No se puede sustituir «$name»: ya se ha sincronizado con el servidor, y una competición sincronizada aún no se puede sustituir. Una versión futura te permitirá eliminar la competición para poder importarla de nuevo.';
  }

  @override
  String get importWizardRepeat => 'Aparece más de una vez';

  @override
  String importWizardReplacesLine(String name, String state) {
    return 'Reemplaza «$name» en su lugar, conservando su posición en tu lista · $state';
  }

  @override
  String get importWizardRequired => '(obligatorio)';

  @override
  String get importWizardRestoreNote =>
      'Una importación es una restauración puntual. Cada competición se importa exactamente como la contiene el archivo ahora, completa o nada. Cuando hayas iniciado sesión, las competiciones se sincronizarán con tu cuenta, y una competición sincronizada no se puede reemplazar volviendo a importarla.';

  @override
  String get importWizardResultNew => 'Competición nueva';

  @override
  String get importWizardResultRefused => 'Rechazado';

  @override
  String get importWizardResultReplaces => 'Sustituye una competición';

  @override
  String get importWizardResultSkipped => 'Omitido';

  @override
  String get importWizardResultUnchanged => 'Sin cambios';

  @override
  String importWizardRowDrops(String name, String competitions, int number) {
    return 'Mientras $name esté omitido, esto no se puede importar: $competitions. El piloto de GliderScore $number voló allí o fue sorteado. Añade o actualiza este piloto para conservarlo.';
  }

  @override
  String importWizardSame(String name) {
    return 'Es la misma competición: sustituir «$name»';
  }

  @override
  String importWizardSameAs(String name) {
    return 'Igual que «$name». No se escribe nada.';
  }

  @override
  String get importWizardSameOff =>
      'Desactivado: se importa como una competición nueva junto a ella.';

  @override
  String get importWizardSameOn =>
      'Se sustituye en su lugar y mantiene su posición en tu lista.';

  @override
  String get importWizardSaveFailedAfter =>
      'Tus participantes se guardaron, pero no se importó ninguna competición. Puedes intentarlo de nuevo.';

  @override
  String get importWizardSaveFailedBody =>
      'No se pudieron guardar tus participantes, así que no se ha escrito nada. Puedes intentarlo de nuevo.';

  @override
  String get importWizardSaveFailedTitle => 'La importación no se completó';

  @override
  String importWizardSelectAll(int count) {
    return 'Seleccionar todo ($count)';
  }

  @override
  String get importWizardShow => 'Mostrar';

  @override
  String importWizardShowName(String name) {
    return 'Mostrar $name';
  }

  @override
  String get importWizardStatusApplied => 'Aplicado';

  @override
  String get importWizardStatusFinished => 'Finalizado';

  @override
  String get importWizardStatusImporting => 'Importando…';

  @override
  String get importWizardStatusReading => 'Leyendo…';

  @override
  String importWizardStaysColumns(String columns) {
    return 'Detalles de los pilotos que Soar Score no tiene donde guardar: $columns';
  }

  @override
  String get importWizardStaysHint =>
      'Soar Score no conserva esto, así que no se importa:';

  @override
  String get importWizardStaysSeeds => 'Semillas del sorteo';

  @override
  String get importWizardStaysTeams =>
      'Nombres de equipos (los equipos se llaman Equipo 1, Equipo 2, etc.)';

  @override
  String get importWizardStaysTest =>
      'Pilotos de prueba (apellido que empieza por ZZ)';

  @override
  String get importWizardStaysTitle => 'Permanece en GliderScore';

  @override
  String get importWizardStepCompetitions => 'Competiciones';

  @override
  String get importWizardStepFile => 'Elegir archivo';

  @override
  String get importWizardStepPilots => 'Pilotos';

  @override
  String get importWizardStepReview => 'Revisar e importar';

  @override
  String get importWizardStepSummary => 'Resumen de la importación';

  @override
  String importWizardSummaryDropped(String competition, String pilots) {
    return '$competition, por los pilotos omitidos en la revisión: $pilots';
  }

  @override
  String importWizardSummarySkipped(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count competiciones que no se pueden importar: $names',
      one: '1 competición que no se puede importar: $names',
    );
    return '$_temp0';
  }

  @override
  String get importWizardTileAdded => 'Participantes añadidos';

  @override
  String get importWizardTileAddedSub => 'Nuevos en tu lista';

  @override
  String get importWizardTileCompleted => 'Marcadas como completadas';

  @override
  String get importWizardTileCompletedSub => 'Rondas bloqueadas';

  @override
  String get importWizardTileCreated => 'Competiciones creadas';

  @override
  String get importWizardTileCreatedShort => 'Creada';

  @override
  String get importWizardTileCreatedSub => 'Nuevas en tu lista';

  @override
  String get importWizardTileFailed => 'Error';

  @override
  String get importWizardTileFlightsLong => 'Vuelos puntuados restaurados';

  @override
  String get importWizardTileFlightsSub => 'Restaurados desde GliderScore';

  @override
  String get importWizardTileLeftOut => 'Excluidos';

  @override
  String get importWizardTileLeftOutLong => 'Participantes omitidos';

  @override
  String get importWizardTileLeftOutSub =>
      'Omitidos, pilotos de prueba y filas no utilizables';

  @override
  String get importWizardTileReplaced => 'Competiciones sustituidas';

  @override
  String get importWizardTileReplacedShort => 'Reemplazada';

  @override
  String get importWizardTileReplacedSub => 'Conservadas en su lugar';

  @override
  String get importWizardTileUnchangedSub => 'Nada escrito';

  @override
  String get importWizardTileUpdated => 'Participantes actualizados';

  @override
  String get importWizardTileUpdatedSub => 'Los nombres nunca cambian';

  @override
  String get importWizardTilesContests => 'Competiciones';

  @override
  String get importWizardTilesPeople => 'Participantes y puntuaciones';

  @override
  String get importWizardTilesPilots => 'Participantes';

  @override
  String get importWizardTitle => 'Importar desde GliderScore';

  @override
  String importWizardTotalLeftOut(int count) {
    return '$count excluidos';
  }

  @override
  String importWizardTotalNew(int count) {
    return '$count nuevos';
  }

  @override
  String importWizardTotalSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sin cambios',
      one: '1 sin cambios',
    );
    return '$_temp0';
  }

  @override
  String importWizardTotalSkipped(int count) {
    return '$count omitidos';
  }

  @override
  String importWizardTotalUpdated(int count) {
    return '$count actualizados';
  }

  @override
  String get importWizardTruncatedTitle =>
      'Solo se pudo leer parte de la tabla de pilotos';

  @override
  String get importWizardTrust =>
      'El archivo es de solo lectura · aún no se ha escrito nada';

  @override
  String importWizardTrustDone(String time) {
    return 'Importación finalizada · $time';
  }

  @override
  String get importWizardTrustShort => 'Aún no se ha escrito nada';

  @override
  String get importWizardTrustWriting => 'Escribiendo en este equipo…';

  @override
  String importWizardUnchangedReason(String name) {
    return 'Sin cambios desde que la importaste como «$name». No se escribirá nada.';
  }

  @override
  String importWizardUnusable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilotos de prueba o filas no utilizables',
      one: '1 piloto de prueba o fila no utilizable',
    );
    return '$_temp0';
  }

  @override
  String get importWizardWaiting => 'En espera';

  @override
  String get importWizardWillCreate => 'Se crearán';

  @override
  String importWizardWillReplace(String name) {
    return 'Sustituirá «$name», manteniendo su posición en tu lista.';
  }

  @override
  String get importWizardWillReplaceTitle => 'Sustituirán';

  @override
  String get importWizardWithoutLinksTitle =>
      'Importando sin los enlaces recordados';

  @override
  String get importWizardWontImport => 'No se importarán';

  @override
  String importWizardWontPilot(String pilots) {
    return 'No se importa, por los pilotos omitidos en el paso de Pilotos: $pilots.';
  }

  @override
  String get importWizardWordCompetition => 'Competición en GliderScore';

  @override
  String get importWizardWordContest => 'Competición en Soar Score';

  @override
  String importWizardWriting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Escribiendo $count vuelos…',
      one: 'Escribiendo 1 vuelo…',
      zero: 'Escribiendo…',
    );
    return '$_temp0';
  }

  @override
  String get importWizardWritten => 'Escrito';

  @override
  String get importedChipLabel => 'Importado desde GliderScore';

  @override
  String importedChipTooltip(String date) {
    return 'Importado desde GliderScore el $date';
  }

  @override
  String get importedContestNoteBody =>
      'El sorteo, las puntuaciones, los re-vuelos y las retiradas son como GliderScore los mantuvo cuando se creó el archivo. Importar la competición de nuevo los reemplaza.';

  @override
  String get importedContestNoteNoLanes =>
      'GliderScore no usó carriles, por lo que no se establecen ninguno.';

  @override
  String importedContestNoteTitle(String date) {
    return 'Importado desde GliderScore el $date';
  }

  @override
  String get inspectionChipLabel => 'Copia importada, no sincronizada';

  @override
  String get inspectionNotice =>
      'Esta competición se importó para inspección. Permanece en este equipo: nada de su contenido se envía al servicio, sin importar quién esté iniciado en la sesión.';

  @override
  String get invitationsCopyFailed => 'No se pudo copiar el enlace.';

  @override
  String invitationsCoverage(int have, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total pilotos tienen',
      one: '1 piloto tiene',
    );
    return '$have de $_temp0 un código QR. Enviar crea el resto y envía el enlace por correo electrónico a los pilotos que tienen una dirección.';
  }

  @override
  String invitationsCoverageAll(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Todos los $total pilotos tienen',
      one: 'El piloto tiene',
    );
    return '$_temp0 un código QR. Imprima las tarjetas de piloto para entregarlas, o envíe de nuevo para enviar el enlace por correo electrónico de nuevo.';
  }

  @override
  String get invitationsHelperNeedsTeam =>
      'Añada a este ayudante a un equipo para enviarle una invitación.';

  @override
  String get invitationsHelperTeamsOff =>
      'Active los equipos para invitar a ayudantes.';

  @override
  String get invitationsLinkCopied => 'Enlace copiado.';

  @override
  String get invitationsLinkStale =>
      'El enlace de este piloto fue cambiado por otra persona. Recarga la página para ver el actual.';

  @override
  String get invitationsLinkUnavailable =>
      'El enlace de este piloto no se puede mostrar ahora. Regéneralo para obtener uno nuevo.';

  @override
  String get invitationsLinkUncertain =>
      'El enlace de este piloto puede haberse reemplazado hace un momento. Regenera de nuevo para obtener el actual.';

  @override
  String get invitationsLoadFailed =>
      'No se pudieron cargar las invitaciones. Verifique la conexión y reintente.';

  @override
  String get invitationsLoading => 'Cargando invitaciones…';

  @override
  String get invitationsMenu => 'Invitaciones';

  @override
  String get invitationsMenuSend => 'Enviar invitaciones';

  @override
  String invitationsMenuSendCount(int count) {
    return 'Enviar invitaciones ($count)';
  }

  @override
  String get invitationsNoLinkYet =>
      'Este piloto aún no tiene una invitación. Envíe una primero.';

  @override
  String get invitationsNoPilots =>
      'Agregue pilotos a la competición para enviar invitaciones.';

  @override
  String get invitationsNotReady => 'Las invitaciones aún se están cargando.';

  @override
  String get invitationsOffline =>
      'Está sin conexión, por lo que no se pueden enviar invitaciones ahora.';

  @override
  String get invitationsOnlyPilots =>
      'Solo los pilotos y los ayudantes reciben invitaciones.';

  @override
  String get invitationsOpenCards => 'Abrir tarjetas de piloto';

  @override
  String get invitationsRegenerateBody =>
      'El enlace anterior deja de funcionar de inmediato, igual que cualquier código QR o correo que lo contenga, y quien lo use cierra sesión en la autopuntuación. Se crea un enlace nuevo, pero no se envía por correo. Usa «Enviar invitaciones» para enviarlo y vuelve a imprimir la tarjeta del piloto si la imprimiste.';

  @override
  String get invitationsRegenerateConfirm => 'Regenerar';

  @override
  String invitationsRegenerateConflictNotLoadedSnack(String name) {
    return 'El enlace de $name acaba de ser cambiado por otra persona, así que aquí no se reemplazó nada. No se pudo recargar la lista; recarga la página para ver el enlace actual.';
  }

  @override
  String invitationsRegenerateConflictSnack(String name) {
    return 'El enlace de $name acaba de ser cambiado por otra persona, así que aquí no se reemplazó nada. La lista muestra ahora el enlace actual.';
  }

  @override
  String get invitationsRegenerateFailedSnack =>
      'No se pudo regenerar el enlace. El enlace anterior sigue funcionando. Inténtalo de nuevo.';

  @override
  String invitationsRegenerateTitle(String name) {
    return '¿Regenerar el enlace de $name?';
  }

  @override
  String invitationsRegenerateUncertainSnack(String name) {
    return 'No llegó respuesta para $name. Puede que el enlace ya se haya reemplazado, así que el anterior quizá no funcione. Elige Regenerar de nuevo para obtener el enlace actual.';
  }

  @override
  String invitationsRegeneratedNotLoadedSnack(String name) {
    return 'Enlace nuevo creado para $name, pero no se pudo recargar la lista. Recarga la página para verlo. El enlace anterior ya no funciona.';
  }

  @override
  String invitationsRegeneratedSnack(String name) {
    return 'Enlace nuevo creado para $name. El enlace anterior ya no funciona. Usa «Enviar invitaciones» para enviar el nuevo.';
  }

  @override
  String get invitationsResultClose => 'Cerrar';

  @override
  String get invitationsResultLead =>
      'Los enlaces y códigos QR están listos. Copie los enlaces de estos pilotos o imprima sus tarjetas para entregarlos.';

  @override
  String get invitationsResultLimit =>
      'Límite horario de correos electrónicos alcanzado. Envíe de nuevo más tarde';

  @override
  String get invitationsResultNoAddress =>
      'No hay dirección de correo electrónico registrada';

  @override
  String get invitationsResultNotSent => 'Correo electrónico no enviado';

  @override
  String get invitationsResultServiceDown =>
      'No se pudo enviar el correo electrónico ahora, por lo que no se envió a nadie. Los enlaces y códigos QR están listos: cópielos o imprima las tarjetas, o envíe de nuevo más tarde.';

  @override
  String get invitationsResultTitle =>
      'Algunos pilotos no fueron enviados por correo electrónico';

  @override
  String get invitationsResultUnknown => 'Puede que se haya enviado o no';

  @override
  String invitationsResultUnnamed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilotos cuyos nombres no se pudieron cargar',
      one: '1 piloto cuyo nombre no se pudo cargar',
    );
    return '$_temp0';
  }

  @override
  String get invitationsSectionTitle => 'Invitaciones de pilotos';

  @override
  String get invitationsSelectOne =>
      'Seleccione un piloto para copiar un enlace.';

  @override
  String get invitationsSelectPilots =>
      'Seleccione pilotos para enviar invitaciones.';

  @override
  String invitationsSendAgainNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count de estos pilotos fueron enviados por correo electrónico antes y se les enviará de nuevo.',
      one: '1 de estos pilotos fue enviado por correo electrónico antes y se le enviará de nuevo.',
    );
    return '$_temp0';
  }

  @override
  String get invitationsSendEmailNote =>
      'A los pilotos con una dirección de correo electrónico registrada se les envía su enlace desde la dirección de notificaciones. Las respuestas a esa dirección no se leen. El enlace y el código QR funcionan pase lo que pase con el correo electrónico.';

  @override
  String get invitationsSendFailedSnack =>
      'No se pudieron crear las invitaciones. No se envió nada. Inténtelo de nuevo.';

  @override
  String invitationsSendMissing(int count) {
    return 'Enviar invitaciones ($count)';
  }

  @override
  String get invitationsSendNamesTitle => 'Enviando a';

  @override
  String invitationsSentNoAddressNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count pilotos no tienen una dirección de correo electrónico registrada.',
      one: '1 piloto no tiene una dirección de correo electrónico registrada.',
    );
    return ' $_temp0';
  }

  @override
  String get invitationsSentNotLoadedSnack =>
      'Las invitaciones se crearon, pero no se pudieron cargar de nuevo. Recargue la página para verlas.';

  @override
  String invitationsSentSnack(int count, int emailed) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invitaciones enviadas',
      one: '1 invitación enviada',
    );
    String _temp1 = intl.Intl.pluralLogic(
      emailed,
      locale: localeName,
      other: '$emailed pilotos enviados por correo electrónico.',
      one: '1 piloto enviado por correo electrónico.',
      zero: 'Nadie fue enviado por correo electrónico.',
    );
    return '$_temp0. $_temp1';
  }

  @override
  String invitationsSentUnconfirmedSnack(int count, int emailed, int unknown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invitaciones enviadas',
      one: '1 invitación enviada',
    );
    return '$_temp0. $emailed confirmados enviados por correo electrónico, $unknown no confirmados: pueden haber sido enviados o no, por lo que verifique antes de enviar de nuevo.';
  }

  @override
  String get invitationsServerUnreachable =>
      'No se puede conectar con el servidor, por lo que no se pueden enviar invitaciones ahora.';

  @override
  String get landingCheckingSignIn => 'Comprobando inicio de sesión…';

  @override
  String get landingContinue => 'Continuar';

  @override
  String get landingContinueOffline => 'Continuar sin conexión';

  @override
  String get landingCreateAccount => 'Crear cuenta';

  @override
  String get landingEditorAddEntry => 'Agregar entrada';

  @override
  String get landingEditorCancel => 'Cancelar';

  @override
  String get landingEditorEntries => 'Entradas';

  @override
  String get landingEditorEntryLabel => 'Etiqueta';

  @override
  String get landingEditorEntryPoints => 'Puntos';

  @override
  String get landingEditorName => 'Nombre';

  @override
  String landingEditorRemoveEntry(int n) {
    return 'Eliminar entrada $n';
  }

  @override
  String get landingEditorSave => 'Guardar';

  @override
  String get landingEditorUnitLabel => 'Qué significan las claves';

  @override
  String get landingHelp => 'Ayuda';

  @override
  String get landingOfflineNote =>
      'Los concursos sin conexión permanecen en este dispositivo a menos que los publiques o inicies sesión para habilitar la sincronización.';

  @override
  String get landingOpenExternalCancel => 'Cancelar';

  @override
  String landingOpenExternalContent(String label) {
    return 'Estás a punto de salir de Soar Score y abrir \"$label\" en una nueva pestaña del navegador. El trabajo local no guardado no se verá afectado.';
  }

  @override
  String landingOpenExternalFailed(String label) {
    return 'No se pudo abrir \"$label\".';
  }

  @override
  String get landingOpenExternalOpen => 'Abrir';

  @override
  String get landingOpenExternalTitle => 'Abriendo sitio externo';

  @override
  String get landingPickerCreateTable => 'Crear una tabla en Aterrizajes';

  @override
  String get landingPickerCurrent => 'Actual';

  @override
  String get landingPickerNote =>
      'Cualquier tabla funciona para cualquier disciplina. Verifica que la unidad coincida con cómo miden tus puntuadores.';

  @override
  String get landingPickerPreview => 'Vista previa';

  @override
  String get landingPickerProfileDefault => 'Predeterminado del perfil';

  @override
  String get landingPickerTitle => 'Elige una tabla de aterrizajes';

  @override
  String get landingPickerUse => 'Usar esta tabla';

  @override
  String get landingPublicSite => 'Sitio público del concurso';

  @override
  String get landingRetry => 'Reintentar';

  @override
  String get landingSignIn => 'Iniciar sesión';

  @override
  String get landingSignInUnavailable => 'Inicio de sesión no disponible';

  @override
  String landingSignInUnavailableDetail(String error) {
    return 'El proveedor de identidad no está disponible actualmente: $error.';
  }

  @override
  String get landingSignOut => 'Cerrar sesión';

  @override
  String landingSignedInAs(String name) {
    return 'Sesión iniciada como $name';
  }

  @override
  String get landingTagline => 'Gestiona y puntúa concursos de planeadores RC.';

  @override
  String get landingsBackToLandings => 'Volver a aterrizajes';

  @override
  String landingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tablas',
      one: '1 tabla',
    );
    return '$_temp0';
  }

  @override
  String get landingsCreateCopy => 'Crear copia';

  @override
  String get landingsDeleteCancel => 'Cancelar';

  @override
  String get landingsDeleteConfirm => 'Eliminar';

  @override
  String landingsDeleteConfirmContent(String name) {
    return '$name será eliminado.';
  }

  @override
  String get landingsDeleteConfirmTitle => '¿Eliminar tabla de aterrizajes?';

  @override
  String landingsDeleteTooltip(String name) {
    return 'Eliminar $name';
  }

  @override
  String get landingsEmpty => 'Aún no hay tablas de aterrizajes.';

  @override
  String landingsEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas',
      one: '1 entrada',
    );
    return '$_temp0';
  }

  @override
  String get landingsLabelHeading => 'Etiqueta';

  @override
  String get landingsLoadFailed =>
      'No se pudieron cargar las tablas de aterrizajes.';

  @override
  String get landingsLoading => 'Cargando tablas de aterrizajes';

  @override
  String get landingsLockedInUse =>
      'Bloqueado: un concurso usa esta tabla, por lo que no se puede eliminar.';

  @override
  String landingsLockedNote(String reason) {
    return '$reason Una tabla nunca cambia; crea una copia para hacer una diferente.';
  }

  @override
  String get landingsLockedSystem =>
      'Las tablas del sistema son de solo lectura y no se pueden eliminar.';

  @override
  String get landingsPointsHeading => 'Puntos';

  @override
  String get landingsSystem => 'Sistema';

  @override
  String get landingsTitle => 'Aterrizajes';

  @override
  String get landingsUnitFeet => 'Pies';

  @override
  String get landingsUnitMeters => 'Metros';

  @override
  String get landingsUnitPoints => 'Puntos';

  @override
  String get landingsYours => 'Tuya';

  @override
  String get lifecycleCompleted => 'Completado';

  @override
  String get lifecycleConfiguring => 'Configurando';

  @override
  String get lifecycleCreated => 'Creado';

  @override
  String get lifecycleReady => 'Listo';

  @override
  String get lifecycleRunning => 'En curso';

  @override
  String get localeDe => 'Alemán';

  @override
  String get localeDescription =>
      'Establece el idioma y cómo se escriben las fechas y los números para ti. Esto sigue tu cuenta.';

  @override
  String get localeDevice => 'Usar el idioma de este dispositivo';

  @override
  String get localeEnUs => 'Inglés (Estados Unidos)';

  @override
  String get localeEs => 'Español';

  @override
  String get localeFr => 'Francés';

  @override
  String get localeHeading => 'Idioma y formatos';

  @override
  String get localeIt => 'Italiano';

  @override
  String get localeLabel => 'Idioma y formato';

  @override
  String get localeSaveFailed =>
      'No se pudo guardar el idioma. Se aplicará hasta que cierres la aplicación.';

  @override
  String get matrixActionLocked =>
      'La administración está bloqueada. Desbloquea la competición para añadir o volver a sortear rondas.';

  @override
  String get matrixActionNotEditable =>
      'Las rondas se pueden añadir o volver a sortear desde el primer sorteo hasta que la competición esté completa.';

  @override
  String get matrixActionReload => 'Recarga la competición antes de sortear.';

  @override
  String get matrixAddAction => 'Añadir rondas';

  @override
  String get matrixAddActionBusy => 'Añadiendo rondas…';

  @override
  String get matrixAddConfirmTitle => '¿Añadir rondas?';

  @override
  String matrixAddIntro(int last) {
    return 'Las nuevas rondas continúan después de la ronda $last. Los pilotos que ya se han enfrentado se mantienen separados como en el primer sorteo, y el resumen de equidad cuenta todas las rondas. Los pilotos retirados no se sortean.';
  }

  @override
  String get matrixAddRoundsButton => 'Añadir rondas';

  @override
  String matrixAddRoundsNote(String span) {
    return 'Sortea $span.';
  }

  @override
  String get matrixAddTitle => 'Añadir rondas';

  @override
  String get matrixAdditionalChosenHelp =>
      'Añade una columna para cada elemento que marques';

  @override
  String get matrixAdditionalDefaultHelp =>
      'Columnas de Club, ID de la FAI e ID Nacional';

  @override
  String get matrixAdditionalInfo => 'Información adicional del piloto';

  @override
  String get matrixAdditionalKept =>
      'Se mantienen como se configuraron. Se aplican de nuevo cuando el modo compacto está desactivado.';

  @override
  String get matrixAdditionalUnavailable => 'No disponible en modo compacto';

  @override
  String get matrixAdvancedSaveFailed =>
      'No se pudo guardar la selección de la sección. Se aplica hasta que cierres la aplicación.';

  @override
  String get matrixAdvancedSubtitle =>
      'Semilla aleatoria, intentos por ronda, número de semillas';

  @override
  String get matrixAdvancedTitle => 'Avanzado';

  @override
  String get matrixAllTeams => 'Todos los equipos';

  @override
  String get matrixAttemptsHelp =>
      'Agrupaciones que el servidor prueba para cada ronda. Más intentos pueden mejorar la equidad.';

  @override
  String get matrixAttemptsLabel => 'Intentos por ronda';

  @override
  String get matrixBackToBackLabel => 'Vuelos consecutivos';

  @override
  String get matrixBackToBackOffNote =>
      'Ningún piloto vuela el último grupo de una ronda y el primer grupo de la siguiente.';

  @override
  String get matrixBackToMatrix => 'Volver a la matriz';

  @override
  String get matrixChange => 'Cambiar';

  @override
  String matrixChangeInConfig(String label) {
    return 'Cambiar $label en Configuración';
  }

  @override
  String get matrixClearHighlight => 'Borrar resaltado (Esc)';

  @override
  String get matrixClearSearch => 'Borrar búsqueda';

  @override
  String get matrixClearTeamFilter => 'Borrar filtro de equipo';

  @override
  String get matrixClub => 'Club';

  @override
  String get matrixColumns => 'Columnas';

  @override
  String get matrixCompactHelp => 'Dos columnas por página, texto de 9 pt';

  @override
  String get matrixCompactMode => 'Modo compacto';

  @override
  String get matrixConfigChangedBanner =>
      'Configuración cambiada desde este sorteo';

  @override
  String get matrixConfigFromTitle => 'De la configuración de la competición';

  @override
  String get matrixConfigReadOnlyNote =>
      'Solo lectura aquí. Cambia estos en Configuración.';

  @override
  String get matrixConfigRevisionLabel => 'Revisión de configuración';

  @override
  String get matrixConfirmAddNote =>
      'Las rondas se pueden añadir de nuevo más tarde. Las nuevas rondas se pueden re-sortear hasta que tengan puntuaciones.';

  @override
  String matrixConfirmAdds(String span) {
    return 'Añade $span';
  }

  @override
  String get matrixConfirmCancel => 'Cancelar';

  @override
  String matrixConfirmConfiguration(String revision) {
    return 'Revisión de configuración $revision';
  }

  @override
  String matrixConfirmGroups(int groups, String sizes) {
    return '$groups grupos por ronda ($sizes pilotos)';
  }

  @override
  String matrixConfirmPilots(int count) {
    return '$count pilotos puntuables';
  }

  @override
  String get matrixConfirmRedrawNote =>
      'Las rondas reemplazadas no se pueden restaurar. Las rondas con puntuaciones no se tocan.';

  @override
  String matrixConfirmReplaces(String span) {
    return 'Re-sorteo $span';
  }

  @override
  String matrixConfirmRevision(int revision) {
    return 'Revisión actual de la matriz $revision';
  }

  @override
  String get matrixConflictFirstBody =>
      'Ya se ha sorteado una matriz para esta competición, o la competición ya no puede sortearse. Recarga para ver el estado actual. Tus valores permanecen hasta que recargues.';

  @override
  String get matrixConflictTitle =>
      'Esta competición ha cambiado en el servidor';

  @override
  String get matrixContestSavedBody =>
      'La matriz aún no está sorteada. Revise los valores de abajo y sortéela aquí.';

  @override
  String get matrixContestSavedTitle => 'Su concurso está guardado';

  @override
  String get matrixContinued => ' (continuación)';

  @override
  String get matrixCopySeedTooltip => 'Copiar semilla aleatoria';

  @override
  String get matrixDetailAlgorithm => 'Algoritmo';

  @override
  String get matrixDetailConfigurationRevision => 'Revisión de configuración';

  @override
  String get matrixDetailDrawn => 'Sorteado';

  @override
  String get matrixDetailMatrixRevision => 'Revisión de la matriz';

  @override
  String get matrixDetailRandomSeed => 'Semilla aleatoria';

  @override
  String matrixDistinctOf(int distinct, int total) {
    return '$distinct de $total';
  }

  @override
  String get matrixDrawAction => 'Sortear matriz';

  @override
  String get matrixDrawActionBusy => 'Sorteando matriz…';

  @override
  String get matrixDrawConfirmAction => 'Sortear matriz';

  @override
  String matrixDrawConfirmGroups(int groups, String sizes) {
    return '$groups grupos por ronda ($sizes pilotos)';
  }

  @override
  String get matrixDrawConfirmNumbers =>
      'Los números de piloto de la competición se asignan con este sorteo.';

  @override
  String matrixDrawConfirmRounds(int count, String rounds) {
    return '$count$rounds';
  }

  @override
  String get matrixDrawConfirmRoundsWord => 'rondas';

  @override
  String get matrixDrawConfirmSeededRounds => 'rondas preliminares con semilla';

  @override
  String get matrixDrawConfirmTitle => '¿Sortear la matriz?';

  @override
  String get matrixDrawConfirmWarning =>
      'La matriz no se puede deshacer. Las rondas sin puntuar se pueden volver a sortear después.';

  @override
  String get matrixDrawDetails => 'Detalles del sorteo';

  @override
  String get matrixDrawFirstTitle => 'Sortear la primera matriz';

  @override
  String get matrixDrawn => 'Matriz sorteada.';

  @override
  String matrixDriftBanner(String differences) {
    return '$differences La matriz no ha cambiado. Vuelve a sortear las rondas sin puntuar para aplicar estos cambios; las rondas con puntuaciones conservan su sorteo.';
  }

  @override
  String matrixDriftBannerBlocked(String differences, String reason) {
    return '$differences La matriz no ha cambiado. $reason';
  }

  @override
  String matrixDropSemantics(int dropNumber) {
    return 'Descartar $dropNumber comienza después de esta ronda';
  }

  @override
  String matrixDropTooltip(int dropNumber) {
    return 'Descartar $dropNumber: la puntuación más baja de la ronda se descarta una vez que esta ronda esté completa';
  }

  @override
  String get matrixEdited => 'Editado';

  @override
  String get matrixErrorsKept =>
      'Tus valores se conservan. No se ha sorteado nada.';

  @override
  String get matrixExactlyOnce =>
      'Cada piloto puntuable aparece exactamente una vez en esta ronda';

  @override
  String get matrixFaiId => 'ID de la FAI';

  @override
  String matrixFairnessCompact(String score) {
    return 'Equidad $score';
  }

  @override
  String matrixFairnessCompactStats(
    String unmet,
    String maxRepeats,
    String mad,
  ) {
    return '$unmet pares no enfrentados · máx $maxRepeats× · DAM $mad';
  }

  @override
  String get matrixFairnessPairsTitle =>
      'Parejas de pilotos por número de encuentros';

  @override
  String get matrixFairnessScale =>
      'El 0% es la media de sorteos aleatorios, el 100% es lo mejor posible.';

  @override
  String get matrixFairnessScore => 'PUNTUACIÓN DE EQUIDAD';

  @override
  String get matrixFindName => 'Buscar piloto por nombre';

  @override
  String get matrixFindNameOrNumber => 'Buscar piloto por nombre o número';

  @override
  String matrixFixFields(int count, String plural) {
    return 'Corrige $count campo$plural antes de sortear';
  }

  @override
  String matrixGridCellSemantics(int round, String group, int count) {
    return 'Ronda $round, grupo $group, $count pilotos';
  }

  @override
  String get matrixGridGroups => 'Grupos';

  @override
  String get matrixGridLabel =>
      'Cuadrícula de la matriz, se desplaza en ambas direcciones';

  @override
  String matrixGridPilots(int count) {
    return '$count pilotos';
  }

  @override
  String matrixGridUpToPilots(int count) {
    return 'hasta $count pilotos';
  }

  @override
  String matrixGroupLabel(String letter) {
    return 'Grupo $letter';
  }

  @override
  String matrixGroupMinimum(int min, String team) {
    return 'Mínimo $min grupos. La protección de equipo mantiene separados a los compañeros, y el equipo más grande$team tiene $min pilotos puntuables.';
  }

  @override
  String matrixGroupPilots(int count, String plural) {
    return '$count piloto$plural';
  }

  @override
  String matrixGroupRow(String label) {
    return 'Grupo $label';
  }

  @override
  String matrixGroupSeeded(int rounds) {
    return 'Hombres contra hombres con siembra: solo se sortean ahora las $rounds rondas preliminares. Las rondas con siembra se sortearán más tarde a partir de los resultados preliminares.';
  }

  @override
  String matrixGroupSize(int size, String word) {
    return '$size$word';
  }

  @override
  String get matrixGroupSizesEnter =>
      'Introduce grupos por ronda para ver los tamaños de los grupos.';

  @override
  String get matrixGroupSizesMore => 'Más grupos que pilotos puntuables';

  @override
  String matrixGroupSizesTitle(
    int groups,
    String groupsPlural,
    String sizes,
    String pilotsPlural,
  ) {
    return '$groups grupo$groupsPlural: $sizes piloto$pilotsPlural';
  }

  @override
  String matrixGroupsErrorLabel(String error) {
    return 'Grupos por ronda: $error';
  }

  @override
  String matrixGroupsFromRound(int round) {
    return 'Desde la ronda $round de la matriz actual.';
  }

  @override
  String get matrixGroupsLabel => 'Grupos por ronda';

  @override
  String matrixGroupsText(int count) {
    return '$count grupos por ronda';
  }

  @override
  String get matrixHideSummary => 'Ocultar resumen';

  @override
  String get matrixJumpFirst => 'Saltar al primero';

  @override
  String get matrixLaneModeLabel => 'Modo de carril';

  @override
  String get matrixLaneNone => 'Ninguno';

  @override
  String get matrixLaneNoneNote => 'A los pilotos no se les asignan carriles.';

  @override
  String get matrixLaneRandom => 'Aleatorio';

  @override
  String get matrixLaneRandomNote =>
      'Cada piloto obtiene un carril en cada grupo.';

  @override
  String get matrixLaneUniformityLabel => 'Uniformidad de carriles';

  @override
  String get matrixLaneUniformitySub =>
      'distribución del uso de carriles, menor es más uniforme; los carriles son aleatorios dentro de cada grupo';

  @override
  String matrixLiveMatches(int count) {
    return '$count pilotos coinciden.';
  }

  @override
  String get matrixLiveNoMatches => 'Ningún piloto coincide.';

  @override
  String matrixLiveSelected(String name, int rounds) {
    return '$name resaltado en $rounds rondas. Panel de oponentes abierto.';
  }

  @override
  String matrixLiveTeamFilter(String name, int count) {
    return 'Mostrando solo $name: $count pilotos en cada ronda.';
  }

  @override
  String get matrixLoadFailed => 'No se pudo cargar la matriz.';

  @override
  String get matrixLoading => 'Cargando matriz…';

  @override
  String get matrixLoadingLabel => 'Cargando matriz';

  @override
  String get matrixMaxRepeatsLabel => 'Máx. repeticiones';

  @override
  String get matrixMaxRepeatsSub => 'máximo de enfrentamientos de un par';

  @override
  String matrixMeanAbsDeviation(String value) {
    return 'Desviación absoluta media $value';
  }

  @override
  String get matrixMeetsAll =>
      'Se enfrenta a todos los demás pilotos al menos una vez.';

  @override
  String matrixMoveBlockAlready(int round) {
    return 'El piloto ya vuela en este grupo en la ronda $round.';
  }

  @override
  String get matrixMoveBlockCurrent => 'El piloto vuela ahora en este grupo.';

  @override
  String get matrixMoveBlockGroupLocked =>
      'Este grupo está bloqueado. Desbloquea el grupo primero.';

  @override
  String get matrixMoveBlockRoundLocked =>
      'Esta ronda está bloqueada. Desbloquea la ronda primero.';

  @override
  String get matrixMoveBlockTeam =>
      'La protección de equipo está activada y un compañero vuela en este grupo.';

  @override
  String get matrixMoveCancel => 'Cancelar';

  @override
  String get matrixMoveChanged =>
      'La matriz o la competición ha cambiado desde que se cargó esta página. No se ha movido nada. Recarga para ver la matriz actual.';

  @override
  String get matrixMoveChecking => 'Comprobando puntuaciones…';

  @override
  String get matrixMoveConfirm => 'Mover piloto';

  @override
  String get matrixMoveConfirmDiscard => 'Descartar puntuación y mover';

  @override
  String matrixMoveFrom(int round, String group) {
    return 'Ahora vuela la ronda $round, grupo $group.';
  }

  @override
  String matrixMoveFromLane(int round, String group, int lane) {
    return 'Ahora vuela la ronda $round, grupo $group, carril $lane.';
  }

  @override
  String get matrixMoveGroupHeading => 'Mover al grupo';

  @override
  String matrixMoveGroupLabel(String group) {
    return 'Grupo $group';
  }

  @override
  String get matrixMoveGroupRequired =>
      'Elige un grupo al que mover al piloto.';

  @override
  String get matrixMoveLane => 'Carril';

  @override
  String matrixMoveLaneFree(int lane) {
    return 'Carril $lane';
  }

  @override
  String get matrixMoveLaneRequired => 'Elige un carril.';

  @override
  String matrixMoveLaneTaken(int lane, String name) {
    return 'Carril $lane, ocupado por $name';
  }

  @override
  String get matrixMoveLocked =>
      'La administración está bloqueada. Desbloquea la competición para mover un piloto.';

  @override
  String get matrixMoveMenu => 'Mover';

  @override
  String get matrixMoveNetwork =>
      'Soar Score no puede contactar con el servidor. No se ha movido nada. Inténtalo de nuevo.';

  @override
  String get matrixMoveNotEditable =>
      'Los pilotos se pueden mover una vez que la matriz esté sorteada y hasta que la competición esté completa.';

  @override
  String get matrixMoveNotIdeal => 'No ideal';

  @override
  String get matrixMoveReasonHasScores =>
      'Los pilotos de este grupo ya tienen puntuaciones.';

  @override
  String get matrixMoveReasonHelp =>
      'Obligatorio. Se guarda con el movimiento en el historial.';

  @override
  String get matrixMoveReasonLabel => 'Motivo';

  @override
  String get matrixMoveReasonRequired => 'Introduce un motivo.';

  @override
  String get matrixMoveReasonRoundCompleted =>
      'Esta ronda parece estar completada.';

  @override
  String get matrixMoveReasonTeammate => 'Un compañero vuela en este grupo.';

  @override
  String get matrixMoveRecommended => 'Recomendado';

  @override
  String get matrixMoveReload => 'Recargar';

  @override
  String get matrixMoveRound => 'Ronda';

  @override
  String matrixMoveRoundOption(int round) {
    return 'Ronda $round';
  }

  @override
  String get matrixMoveScoredWarning =>
      'Este vuelo tiene una puntuación. Mover al piloto la descarta: la puntuación permanece en el historial como un reinicio y ya no cuenta. Esta no es la forma estándar de corregir un vuelo, así que comprueba que quieres esto antes de continuar.';

  @override
  String matrixMoveScoresFailed(String error) {
    return 'No se pudieron comprobar las puntuaciones, por lo que el piloto no se ha movido. $error';
  }

  @override
  String get matrixMoveSourceGroupLocked =>
      'El grupo del piloto está bloqueado. Desbloquea el grupo antes de mover al piloto.';

  @override
  String get matrixMoveSourceRetired =>
      'Este piloto se ha retirado y no puede ser movido.';

  @override
  String get matrixMoveSourceScoreLocked =>
      'La puntuación del piloto está bloqueada. Desbloquea la puntuación antes de mover al piloto.';

  @override
  String matrixMoveTitle(String name) {
    return 'Mover $name';
  }

  @override
  String get matrixMoveWorking => 'Moviendo…';

  @override
  String get matrixMovedHeading => 'Movimientos';

  @override
  String get matrixMovedLabel => 'Movido';

  @override
  String matrixMovedLine(int round, String reason) {
    return 'Ronda $round: $reason';
  }

  @override
  String get matrixNationalId => 'ID Nacional';

  @override
  String get matrixNeedsAttention => 'Requiere atención';

  @override
  String get matrixNetworkFirstBody =>
      'La matriz no se ha sorteado y la página no ha cambiado. Tus valores se conservan.';

  @override
  String get matrixNetworkTitle => 'No se pudo contactar con el servidor';

  @override
  String matrixNeverMeets(int count) {
    return 'Nunca se enfrenta a ($count)';
  }

  @override
  String matrixNoGroupWith(String name) {
    return 'Pilotos en ningún grupo con $name.';
  }

  @override
  String get matrixNoMatrixIntro =>
      'No se ha sorteado ninguna matriz de vuelo para esta competición. Sortea la primera matriz aquí; después puedes añadir rondas y volver a sortear las rondas sin puntuar.';

  @override
  String get matrixNoMatrixTitle => 'Aún no se ha sorteado ninguna matriz';

  @override
  String matrixNoPilotMatches(String query) {
    return 'Ningún piloto coincide con “$query”';
  }

  @override
  String get matrixNoTeam => 'Sin equipo';

  @override
  String matrixNonFlyingExcluded(int count, String plural) {
    return '$count participante$plural no volador(es) excluido(s).';
  }

  @override
  String matrixNoteEdited(int configured) {
    return 'Difiere del valor sugerido ($configured). Cambiarlo aquí no cambia la configuración de la competición.';
  }

  @override
  String matrixNoteFrom(String source, String text) {
    return 'De $source: $text';
  }

  @override
  String get matrixNoteNoValue =>
      'La configuración de la competición no tiene valor. Introduce uno aquí o establécelo en Configuración.';

  @override
  String get matrixOpen => 'Abrir';

  @override
  String get matrixOpenConfiguration => 'Abrir Configuración';

  @override
  String get matrixOpponentOnce => 'una vez';

  @override
  String matrixOpponentTimes(int count) {
    return '$count veces';
  }

  @override
  String matrixOpponentsCount(int met, int total) {
    return 'Oponentes ($met de $total)';
  }

  @override
  String matrixOpponentsOf(String name) {
    return 'Oponentes de $name';
  }

  @override
  String get matrixOpponentsSub =>
      'Más enfrentamientos primero. Las repeticiones están marcadas.';

  @override
  String get matrixPilotActions => 'Acciones del piloto';

  @override
  String matrixPilotMoved(String name) {
    return '$name movido.';
  }

  @override
  String matrixPilotNo(String number) {
    return 'N.º $number';
  }

  @override
  String get matrixPilotsInDrawLabel => 'Pilotos en el sorteo';

  @override
  String matrixPilotsInDrawValue(int count, String plural) {
    return '$count piloto$plural puntuable(s)';
  }

  @override
  String matrixPilotsMatch(int count, String plural, String es) {
    return '$count piloto$plural coincide$es';
  }

  @override
  String matrixPilotsOnce(int count) {
    return '$count pilotos, cada uno una vez';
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
    return 'Grupo $letter, re-vuelo $number';
  }

  @override
  String matrixReFlightGroupName(String letter, int number) {
    return '$letter, re-vuelo $number';
  }

  @override
  String get matrixReasonHint => 'Guardado en el historial de la matriz';

  @override
  String get matrixReasonLabel => 'Motivo (opcional)';

  @override
  String get matrixRedrawAction => 'Volver a sortear rondas';

  @override
  String get matrixRedrawActionBusy => 'Volviendo a sortear rondas…';

  @override
  String get matrixRedrawAllScored =>
      'Todas las rondas tienen puntuaciones, por lo que no hay nada que volver a sortear.';

  @override
  String get matrixRedrawButton => 'Volver a sortear las rondas sin puntuar';

  @override
  String get matrixRedrawConfirmTitle =>
      '¿Volver a sortear las rondas sin puntuar?';

  @override
  String matrixRedrawGroupLocked(int round) {
    return 'Un grupo de la ronda $round está bloqueado. Desbóquelo antes de volver a sortear.';
  }

  @override
  String matrixRedrawIntro(String span) {
    return 'Reemplaza las $span sin puntuar. Las rondas anteriores permanecen como están y cuentan para quién se ha enfrentado a quién. Los pilotos retirados no se sortean. Cada re-sorteo utiliza una nueva semilla aleatoria a menos que definas una en Avanzado.';
  }

  @override
  String matrixRedrawRoundLocked(int round) {
    return 'La ronda $round está bloqueada. Desbóquela antes de volver a sortear.';
  }

  @override
  String matrixRedrawRoundsNote(String span) {
    return 'Sortea $span en lugar de las rondas sin puntuar.';
  }

  @override
  String matrixRedrawRoundsRemoved(String span, String removed) {
    return 'Sortea $span. $removed se eliminará.';
  }

  @override
  String get matrixRedrawTitle => 'Volver a sortear las rondas sin puntuar';

  @override
  String get matrixReload => 'Recargar';

  @override
  String get matrixReset => 'Restablecer';

  @override
  String matrixResetTo(String value) {
    return 'Restablecer a $value';
  }

  @override
  String matrixRoundLabel(int round) {
    return 'Ronda $round';
  }

  @override
  String matrixRoundLabelNotDrawn(int round) {
    return 'Ronda $round · no sorteada';
  }

  @override
  String get matrixRoundLocked => 'Ronda bloqueada';

  @override
  String matrixRoundRow(int ordinal) {
    return 'Ronda $ordinal';
  }

  @override
  String matrixRoundSpan(int count, int first, int last) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rondas $first a $last',
      one: 'ronda $first',
    );
    return '$_temp0';
  }

  @override
  String matrixRoundTitle(int round) {
    return 'Ronda $round';
  }

  @override
  String get matrixRoundsAdded => 'Rondas añadidas.';

  @override
  String get matrixRoundsConflict =>
      'La matriz ha cambiado en el servidor. Recarga para ver el estado actual. Tus valores permanecen hasta que recargues.';

  @override
  String get matrixRoundsLabel => 'Número de rondas';

  @override
  String get matrixRoundsNetworkFailure =>
      'La matriz no se ha cambiado y la página no ha cambiado. Tus valores se conservan.';

  @override
  String get matrixRoundsRedrawn => 'Rondas re-sorteadas.';

  @override
  String get matrixRoundsRejected => 'El servidor no ha cambiado la matriz';

  @override
  String matrixRoundsText(int count) {
    return '$count rondas';
  }

  @override
  String get matrixRoundsToAdd => 'Rondas a añadir';

  @override
  String get matrixRoundsToDraw => 'Rondas a sortear';

  @override
  String get matrixRowHighlighted => ', resaltado';

  @override
  String matrixRowLane(int lane) {
    return ', carril $lane';
  }

  @override
  String matrixRowLaneShort(int lane) {
    return 'L$lane';
  }

  @override
  String get matrixRowMatched => ', coincidencia de búsqueda';

  @override
  String get matrixRowNoTeam => 'sin equipo';

  @override
  String matrixRowPilot(String number, String name) {
    return 'Piloto $number, $name';
  }

  @override
  String matrixRowRoundGroup(int round, String group) {
    return ', ronda $round, grupo $group';
  }

  @override
  String get matrixSeedCopied => 'Semilla aleatoria copiada.';

  @override
  String get matrixSeedCountHelp =>
      'Inicios independientes que ejecuta el servidor. Se conserva el resultado más equitativo.';

  @override
  String get matrixSeedCountLabel => 'Número de semillas';

  @override
  String get matrixSeedHelp =>
      'La misma semilla y configuración dan la misma matriz. Déjalo en blanco y el servidor elegirá una.';

  @override
  String get matrixSeedHint => 'Elige una por mí';

  @override
  String get matrixSeedLabel => 'Semilla aleatoria';

  @override
  String get matrixSeededOneRound =>
      'Las rondas con semilla se sortean una a la vez.';

  @override
  String matrixSeededPrelimNote(int count) {
    return 'Solo se sortean ahora las $count rondas preliminares.';
  }

  @override
  String get matrixSeededRoundsLabel => 'Rondas preliminares con semilla';

  @override
  String matrixSeededRoundsText(int count) {
    return '$count rondas preliminares con semilla';
  }

  @override
  String matrixSeededStatusDone(int rounds) {
    return 'Hombre contra Hombre con semilla: $rounds rondas preliminares, todas puntuadas. Una ronda con semilla también necesita puntuaciones oficiales y clasificaciones actuales; el servidor lo comprueba al sortear.';
  }

  @override
  String matrixSeededStatusWaiting(int rounds, int missing) {
    return 'Hombre contra Hombre con semilla: $rounds rondas preliminares, $missing vuelos aún necesitan puntuación. Una ronda con semilla puede sortearse una vez que sean oficiales.';
  }

  @override
  String get matrixSelectAgain =>
      'Selecciona el piloto de nuevo o pulsa Esc para borrar.';

  @override
  String get matrixServerPrefix => 'Servidor: ';

  @override
  String get matrixServerRejected => 'El servidor rechazó el sorteo';

  @override
  String get matrixShowAllDrawn => 'Mostrar todas las rondas sorteadas';

  @override
  String get matrixShowAllRounds => 'Mostrar todas las rondas';

  @override
  String get matrixShowSummary => 'Mostrar resumen';

  @override
  String get matrixSourceConfiguration => 'configuración de la competición';

  @override
  String get matrixSourceWizard => 'el asistente de Nueva Competición';

  @override
  String get matrixSummarySaveFailed =>
      'No se pudo guardar la selección del resumen. Se aplica hasta que cierres la aplicación.';

  @override
  String matrixTableLabel(int page) {
    return 'Página $page';
  }

  @override
  String matrixTableLabelColumn(int page, int column) {
    return 'Página $page, columna $column';
  }

  @override
  String get matrixTasksConfirmList => 'Tareas, guardadas antes del sorteo';

  @override
  String get matrixTasksConfirmStay => 'Estas tareas se mantienen';

  @override
  String get matrixTasksContestSaved =>
      'Tu concurso y sus tareas están guardados';

  @override
  String matrixTasksGoToRound(int round) {
    return 'Ir a la ronda $round';
  }

  @override
  String get matrixTasksIntroAdd =>
      'Las sugerencias y advertencias también tienen en cuenta las rondas que ya están en la matriz.';

  @override
  String get matrixTasksIntroDraw =>
      'El sorteo decide quién vuela con quién. Las tareas deciden qué vuela cada ronda. Al realizar el sorteo, tus tareas se guardan primero.';

  @override
  String get matrixTasksIntroRedraw =>
      'Los grupos se sortean de nuevo. Las tareas se mantienen, y aún puedes cambiarlas aquí.';

  @override
  String get matrixTasksKeptAdd =>
      'Tus tareas están guardadas. Las rondas no se añadieron.';

  @override
  String get matrixTasksKeptCancelled =>
      'Cancelaste el sorteo. Todo lo de abajo queda como lo dejaste.';

  @override
  String get matrixTasksKeptDraw =>
      'Tus tareas están guardadas. La matriz no se sorteó.';

  @override
  String get matrixTasksKeptFailed =>
      'Todo lo de abajo queda como lo dejaste, así que puedes intentarlo de nuevo.';

  @override
  String get matrixTasksKeptNoAnswer =>
      'El servidor no respondió. Todo lo de abajo queda como lo dejaste, así que puedes intentarlo de nuevo.';

  @override
  String get matrixTasksKeptRedraw =>
      'Tus tareas están guardadas. Las rondas no se sortearon de nuevo.';

  @override
  String get matrixTasksLeaveBody =>
      'Las tareas que cambiaste no están guardadas y se perderán.';

  @override
  String get matrixTasksLeaveDiscard => 'Salir sin guardar';

  @override
  String get matrixTasksLeaveKeep => 'Seguir editando';

  @override
  String get matrixTasksLeaveTitle => '¿Salir sin guardar las tareas?';

  @override
  String get matrixTasksNeedRounds =>
      'Introduce un número válido de rondas para elegir sus tareas.';

  @override
  String matrixTasksNeeded(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Las rondas $rounds necesitan una tarea.',
      one: 'La ronda $rounds necesita una tarea.',
    );
    return '$_temp0';
  }

  @override
  String get matrixTasksNotSaved => 'Tus tareas no se guardaron';

  @override
  String matrixTasksNotSavedBody(String reason) {
    return '$reason Las tareas que elegiste se conservan aquí.';
  }

  @override
  String get matrixTasksNotSavedChanged =>
      'El concurso cambió en el servidor. Vuelve a cargar para obtener la última versión. Las tareas que elegiste se conservan aquí.';

  @override
  String get matrixTasksNotSavedDraw =>
      'Tus tareas no se guardaron, así que no se sorteó nada';

  @override
  String get matrixTasksRemovalFailed =>
      'Las rondas se sortearon de nuevo, pero no se pudieron eliminar las tareas de las rondas eliminadas. Se sugerirán cuando añadas rondas.';

  @override
  String matrixTasksRemovedDraw(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guardar o sortear elimina estas tareas:',
      one: 'Guardar o sortear elimina esta tarea:',
    );
    return '$_temp0';
  }

  @override
  String get matrixTasksRemovedHint =>
      'Aumenta de nuevo el número de rondas para deshacer esto.';

  @override
  String matrixTasksRemovedRedraw(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'El nuevo sorteo elimina estas rondas y sus tareas:',
      one: 'El nuevo sorteo elimina esta ronda y su tarea:',
    );
    return '$_temp0';
  }

  @override
  String matrixTasksRoundsEdited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Las tareas guardadas son para $count rondas.',
      one: 'Las tareas guardadas son para 1 ronda.',
    );
    return '$_temp0';
  }

  @override
  String get matrixTasksRoundsEmpty => 'Cada ronda recibe una tarea abajo.';

  @override
  String matrixTasksRoundsFromTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rondas',
      one: '1 ronda',
    );
    return 'A partir de las tareas guardadas: $_temp0';
  }

  @override
  String matrixTasksRoundsFull(int max) {
    return 'Este concurso ya tiene $max rondas, el máximo posible.';
  }

  @override
  String get matrixTasksSave => 'Guardar tareas';

  @override
  String get matrixTasksSavedOnly =>
      'Tareas guardadas. La matriz aún no se ha sorteado.';

  @override
  String get matrixTasksSaving => 'Guardando tareas…';

  @override
  String get matrixTasksStored => 'Las tareas están guardadas';

  @override
  String get matrixTasksUnsaved =>
      'Tus cambios en las tareas aún no están guardados';

  @override
  String matrixTeamFilterLabel(String name) {
    return 'Equipo: $name';
  }

  @override
  String get matrixTeamProtectionNote =>
      'Los compañeros de equipo nunca vuelan en el mismo grupo.';

  @override
  String get matrixTeamProtectionSeededOffNote =>
      'Desactivado porque el orden con semilla está activado.';

  @override
  String get matrixTeamsOutlinedNote =>
      'Los equipos 13 y superiores usan marcadores con contorno. Sus letras permanecen únicas.';

  @override
  String get matrixTryAgain => 'Inténtalo de nuevo';

  @override
  String get matrixUnavailableBody =>
      'Soar Score no puede contactar con el servidor, por lo que no se puede mostrar la matriz. Nada de esta competición ha cambiado.';

  @override
  String get matrixUnavailableTitle => 'Matriz no disponible';

  @override
  String get matrixUnmetLabel => 'Oponentes no enfrentados';

  @override
  String get matrixUnmetSub => 'pares que nunca se enfrentan';

  @override
  String get matrixValueOff => 'Desactivado';

  @override
  String get matrixValueOn => 'Activado';

  @override
  String get modelsAddButton => 'Añadir un modelo';

  @override
  String modelsCellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelos',
      one: '1 modelo',
    );
    return '$_temp0';
  }

  @override
  String get modelsCellNone => 'No se han introducido modelos';

  @override
  String get modelsCellNoneTooltip =>
      'Un piloto sin modelo está bien. Puedes añadir modelos en cualquier momento.';

  @override
  String modelsDetailContestId(String value) {
    return 'Concurso $value';
  }

  @override
  String modelsDetailModelId(String value) {
    return 'ID $value';
  }

  @override
  String get modelsDialogEmpty =>
      'Aún no hay modelos. El concurso puede continuar sin ellos.';

  @override
  String modelsDialogTitle(String name) {
    return 'Modelos para $name';
  }

  @override
  String get modelsDone => 'Hecho';

  @override
  String get modelsDuplicate =>
      'Este piloto ya tiene un modelo con el mismo nombre, fabricante e ID.';

  @override
  String modelsEditEntry(String model) {
    return 'Editar $model';
  }

  @override
  String modelsEditTooltip(String name) {
    return 'Editar modelos de $name';
  }

  @override
  String get modelsFieldContestId => 'Identificador del concurso';

  @override
  String get modelsFieldContestIdHelper =>
      'Aplicado por ti para este concurso, como un número de serie';

  @override
  String get modelsFieldManufacturer => 'Fabricante';

  @override
  String get modelsFieldModelId => 'ID del modelo';

  @override
  String get modelsFieldModelIdHelper =>
      'La marca que el piloto puso en el modelo';

  @override
  String get modelsFieldName => 'Nombre del modelo *';

  @override
  String get modelsFormCancel => 'Cancelar';

  @override
  String get modelsNameRequired => 'Introduce un nombre de modelo.';

  @override
  String get modelsPickHint => 'O escribe uno nuevo abajo';

  @override
  String get modelsPickLabel => 'Elige uno de sus modelos';

  @override
  String get modelsProfileRetry => 'Reintentar';

  @override
  String get modelsProfileUnavailable =>
      'No se pudieron cargar los modelos guardados. Aún puedes escribir un modelo.';

  @override
  String modelsRemoveEntry(String model) {
    return 'Eliminar $model';
  }

  @override
  String get modelsSaveAdd => 'Añadir modelo';

  @override
  String get modelsSaveEdit => 'Guardar modelo';

  @override
  String modelsSaveFailed(String error) {
    return 'No se pudo guardar el modelo. $error';
  }

  @override
  String get modelsStale =>
      'Los modelos de este piloto se cambiaron en otro lugar. Cierra esta ventana para actualizarlos y luego inténtalo de nuevo.';

  @override
  String get panelsDescription =>
      'Los paneles que ocultas o minimizas, como el resumen de la matriz, permanecen así en este dispositivo para tu cuenta, en cada concurso.';

  @override
  String get panelsHeading => 'Paneles';

  @override
  String get panelsResetButton =>
      'Restablecer paneles a los valores predeterminados';

  @override
  String get panelsResetDone =>
      'Los paneles están de vuelta a sus valores predeterminados.';

  @override
  String get panelsResetSaveFailed =>
      'No se pudo guardar el restablecimiento. Se aplicará hasta que cierres la aplicación.';

  @override
  String get participantActionCopy => 'Copiar URL de invitación';

  @override
  String get participantActionRegenerate => 'Regenerar URL de invitación';

  @override
  String get participantActionRemove => 'Eliminar';

  @override
  String get participantActionSend => 'Enviar invitación';

  @override
  String get participantActions => 'Acciones del participante';

  @override
  String get participantBulkNothing => 'Nada introducido aún';

  @override
  String get participantBulkSelectionHasFlights =>
      'La selección contiene un piloto con vuelos.';

  @override
  String get participantClassNone => 'Sin clase';

  @override
  String get participantClassNotScored => 'Sin puntuación';

  @override
  String get participantClassRequired => 'Obligatorio';

  @override
  String participantClassSemantics(String name) {
    return 'Clase para $name';
  }

  @override
  String get participantColumnClass => 'Clase *';

  @override
  String get participantColumnEmail => 'Correo electrónico';

  @override
  String get participantColumnModels => 'Modelos';

  @override
  String get participantColumnName => 'Nombre';

  @override
  String get participantColumnPilotNo => 'N.º de piloto';

  @override
  String get participantColumnRole => 'Rol';

  @override
  String get participantColumnStatus => 'Estado';

  @override
  String get participantColumnTeam => 'Equipo';

  @override
  String get participantDiscardAndLeave => 'Descartar y salir';

  @override
  String get participantEditorAddTitle => 'Agregar participante';

  @override
  String get participantEditorAddToContest => 'Agregar al concurso';

  @override
  String participantEditorAddedSnack(String name) {
    return '$name agregado';
  }

  @override
  String get participantEditorBackToWizard =>
      'Volver a la configuración del concurso';

  @override
  String get participantEditorCancel => 'Cancelar';

  @override
  String get participantEditorChangeEmail => 'Cambiar el correo electrónico';

  @override
  String get participantEditorChooseOption =>
      'Elige una opción anterior para continuar.';

  @override
  String get participantEditorClearKept => 'Borrarlos';

  @override
  String get participantEditorCountry => 'País';

  @override
  String get participantEditorDiscard => 'Descartar';

  @override
  String get participantEditorDiscardAndClose => 'Cerrar y descartar';

  @override
  String get participantEditorDiscardBody =>
      'Tus cambios sin guardar se perderán.';

  @override
  String get participantEditorDiscardClosing =>
      'Cerrar la aplicación perderá tus cambios sin guardar para este participante.';

  @override
  String get participantEditorDiscardTitle => '¿Descartar cambios?';

  @override
  String participantEditorDuplicateAdds(String name) {
    return 'Agrega $name a este concurso. No se crea nada nuevo y lo que ingresaste aquí no se guarda.';
  }

  @override
  String get participantEditorDuplicateCompare =>
      'Compara los dos y elige. La coincidencia ignora mayúsculas y minúsculas.';

  @override
  String get participantEditorDuplicateEntered => 'Lo que ingresaste';

  @override
  String get participantEditorDuplicateExisting => 'Participante existente';

  @override
  String get participantEditorDuplicateLead =>
      'Se requiere una decisión. No se ha guardado nada.';

  @override
  String participantEditorDuplicateNote(String name) {
    return 'Dos participantes no pueden compartir un correo electrónico. Vuelve e ingresa uno diferente para $name.';
  }

  @override
  String participantEditorDuplicateOpens(String name) {
    return 'Abre $name. No se crea nada nuevo y lo que ingresaste aquí no se guarda.';
  }

  @override
  String get participantEditorDuplicateTitle =>
      'Ya existe alguien con este correo electrónico';

  @override
  String participantEditorEmailPrefix(String letter) {
    return 'Correo electrónico oculto, comienza con $letter';
  }

  @override
  String get participantEditorKeepClubLocation =>
      'Mantener club y ubicación para el siguiente participante';

  @override
  String get participantEditorKeepClubLocationSub =>
      'Se usa con Guardar y agregar otro, por lo que una fila de pilotos de un club solo necesita ingresarlos una vez.';

  @override
  String get participantEditorKeepEditing => 'Seguir editando';

  @override
  String participantEditorKeptTitle(String name) {
    return 'Club y ubicación conservados de $name.';
  }

  @override
  String get participantEditorLoadFailedTitle =>
      'No se pudo cargar este participante';

  @override
  String get participantEditorLoading => 'Cargando participante';

  @override
  String get participantEditorLoadingText => 'Cargando participante…';

  @override
  String get participantEditorNoClub => 'Sin club';

  @override
  String get participantEditorNoLocation => 'Sin ubicación';

  @override
  String get participantEditorNoName => 'Sin nombre';

  @override
  String get participantEditorReloadLatest => 'Recargar su versión';

  @override
  String get participantEditorResolveConflict =>
      'Resuelve el conflicto anterior para guardar.';

  @override
  String get participantEditorReuseDetails =>
      'Los detalles se reutilizan en cada concurso al que los agregues.';

  @override
  String get participantEditorReviewApply => 'Guardar con estas selecciones';

  @override
  String get participantEditorReviewBlank => '(vacío)';

  @override
  String get participantEditorReviewBody =>
      'Elige el valor que deseas conservar para cada campo que difiera. Los campos que modificaste comienzan con tu versión; los campos que solo ellos modificaron comienzan con la suya.';

  @override
  String get participantEditorReviewReload => 'Recargar su versión';

  @override
  String get participantEditorReviewStart => 'Revisar diferencias';

  @override
  String get participantEditorReviewTheirVersion => 'Su versión';

  @override
  String get participantEditorReviewTitle => 'Revisar diferencias';

  @override
  String get participantEditorReviewYourVersion => 'Tu versión';

  @override
  String get participantEditorSaveAnother => 'Guardar y agregar otro';

  @override
  String get participantEditorSaveChanges => 'Guardar cambios';

  @override
  String get participantEditorSaveFailedKept =>
      'No se guardó nada y se conservan tus entradas, por lo que es seguro intentarlo de nuevo.';

  @override
  String get participantEditorSaveFailedTitle => 'No se pudo guardar';

  @override
  String get participantEditorSaveFailedTry => 'Intentar de nuevo';

  @override
  String get participantEditorSaving => 'Guardando…';

  @override
  String participantEditorStaleBody(String fields, String verb) {
    return '$fields$verb se modificaron en otro lugar. No se guardó nada y se conservan tus ediciones.';
  }

  @override
  String get participantEditorStaleTitle =>
      'Este participante fue modificado en otro lugar desde que lo abriste.';

  @override
  String participantEditorStorage(String storage) {
    return 'Almacenamiento: $storage';
  }

  @override
  String get participantEditorThisPerson => 'esta persona';

  @override
  String get participantEditorUnsaved => 'Cambios sin guardar';

  @override
  String get participantEditorUseExisting => 'Usar participante existente';

  @override
  String get participantEditorWas => 'fue';

  @override
  String get participantEditorWere => 'fueron';

  @override
  String get participantEmailHas => 'Tiene correo electrónico';

  @override
  String get participantEmailHasExplanation =>
      'Correo electrónico en el perfil';

  @override
  String get participantEmailNone => 'Ninguno';

  @override
  String get participantEmailNoneExplanation =>
      'No hay correo electrónico en el perfil';

  @override
  String get participantEmailPrivate => 'Privado';

  @override
  String get participantEmailPrivateExplanation =>
      'Esta persona no ha permitido que se muestre su correo electrónico.';

  @override
  String participantLeaveBody(int count, String plural, String action) {
    return 'Tienes cambios sin guardar en $count participante$plural. $action los descarta.';
  }

  @override
  String get participantLeaveClosing => 'Cerrando la aplicación';

  @override
  String get participantLeaveLeaving => 'Saliendo';

  @override
  String get participantLeaveTitle => '¿Salir con cambios sin guardar?';

  @override
  String get participantLoadFailed =>
      'No se pudieron cargar los participantes.';

  @override
  String get participantLoading => 'Cargando participantes';

  @override
  String get participantNameFlights => 'Tiene vuelos';

  @override
  String participantNeeds(String issues) {
    return 'Necesita $issues';
  }

  @override
  String get participantNoApi => 'No hay cliente de API disponible.';

  @override
  String get participantReady => 'Listo';

  @override
  String get participantRemoveHasFlights =>
      'No se pueden eliminar pilotos con vuelos.';

  @override
  String get participantRemoveUnavailable =>
      'No se pueden eliminar participantes de esta competición ahora mismo.';

  @override
  String participantRoleNotAvailable(String role) {
    return '$role (no disponible: tiene vuelos)';
  }

  @override
  String participantRoleSemantics(String name) {
    return 'Rol para $name';
  }

  @override
  String participantSelect(String name) {
    return 'Seleccionar $name';
  }

  @override
  String get participantSelectAll => 'Seleccionar todo';

  @override
  String get participantStatusNonFlying => 'No vuela';

  @override
  String get participantStay => 'Quedarse';

  @override
  String get participantTeamNone => 'Sin equipo';

  @override
  String participantTeamSemantics(String name) {
    return 'Equipo para $name';
  }

  @override
  String get participantThisContest => 'esta competición';

  @override
  String get participantsBackToParticipants => 'Volver a participantes';

  @override
  String get participantsCity => 'Ciudad';

  @override
  String get participantsClub => 'Club';

  @override
  String participantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participantes',
      one: '1 participante',
    );
    return '$_temp0';
  }

  @override
  String participantsCountOf(int shown, int total) {
    return '$shown de $total';
  }

  @override
  String get participantsCountry => 'País';

  @override
  String get participantsDeleteCancel => 'Cancelar';

  @override
  String get participantsDeleteConfirm => 'Eliminar';

  @override
  String participantsDeleteContent(String name) {
    return '$name se eliminará de tu lista de participantes.';
  }

  @override
  String get participantsDeleteTitle => '¿Eliminar participante?';

  @override
  String participantsDeleteTooltip(String name) {
    return 'Eliminar $name';
  }

  @override
  String get participantsEdit => 'Editar';

  @override
  String get participantsEmailPrivate =>
      'Correo electrónico (privado, solo para coincidencias)';

  @override
  String get participantsEmpty => 'Aún no hay participantes.';

  @override
  String get participantsEmptyImportHint =>
      '¿Tiene una lista de pilotos? Impórtela desde un archivo CSV.';

  @override
  String get participantsEmptyText =>
      'Agrega personas que hayas guardado antes o crea una nueva.';

  @override
  String get participantsEmptyTitle => 'Aún no hay participantes';

  @override
  String get participantsFaiNumber => 'Número FAI';

  @override
  String get participantsLabelLocal => 'Local';

  @override
  String get participantsLabelRemote => 'Remoto';

  @override
  String get participantsLoadFailed =>
      'No se pudieron cargar los participantes.';

  @override
  String get participantsLoading => 'Cargando participantes';

  @override
  String get participantsNationalOrgId => 'ID de organización nacional';

  @override
  String get participantsNoMatch => 'Ningún participante coincide.';

  @override
  String get participantsRefreshDetails => 'Actualizar';

  @override
  String participantsRefreshDetailsTooltip(String name) {
    return 'Consultar los detalles de $name en el directorio de pilotos';
  }

  @override
  String get participantsSearchHint =>
      'Buscar por nombre, correo electrónico, número FAI o identificación nacional';

  @override
  String get participantsSectionContact => 'Contacto';

  @override
  String get participantsSectionIdentification => 'Identificación';

  @override
  String get participantsSectionLocation => 'Ubicación';

  @override
  String get participantsState => 'Estado/provincia';

  @override
  String get participantsTableLabel => 'Participantes del concurso';

  @override
  String get participantsTitle => 'Participantes';

  @override
  String get pilotAccountsCheckRest => 'Comprobar el resto';

  @override
  String get pilotAccountsFindButton => 'Buscar cuentas de pilotos';

  @override
  String pilotAccountsFoundHeading(int count) {
    return 'Cuentas de pilotos encontradas: $count';
  }

  @override
  String get pilotAccountsFoundHint =>
      'Al vincular, la cuenta del piloto se conecta con su ficha de piloto. Los datos de su piloto no cambian.';

  @override
  String pilotAccountsLinkButton(int count) {
    return 'Vincular $count seleccionados';
  }

  @override
  String pilotAccountsLinkFailed(int count) {
    return 'No se pudo vincular: $count. Puede que ya no figuren en la lista. Puede intentarlo de nuevo.';
  }

  @override
  String pilotAccountsLinked(int count) {
    return 'Vinculados: $count.';
  }

  @override
  String get pilotAccountsLinking => 'Vinculando cuentas de pilotos…';

  @override
  String get pilotAccountsNoneFound =>
      'Ninguna cuenta de piloto de la lista coincide.';

  @override
  String pilotAccountsNotChecked(int count) {
    return 'Aún sin comprobar: $count.';
  }

  @override
  String get pilotAccountsOffer =>
      'Es posible que algunos de estos pilotos ya tengan una cuenta de RC Soar Score. Puede buscarlos en el directorio de pilotos y vincularlos. Solo se encuentran los pilotos que eligieron aparecer en la lista.';

  @override
  String pilotAccountsRateLimited(int count) {
    return 'Demasiadas solicitudes por ahora. Pendientes: $count. Inténtelo de nuevo en unos minutos.';
  }

  @override
  String get pilotAccountsSearching => 'Buscando en el directorio de pilotos…';

  @override
  String pilotAccountsSkipped(int count) {
    return 'Sin buscar: $count (sin correo, número FAI ni ID nacional, o ya vinculados).';
  }

  @override
  String get pilotAccountsUnavailable =>
      'No se pudo acceder al directorio de pilotos. Inténtelo de nuevo más tarde.';

  @override
  String get pilotCardsCancel => 'Cancelar';

  @override
  String get pilotCardsDismiss => 'Descartar';

  @override
  String get pilotCardsFailedLead => 'No se pudieron crear los códigos QR.';

  @override
  String get pilotCardsFailedText =>
      'No se agregaron códigos QR. Verifique la conexión e inténtelo de nuevo, o imprima sin códigos QR.';

  @override
  String get pilotCardsLoadCodes => 'Cargar códigos QR';

  @override
  String get pilotCardsLoadFailedLead =>
      'No se pudieron cargar los códigos QR.';

  @override
  String get pilotCardsLoadFailedText =>
      'Las tarjetas se imprimen sin códigos QR hasta que se carguen. Verifique la conexión y reintente.';

  @override
  String get pilotCardsMissingAll =>
      'Algunas tarjetas no tienen código QR. Envíe invitaciones para agregarlos.';

  @override
  String pilotCardsMissingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarjetas tienen',
      one: '1 tarjeta tiene',
    );
    return '$_temp0 un código QR. Envíe invitaciones para agregarlos.';
  }

  @override
  String get pilotCardsMissingLead => 'Sin código QR.';

  @override
  String pilotCardsMissingReason(String reason) {
    return '$reason Aún puede imprimir sin códigos QR.';
  }

  @override
  String get pilotCardsNotLoadedLead => 'Códigos QR creados.';

  @override
  String get pilotCardsNotLoadedText =>
      'No se pudieron cargar los códigos QR, por lo que las tarjetas aún no los muestran. No hay necesidad de crearlos de nuevo: ya existen.';

  @override
  String get pilotCardsOfflineLead => 'Sin conexión.';

  @override
  String get pilotCardsOfflineText =>
      'Conéctese para enviar invitaciones. Los códigos QR emitidos aún se imprimen.';

  @override
  String pilotCardsQrCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count códigos QR',
      one: '1 código QR',
    );
    return '$_temp0';
  }

  @override
  String pilotCardsReminderNone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ninguna de estas $count tarjetas tiene un código QR aún.',
      one: 'Esta tarjeta aún no tiene un código QR.',
    );
    return '$_temp0 Los pilotos sin uno no pueden escanear para ingresar puntuaciones.';
  }

  @override
  String get pilotCardsReminderOffline =>
      'Está sin conexión, por lo que no se pueden enviar invitaciones ahora. Los códigos QR emitidos aún se imprimen.';

  @override
  String get pilotCardsReminderSend => 'Enviar invitaciones e imprimir';

  @override
  String pilotCardsReminderSome(int missing, int selected) {
    String _temp0 = intl.Intl.pluralLogic(
      selected,
      locale: localeName,
      other: '$selected tarjetas',
      one: '1 tarjeta',
    );
    String _temp1 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: 'no',
      one: 'no',
    );
    return '$missing de $_temp0 $_temp1 tienen un código QR aún. Los pilotos sin uno no pueden escanear para ingresar puntuaciones.';
  }

  @override
  String get pilotCardsReminderTitle =>
      'Algunas tarjetas se imprimirán sin códigos QR.';

  @override
  String get pilotCardsReminderUnsynced =>
      'Esta competición no se ha sincronizado, por lo que aún no se pueden crear códigos QR.';

  @override
  String get pilotCardsReminderWithout => 'Imprimir sin códigos QR';

  @override
  String get pilotCardsResendLead => 'Cada tarjeta tiene un código QR.';

  @override
  String get pilotCardsResendText =>
      'Para enviarles por correo electrónico a estos pilotos su enlace de nuevo, envíe invitaciones. No se crea nada nuevo.';

  @override
  String get pilotCardsRetry => 'Reintentar';

  @override
  String get pilotCardsSendAction => 'Enviar invitaciones';

  @override
  String get pilotCardsSendBody =>
      'Se creará un enlace y un código QR para cada uno de estos pilotos que no tenga ninguno, para que las tarjetas puedan llevarlos. A los pilotos con una dirección de correo electrónico registrada también se les enviará su enlace por correo electrónico.';

  @override
  String get pilotCardsSendConfirm => 'Enviar invitaciones';

  @override
  String get pilotCardsSendCountNote =>
      ' — uno por piloto, el mismo en cada reimpresión.';

  @override
  String get pilotCardsSendTitle => '¿Enviar invitaciones?';

  @override
  String get pilotCardsSendingLead => 'Creando códigos QR.';

  @override
  String pilotCardsSendingText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count códigos QR',
      one: '1 código QR',
    );
    return 'Creando $_temp0. La impresión está en pausa hasta que los códigos estén listos; puede seguir cambiando opciones.';
  }

  @override
  String get pilotCardsSentLead => 'Códigos QR creados.';

  @override
  String get pilotCardsSentText => 'Las tarjetas ahora los llevan.';

  @override
  String get pilotCardsUnavailableLinks =>
      'Algunas invitaciones no se pueden mostrar como códigos QR porque el secreto de invitación del servidor cambió después de que se emitieron.';

  @override
  String get pilotCardsUnavailableServer =>
      'Este servidor no emite invitaciones, por lo que no se pueden crear códigos QR.';

  @override
  String get pilotCardsUnavailableSignIn =>
      'Inicie sesión para enviar invitaciones.';

  @override
  String get pilotCardsUnavailableVersion =>
      'El envío de invitaciones aún no está disponible en esta versión de la aplicación.';

  @override
  String get pilotCardsUnsyncedLead => 'Aún no hay códigos QR.';

  @override
  String get pilotCardsUnsyncedText =>
      'Esta competición se organizó sin conexión y no se ha sincronizado. Sincronícela primero para crear códigos QR. Las tarjetas se imprimen sin ellos.';

  @override
  String get pilotImportButton => 'Importar pilotos desde GliderScore…';

  @override
  String get pilotImportChangedDuringReview =>
      'Sus participantes cambiaron mientras usted estaba revisando. Revise de nuevo antes de importar.';

  @override
  String get pilotImportChoiceAdd => 'Agregar como nuevo';

  @override
  String get pilotImportChoiceSkip => 'Omitir';

  @override
  String pilotImportChoiceUpdate(String name) {
    return 'Actualizar $name';
  }

  @override
  String get pilotImportChooseAgain => 'Elegir un archivo de nuevo';

  @override
  String get pilotImportChooseButton => 'Elegir archivo…';

  @override
  String get pilotImportConfirm => 'Importar';

  @override
  String get pilotImportConflict =>
      'Sus direcciones de correo electrónico y números de registro coinciden con personas diferentes en su lista.';

  @override
  String pilotImportCountryNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilotos no tienen un país reconocido.',
      one: '1 piloto no tiene un país reconocido.',
    );
    return '$_temp0';
  }

  @override
  String pilotImportCsvBadEmails(int count, String rows) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Los correos de las filas $rows no son válidos y se dejaron en blanco.',
      one: 'El correo de la fila $rows no es válido y se dejó en blanco.',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportCsvButton => 'Importar pilotos desde CSV…';

  @override
  String pilotImportCsvDuplicateOfRow(int row) {
    return 'Parece el piloto de la fila $row.';
  }

  @override
  String get pilotImportCsvEmpty =>
      'El archivo está vacío. Añada una fila de encabezado y un piloto por fila.';

  @override
  String get pilotImportCsvIntro =>
      'Elija un archivo CSV con un piloto por fila. El archivo se lee aquí y usted revisa los pilotos antes de guardar nada.';

  @override
  String get pilotImportCsvLinkFailed => 'No se pudo abrir el enlace.';

  @override
  String pilotImportCsvMissingColumn(String columns) {
    return 'Falta en la fila de encabezado: $columns.';
  }

  @override
  String get pilotImportCsvSchemaLink => 'Cómo dar formato al archivo';

  @override
  String pilotImportCsvSkippedRows(int count, String rows) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Las filas $rows no tienen nombre o apellido y se omitieron.',
      one: 'La fila $rows no tiene nombre o apellido y se omitió.',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportCsvTemplateLink => 'Descargar la plantilla';

  @override
  String get pilotImportCsvTitle => 'Importar pilotos desde CSV';

  @override
  String pilotImportCsvTooLarge(int kb) {
    return 'El archivo supera los $kb KB. Divida el archivo e importe las partes.';
  }

  @override
  String pilotImportCsvTooManyRows(int count, int max) {
    return 'El archivo tiene $count pilotos, pero una importación admite como máximo $max. Divida el archivo e importe las partes.';
  }

  @override
  String get pilotImportCsvUnreadable =>
      'No se pudo leer el archivo como texto UTF-8. Guárdelo como CSV (UTF-8) e inténtelo de nuevo.';

  @override
  String pilotImportCsvUnusedColumns(String columns) {
    return 'Columnas no utilizadas: $columns.';
  }

  @override
  String pilotImportDone(int added, int updated, int unchanged, int skipped) {
    return 'Agregados $added, actualizados $updated, sin cambios $unchanged, excluidos $skipped.';
  }

  @override
  String get pilotImportDoneButton => 'Listo';

  @override
  String pilotImportDroppedDetails(String columns) {
    return 'No se importaron, porque los participantes no tienen lugar para ellos: $columns.';
  }

  @override
  String get pilotImportDuplicateInFile =>
      'Parece ser otro piloto anterior en este archivo.';

  @override
  String pilotImportFailed(String reason) {
    return 'La importación no funcionó. $reason';
  }

  @override
  String get pilotImportFieldCity => 'ciudad';

  @override
  String get pilotImportFieldClub => 'club';

  @override
  String get pilotImportFieldCountry => 'país';

  @override
  String get pilotImportFieldEmail => 'correo electrónico';

  @override
  String get pilotImportFieldFai => 'número FAI';

  @override
  String get pilotImportFieldFirstName => 'nombre';

  @override
  String get pilotImportFieldLastName => 'apellido';

  @override
  String get pilotImportFieldNationalId => 'identificación nacional';

  @override
  String get pilotImportFieldState => 'estado';

  @override
  String get pilotImportLinkReview =>
      'Esperando su decisión en Sincronización de cuenta: dos dispositivos vincularon a este piloto a participantes diferentes.';

  @override
  String get pilotImportLinkReviewPending =>
      'Un piloto en esta importación se vinculó a participantes diferentes en dos dispositivos. Decida el vínculo en Sincronización de cuenta y luego revise de nuevo.';

  @override
  String get pilotImportManagedElsewhere =>
      'Otro equipo administra los vínculos de pilotos de GliderScore recordados para esta cuenta, por lo que esta importación no puede reutilizarlos ni modificarlos. Puede importar sin vínculos recordados: usted confirma cada coincidencia y los vínculos guardados permanecen como están.';

  @override
  String get pilotImportManagedElsewhereNow =>
      'Otro equipo administra ahora los vínculos de pilotos recordados, por lo que no se guardó nada. Revise de nuevo y luego importe sin vínculos recordados.';

  @override
  String get pilotImportNoPilots =>
      'No se encontraron pilotos en este archivo.';

  @override
  String pilotImportReading(String file) {
    return 'Leyendo $file…';
  }

  @override
  String get pilotImportReviewAgain => 'Revisar de nuevo';

  @override
  String get pilotImportSaving => 'Guardando pilotos…';

  @override
  String pilotImportSkippedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count filas no se pudieron usar (sin nombre o número de piloto).',
      one: '1 fila no se pudo usar (sin nombre o número de piloto).',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportSourceChanged =>
      'Los detalles de GliderScore cambiaron. Seleccione para aprobar esta importación.';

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
          'Se excluyeron $count pilotos de prueba de GliderScore (apellido que comienza con ZZ).',
      one: 'Se excluyó 1 piloto de prueba de GliderScore (apellido que comienza con ZZ).',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportTitle => 'Importar pilotos desde GliderScore';

  @override
  String get pilotImportTruncated =>
      'El archivo tiene más pilotos de los que se pudieron leer. Algunos faltan.';

  @override
  String get pilotImportUnavailable =>
      'La importación desde GliderScore no está disponible en este equipo.';

  @override
  String pilotImportWillUpdate(String fields) {
    return 'Se actualizará: $fields';
  }

  @override
  String get pilotImportWithoutLinks => 'Importar sin vínculos recordados';

  @override
  String get pilotImportWithoutLinksActive =>
      'Importando sin vínculos recordados: confirme cada coincidencia a continuación. Los vínculos guardados permanecen como están.';

  @override
  String get pilotLinkReviewChanged =>
      'El vínculo de este piloto cambió mientras usted estaba revisando. La comparación se actualiza; decida de nuevo.';

  @override
  String get pilotLinkReviewIntro =>
      'Dos dispositivos vincularon a este piloto a participantes diferentes. Elija el participante al que este piloto está vinculado en todos los dispositivos.';

  @override
  String pilotLinkReviewKeep(String name) {
    return 'Mantener $name';
  }

  @override
  String pilotLinkReviewKept(String name) {
    return 'Vínculo que la cuenta tiene ahora: $name';
  }

  @override
  String get pilotLinkReviewNoParticipant =>
      'un participante que no está en su lista';

  @override
  String pilotLinkReviewOther(String name) {
    return 'Vínculo desde el otro dispositivo: $name';
  }

  @override
  String get pilotLinkReviewPick => 'O elija otro participante';

  @override
  String get pilotLinkReviewPickRefused =>
      'Ese participante ya no está disponible. Elija otro participante.';

  @override
  String pilotLinkReviewTitle(int number) {
    return 'Piloto de GliderScore $number';
  }

  @override
  String pilotLinkReviewUse(String name) {
    return 'Usar $name';
  }

  @override
  String get pilotLinkReviewUsePicked => 'Usar este participante';

  @override
  String get preferencesNeedSignIn =>
      'Inicia sesión para mantener esto en tu cuenta. Se aplicará hasta que cierres la aplicación.';

  @override
  String get publicDialogBody =>
      'Los resultados se listarán en el sitio público, donde cualquiera puede encontrarlos.';

  @override
  String get publicDialogConfirm => 'Hacer público';

  @override
  String get publicDialogTitle => '¿Hacer públicos los resultados?';

  @override
  String get publicationActionMakePublic => 'Hacer público';

  @override
  String get publicationActionMakeUnlisted => 'Hacer no listado';

  @override
  String get publicationActionOpenPage => 'Abrir página de Publicación';

  @override
  String get publicationActionPublish => 'Publicar resultados';

  @override
  String get publicationActionRequestDelisting => 'Solicitar no listado';

  @override
  String get publicationActionRetry => 'Reintentar';

  @override
  String get publicationActionUpdate => 'Publicar actualización';

  @override
  String get publicationActionWithdrawDelisting =>
      'Retirar solicitud de no listado';

  @override
  String get publicationCardTitle => 'Publicación';

  @override
  String get publicationChangePolicy => 'Cambiar en Configuración';

  @override
  String get publicationDelistRequestedDone =>
      'Solicitud de no listado realizada.';

  @override
  String get publicationDelistWithdrawnDone =>
      'Solicitud de no listado retirada.';

  @override
  String get publicationDialogCancel => 'Cancelar';

  @override
  String get publicationFailDelisted =>
      'Esta publicación fue no listada y ya no se puede modificar.';

  @override
  String get publicationFailNetwork =>
      'No se pudo conectar con el servidor. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get publicationFailNotDirector =>
      'Solo el director del concurso puede publicarlo.';

  @override
  String get publicationFailNotPublic =>
      'Solo se puede solicitar el no listado para una publicación Pública.';

  @override
  String get publicationFailNotReady =>
      'El concurso aún no está listo para publicarse.';

  @override
  String get publicationFailNotSynced =>
      'El servidor aún no tiene este concurso. Espera a que se sincronice y luego vuelve a publicar.';

  @override
  String get publicationFailNothingPending =>
      'Ya no hay ninguna solicitud de no listado pendiente.';

  @override
  String get publicationFailOther =>
      'La publicación falló. Inténtalo de nuevo.';

  @override
  String get publicationFailSignIn =>
      'Inicia sesión para publicar este concurso.';

  @override
  String get publicationFailSignInExpired =>
      'Tu sesión ha expirado. Inicia sesión de nuevo para publicar este concurso.';

  @override
  String get publicationFailStaleContest =>
      'El concurso cambió desde que abriste esta página. Revísalo y vuelve a publicar.';

  @override
  String get publicationFailStaleResults =>
      'Los resultados están desactualizados. Recalúcalos y vuelve a publicar.';

  @override
  String get publicationFailUnavailable =>
      'Este servidor no publica concursos.';

  @override
  String get publicationNeedsConnection => 'Requiere una conexión.';

  @override
  String get publicationNotCompletedHint =>
      'Puedes publicar en cualquier momento. La mayoría de los directores publican una vez que el concurso está completado.';

  @override
  String publicationPageCopyNumber(String number) {
    return 'Copia $number';
  }

  @override
  String publicationPageDelistPending(String time) {
    return 'Solicitud de no listado $time. Un administrador del sistema decidirá.';
  }

  @override
  String publicationPageFromRevision(String revision) {
    return 'Creado a partir de la revisión del concurso $revision';
  }

  @override
  String get publicationPageHistoryAutomatic => 'Actualizado automáticamente';

  @override
  String get publicationPageHistoryByDirector => 'Publicado por un director';

  @override
  String get publicationPageHistoryByYou => 'Publicado por ti';

  @override
  String publicationPageHistoryEntry(
    String number,
    String revision,
    String time,
  ) {
    return 'Copia $number, de la revisión del concurso $revision, $time';
  }

  @override
  String get publicationPageHistoryFailed =>
      'No se pudo leer el historial de publicaciones.';

  @override
  String get publicationPageHistoryTitle => 'Historial de publicaciones';

  @override
  String get publicationPageLatestCopy => 'Última copia publicada';

  @override
  String get publicationPageLoadFailed => 'No se pudo cargar el concurso.';

  @override
  String get publicationPageNoCopy => 'Aún no se ha publicado nada.';

  @override
  String publicationPagePublishedAt(String time) {
    return 'Publicado $time';
  }

  @override
  String get publicationPolicyAutomatic =>
      'Actualizaciones públicas: automáticas tras cada puntuación.';

  @override
  String get publicationPolicyManual =>
      'Actualizaciones públicas: solo cuando publiques.';

  @override
  String get publicationPolicyRoundCompletion =>
      'Actualizaciones públicas: tras cada ronda completada.';

  @override
  String get publicationPolicyUnknown =>
      'Actualizaciones públicas: aún no configuradas.';

  @override
  String get publicationPolicyUnreadable =>
      'Actualizaciones públicas: no se pudo leer la política.';

  @override
  String get publicationPublishedDone => 'Resultados publicados.';

  @override
  String get publicationPublishedListingUnconfirmed =>
      'Resultados publicados, pero no se pudo confirmar que estén listados públicamente. Comprueba la visibilidad y usa «Hacer público» si sigue como No listado.';

  @override
  String get publicationPublishedPublicDone =>
      'Resultados publicados y listados públicamente.';

  @override
  String publicationScopePublished(String time) {
    return 'Última publicación $time.';
  }

  @override
  String get publicationScopeUnpublished =>
      'Publicar coloca una copia de los resultados en el sitio público. Tú eliges si se lista públicamente o si solo se comparte mediante el enlace.';

  @override
  String get publicationSignInReason =>
      'Inicia sesión para publicar. La publicación se realiza a través del servidor alojado.';

  @override
  String publicationStatePublished(String visibility) {
    return 'Publicado, $visibility';
  }

  @override
  String publicationStatePublishedDelistPending(String visibility) {
    return 'Publicado, $visibility. Solicitud de no listado pendiente.';
  }

  @override
  String get publicationStateSignIn => 'Se requiere inicio de sesión';

  @override
  String get publicationStateUnavailable => 'No disponible';

  @override
  String get publicationStateUnknown => 'Desconocido';

  @override
  String get publicationStateUnpublished => 'No publicado';

  @override
  String get publicationUnavailableReason =>
      'Este servidor no publica concursos.';

  @override
  String get publicationUnknownReason =>
      'No se pudo leer la publicación, por lo que su estado no se muestra.';

  @override
  String get publicationVisibilityDelisted => 'No listado';

  @override
  String publicationVisibilityDone(String visibility) {
    return 'La visibilidad ahora es $visibility.';
  }

  @override
  String get publicationVisibilityPublic => 'Público';

  @override
  String get publicationVisibilityUnlisted => 'No listado';

  @override
  String get publishDialogBody =>
      'Esto copia el concurso tal como está ahora al sitio público.';

  @override
  String get publishDialogConfirm => 'Publicar';

  @override
  String get publishDialogListPublicly => 'Listar en el sitio público';

  @override
  String get publishDialogListPubliclyHint =>
      'Cualquiera puede encontrar los resultados.';

  @override
  String publishDialogRevision(String revision) {
    return 'Revisión del concurso: $revision';
  }

  @override
  String get publishDialogTitle => '¿Publicar resultados?';

  @override
  String publishDialogVisibility(String visibility) {
    return 'Visibilidad: $visibility';
  }

  @override
  String get reFlightDetailClaimed => 'Solicitó el re-vuelo';

  @override
  String get reFlightDetailCounts => 'Cuenta para la ronda';

  @override
  String get reFlightDetailFlightsHeading => 'Vuelos de esta ronda';

  @override
  String reFlightDetailLine(String source, int number) {
    return 'Grupo $source, Re-vuelo $number';
  }

  @override
  String get reFlightDetailNoFlights =>
      'Ningún vuelo de este piloto tiene un resultado aún.';

  @override
  String get reFlightDetailNotClaimed => 'No solicitó el re-vuelo';

  @override
  String get reFlightDetailNotCounted => 'No cuenta';

  @override
  String reFlightDetailOriginalFlight(String group) {
    return 'Grupo $group, vuelo original';
  }

  @override
  String get reFlightDetailPilotClaimed => 'Este piloto fue premiado con él';

  @override
  String reFlightDetailReFlight(String group) {
    return 'Grupo $group, re-vuelo';
  }

  @override
  String get reFlightDetailReFlightsHeading => 'Re-vuelos de esta ronda';

  @override
  String reFlightDetailScore(String score) {
    return '$score en su propio grupo';
  }

  @override
  String reFlightDetailTitle(int round, String pilot) {
    return 'Resultado de la ronda $round, $pilot';
  }

  @override
  String reFlightGroupName(String source, int number) {
    return '$source, Re-vuelo $number';
  }

  @override
  String get reFlightStatusCancelled => 'cancelado';

  @override
  String get reFlightStatusFinalized => 'volado';

  @override
  String get reFlightStatusPending => 'en preparación';

  @override
  String get reFlightStatusReady => 'listo para volar';

  @override
  String reFlightTypeMoveToGroup(String group) {
    return 'movido al Grupo $group';
  }

  @override
  String reFlightTypeRandomDraw(String group) {
    return 'sorteo aleatorio, volado como Grupo $group';
  }

  @override
  String reFlightTypeReflyGroup(String group) {
    return 'grupo completo volado de nuevo como Grupo $group';
  }

  @override
  String get reFlyAlreadyNote => 'Ya re-volado desde este grupo';

  @override
  String get reFlyBack => 'Volver a puntuación';

  @override
  String reFlyBandBetterText(String pilot, String name, int round) {
    return '$pilot también vuela en $name. La mejor de las dos puntuaciones es la de la ronda $round.';
  }

  @override
  String get reFlyBandBetterTitle => 'El mejor de dos vuelos';

  @override
  String get reFlyBandCounts => 'Cuenta';

  @override
  String reFlyBandFlightText(String pilot, int round, String other) {
    return 'Este vuelo es la puntuación de $pilot en la ronda $round. El vuelo de $other no cuenta.';
  }

  @override
  String reFlyBandGo(String name) {
    return 'Ir a $name';
  }

  @override
  String get reFlyBandGrantedTitle => 'Re-vuelo concedido';

  @override
  String get reFlyBandNotCounted => 'No cuenta';

  @override
  String get reFlyBandNotFlown => 'Aún no volado';

  @override
  String reFlyBandOriginalText(
    String pilot,
    String where,
    int round,
    String here,
  ) {
    return '$pilot vuelve a volar en $where. Ese vuelo es la puntuación de la ronda $round; este vuelo de $here no cuenta.';
  }

  @override
  String get reFlyBandWaiting => 'Pendiente';

  @override
  String get reFlyBlockedNoGrant =>
      'Active \'Re-vuelo concedido\' para al menos un piloto.';

  @override
  String get reFlyBlockedNoReason => 'Introduzca un motivo.';

  @override
  String get reFlyCancelConfirm => 'Cancelar re-vuelo';

  @override
  String reFlyCancelDone(String name) {
    return '$name cancelado. Cuentan las puntuaciones originales.';
  }

  @override
  String get reFlyCancelFailedTitle => 'El re-vuelo no se canceló';

  @override
  String reFlyCancelGroupBody(String name) {
    return '$name se cancela y su grupo desaparece. Vuelve a contar la puntuación original de cada piloto. La cancelación queda en el historial.';
  }

  @override
  String get reFlyCancelKeep => 'Mantener re-vuelo';

  @override
  String get reFlyCancelMenu => 'Cancelar re-vuelo…';

  @override
  String reFlyCancelMoveBody(String pilot, String group) {
    return 'Se cancela el traslado de $pilot al grupo $group y ese vuelo desaparece. Vuelve a contar el vuelo original. La cancelación queda en el historial.';
  }

  @override
  String get reFlyCancelNoteFinalized =>
      'Los re-vuelos finalizados no se pueden cancelar aquí';

  @override
  String get reFlyCancelNoteFollowUp =>
      'Hay un re-vuelo posterior. Cancélelo primero';

  @override
  String get reFlyCancelNoteScores =>
      'Hay puntuaciones registradas en este re-vuelo';

  @override
  String get reFlyCancelPending => 'El re-vuelo todavía se está cancelando.';

  @override
  String get reFlyCancelReason => 'Re-vuelo cancelado';

  @override
  String get reFlyCancelTitle => '¿Cancelar este re-vuelo?';

  @override
  String get reFlyChipFinalized => 'Finalizado';

  @override
  String get reFlyChipPending => 'En preparación';

  @override
  String get reFlyChipReady => 'Listo para volar';

  @override
  String get reFlyCountsSemantic => 'Cuenta como puntuación de la ronda';

  @override
  String get reFlyCreate => 'Crear grupo';

  @override
  String reFlyCreated(String group) {
    return '$group creado. Está listo para volar.';
  }

  @override
  String get reFlyDialogBody =>
      'Se puede realizar un re-vuelo de este grupo según su participación actual. Se conservan las puntuaciones originales y la puntuación final de la ronda para el piloto será la mejor de las dos. Las puntuaciones no ingresadas se contarán como cero. Seleccione \'No\' si se va a realizar un re-vuelo por sorteo aleatorio. Seleccione el botón \'Cancelar\' y use el menú de acciones en la fila de un piloto para mover pilotos individuales a un grupo posterior.';

  @override
  String get reFlyDialogNo => 'No';

  @override
  String get reFlyDialogTitle => '¿Re-volar todo el grupo?';

  @override
  String get reFlyDialogYes => 'Sí';

  @override
  String get reFlyDrawAccepts => 'Acepta';

  @override
  String reFlyDrawAddedRandom(String name) {
    return '$name añadido al azar. Elija Acepta o Rechaza.';
  }

  @override
  String reFlyDrawAddedSearch(String name) {
    return '$name añadido, Re-vuelo concedido.';
  }

  @override
  String reFlyDrawBlockedChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilotos necesitan una elección.',
      one: '1 piloto necesita una elección.',
    );
    return '$_temp0';
  }

  @override
  String get reFlyDrawBlockedDeviation => 'Marque primero «Lo entiendo».';

  @override
  String get reFlyDrawBlockedGrant =>
      'Marca al menos un piloto como Re-vuelo concedido.';

  @override
  String reFlyDrawBlockedPilot(String name, String reason) {
    return '$name: $reason';
  }

  @override
  String get reFlyDrawBlockedSmall => 'Confirme el grupo más pequeño.';

  @override
  String get reFlyDrawBlockedTwo => 'Añada al menos 2 pilotos.';

  @override
  String get reFlyDrawCannotGrant => 'No se le puede conceder un re-vuelo';

  @override
  String reFlyDrawChoiceFor(String name) {
    return 'Elección para $name';
  }

  @override
  String reFlyDrawCount(int count, int size) {
    return '$count de $size plazas ocupadas';
  }

  @override
  String reFlyDrawDeclinedCount(int count) {
    return '$count rechazaron, no se cuentan';
  }

  @override
  String get reFlyDrawDeclines => 'Rechaza';

  @override
  String reFlyDrawDevBody(String name, String group) {
    return 'Mover a $name al Grupo $group también daría un re-vuelo dentro de esta ronda, sin sortear pilotos adicionales.';
  }

  @override
  String get reFlyDrawDevConfirm =>
      'Lo entiendo, crear un grupo de re-vuelo en su lugar';

  @override
  String get reFlyDrawDevTitle => 'Mover al piloto era la opción preferida';

  @override
  String get reFlyDrawEmptyBody =>
      'Encuentre a cada uno arriba. Luego use Añadir aleatorio para completar el grupo con pilotos elegidos al azar.';

  @override
  String get reFlyDrawEmptyTitle =>
      'Añade los pilotos con un re-vuelo concedido';

  @override
  String reFlyDrawEyebrow(int round) {
    return 'Ronda $round · Re-vuelo por sorteo';
  }

  @override
  String reFlyDrawFailedBody(String reason) {
    return '$reason No se guardó nada y tu grupo se mantiene aquí. Revísalo e inténtalo de nuevo.';
  }

  @override
  String get reFlyDrawFull => 'El grupo está lleno';

  @override
  String get reFlyDrawHowRandom => 'Añadido al azar';

  @override
  String get reFlyDrawHowRow => 'Desde el menú de fila';

  @override
  String get reFlyDrawHowSearch => 'Añadido mediante búsqueda';

  @override
  String reFlyDrawIntro(int round) {
    return 'Añade los pilotos con un re-vuelo concedido y completa el grupo con pilotos sorteados. Los pilotos con re-vuelo concedido obtienen el resultado del re-vuelo; los demás conservan la mejor de sus dos puntuaciones. El grupo se añade al final de la ronda $round.';
  }

  @override
  String get reFlyDrawLarger => 'Grupo más grande';

  @override
  String get reFlyDrawListTitle => 'Pilotos en este re-vuelo';

  @override
  String get reFlyDrawListed => 'Ya está listado';

  @override
  String get reFlyDrawMinNone =>
      'Un grupo de re-vuelo necesita al menos 2 pilotos.';

  @override
  String get reFlyDrawMinOne =>
      'Un grupo de re-vuelo necesita al menos 2 pilotos. Añade uno más o usa Añadir aleatorio.';

  @override
  String get reFlyDrawMixed =>
      'Vuela en un re-vuelo distinto al de los pilotos ya elegidos';

  @override
  String reFlyDrawNoMatch(String query) {
    return 'Ningún piloto coincide con «$query».';
  }

  @override
  String get reFlyDrawNotFlying => 'No vuela en esta ronda';

  @override
  String get reFlyDrawNoteChoose => 'Elija Acepta o Rechaza para este piloto.';

  @override
  String get reFlyDrawNoteDeclined =>
      'Rechazado. Sigue listado, no cuenta para el tamaño del grupo y Añadir aleatorio no volverá a elegir a este piloto.';

  @override
  String get reFlyDrawOfflineBody =>
      'Aún puede crear el grupo. Se guarda en este dispositivo y se sincroniza cuando vuelva a estar en línea.';

  @override
  String get reFlyDrawOfflineTitle => 'Está sin conexión';

  @override
  String reFlyDrawOriginal(String group) {
    return 'Grupo original: Grupo $group';
  }

  @override
  String get reFlyDrawOtherDraw => 'Hay otro sorteo en curso para este piloto';

  @override
  String get reFlyDrawOverBody =>
      'Los demás pilotos están retirados, ya están listados o son compañeros de equipo de pilotos ya listados.';

  @override
  String reFlyDrawOverTitle(int count) {
    return 'Solo $count pilotos pueden volar en este grupo.';
  }

  @override
  String get reFlyDrawRandom => 'Añadir aleatorio';

  @override
  String get reFlyDrawRandomFull =>
      'El grupo está lleno. Quite un piloto o haga el grupo más grande para añadir más.';

  @override
  String get reFlyDrawRandomHelp =>
      'Añade un piloto a la vez, elegido entre los pilotos que no están en este grupo. Nunca elige pilotos retirados, compañeros de equipo de pilotos ya listados ni a nadie que haya rechazado.';

  @override
  String get reFlyDrawRandomNone => 'No queda ningún piloto para sortear.';

  @override
  String get reFlyDrawRedrawBody =>
      'Los pilotos que se pueden sortear han cambiado. Se quitaron los añadidos al azar, salvo los que tienen un re-vuelo concedido o lo rechazaron. Usa Añadir aleatorio de nuevo.';

  @override
  String get reFlyDrawRedrawTitle =>
      'Se eliminaron los pilotos seleccionados al azar';

  @override
  String reFlyDrawRemove(String name) {
    return 'Quitar $name';
  }

  @override
  String reFlyDrawRemoved(String name) {
    return '$name quitado.';
  }

  @override
  String get reFlyDrawRetired => 'Retirado';

  @override
  String get reFlyDrawSearchHint => 'Buscar un piloto por nombre o número';

  @override
  String get reFlyDrawSearchLabel =>
      'Buscar un piloto para concederle un re-vuelo';

  @override
  String reFlyDrawShortTitle(int count, int size) {
    return '$count de $size plazas están ocupadas.';
  }

  @override
  String get reFlyDrawShow => 'Mostrar';

  @override
  String reFlyDrawSizeHelp(int round, int median, int max) {
    return 'Mediana de la ronda $round: $median · el concurso permite hasta $max';
  }

  @override
  String get reFlyDrawSizeLabel => 'Tamaño del grupo';

  @override
  String reFlyDrawSizeNote(int recommended, int size) {
    return 'El tamaño de grupo de la disciplina es $recommended. Este grupo de re-vuelo tendrá $size plazas.';
  }

  @override
  String reFlyDrawSmallConfirm(int count, int size) {
    return 'Crear un grupo de $count en lugar de $size';
  }

  @override
  String reFlyDrawSmallTitle(int count, int recommended) {
    return 'Este grupo tendrá $count pilotos, menos que el tamaño de grupo de $recommended.';
  }

  @override
  String get reFlyDrawSmaller => 'Grupo más pequeño';

  @override
  String reFlyDrawTeammate(String names) {
    return 'Compañero de equipo de $names';
  }

  @override
  String get reFlyEarlierBody =>
      'Un intento anterior llegó al servidor. Los cambios que hizo después no se guardaron. Revise el grupo en la página de puntuación.';

  @override
  String get reFlyEarlierOpen => 'Abrir el grupo';

  @override
  String get reFlyEarlierTitle => 'El grupo ya se había creado';

  @override
  String get reFlyEarlierUnreadBody =>
      'Un intento anterior llegó al servidor y los cambios que hizo después no se guardaron. Todavía no se pudo leer el grupo. Inténtelo de nuevo.';

  @override
  String get reFlyExistingBody =>
      '¿Debe concederse a este piloto un re-vuelo en un próximo grupo? Selecciona «No» si el piloto debe recibir un re-vuelo en un grupo completado por sorteo.';

  @override
  String get reFlyExistingTitle => '¿Re-volar en un grupo existente?';

  @override
  String reFlyFailedBody(String reason) {
    return '$reason No se guardó nada. Recargue la página de puntuación para ver las puntuaciones más recientes y luego intente de nuevo.';
  }

  @override
  String get reFlyFailedTitle => 'El grupo de re-vuelo no se creó';

  @override
  String reFlyGrantedCount(int granted, int total) {
    return '$granted de $total Re-vuelo concedido';
  }

  @override
  String get reFlyGrantedLabel => 'Re-vuelo concedido';

  @override
  String reFlyGrantedSemantic(String pilot) {
    return 'Re-vuelo concedido a $pilot';
  }

  @override
  String get reFlyGroupMenu => 'Re-volar grupo…';

  @override
  String get reFlyKeepEditing => 'Seguir editando';

  @override
  String get reFlyLeave => 'Salir';

  @override
  String get reFlyLeaveBody => 'Sus selecciones en esta página se perderán.';

  @override
  String get reFlyLeaveTitle => '¿Salir sin crear el grupo?';

  @override
  String get reFlyLoadFailed => 'No se pudo cargar el grupo';

  @override
  String get reFlyLoading => 'Cargando el grupo…';

  @override
  String get reFlyMarkAccepted => 'Aceptado · la mejor de 2';

  @override
  String get reFlyMarkGranted => 'Re-vuelo concedido';

  @override
  String reFlyMoveBody(String name, int round) {
    return '$name volverá a volar en el grupo que elijas, dentro de la ronda $round. Solo se listan los grupos que no han volado.';
  }

  @override
  String get reFlyMoveConfirm => 'Mover piloto';

  @override
  String reFlyMoveDone(String name, String group) {
    return '$name movido al Grupo $group para un re-vuelo.';
  }

  @override
  String get reFlyMoveEarlierTitle => 'El piloto ya se había movido';

  @override
  String get reFlyMoveFailedTitle => 'El piloto no fue movido';

  @override
  String reFlyMoveFull(int count, int max) {
    return 'Completo: $count de $max plazas ocupadas';
  }

  @override
  String get reFlyMoveGroupLabel => 'Grupo';

  @override
  String reFlyMoveGroupOption(String group) {
    return 'Grupo $group';
  }

  @override
  String get reFlyMoveHelp =>
      'Los grupos marcados como No ideal aún pueden ser elegidos.';

  @override
  String get reFlyMoveLaneLabel => 'Carril';

  @override
  String get reFlyMoveLoadFailed => 'No se pudieron cargar los grupos';

  @override
  String get reFlyMoveLoading => 'Buscando grupos';

  @override
  String reFlyMoveNone(String name) {
    return 'Ningún grupo en esta ronda puede aceptar a $name para un re-vuelo.';
  }

  @override
  String get reFlyMoveNotIdeal => 'No ideal';

  @override
  String reFlyMovePlaces(int count, int max) {
    return '$count de $max plazas ocupadas · no ha volado';
  }

  @override
  String get reFlyMoveReason => 'Re-vuelo concedido';

  @override
  String reFlyMoveTeammate(String names) {
    return 'Compañero en este grupo: $names';
  }

  @override
  String get reFlyMoveTitle => 'Selecciona el grupo';

  @override
  String reFlyMoveWhy(String reason) {
    return 'No ideal: $reason';
  }

  @override
  String reFlyMovedMark(String group) {
    return 'Re-vuelo desde el Grupo $group';
  }

  @override
  String get reFlyNoteAdminLocked => 'Desbloquee primero la administración';

  @override
  String get reFlyNoteAllReFlown =>
      'Todos los pilotos de aquí ya han sido re-volados';

  @override
  String get reFlyNoteCompleted => 'Este concurso está completado';

  @override
  String get reFlyNoteLocked => 'Desbloquee primero el grupo o la ronda';

  @override
  String get reFlyNoteNotFlown => 'Este grupo aún no ha volado';

  @override
  String get reFlyNoteScoresLocked =>
      'Desbloquea primero las puntuaciones de los pilotos';

  @override
  String reFlyPilotNumberSub(int number, String group) {
    return '#$number · Grupo original: Grupo $group';
  }

  @override
  String reFlyPilotSub(String group) {
    return 'Grupo original: Grupo $group';
  }

  @override
  String reFlyPilotsHeading(String group) {
    return 'Pilotos del Grupo $group';
  }

  @override
  String get reFlyReasonHelp =>
      'Se conserva con el re-vuelo en el historial de puntuaciones. Puede dejarlo como está.';

  @override
  String get reFlyReasonLabel => 'Motivo';

  @override
  String get reFlyReload => 'Recargar página de puntuación';

  @override
  String get reFlyRetiredNote =>
      'Retirado, por lo que no se puede conceder re-vuelo';

  @override
  String reFlyRowFliesIn(String name) {
    return 'Vuela en $name';
  }

  @override
  String reFlyRowFliesInRound(String group) {
    return 'Vuela en el grupo $group en esta ronda';
  }

  @override
  String get reFlyRowMenu => 'Seleccionar para re-vuelo…';

  @override
  String get reFlyRowNotEditable => 'No se puede editar aquí';

  @override
  String get reFlyRowNoteGranted => 'Re-vuelo ya concedido';

  @override
  String get reFlyRowNoteScoreLocked =>
      'Desbloquea primero la puntuación del piloto';

  @override
  String get reFlyScoreLockedNote =>
      'Puntuación bloqueada. Desbloquéala para conceder un re-vuelo';

  @override
  String get reFlySelectionTitle => 'Selección de grupo de re-vuelo';

  @override
  String get reFlyStillCreating =>
      'El grupo aún se está creando. Espera a que termine.';

  @override
  String get reFlyStillMoving =>
      'El piloto aún está siendo movido. Espera a que termine.';

  @override
  String reFlyStripDraw(String group) {
    return 'Re-vuelo sorteado del grupo $group';
  }

  @override
  String reFlyStripIncludes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Incluye $count re-vuelos',
      one: 'Incluye 1 re-vuelo',
    );
    return '$_temp0';
  }

  @override
  String reFlyStripReason(String reason) {
    return 'Motivo: $reason';
  }

  @override
  String reFlyStripWhole(String group) {
    return 'Re-vuelo de todo el grupo $group';
  }

  @override
  String get reFlyTryAgain => 'Intentar de nuevo';

  @override
  String get reFlyUnavailableTitle => 'Este grupo no se puede re-volar';

  @override
  String reFlyUnreachableBody(String reason) {
    return '$reason Sus selecciones se conservan. Intente de nuevo.';
  }

  @override
  String reFlyWholeEyebrow(int round, String group) {
    return 'Ronda $round · Re-vuelo de todo el grupo del Grupo $group';
  }

  @override
  String reFlyWholeIntro(String group) {
    return 'Todos los del Grupo $group vuelan de nuevo en un nuevo grupo inmediatamente después. Active \'Re-vuelo concedido\' para cada piloto al que se le haya concedido: obtendrán el resultado del re-vuelo. Todos los demás conservan la mejor de sus dos puntuaciones.';
  }

  @override
  String get reFlyWholeReason => 'Re-volar todo el grupo';

  @override
  String refreshSemanticsLabel(String status) {
    return 'Actualizar: $status';
  }

  @override
  String get refreshStatusFailed => 'Error al actualizar';

  @override
  String get refreshStatusReady => 'Actualizar';

  @override
  String get refreshStatusRefreshing => 'Actualizando';

  @override
  String get refreshTooltipAction =>
      'Haga clic para actualizar ahora. La página también se actualiza sola cada pocos minutos si algo ha cambiado.';

  @override
  String refreshTooltipLast(String time) {
    return 'Última actualización $time';
  }

  @override
  String get reportCardBlocked =>
      'Tu navegador bloqueó la nueva pestaña. Permite las ventanas emergentes para Soar Score o abre el informe aquí y usa Volver para regresar.';

  @override
  String get reportCardNeedsMatrix => 'Requiere una matriz';

  @override
  String get reportCardNeedsScores => 'Requiere puntuaciones';

  @override
  String get reportCardNoScoresNeeded => 'No se necesitan puntuaciones';

  @override
  String get reportCardOpen => 'Abrir';

  @override
  String get reportCardOpenHere => 'Abrir aquí';

  @override
  String get reportCardOpened => 'Abierto en una nueva pestaña';

  @override
  String get reportOptionsDescription =>
      'Las opciones de informe se recuerdan cada vez que las cambias. Puedes restablecerlas todas a los valores predeterminados.';

  @override
  String get reportOptionsHeading => 'Opciones de informe';

  @override
  String get reportOptionsResetButton => 'Restablecer opciones de informe';

  @override
  String get reportOptionsResetDone =>
      'Las opciones de informe están de vuelta a sus valores predeterminados.';

  @override
  String get reportOptionsResetSaveFailed =>
      'No se pudo guardar el restablecimiento.';

  @override
  String get reportsBuiltFrom => 'Los informes se crean a partir de';

  @override
  String get reportsFactCompleted =>
      'Completado · Los resultados son definitivos';

  @override
  String get reportsFactConfiguration => 'Configuración';

  @override
  String get reportsFactLifecycle => 'Ciclo de vida';

  @override
  String get reportsFactMatrix => 'Matriz';

  @override
  String get reportsFactNoMatrix => 'No se ha dibujado la matriz';

  @override
  String get reportsFactNoneSaved => 'Ninguno guardado';

  @override
  String get reportsFactScoringProgress => 'Progreso de puntuación';

  @override
  String get reportsLoadingLabel => 'Cargando informes';

  @override
  String get reportsLoadingText => 'Cargando informes…';

  @override
  String get reportsOfflineLocalOnly => 'Basado en datos locales.';

  @override
  String reportsOfflinePending(int count, String change) {
    return 'Basado en datos locales, $count$change aún no sincronizados.';
  }

  @override
  String get reportsOfflineSuffix =>
      'Los informes muestran lo que tiene este dispositivo.';

  @override
  String get reportsOpenSync => 'Abrir Sincronización';

  @override
  String reportsResultStatusLabel(String status) {
    return 'Estado del resultado: $status';
  }

  @override
  String get reportsResultStatusLead =>
      'Las clasificaciones generadas ahora serían';

  @override
  String get reportsUnavailableBody =>
      'La lista de informes necesita la matriz y las puntuaciones de la competición, y no se pudieron cargar desde este dispositivo ni desde el servidor. No se ha cambiado nada.';

  @override
  String get reportsUnavailableRetry => 'Reintentar';

  @override
  String get reportsUnavailableTitle =>
      'No se pueden leer los datos de esta competición';

  @override
  String get resultStatusHelpButton => '¿Qué significan estos?';

  @override
  String get resultStatusHelpFooter =>
      'Cada página impresa repite el estado en su pie de página.';

  @override
  String get resultStatusHelpTitle => 'Estado del resultado';

  @override
  String get resultStatusOfficial =>
      'Cada ronda hasta la última mostrada está completa: cada piloto tiene una puntuación oficial y no hay revisiones abiertas. Las páginas impresas no llevan sello.';

  @override
  String get resultStatusPreliminary =>
      'Una ronda hasta la última mostrada tiene una puntuación faltante, una puntuación que aún no se ha marcado como oficial o una revisión abierta. Cada página lleva el sello PRELIMINAR.';

  @override
  String resultsCardHidden(int round, String time) {
    return 'Oculto hasta la ronda $round, termina a las $time';
  }

  @override
  String get resultsCardHiddenMessage =>
      'Resultados ocultos. Volverán a mostrarse en 24 horas, o cuando los muestres o el concurso finalice.';

  @override
  String get resultsCardHide => 'Ocultar resultados';

  @override
  String get resultsCardHideBusy => 'Ocultando…';

  @override
  String get resultsCardNeedsConnection => 'Requiere una conexión.';

  @override
  String get resultsCardNoApi => 'No hay un cliente de API disponible.';

  @override
  String get resultsCardNotRunning =>
      'Los resultados solo pueden ocultarse mientras el concurso esté en curso.';

  @override
  String resultsCardRemaining(String time) {
    return 'Quedan $time para que los resultados vuelvan a mostrarse.';
  }

  @override
  String resultsCardRemainingHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours horas',
      one: '1 hora',
    );
    return '$_temp0';
  }

  @override
  String resultsCardRemainingMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get resultsCardScopeHidden =>
      'Las puntuaciones y clasificaciones generales están ocultas del sitio público y de las vistas de los participantes. El ocultamiento termina automáticamente 24 horas después de activarse, o cuando el concurso finalice. Mostrar los resultados lo termina ahora.';

  @override
  String get resultsCardScopeVisible =>
      'Al ocultarlos, se eliminan las puntuaciones y clasificaciones generales del sitio público y de las vistas de los participantes. Las puntuaciones por ronda siguen siendo visibles.';

  @override
  String get resultsCardShow => 'Mostrar resultados';

  @override
  String get resultsCardShowBusy => 'Mostrando…';

  @override
  String get resultsCardShownMessage => 'Los resultados son visibles de nuevo.';

  @override
  String get resultsCardVisible => 'Visible';

  @override
  String get resultsCardWhat => 'ocultamiento de resultados';

  @override
  String get reviewAlreadyDecided =>
      'Esta solicitud ya se decidió de otra manera. La lista se ha actualizado.';

  @override
  String get reviewApprove => 'Aprobar';

  @override
  String get reviewApproveTooltip => 'Hacer oficial la puntuación propuesta.';

  @override
  String get reviewApproved =>
      'Revisión aprobada. La puntuación propuesta es oficial.';

  @override
  String reviewBaseRevision(int base, int current) {
    return 'Basada en la versión $base de la puntuación; ahora está en la versión $current.';
  }

  @override
  String get reviewChipTooltip =>
      'Hay una solicitud de revisión pendiente. Selecciona para decidirla.';

  @override
  String get reviewChipTooltipLocked =>
      'Esta puntuación está bloqueada. Selecciona para abrir la solicitud de revisión.';

  @override
  String get reviewClose => 'Cerrar solicitud';

  @override
  String get reviewCloseTooltip =>
      'Cerrar la solicitud sin cambiar la puntuación.';

  @override
  String get reviewClosedSnack => 'Solicitud de revisión cerrada.';

  @override
  String get reviewCurrentLabel => 'Puntuación actual';

  @override
  String get reviewDecisionMessageHelper =>
      'El piloto lo lee si rechazas la solicitud.';

  @override
  String get reviewDecisionMessageLabel =>
      'Tu mensaje para el piloto (opcional)';

  @override
  String reviewDialogTitle(String pilot) {
    return 'Solicitud de revisión · $pilot';
  }

  @override
  String reviewDialogWhere(int round, String group) {
    return 'Ronda $round, $group';
  }

  @override
  String get reviewLoadFailed =>
      'No se pudieron leer las solicitudes de revisión.';

  @override
  String get reviewLockedNote =>
      'Esta puntuación está bloqueada. Para aprobar la solicitud, elige «Desbloquear puntuación» en el menú de su fila, apruébala y vuelve a bloquearla. Aún puedes rechazar la solicitud.';

  @override
  String get reviewLockedNoteBoth =>
      'Esta puntuación y su grupo o ronda están bloqueados. Para aprobar la solicitud, quita todos los bloqueos que apliquen: «Desbloquear puntuación» en el menú de su fila, y «Desbloquear grupo» y «Desbloquear ronda» en el menú «Más acciones del grupo». Aprueba y restablece cada bloqueo. Aún puedes rechazar la solicitud.';

  @override
  String get reviewLockedNoteGroup =>
      'Esta puntuación está en un grupo o una ronda bloqueados. Para aprobar la solicitud, quita todos los bloqueos que apliquen con «Desbloquear grupo» y «Desbloquear ronda» en el menú «Más acciones del grupo», apruébala y restablece cada bloqueo. Aún puedes rechazar la solicitud.';

  @override
  String get reviewLockedNoteStale =>
      'Esta puntuación está bloqueada. Aún puedes cerrar la solicitud.';

  @override
  String get reviewMessageHeading => 'Mensaje del solicitante';

  @override
  String get reviewNeedsHostedService =>
      'Las solicitudes de revisión se deciden en el servicio alojado. Conéctate a él e inténtalo de nuevo.';

  @override
  String get reviewNoCurrentScore => 'Todavía no hay nada oficial.';

  @override
  String get reviewNoLongerOpen =>
      'Esa solicitud de revisión ya no está abierta. La lista se ha actualizado.';

  @override
  String get reviewNowStale =>
      'La puntuación cambió entretanto. Cierra la solicitud para conservar la puntuación actual.';

  @override
  String get reviewProposedLabel => 'Puntuación propuesta';

  @override
  String get reviewPublicUpdatePending =>
      'La actualización pública falló y se reintentará; los resultados públicos pueden ir un poco por detrás.';

  @override
  String get reviewReject => 'Rechazar';

  @override
  String get reviewRejectTooltip =>
      'Mantener la puntuación actual e informar al piloto.';

  @override
  String get reviewRejected => 'Revisión rechazada. La puntuación se mantiene.';

  @override
  String reviewRequestedByHelper(String time) {
    return 'Solicitada por el ayudante del piloto · $time';
  }

  @override
  String reviewRequestedByPilot(String time) {
    return 'Solicitada por el piloto · $time';
  }

  @override
  String get reviewRetiredNote =>
      'Este piloto se ha retirado. La decisión sigue aplicándose a este vuelo.';

  @override
  String get reviewStaleNote =>
      'La puntuación cambió después de esta solicitud, por lo que ya no se puede aprobar ni rechazar. Cierra la solicitud para conservar la puntuación actual.';

  @override
  String get rolesBackToRoles => 'Volver a roles';

  @override
  String rolesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count roles',
      one: '1 rol',
    );
    return '$_temp0';
  }

  @override
  String get rolesCreate => 'Crear';

  @override
  String get rolesDelete => 'Eliminar';

  @override
  String rolesDeleteBody(String name) {
    return '$name se eliminará de tus roles. Los concursos no se ven afectados.';
  }

  @override
  String get rolesDeleteTitle => '¿Eliminar rol?';

  @override
  String rolesDeleteTooltip(String name) {
    return 'Eliminar $name';
  }

  @override
  String get rolesInUseExplanation =>
      'Un rol que tienen los participantes no se puede eliminar. Cambia primero a esos participantes a otro rol.';

  @override
  String get rolesInUseTooltip => 'En uso, no se puede eliminar';

  @override
  String get rolesLoadFailed => 'No se pudieron cargar los roles.';

  @override
  String get rolesLoading => 'Cargando roles';

  @override
  String get rolesNameError => 'Introduce un nombre para el rol.';

  @override
  String get rolesNameLabel => 'Nombre del rol';

  @override
  String get rolesNew => 'Nuevo rol';

  @override
  String get rolesNoScores => 'Sin puntuaciones';

  @override
  String get rolesNonFlier => 'No piloto';

  @override
  String get rolesOwner => 'Propietario';

  @override
  String get rolesOwnerSystem => 'Sistema';

  @override
  String get rolesOwnerYou => 'Tú';

  @override
  String get rolesPilot => 'Piloto';

  @override
  String get rolesPilotExplanation =>
      'El rol de Piloto es fijo. Cada participante comienza como piloto, y solo los pilotos vuelan y reciben puntuaciones, por lo que no se puede renombrar ni eliminar.';

  @override
  String get rolesReceivesScores => 'Recibe puntuaciones';

  @override
  String get rolesRename => 'Renombrar rol';

  @override
  String get rolesRenameButton => 'Renombrar';

  @override
  String get rolesScores => 'Puntuaciones';

  @override
  String get rolesSystemExplanation =>
      'Este es un rol de sistema compartido por todos los directores, por lo que no se puede renombrar ni eliminar.';

  @override
  String get rolesSystemRole => 'Rol de sistema';

  @override
  String get rolesTitle => 'Roles';

  @override
  String get rolesType => 'Tipo';

  @override
  String get rolesUsageEmpty => 'Aún no hay concursos que utilicen este rol.';

  @override
  String rolesUsageItem(String contest, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participantes',
      one: '1 participante',
    );
    return '$contest: $_temp0';
  }

  @override
  String rolesUsageLoadFailed(String error) {
    return 'No se pudo cargar el uso. $error';
  }

  @override
  String get rolesUsageTitle => 'Dónde se utiliza';

  @override
  String get rolesYourRole => 'Tu rol';

  @override
  String get roundTaskChangeButton => 'Cambiar tarea';

  @override
  String get roundTaskChangeNote =>
      'Un cambio se guarda de inmediato. Los grupos quedan como están.';

  @override
  String roundTaskChanged(int round, String task) {
    return 'La ronda $round ahora vuela $task';
  }

  @override
  String roundTaskChangedBody(String task) {
    return 'Los grupos no cambian. Las tarjetas de puntuación y las hojas impresas antes aún muestran $task para esta ronda.';
  }

  @override
  String roundTaskChangedMeanwhile(String task) {
    return 'Esta ronda se cambió a $task mientras elegías. Elige de nuevo si todavía quieres otra tarea.';
  }

  @override
  String get roundTaskChosenBody =>
      'Los grupos no cambian. Las tarjetas de puntuación y las hojas impresas antes no muestran ninguna tarea para esta ronda.';

  @override
  String get roundTaskClose => 'Cerrar';

  @override
  String get roundTaskCompleted =>
      'El concurso está completado, así que sus tareas no pueden cambiar.';

  @override
  String get roundTaskDismiss => 'Descartar';

  @override
  String roundTaskFixedBody(int round) {
    return 'La tarea puede cambiar de nuevo cuando se elimine cada puntuación de la ronda $round.';
  }

  @override
  String get roundTaskLocked =>
      'El concurso está bloqueado, así que sus tareas no pueden cambiar. Desbloquéalo en Configuración.';

  @override
  String get roundTaskMissingBody =>
      'Una ronda sin tarea no puede recibir puntuaciones. Elegir una deja los grupos como están.';

  @override
  String roundTaskMissingTitle(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Las rondas $rounds necesitan una tarea',
      one: 'La ronda $rounds necesita una tarea',
    );
    return '$_temp0';
  }

  @override
  String get roundTaskNeeded => 'Necesita una tarea';

  @override
  String roundTaskNotChanged(int round) {
    return 'La tarea de la ronda $round no se cambió';
  }

  @override
  String roundTaskOpen(int round, String task, String time) {
    return 'Tarea de la ronda $round: $task, $time. Mostrar detalles';
  }

  @override
  String roundTaskOpenFixed(int round, String task, String time) {
    return 'Tarea de la ronda $round: $task, $time. No se puede cambiar. Mostrar detalles';
  }

  @override
  String roundTaskOpenMissing(int round) {
    return 'La ronda $round necesita una tarea. Elegir una tarea';
  }

  @override
  String get roundTaskRefused =>
      'El concurso cambió desde que se abrió esta página, por ejemplo porque llegó una puntuación. La página ahora muestra la última versión.';

  @override
  String get scoreAcceptedAutomatically => 'Oficial · auto';

  @override
  String get scoreAdoptionWaiting => 'Marcar como oficial está en cola';

  @override
  String get scoreAttemptAnyOrder => 'en cualquier orden';

  @override
  String scoreAttemptCounts(String time) {
    return 'cuenta $time';
  }

  @override
  String scoreAttemptCredited(int number) {
    return 'Tiempo acreditado $number';
  }

  @override
  String get scoreAttemptFormat => 'm:ss.t';

  @override
  String get scoreAttemptFormatWhole => 'm:ss';

  @override
  String get scoreAttemptGap =>
      'Vacío antes de un intento posterior. Mueva los tiempos a la izquierda.';

  @override
  String scoreAttemptLabel(int number) {
    return 'Intento $number';
  }

  @override
  String scoreAttemptMatched(String target) {
    return 'Asignado a $target';
  }

  @override
  String scoreAttemptMatchedCounts(String target, String counted) {
    return 'Asignado a $target · cuenta $counted';
  }

  @override
  String scoreAttemptNotFlownAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count intentos',
      one: '$count intento',
    );
    return '¿No voló? Pulsar Intro de nuevo guarda $_temp0.';
  }

  @override
  String scoreAttemptReads(String time) {
    return 'Se lee $time';
  }

  @override
  String scoreAttemptReadsCounts(String time, String counted) {
    return 'Se lee $time, cuenta $counted';
  }

  @override
  String get scoreAttemptScoredZero => 'Puntuación cero';

  @override
  String get scoreAttemptSecondsTooHigh => 'Los segundos no pueden superar 59.';

  @override
  String get scoreAttemptSemEmpty => 'no voló';

  @override
  String get scoreAttemptSemZero => 'puntuación cero';

  @override
  String scoreAttemptSemantics(String attempt, String pilot, String state) {
    return '$attempt, $pilot, $state';
  }

  @override
  String scoreAttemptTarget(String time) {
    return 'objetivo $time';
  }

  @override
  String scoreAttemptTooLong(String time) {
    return 'Más del tiempo de trabajo de $time.';
  }

  @override
  String scoreAttemptTooLongWindow(String time) {
    return 'Más de $time, de la señal de lanzamiento al final de la ventana de aterrizaje.';
  }

  @override
  String scoreAttemptTooPrecise(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count decimales',
      one: '$count decimal',
    );
    return 'Como máximo $_temp0.';
  }

  @override
  String get scoreAttemptUnreadable =>
      'Escriba minutos y segundos, por ejemplo 158.2 para 1:58.2.';

  @override
  String get scoreAttemptWholeSeconds =>
      'Esta competición usa segundos enteros.';

  @override
  String get scoreAttemptZeroRefused =>
      'Poker no admite 0. Deje vacío un objetivo que no se cumplió.';

  @override
  String get scoreAttemptsEnterHint =>
      'Intro pasa al siguiente intento y guarda tras el último. En un intento vacío, Intro dos veces guarda los intentos hasta ahora.';

  @override
  String get scoreAttemptsEnterHintOne =>
      'Intro guarda y abre el siguiente piloto.';

  @override
  String scoreAttemptsEntered(int count, int total) {
    return '$count de $total intentos';
  }

  @override
  String get scoreAttemptsHeading => 'Intentos';

  @override
  String get scoreAttemptsHeadingNoTask => 'definido por la tarea';

  @override
  String scoreAttemptsTotalTooLong(String total, String limit) {
    return 'Los intentos suman $total, más del tiempo de trabajo de $limit. Revise la hoja.';
  }

  @override
  String scoreAttemptsZeroAll(String pilot) {
    return '¿Guardar una puntuación de 0 para $pilot? Todos los intentos son cero. Intro confirma.';
  }

  @override
  String scoreAttemptsZeroCredited(String pilot) {
    return '¿Guardar una puntuación de 0 para $pilot? No se ha introducido ningún tiempo acreditado. Intro confirma.';
  }

  @override
  String scoreAttemptsZeroNone(String pilot) {
    return '¿Guardar una puntuación de 0 para $pilot? No se ha introducido ningún intento. Intro confirma.';
  }

  @override
  String get scoreAutomaticLocked =>
      'Oficial (auto). Esta puntuación está bloqueada.';

  @override
  String get scoreAutomaticNote => 'Confírmelo para cerrarlo a revisión.';

  @override
  String scoreCheckClean(int count) {
    return 'Todos los $count pilotos introducidos, nada fuera de rango.';
  }

  @override
  String get scoreCheckClose => 'Cerrar';

  @override
  String scoreCheckCount(int count) {
    return 'Revisión: $count';
  }

  @override
  String scoreCheckFewerAttempts(int count, int total) {
    return '$count de $total intentos introducidos';
  }

  @override
  String scoreCheckFindings(int findings, int pilots, int checked) {
    return '$findings para revisar para $pilots de $checked pilotos.';
  }

  @override
  String get scoreCheckInformation => 'Información';

  @override
  String get scoreCheckInformationNote =>
      'La información nunca bloquea guardar, marcar como oficial ni bloquear.';

  @override
  String get scoreCheckNoCredited => 'Sin tiempo acreditado';

  @override
  String scoreCheckSummary(int resolve, int information) {
    return 'Comprobación de puntuación · $resolve por resolver, $information informativos';
  }

  @override
  String get scoreCheckZeroNoAttempts =>
      'Puntuación cero, sin intentos introducidos';

  @override
  String get scoreClearAttempts => 'Borrar intentos';

  @override
  String get scoreConfirm => 'Confirmar';

  @override
  String get scoreConfirmChanged =>
      'No confirmado: la puntuación ha cambiado desde que abrió esta fila. Compruebe los valores mostrados y confírmelo de nuevo.';

  @override
  String scoreConfirmQueued(String pilot) {
    return 'La confirmación para $pilot está en cola y se decidirá cuando este dispositivo se sincronice.';
  }

  @override
  String get scoreConfirmQueuedNote =>
      'La confirmación está en cola; el servicio lo decidirá cuando este dispositivo se sincronice.';

  @override
  String scoreConfirmRefused(String message) {
    return 'No confirmado: $message';
  }

  @override
  String get scoreConfirmReloadFailed =>
      'No confirmado: la puntuación ha cambiado y no se pudieron leer los valores más recientes. Actualice para verlos.';

  @override
  String scoreConfirmTooltip(String pilot) {
    return 'Confirmar la puntuación aceptada automáticamente de $pilot como decisión del director.';
  }

  @override
  String get scoreConfirmTryAgain =>
      'No se pudo confirmar. El servidor estaba ocupado o no se pudo conectar, por lo que la confirmación puede o no haberse registrado. Compruebe la fila e inténtelo de nuevo.';

  @override
  String get scoreConfirmWaiting => 'Confirmación en cola';

  @override
  String get scoreConfirmZero => 'Confirmar cero';

  @override
  String get scoreConfirming => 'Confirmando…';

  @override
  String get scoreConflictChip => 'Conflicto';

  @override
  String get scoreConflictTooltip =>
      'Un piloto o ayudante introdujo otra puntuación para este vuelo. La suya prevalece. Revísela en Conflictos de entradas.';

  @override
  String scoreCrumbRound(int round) {
    return 'Ronda $round';
  }

  @override
  String scoreCumulativePenalty(int count) {
    return '$count total';
  }

  @override
  String get scoreCumulativePenaltyTitle => 'Penalización acumulada';

  @override
  String get scoreDiscardAuditReason =>
      'Descartado por el director del concurso.';

  @override
  String scoreDiscardDone(String pilot) {
    return 'Puntuación descartada para $pilot.';
  }

  @override
  String get scoreDiscardFailed =>
      'No se pudo descartar la puntuación. Actualice e inténtelo de nuevo.';

  @override
  String get scoreDiscardMenu => 'Descartar puntuación';

  @override
  String scoreDiscardMessage(String pilot, int round, int group) {
    return '¿Borrar la puntuación de $pilot en la ronda $round, grupo $group? El vuelo se mostrará como sin puntuar.';
  }

  @override
  String get scoreDiscardOfficial =>
      'Esta puntuación ha sido marcada como oficial.';

  @override
  String scoreDiscardQueued(String pilot) {
    return 'Descarte solicitado para $pilot. La puntuación se borrará cuando el servicio del concurso lo acepte.';
  }

  @override
  String get scoreDiscardTitle => '¿Descartar puntuación?';

  @override
  String get scoreEnterHint =>
      'Enter avanza. Enter en la penalización guarda y abre al siguiente piloto.';

  @override
  String scoreEnteredAt(String time) {
    return 'Introducido $time';
  }

  @override
  String scoreEnteredBy(String name, String time) {
    return 'Introducido por $name · $time';
  }

  @override
  String get scoreFixToSave => 'Corregir para guardar';

  @override
  String get scoreFlagLateLanding => 'Aterrizaje tardío';

  @override
  String get scoreFlagLimiterInvalid => 'Limitador no válido';

  @override
  String get scoreFlagMotorRestart => 'Reinicio del motor';

  @override
  String get scoreFlagNoAltitude => 'Sin altitud';

  @override
  String get scoreFlagNoLandingBonus => 'Sin bonificación de aterrizaje';

  @override
  String get scoreFlagOutOfBounds => 'Fuera de límites';

  @override
  String get scoreFlagOverThirty => 'Más de 30 s tarde';

  @override
  String get scoreFlagOverflight => 'Sobrevuelo';

  @override
  String scoreFlightPenalty(int count) {
    return '$count vuelo';
  }

  @override
  String get scoreFlightPenaltyTitle => 'Penalización de vuelo';

  @override
  String get scoreGroupLabel => 'Puntuación del grupo';

  @override
  String get scoreHeightLabel => 'Altura de lanzamiento (m)';

  @override
  String scoreHighLaunch(int height) {
    return '$height m es un lanzamiento alto. ¿Es correcto? Aún puede guardar.';
  }

  @override
  String get scoreHistoryAuthorityAdmin => 'Administrador';

  @override
  String get scoreHistoryAuthorityDirector => 'Director';

  @override
  String get scoreHistoryAuthorityHelper => 'Asistente';

  @override
  String get scoreHistoryAuthorityParticipant => 'Participante';

  @override
  String get scoreHistoryAuthoritySystem => 'Sistema';

  @override
  String get scoreHistoryAutomatic => 'Sistema (automático)';

  @override
  String get scoreHistoryConfirmed => 'Confirmado por el director';

  @override
  String get scoreHistoryCurrent => 'Actual';

  @override
  String get scoreHistoryDirector => 'Director';

  @override
  String get scoreHistoryDiscarded => 'Descartado';

  @override
  String scoreHistoryDiscardedBy(String actor, String time) {
    return 'Descartado por $actor · $time';
  }

  @override
  String get scoreHistoryEmpty => 'Aún no se han introducido puntuaciones.';

  @override
  String get scoreHistoryGroupTitle => 'Historial del grupo';

  @override
  String scoreHistoryMadeOfficialBy(String who) {
    return 'Hecho oficial por $who';
  }

  @override
  String get scoreHistoryMenu => 'Historial de puntuaciones';

  @override
  String get scoreHistoryNotAdopted => 'No adoptado';

  @override
  String get scoreHistoryPending => 'Esperando decisión';

  @override
  String scoreHistoryReason(String reason) {
    return 'Motivo: $reason';
  }

  @override
  String get scoreHistoryReplaced => 'Reemplazado';

  @override
  String scoreHistoryRevision(int revision) {
    return 'Revisión $revision';
  }

  @override
  String get scoreHistorySubmission => 'Envío';

  @override
  String scoreHistorySubmittedBy(String who) {
    return 'Enviado por $who';
  }

  @override
  String scoreHistoryTimesZone(String zone) {
    return 'Las horas están en la zona horaria del concurso ($zone).';
  }

  @override
  String scoreHistoryTitle(String pilot) {
    return 'Historial de puntuaciones · $pilot';
  }

  @override
  String get scoreIncomplete => 'Incompleto';

  @override
  String get scoreIndicatorsLabel => 'Indicadores';

  @override
  String scoreLandingBad(String value, String hint) {
    return '$value no está en la tabla de aterrizaje. Use $hint';
  }

  @override
  String scoreLandingBand(String display, int points) {
    return '$display · $points';
  }

  @override
  String get scoreLandingFollows =>
      'Sigue el campo de Aterrizaje · escriba puntos de la tabla, ↑↓ para avanzar';

  @override
  String get scoreLandingHeading => 'Aterrizaje';

  @override
  String get scoreLandingLabel => 'Aterrizaje (pts)';

  @override
  String get scoreLandingLate => '0 · tardío';

  @override
  String get scoreLandingNoBonus => '0 · sin bonificación';

  @override
  String get scoreLandingOffNoBonus =>
      'Sin bonificación de aterrizaje: no se introduce ningún aterrizaje';

  @override
  String scoreLandingSelected(String display, int points) {
    return '$display · $points pts';
  }

  @override
  String scoreLandingTypeHint(String hint) {
    return 'Escriba puntos de la tabla: $hint';
  }

  @override
  String get scoreLateLanding => 'Aterrizaje tardío';

  @override
  String get scoreLateLandingNote =>
      'No se otorga la bonificación de aterrizaje.';

  @override
  String get scoreLimiterInvalid => 'Limitador de lanzamiento no válido';

  @override
  String get scoreLimiterInvalidNote =>
      'Los ajustes del registrador no eran los exigidos. Puntúa 0.';

  @override
  String get scoreLoadFailed => 'No se pudieron cargar las puntuaciones.';

  @override
  String get scoreLoading => 'Cargando las puntuaciones';

  @override
  String scoreLockAlready(String lock) {
    String _temp0 = intl.Intl.selectLogic(lock, {
      'lock': 'Ya está bloqueado.',
      'other': 'Ya está desbloqueado.',
    });
    return '$_temp0 No cambia nada.';
  }

  @override
  String scoreLockBodyGroup(int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: 'Bloquea las $scores puntuaciones de este grupo.',
      one: 'Bloquea la 1 puntuación de este grupo.',
    );
    return '$_temp0 Hasta que se desbloquee, nadie puede introducirlas, corregirlas, moverlas ni revisarlas.';
  }

  @override
  String scoreLockBodyRound(int groups, int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups grupos',
      one: '1 grupo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores puntuaciones',
      one: '1 puntuación',
    );
    return 'Bloquea $_temp0 y $_temp1 de esta ronda. Hasta que se desbloquee, nadie puede introducirlos, corregirlos, moverlos ni revisarlos.';
  }

  @override
  String scoreLockBodyScore(int round, String group) {
    return 'Hasta que se desbloquee, nadie puede introducir, corregir, mover ni revisar esta puntuación en la ronda $round, grupo $group.';
  }

  @override
  String get scoreLockClose => 'Cerrar';

  @override
  String get scoreLockConfirm => 'Bloquear';

  @override
  String get scoreLockCoverageChanged =>
      'Lo que abarca ha cambiado mientras el diálogo estaba abierto. Las cifras de arriba están actualizadas; compruébalas y confirma de nuevo.';

  @override
  String get scoreLockDoneGroup => 'Grupo bloqueada.';

  @override
  String get scoreLockDoneRound => 'Ronda bloqueada.';

  @override
  String get scoreLockDoneScore => 'Puntuación bloqueada.';

  @override
  String get scoreLockFailed => 'No se pudo cambiar el bloqueo.';

  @override
  String get scoreLockFollowUpFailed =>
      'Desbloqueado, pero no se pudieron actualizar los resultados. Inténtalo de nuevo para terminar.';

  @override
  String get scoreLockMenuGroup => 'Bloquear grupo';

  @override
  String get scoreLockMenuRound => 'Bloquear ronda';

  @override
  String get scoreLockMenuScore => 'Bloquear puntuación';

  @override
  String get scoreLockNoteAdmin =>
      'Administración bloqueada: desbloquéala primero';

  @override
  String get scoreLockNoteHelp => 'Solo los directores pueden ver esta nota.';

  @override
  String get scoreLockNoteLabel => 'Nota (opcional)';

  @override
  String get scoreLockNoteUnsavedRow =>
      'Guarda o descarta primero los cambios de esta fila';

  @override
  String get scoreLockNoteUnsavedRows =>
      'Guarda o descarta primero las filas sin guardar';

  @override
  String get scoreLockRetry => 'Intentar de nuevo';

  @override
  String get scoreLockStale =>
      'Esto cambió mientras el diálogo estaba abierto. La página muestra ahora lo guardado; inténtalo de nuevo.';

  @override
  String scoreLockTitleGroup(String group, int round) {
    return '¿Bloquear el grupo $group de la ronda $round?';
  }

  @override
  String scoreLockTitleRound(int round) {
    return '¿Bloquear la ronda $round?';
  }

  @override
  String scoreLockTitleScore(String pilot) {
    return '¿Bloquear la puntuación de $pilot?';
  }

  @override
  String get scoreLockToolbarHint =>
      'Bloquea este grupo para que nada en él pueda cambiar.';

  @override
  String get scoreLockedLater =>
      'Corregir puntuación bloqueada · Versión posterior';

  @override
  String scoreLockedScoresChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count puntuaciones bloqueadas',
      one: '1 puntuación bloqueada',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas han cambiado desde que las abrió.',
      one: '1 fila ha cambiado desde que la abrió.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas marcadas como oficiales.',
      one: '1 fila marcada como oficial.',
    );
    return '$_temp0';
  }

  @override
  String get scoreMarkAllNoneValid =>
      'Ninguna fila está lista para marcarse como oficial. Guarde o revierta las filas editadas, espere a que se complete una guardado en curso o abra una revisión primero.';

  @override
  String get scoreMarkAllNothing => 'Nada se ha marcado como oficial.';

  @override
  String get scoreMarkAllOfficial =>
      'Marcar todas las filas válidas como oficiales';

  @override
  String scoreMarkAllQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas están esperando a sincronizar.',
      one: '1 fila está esperando a sincronizar.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllRefused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas fueron rechazadas.',
      one: '1 fila fue rechazada.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllRetry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas no se han marcado; inténtelas de nuevo.',
      one: '1 fila no se ha marcado; inténtela de nuevo.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipClosed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas bloqueadas se excluyen.',
      one: '1 fila bloqueada se excluye.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipEdited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas con ediciones no guardadas se excluyen.',
      one: '1 fila con ediciones no guardadas se excluye.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipRetired(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilotos retirados se excluyen.',
      one: '1 piloto retirado se excluye.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas con una revisión abierta se excluyen.',
      one: '1 fila con una revisión abierta se excluye.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas que ya están esperando a sincronizar se excluyen.',
      one: '1 fila que ya está esperando a sincronizar se excluye.',
    );
    return '$_temp0';
  }

  @override
  String get scoreMarkOfficial => 'Marcar como oficial';

  @override
  String get scoreMarkOfficialChanged =>
      'No se ha marcado como oficial: la entrada del piloto o la puntuación ha cambiado desde que abrió esta fila. Compruebe los valores mostrados y márquela como oficial de nuevo.';

  @override
  String get scoreMarkOfficialClosed =>
      'La entrada está cerrada para esta fila.';

  @override
  String get scoreMarkOfficialEdited =>
      'Guarde o revierta sus ediciones primero.';

  @override
  String scoreMarkOfficialFailed(String message) {
    return 'No se ha marcado como oficial. $message';
  }

  @override
  String get scoreMarkOfficialMarking => 'Marcando…';

  @override
  String scoreMarkOfficialQueued(String pilot) {
    return 'Marcar como oficial para $pilot está en cola y se revisará cuando este dispositivo se sincronice.';
  }

  @override
  String get scoreMarkOfficialRefresh => 'Actualizar';

  @override
  String scoreMarkOfficialRefused(String message) {
    return 'No se ha marcado como oficial: $message';
  }

  @override
  String get scoreMarkOfficialRefusedNoReason =>
      'No se ha marcado como oficial: el servidor lo rechazó.';

  @override
  String get scoreMarkOfficialReloadFailed =>
      'No se ha marcado como oficial: la entrada del piloto o la puntuación ha cambiado y no se pudieron leer los valores más recientes. Actualice para verlos.';

  @override
  String get scoreMarkOfficialRetry => 'Reintentar';

  @override
  String scoreMarkOfficialTooltip(String pilot) {
    return 'Aceptar la entrada de $pilot como la puntuación oficial.';
  }

  @override
  String get scoreMarkOfficialTryAgain =>
      'No se ha marcado como oficial. El servidor está ocupado o no se pudo conectar. No se ha cambiado nada; inténtelo de nuevo.';

  @override
  String get scoreMarkOfficialWaiting =>
      'En cola; el servicio lo decidirá cuando este dispositivo se sincronice.';

  @override
  String scoreMoreTooltip(String pilot) {
    return 'Más para $pilot';
  }

  @override
  String get scoreMotorRestart => 'Reinicio del motor';

  @override
  String get scoreMotorRestartNonDroppable =>
      'Puntúa 0, y el cero no se puede descartar.';

  @override
  String get scoreMotorRestartZero => 'Puntúa 0.';

  @override
  String get scoreNoAltitude => 'Sin altitud registrada';

  @override
  String get scoreNoAltitudeNote => 'Puntúa 0.';

  @override
  String get scoreNoApiClient => 'No hay cliente de API disponible.';

  @override
  String get scoreNoAttempts => 'Puntuación cero, sin intentos';

  @override
  String get scoreNoLandingBonus => 'Sin bonificación de aterrizaje';

  @override
  String get scoreNoLandingBonusNote =>
      'El reglamento no da bonificación a este aterrizaje. El tiempo de vuelo cuenta.';

  @override
  String get scoreNoLandingTable => 'Sin tabla de aterrizaje';

  @override
  String get scoreNoLandingTableBand =>
      'El concurso no tiene tabla de aterrizaje. Elija una en la página de Configuración.';

  @override
  String get scoreNoMatrixBody =>
      'Dibuje la matriz primero. Entonces se podrán introducir puntuaciones aquí.';

  @override
  String get scoreNoMatrixTitle => 'Este concurso aún no tiene matriz.';

  @override
  String get scoreNoPilotsBody =>
      'Todos los pilotos asignados aquí están ausentes o retirados.';

  @override
  String get scoreNoPilotsTitle => 'No hay pilotos en este grupo.';

  @override
  String get scoreNoTaskAction => 'Elegir una tarea en la página de la Matriz';

  @override
  String get scoreNoTaskBody =>
      'La tarea decide qué intentos se introducen y cómo puntúan, así que esta ronda aún no puede recibir puntuaciones. Los pilotos se listan abajo, cerrados para la entrada.';

  @override
  String scoreNoTaskRow(int round) {
    return 'Cerrado para la entrada hasta que la ronda $round tenga una tarea';
  }

  @override
  String scoreNoTaskTitle(int round) {
    return 'La ronda $round no tiene tarea';
  }

  @override
  String get scoreNoTeam => 'Sin equipo';

  @override
  String scoreNotCountedSemantic(String score) {
    return '$score, no cuenta para la ronda';
  }

  @override
  String get scoreNotSavedNote => 'no guardado';

  @override
  String get scoreOffLateLanding =>
      'Desactivado mientras «Aterrizaje tardío» está activo';

  @override
  String get scoreOffLimiterInvalid =>
      'Desactivado mientras «Limitador de lanzamiento no válido» está activo';

  @override
  String get scoreOffOverThirty =>
      'Desactivado mientras «Más de 30 segundos tarde» está activo';

  @override
  String get scoreOpenForEntry => 'Abierto para entrada';

  @override
  String get scoreOpenMatrix => 'Abrir la matriz';

  @override
  String get scoreOutOfBounds => 'Fuera de límites';

  @override
  String get scoreOutOfBoundsNote =>
      'Aterrizó a más de 75 m del marcador. Puntúa 0.';

  @override
  String get scoreOutOfBoundsZoneNote =>
      'Aterrizó fuera de la zona de aterrizaje fijada por el director del concurso. Puntúa 0.';

  @override
  String get scoreOverThirty => 'Más de 30 segundos tarde';

  @override
  String get scoreOverThirtyNote =>
      'Aterrizó más de 30 segundos después del final del tiempo de trabajo. Puntúa 0.';

  @override
  String get scoreOverflight => 'Sobrevuelo > 1 min';

  @override
  String get scoreOverflightHint =>
      'El tiempo supera el tiempo objetivo en más de un minuto. Si el vuelo se pasó tanto, márquelo como sobrevuelo, que puntúa 0.';

  @override
  String get scoreOverflightNote =>
      'Más de un minuto después del tiempo objetivo. Puntúa 0.';

  @override
  String get scorePenaltiesLabel => 'Penalizaciones';

  @override
  String scorePenaltyCumulativeApplied(String count) {
    return 'Aplicado: $count puntos del total del concurso.';
  }

  @override
  String get scorePenaltyCumulativeContestTotal => 'total del concurso';

  @override
  String get scorePenaltyCumulativeHelp1 => 'Deducido del ';

  @override
  String get scorePenaltyCumulativeHelp2 => '. ';

  @override
  String get scorePenaltyCumulativeHelp3 =>
      ', y sigue contando si este vuelo se repite.';

  @override
  String get scorePenaltyCumulativeInvalid =>
      'Un número entero de puntos, 0 o más.';

  @override
  String get scorePenaltyCumulativeNeverDropped => 'Nunca descartado';

  @override
  String get scorePenaltyCumulativeNone => 'Sin penalización acumulada.';

  @override
  String get scorePenaltyCumulativeOnly =>
      'Se deduce de la puntuación final. Se mantiene si se descarta esta ronda. Esta disciplina no tiene penalización de vuelo.';

  @override
  String get scorePenaltyCumulativeRemoved =>
      'Eliminado. La eliminación se registra como una corrección oficial.';

  @override
  String get scorePenaltyFlightDropped => 'Descartado';

  @override
  String get scorePenaltyFlightHelp1 => 'Deducido de ';

  @override
  String get scorePenaltyFlightHelp2 => ' (nunca por debajo de 0). ';

  @override
  String get scorePenaltyFlightHelp3 => ' si esta ronda se descarta.';

  @override
  String get scorePenaltyFlightThisFlight => 'este vuelo';

  @override
  String get scorePenaltyGuidance => 'Guía de penalizaciones (solo referencia)';

  @override
  String get scorePenaltyGuideLastLaunch =>
      'Aterrizaje posterior a la ventana del último lanzamiento de la Tarea C';

  @override
  String get scorePenaltyGuideNote =>
      'Solo cuenta la penalización de seguridad más alta para un intento. Tocar el suelo en una zona de seguridad no es un cero: el intento conserva su tiempo.';

  @override
  String get scorePenaltyGuideObject =>
      'El modelo toca un objeto o el suelo dentro de una zona de seguridad';

  @override
  String get scorePenaltyGuideOutside =>
      'Un modelo en vuelo toca a una persona, distinta de su piloto, fuera de una zona de seguridad';

  @override
  String get scorePenaltyGuidePerson =>
      'Un modelo en vuelo toca a una persona dentro de una zona de seguridad';

  @override
  String get scorePenaltyGuideRetrieve =>
      'Lanzar fuera del campo mientras se recoge un modelo';

  @override
  String get scorePenaltyGuideTime =>
      'Volar fuera del tiempo de ensayo, del tiempo de trabajo o de la ventana de aterrizaje';

  @override
  String get scorePenaltyNone => 'Ninguna';

  @override
  String get scorePenaltyRemoveBody =>
      'La eliminación es una corrección oficial de la puntuación. Introduzca el motivo para registrarlo.';

  @override
  String get scorePenaltyRemoveButton => 'Eliminar penalización';

  @override
  String get scorePenaltyRemoveReason => 'Motivo de la corrección';

  @override
  String scorePenaltyRemoveTitleMany(int count) {
    return '¿Eliminar las penalizaciones de $count?';
  }

  @override
  String scorePenaltyRemoveTitleOne(String pilot) {
    return '¿Eliminar la penalización de $pilot?';
  }

  @override
  String get scorePenaltyRemoved => 'Eliminado';

  @override
  String get scorePickerCanChange => 'la tarea aún puede cambiar';

  @override
  String get scorePickerGoTo => 'Ir a…';

  @override
  String get scorePickerNoTask => 'Sin tarea';

  @override
  String get scorePickerNoTaskNote =>
      'Sin tarea definida: no puede recibir puntuaciones';

  @override
  String get scorePilotEntryChip => 'Entrada de piloto';

  @override
  String get scorePilotEntryTooltip => 'Introducido por un piloto o asistente.';

  @override
  String scorePilotNo(int number) {
    return 'N.º $number';
  }

  @override
  String scorePointsNote(String points) {
    return '$points pts';
  }

  @override
  String get scorePreviewTooltip =>
      'Vista previa. Se guardará al guardar la fila.';

  @override
  String scoreRawFrom(String sum) {
    return 'de $sum';
  }

  @override
  String get scoreRawLabel => 'Puntuación bruta';

  @override
  String get scoreReFlightDetailsMenu => 'Detalles del re-vuelo';

  @override
  String get scoreReFlightGranted => 'Re-vuelo concedido al piloto';

  @override
  String scoreReenterForTask(String task) {
    return 'Vuelva a introducirlo para la Tarea $task';
  }

  @override
  String get scoreRefresh => 'Actualizar';

  @override
  String scoreReinstateBody(String pilot, int round) {
    return '$pilot volverá a volar desde la ronda $round en adelante. Sus vuelos sin puntuar volverán a contar como faltantes.';
  }

  @override
  String get scoreReinstateButton => 'Reinstaurar piloto';

  @override
  String scoreReinstateMenu(int round) {
    return 'Reinstaurar piloto (retirado de la ronda $round)';
  }

  @override
  String scoreReinstateTitle(String pilot) {
    return '¿Reinstaurar a $pilot?';
  }

  @override
  String scoreReinstated(String pilot) {
    return '$pilot reinstaurado.';
  }

  @override
  String scoreRetireAnyway(int round) {
    return 'Retirar igualmente desde la ronda $round';
  }

  @override
  String scoreRetireBody(String pilot, int round) {
    return '$pilot se retira desde la ronda $round en adelante. Sus vuelos sin puntuar desde entonces no faltan y la entrada de puntuaciones está cerrada para ellos.';
  }

  @override
  String get scoreRetireButton => 'Retirar piloto';

  @override
  String scoreRetireChoiceHeading(int round) {
    return 'Retirar desde la ronda $round:';
  }

  @override
  String scoreRetireInstead(int round) {
    return 'Retirar desde la ronda $round en su lugar';
  }

  @override
  String scoreRetireKeptScores(int count, int round) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count puntuaciones ya introducidas desde la ronda $round en adelante se conservan y siguen contando.',
      one:
          '1 puntuación ya introducida desde la ronda $round en adelante se conserva y sigue contando.',
    );
    return '$_temp0';
  }

  @override
  String get scoreRetireMenu => 'Retirar piloto desde esta ronda en adelante';

  @override
  String get scoreRetireNoChanges => 'No hay cambios en el número de rondas.';

  @override
  String scoreRetireStranded(String pilot, int round) {
    return '$pilot ya tiene entradas desde la ronda $round, así que se retiraría antes de ellas:';
  }

  @override
  String scoreRetireStrandedEntry(int round, int group, String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'waiting': 'esperando su decisión',
      'other': 'oficial',
    });
    return 'Ronda $round, grupo $group: $_temp0';
  }

  @override
  String scoreRetireStrandedHint(int round) {
    return 'Retirar desde la ronda $round conserva todas las entradas de rondas que el piloto voló.';
  }

  @override
  String scoreRetireTitle(String pilot) {
    return '¿Retirar a $pilot?';
  }

  @override
  String scoreRetiredFromRound(String pilot, int round) {
    return '$pilot retirado de la ronda $round.';
  }

  @override
  String scoreRetiredNote(int round) {
    return 'Retirado de la ronda $round';
  }

  @override
  String get scoreRevert => 'Revertir';

  @override
  String get scoreReviewChip => 'Revisión';

  @override
  String get scoreReviewChipLocked => 'Revisión · bloqueada';

  @override
  String get scoreRoundInProgress => 'Ronda en curso';

  @override
  String get scoreRoundNotFlown => 'Ronda no volada';

  @override
  String get scoreRoundScored => 'Ronda puntuada';

  @override
  String scoreRowNotCounted(String pilot) {
    return '$pilot: este vuelo no cuenta para la ronda';
  }

  @override
  String scoreSaveAllZeroBody(int count, String pilots) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Estas $count filas se guardarán como ceros: $pilots.',
      one: 'Esta fila se guardará como cero: $pilots.',
    );
    return '$_temp0';
  }

  @override
  String get scoreSaveAllZeroCancel => 'Volver';

  @override
  String get scoreSaveAllZeroConfirm => 'Confirmar y guardar';

  @override
  String get scoreSaveAllZeroTitle => 'Confirmar puntuaciones en cero';

  @override
  String get scoreSaveKeepMine => 'Conservar la mía';

  @override
  String get scoreSaveNeedsZeroConfirm =>
      'Confirme el cero anterior para habilitar Guardar fila.';

  @override
  String scoreSaveNotSaved(String message) {
    return 'No guardado. $message Sus valores se conservan.';
  }

  @override
  String get scoreSaveNothingEntered => 'nada introducido';

  @override
  String get scoreSaveRefresh => 'Actualizar';

  @override
  String scoreSaveRefused(String reason) {
    return 'Rechazado: $reason. Sus valores se conservan.';
  }

  @override
  String get scoreSaveRefusedNoReason => 'la entrada no fue aceptada';

  @override
  String get scoreSaveRetry => 'Reintentar';

  @override
  String get scoreSaveRow => 'Guardar fila';

  @override
  String scoreSaveStaleText(String mine, String newer) {
    return 'Esta fila ha cambiado desde que la abrió. La suya: $mine. La más reciente: $newer.';
  }

  @override
  String get scoreSaveTakeNewer => 'Tomar el más reciente';

  @override
  String scoreSavedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'filas',
      one: 'fila',
    );
    return 'Guardadas $count $_temp0.';
  }

  @override
  String get scoreSaving => 'Guardando…';

  @override
  String scoreSavingRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guardando $count filas…',
      one: 'Guardando 1 fila…',
    );
    return '$_temp0';
  }

  @override
  String get scoreSemAcceptedAuto => 'aceptado automáticamente';

  @override
  String get scoreSemLocked => 'bloqueado';

  @override
  String get scoreSemNotEntered => 'no introducido';

  @override
  String get scoreSemOfficial => 'oficial';

  @override
  String get scoreSemRetired => 'retirado';

  @override
  String get scoreSemSubmitted => 'enviado por un participante';

  @override
  String get scoreSemUnsaved => 'cambios no guardados';

  @override
  String get scoreStaleAnyOrder =>
      'Los tiempos se comparan de mayor a menor, porque esta tarea los admite en cualquier orden.';

  @override
  String get scoreStaleAttempt => 'Intento';

  @override
  String scoreStaleDiffers(String value) {
    return '$value · diferente';
  }

  @override
  String get scoreStaleKeep => 'Conservar los míos y guardar';

  @override
  String get scoreStalePenalty => 'Penalización acumulativa';

  @override
  String get scoreStaleTake => 'Usar los intentos guardados';

  @override
  String get scoreStaleTheirs => 'Guardado en el otro dispositivo';

  @override
  String scoreStaleTime(int number) {
    return 'Tiempo $number';
  }

  @override
  String get scoreStaleTitle =>
      'Esta fila se guardó en otro dispositivo mientras escribía.';

  @override
  String get scoreStaleYours => 'Suyos (no guardado)';

  @override
  String get scoreStatusLocked => 'Bloqueado';

  @override
  String get scoreStatusNotEntered => 'No introducido';

  @override
  String get scoreStatusOfficial => 'Oficial';

  @override
  String get scoreStatusRetired => 'Retirado';

  @override
  String get scoreStatusSubmitted => 'Enviado';

  @override
  String get scoreStatusUnsaved => 'No guardado';

  @override
  String get scoreSumAttempt => 'Intento';

  @override
  String get scoreSumCounts => 'Cuenta';

  @override
  String scoreSumLimited(String time, int count) {
    return 'Limitado al tiempo de trabajo menos 1 s por cada intento puntuado: $time − $count s';
  }

  @override
  String scoreSumMatched(String time) {
    return '$time (asignado)';
  }

  @override
  String get scoreSumMost => 'Máximo';

  @override
  String get scoreSumNotFlown => 'No voló';

  @override
  String scoreSumPoints(String points) {
    return '$points puntos';
  }

  @override
  String get scoreSumRaw => 'Puntuación bruta';

  @override
  String scoreSumTarget(String time) {
    return '$time (objetivo)';
  }

  @override
  String get scoreSumTitlePreview =>
      'Cómo se calcula la puntuación · vista previa, no guardado';

  @override
  String get scoreSumTitleSaved => 'Cómo se calcula la puntuación · guardado';

  @override
  String get scoreSumTotal => 'Total contado';

  @override
  String get scoreSumTyped => 'Tal como se escribió';

  @override
  String get scoreSumZero => '0 (puntuación cero)';

  @override
  String get scoreTaskChange => 'Cambiar la tarea en la página de la Matriz';

  @override
  String scoreTaskChanged(int round, String now, String was) {
    return 'La tarea de la ronda $round cambió en otro dispositivo: ahora es la Tarea $now (antes era la Tarea $was).';
  }

  @override
  String get scoreTaskChangedCleared =>
      'Estos tiempos sin guardar se escribieron para la tarea anterior y se borraron. Introdúzcalos de nuevo a partir de las hojas:';

  @override
  String scoreTaskChangedEnter(String pilot) {
    return 'Introducir los tiempos de $pilot';
  }

  @override
  String scoreTaskChangedFromNone(int round, String now) {
    return 'La ronda $round ahora tiene una tarea: Tarea $now.';
  }

  @override
  String scoreTaskChangedRow(String pilot, String times) {
    return '$pilot: $times';
  }

  @override
  String scoreTaskChangedToNone(int round, String was) {
    return 'La tarea de la ronda $round se eliminó en otro dispositivo (antes era la Tarea $was). No puede recibir puntuaciones hasta que se elija una tarea.';
  }

  @override
  String scoreTaskEnterAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Introduzca los $count intentos, en el orden volado',
      one: 'Introduzca el intento',
    );
    return '$_temp0';
  }

  @override
  String scoreTaskEnterLast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Introduzca los últimos $count intentos, en el orden volado',
      one: 'Introduzca el último intento',
    );
    return '$_temp0';
  }

  @override
  String scoreTaskEnterLongest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Introduzca los $count intentos más largos, en cualquier orden',
      one: 'Introduzca el intento más largo',
    );
    return '$_temp0';
  }

  @override
  String get scoreTaskEnterOnly => 'Introduzca el único intento';

  @override
  String get scoreTaskEnterTargets =>
      'Introduzca un tiempo acreditado por cada objetivo cumplido';

  @override
  String scoreTaskEyebrow(int round, String task) {
    return 'Tarea de la ronda $round · Tarea $task';
  }

  @override
  String get scoreTaskFixed => 'Fijo: esta ronda tiene puntuaciones';

  @override
  String get scoreTaskLongest => 'Tiempo máximo aceptado';

  @override
  String get scoreTaskMost => 'Máximo por intento';

  @override
  String scoreTaskMostRising(String first, String last) {
    return '$first hasta $last';
  }

  @override
  String get scoreTaskMostTarget => 'El objetivo';

  @override
  String get scoreTaskPokerHint =>
      'Escriba el tiempo acreditado: el objetivo que el piloto llamó y cumplió, no el tiempo volado. Para una llamada de «fin del tiempo de trabajo», escriba el tiempo volado hasta el final. Un objetivo que no se cumplió se deja vacío; no se admite 0.';

  @override
  String get scoreTaskTotal => 'Total';

  @override
  String scoreTaskTotalLimit(String time) {
    return 'como máximo $time − 1 s por intento puntuado';
  }

  @override
  String get scoreTaskTotalNone => 'sin límite';

  @override
  String get scoreTaskWorking => 'Tiempo de trabajo';

  @override
  String get scoreTaskWorkingNone =>
      'Ninguno · cada lanzamiento tiene su propia ventana';

  @override
  String get scoreTimeLabel => 'Tiempo volado (m:ss)';

  @override
  String get scoreToolbarFirstGroup => 'Primer grupo';

  @override
  String get scoreToolbarFirstRound => 'Primera ronda';

  @override
  String scoreToolbarGroupChoice(String letter) {
    return 'Grupo $letter';
  }

  @override
  String get scoreToolbarGroupHistory => 'Historial del grupo';

  @override
  String scoreToolbarGroupTitle(String letter, int count) {
    return 'Grupo $letter de $count';
  }

  @override
  String scoreToolbarGroups(int count) {
    return '$count grupos';
  }

  @override
  String get scoreToolbarLastGroup => 'Último grupo';

  @override
  String get scoreToolbarLastRound => 'Última ronda';

  @override
  String get scoreToolbarLock => 'Bloquear…';

  @override
  String get scoreToolbarLockHint =>
      'El bloqueo aún no está disponible en esta versión.';

  @override
  String get scoreToolbarMoreTooltip => 'Más acciones del grupo';

  @override
  String get scoreToolbarNextGroup => 'Siguiente grupo';

  @override
  String get scoreToolbarNextRound => 'Siguiente ronda';

  @override
  String scoreToolbarPilots(int count) {
    return '$count pilotos';
  }

  @override
  String get scoreToolbarPrevGroup => 'Grupo anterior';

  @override
  String get scoreToolbarPrevRound => 'Ronda anterior';

  @override
  String scoreToolbarRoundChoice(int ordinal) {
    return 'Ronda $ordinal';
  }

  @override
  String scoreToolbarRoundTitle(int current, int total) {
    return 'Ronda $current de $total';
  }

  @override
  String get scoreToolbarSave => 'Guardar';

  @override
  String scoreToolbarSaveRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'filas',
      one: 'fila',
    );
    return 'Guardar $count $_temp0';
  }

  @override
  String get scoreToolbarScoreCheck => 'Revisión de puntuaciones';

  @override
  String get scoreToolbarShowFocusOrder => 'Mostrar orden del teclado';

  @override
  String get scoreTurnOnNoAltitude => 'Activar Sin altitud registrada';

  @override
  String get scoreTurnOnOverflight => 'Activar «Sobrevuelo > 1 min»';

  @override
  String scoreUnlockBodyGroup(int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other:
          'Quita el bloqueo propio de este grupo sobre sus $scores puntuaciones.',
      one: 'Quita el bloqueo propio de este grupo sobre su 1 puntuación.',
    );
    return '$_temp0 Las puntuaciones bloqueadas por separado siguen bloqueadas, y la entrada sigue dependiendo de la ronda y del concurso.';
  }

  @override
  String scoreUnlockBodyRound(int groups, int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups grupos',
      one: '1 grupo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores puntuaciones',
      one: '1 puntuación',
    );
    return 'Quita el bloqueo de esta ronda sobre $_temp0 y $_temp1. Los grupos y las puntuaciones bloqueados por separado siguen bloqueados, y la entrada sigue dependiendo del concurso.';
  }

  @override
  String scoreUnlockBodyScore(int round, String group) {
    return 'Quita el bloqueo propio de esta puntuación en la ronda $round, grupo $group. La entrada también depende del grupo, la ronda y el concurso: si alguno está bloqueado o el concurso está completado, la entrada sigue cerrada.';
  }

  @override
  String get scoreUnlockConfirm => 'Desbloquear';

  @override
  String get scoreUnlockDoneGroup => 'Grupo desbloqueada.';

  @override
  String get scoreUnlockDoneRound => 'Ronda desbloqueada.';

  @override
  String get scoreUnlockDoneScore => 'Puntuación desbloqueada.';

  @override
  String get scoreUnlockMenuGroup => 'Desbloquear grupo';

  @override
  String get scoreUnlockMenuRound => 'Desbloquear ronda';

  @override
  String get scoreUnlockMenuScore => 'Desbloquear puntuación';

  @override
  String scoreUnlockTitleGroup(String group, int round) {
    return '¿Desbloquear el grupo $group de la ronda $round?';
  }

  @override
  String scoreUnlockTitleRound(int round) {
    return '¿Desbloquear la ronda $round?';
  }

  @override
  String scoreUnlockTitleScore(String pilot) {
    return '¿Desbloquear la puntuación de $pilot?';
  }

  @override
  String get scoreUnsavedActionClose => 'cerrar la aplicación';

  @override
  String get scoreUnsavedActionLeave => 'abandonar este grupo';

  @override
  String scoreUnsavedBody(int count, String action) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count filas tienen puntuaciones que no se han guardado. ¿Deseas guardarlas antes de $action?',
      one:
          '1 fila tiene puntuaciones que no se han guardado. ¿Deseas guardarlas antes de $action?',
    );
    return '$_temp0';
  }

  @override
  String get scoreUnsavedCloseTitle => '¿Cerrar RC Soar Score?';

  @override
  String get scoreUnsavedDiscard => 'Descartar';

  @override
  String scoreUnsavedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas no guardadas',
      one: '1 fila no guardada',
    );
    return '$_temp0';
  }

  @override
  String get scoreUnsavedStay => 'Quedarse';

  @override
  String get scoreUnsavedTitle => 'Puntuaciones no guardadas';

  @override
  String get scoreZeroConfirmed =>
      'Cero confirmado. Guarde la fila para registrarlo.';

  @override
  String get scoreZeroHeight =>
      '0 m no es una altura de lanzamiento. Al guardarlo como Sin altitud registrada puntúa 0.';

  @override
  String get scoreZeroLimiterInvalid =>
      'Puntúa 0: limitador de lanzamiento no válido';

  @override
  String get scoreZeroOverThirty => 'Puntúa 0: más de 30 segundos tarde';

  @override
  String get scoreZeroStatusConfirmed => 'Puntuación 0 · confirmado';

  @override
  String get scoreZeroStatusCredited => 'Puntuación 0 · sin tiempo acreditado';

  @override
  String get scoreZeroWhy => 'Al guardar puntúa 0 para este piloto.';

  @override
  String get scoreZeroWhyBlank =>
      'No se ha introducido nada. Al guardar se registra Sin vuelo, un cero.';

  @override
  String get scoreZeroWhyLandingNoTime =>
      'El aterrizaje puntúa 0 sin un tiempo de vuelo. Introduce el tiempo o confirma el cero.';

  @override
  String get scoreZeroWhyLateNoTime =>
      'El aterrizaje tardío puntúa 0 sin un tiempo de vuelo. Introduce el tiempo o confirma el cero.';

  @override
  String get scoreZeroWhyNoBonusNoTime =>
      '«Sin bonificación de aterrizaje» puntúa 0 sin un tiempo de vuelo. Introduce el tiempo o confirma el cero.';

  @override
  String get scoresBecomeOfficialEndOfGroup => 'Al final del grupo de vuelo';

  @override
  String get scoresBecomeOfficialEndOfGroupHelp =>
      'Cuando se hayan enviado todas las puntuaciones de un grupo de vuelo, el concurso las aceptará.';

  @override
  String get scoresBecomeOfficialEndOfRound => 'Al final de la ronda';

  @override
  String get scoresBecomeOfficialEndOfRoundHelp =>
      'Cuando se hayan enviado todas las puntuaciones de una ronda, el concurso las aceptará. Esta es la opción predeterminada para un nuevo concurso.';

  @override
  String get scoresBecomeOfficialHelp =>
      'Las puntuaciones enviadas son provisionales hasta que se vuelven oficiales. Esto no cambia cuando se publican los resultados.';

  @override
  String get scoresBecomeOfficialLabel =>
      'Las puntuaciones se vuelven oficiales';

  @override
  String get scoresBecomeOfficialManual => 'Manualmente';

  @override
  String get scoresBecomeOfficialManualHelp =>
      'Solo usted hace oficiales las puntuaciones, un piloto o un grupo a la vez.';

  @override
  String scoringEnteredOfficialCount(int entered, int total, int official) {
    return '$entered de $total introducidas · $official oficiales';
  }

  @override
  String get searchAlready => 'Ya está en esta competición';

  @override
  String get searchClear => 'Borrar búsqueda';

  @override
  String get searchDirectoryFailed =>
      'No se pudo buscar en el directorio. Inténtalo de nuevo.';

  @override
  String searchDirectoryId(String id) {
    return 'ID $id';
  }

  @override
  String get searchDirectoryLookup =>
      'Buscar en el directorio por correo electrónico exacto, número FAI o identificación nacional';

  @override
  String searchDirectoryNone(String text) {
    return 'Nadie listado coincide exactamente con “$text”.';
  }

  @override
  String get searchDirectoryOffline =>
      'El directorio solo se puede buscar en línea';

  @override
  String get searchDirectoryRateLimited =>
      'Demasiadas búsquedas en el directorio ahora mismo. Espera unos minutos e inténtalo de nuevo.';

  @override
  String searchDirectoryResults(String text) {
    return 'Resultados del directorio para “$text”';
  }

  @override
  String searchDirectorySharedId(String id) {
    return 'Comparte el ID $id con otro piloto';
  }

  @override
  String searchEmailPrefix(String status) {
    return 'Correo: $status';
  }

  @override
  String get searchHeaderProfiles => 'Añadir desde perfiles guardados';

  @override
  String get searchHeaderRemote => 'Añadir desde el directorio y tus perfiles';

  @override
  String get searchHint =>
      'Introduce un nombre o correo electrónico para buscar o filtrar';

  @override
  String get searchLoading => 'Cargando personas…';

  @override
  String get searchNoClub => 'Sin club';

  @override
  String get searchOffline => 'Sin conexión: buscando solo en tus perfiles';

  @override
  String get searchOnline =>
      'En línea: también encuentra pilotos listados por correo electrónico exacto, número FAI o identificación nacional';

  @override
  String get searchProfiles => 'Buscando en tus perfiles de participantes';

  @override
  String get searchRemote => 'Directorio';

  @override
  String get searchYourProfiles => 'Tus perfiles';

  @override
  String get sheetClubHelp =>
      'Desactivado por defecto. Oculto: su ancho se asigna a las celdas de escritura.';

  @override
  String sheetColumnsContinue(int across, int more) {
    String _temp0 = intl.Intl.pluralLogic(
      more,
      locale: localeName,
      other: 'páginas más',
      one: 'página más',
    );
    return 'Las columnas necesitan más de $across mm a lo largo de esta página: continúan en $more $_temp0 para las mismas filas.';
  }

  @override
  String get sheetContinued => ' (Continuado)';

  @override
  String get sheetIncludeRetiredHelp =>
      'Los pilotos retirados permanecen en cada ronda, marcados con (R).';

  @override
  String get sheetPrefillOff =>
      'Imprime las puntuaciones ya introducidas, para que la hoja pueda verificarse contra ellas.';

  @override
  String get sheetPrefillOn =>
      'Imprime las puntuaciones ya introducidas. * marca valores que aún no son oficiales.';

  @override
  String sheetRetiredLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pilotos están',
      one: 'piloto está',
    );
    return '$count $_temp0 excluido(s) de las rondas después de su retiro.';
  }

  @override
  String sheetTableBlank(String label) {
    return '$label. Las celdas de puntuación están en blanco para que los oficiales las rellenen.';
  }

  @override
  String sheetTablePrefilled(String label) {
    return '$label. Las puntuaciones ya introducidas se imprimen en las celdas de puntuación; las demás celdas de puntuación están en blanco para que los oficiales las rellenen.';
  }

  @override
  String sheetTargetTime(String time) {
    return 'Tiempo objetivo $time';
  }

  @override
  String get sheetValidated => 'Validado';

  @override
  String get sheetValidatedHelp =>
      'Un espacio en blanco para las iniciales o notas de los oficiales.';

  @override
  String sheetWorkingTime(String time) {
    return 'Tiempo de trabajo $time';
  }

  @override
  String sheetWritingCells(int writing, int across) {
    return 'Celdas de escritura $writing mm de $across mm a lo largo de la página';
  }

  @override
  String get shellAccountMenu => 'Menú de cuenta';

  @override
  String get shellAccountSettingsAndSignIn =>
      'Configuración e inicio de sesión';

  @override
  String shellAccountTooltip(String name) {
    return 'Cuenta: $name';
  }

  @override
  String get shellAddParticipant => 'Añadir participante';

  @override
  String get shellAdminLocked => 'Bloqueado';

  @override
  String get shellAdminUnlocked => 'Desbloqueado';

  @override
  String get shellCollapseNav => 'Contraer navegación';

  @override
  String get shellContestFallback => 'Competición';

  @override
  String get shellCrumbEdit => 'Editar';

  @override
  String get shellCrumbNew => 'Nuevo';

  @override
  String get shellCrumbNewContest => 'Nueva competición';

  @override
  String get shellCrumbReFlight => 'Re-vuelo';

  @override
  String get shellExpandNav => 'Expandir navegación';

  @override
  String get shellNavAccountSync => 'Sincronización de cuenta';

  @override
  String get shellNavActivity => 'Actividad';

  @override
  String get shellNavConfiguration => 'Configuración';

  @override
  String get shellNavContests => 'Competiciones';

  @override
  String get shellNavLandings => 'Aterrizajes';

  @override
  String get shellNavMatrix => 'Matriz';

  @override
  String get shellNavParticipants => 'Participantes';

  @override
  String get shellNavPublication => 'Publicación';

  @override
  String get shellNavReports => 'Informes';

  @override
  String get shellNavRoles => 'Roles';

  @override
  String get shellNavScoring => 'Puntuación';

  @override
  String get shellNavSettings => 'Configuración';

  @override
  String get shellNavSync => 'Sincronizar';

  @override
  String get shellNavWorkspace => 'Espacio de trabajo';

  @override
  String get shellNewLanding => 'Nuevo aterrizaje';

  @override
  String get shellNewRole => 'Nuevo rol';

  @override
  String get shellNotBuiltDetail =>
      'Esta página aún no se ha creado. Vuelva a comprobarlo pronto.';

  @override
  String get shellRoundFinished => 'Finalizado';

  @override
  String shellRoundGroupValue(int round, int total, String group) {
    return '$round de $total, grupo $group';
  }

  @override
  String get shellRoundLabel => 'Ronda';

  @override
  String get shellRoundNotStarted => 'No iniciado';

  @override
  String shellRoundSemantics(String label, String value) {
    return '$label: $value. Ir a puntuación';
  }

  @override
  String shellRoundValue(int round, int total) {
    return '$round de $total';
  }

  @override
  String get shellScoringClosed => 'Cerrado';

  @override
  String get shellScoringOpen => 'Abierto';

  @override
  String get shellSignIn => 'Iniciar sesión';

  @override
  String get shellSignOut => 'Cerrar sesión';

  @override
  String get shellSignedIn => 'Sesión iniciada';

  @override
  String get shellStatusAdministration => 'Administración';

  @override
  String get shellStatusLifecycle => 'Estado';

  @override
  String get shellStatusPanelLabel => 'Estado de la competición';

  @override
  String get shellStatusScoring => 'Puntuación de participantes';

  @override
  String shellStatusSemantics(String label, String value, String target) {
    String _temp0 = intl.Intl.selectLogic(target, {
      'lifecycle': 'Ir al control de estado',
      'scoring': 'Ir al control de puntuación de participantes',
      'administration': 'Ir al control de administración',
      'other': 'Ir al control',
    });
    return '$label: $value. $_temp0';
  }

  @override
  String get standingsClaimantSemantic =>
      'puntuación como solicitante de un re-vuelo';

  @override
  String get standingsColClass => 'Clase';

  @override
  String get standingsColLineSemantic => 'Línea';

  @override
  String get standingsColNo => 'N.º';

  @override
  String get standingsColNoSemantic => 'Número de piloto';

  @override
  String get standingsColPct => 'Pct';

  @override
  String get standingsColPctSemantic => 'Porcentaje del ganador';

  @override
  String get standingsColPenalty => 'Penalización';

  @override
  String get standingsColPilot => 'Piloto';

  @override
  String get standingsColRank => 'Puesto';

  @override
  String get standingsColRaw => 'Bruta';

  @override
  String get standingsColRawSemantic => 'Puntuación bruta';

  @override
  String get standingsColTeam => 'Equipo';

  @override
  String get standingsColTotal => 'Total';

  @override
  String standingsContinuePage(String text, int page) {
    return '$text continúa en la página $page';
  }

  @override
  String standingsContinuesPage(String text, int page) {
    return '$text continúa en la página $page';
  }

  @override
  String get standingsDetail => 'Detalle';

  @override
  String get standingsDetailHeight => 'Altura';

  @override
  String get standingsDetailLanding => 'Aterrizaje';

  @override
  String get standingsDetailTime => 'Tiempo';

  @override
  String standingsDroppedLabel(String score) {
    return 'Ronda descartada, $score';
  }

  @override
  String get standingsFilter => 'Filtro';

  @override
  String get standingsFlightDetails => 'Detalles del vuelo';

  @override
  String get standingsFlightDetailsF3J =>
      'Añade el tiempo de vuelo y los puntos de aterrizaje bajo cada puntuación de ronda.';

  @override
  String get standingsFlightDetailsF5J =>
      'Añade el tiempo de vuelo, los puntos de aterrizaje y la altura de lanzamiento bajo cada puntuación de ronda.';

  @override
  String get standingsFromRound => 'Desde la ronda';

  @override
  String get standingsImprovedSemantic => 'mejorada porque el re-vuelo contó';

  @override
  String standingsIndicator(int start, int end, String rounds) {
    return 'Pilotos $start a $end · $rounds';
  }

  @override
  String get standingsIndicatorPenalty => ' + Penalización';

  @override
  String get standingsKeyClaimant =>
      '† = puntuación como solicitante de un re-vuelo';

  @override
  String get standingsKeyDropped => '* = ronda descartada (sombreada)';

  @override
  String get standingsKeyFlightDetails =>
      'Detalles del vuelo: tiempo m:ss, puntos de aterrizaje; — = no registrado';

  @override
  String get standingsKeyFlightDetailsHeight =>
      'Detalles del vuelo: tiempo m:ss, puntos de aterrizaje, altura de lanzamiento; — = no registrado';

  @override
  String get standingsKeyHeading => 'Leyenda';

  @override
  String get standingsKeyImproved =>
      '‡ = puntuación mejorada porque el re-vuelo contó';

  @override
  String get standingsKeyNoScore => '— = sin puntuación';

  @override
  String standingsKeyPartial(int round, String partial) {
    return 'R$round parcial: $partial';
  }

  @override
  String get standingsKeyPct => 'Pct = total como % del ganador';

  @override
  String get standingsKeyPenalty =>
      'Penalización: deducida del total, no descartada';

  @override
  String get standingsKeyRaw => 'Bruta = total más rondas descartadas';

  @override
  String get standingsKeyRetired =>
      'R = retirado: cuenta como 0, no se espera vuelo';

  @override
  String get standingsKeyRoundsNone => 'Sin rondas';

  @override
  String get standingsKeyRoundsPenalty => 'Penalización';

  @override
  String standingsKeyRoundsRange(int from, int to) {
    return 'Rondas $from a $to';
  }

  @override
  String get standingsKeyTied => 'Los pilotos empatados comparten puesto';

  @override
  String get standingsNoRounds => 'Aún no se pueden mostrar rondas.';

  @override
  String get standingsNoScore => 'sin puntuación';

  @override
  String get standingsOptions => 'Opciones';

  @override
  String get standingsPenaltySub => 'Deducido del total; no descartado';

  @override
  String get standingsPercentage => 'Porcentaje del total';

  @override
  String get standingsPercentageHelp =>
      'Cada total como porcentaje del ganador';

  @override
  String get standingsPilotClass => 'Clase de piloto';

  @override
  String get standingsPilotNumber => 'Número de piloto';

  @override
  String standingsProvHelpFull(int full) {
    return 'Solo las rondas totalmente puntuadas (de 1 a $full) son oficiales.';
  }

  @override
  String get standingsProvHelpNoFull =>
      'Aún no hay ninguna ronda totalmente puntuada.';

  @override
  String get standingsProvHelpNone =>
      'Muestra las rondas hasta la última con alguna puntuación.';

  @override
  String standingsProvHelpPartial(int partial) {
    return 'La ronda $partial está parcialmente puntuada. Muestra las rondas hasta la última con alguna puntuación.';
  }

  @override
  String get standingsProvisional => 'Provisional';

  @override
  String standingsRangeText(int to) {
    return 'El puesto y el total son la clasificación hasta la ronda $to. Solo se enumeran las rondas con puntuación.';
  }

  @override
  String standingsRankCell(int place) {
    return 'Puesto $place';
  }

  @override
  String get standingsRaw => 'Puntuación bruta';

  @override
  String get standingsRawHelp =>
      'Total más las rondas descartadas. No es la puntuación de cada ronda.';

  @override
  String get standingsRetiredSemantic => 'retirado, cuenta como 0';

  @override
  String get standingsReviewChip => 'Revisión';

  @override
  String get standingsReviewChipSemantic => 'Solo pantalla. Revisión abierta.';

  @override
  String standingsRoundColumn(int round) {
    return 'R$round';
  }

  @override
  String standingsRoundColumnPartial(int round) {
    return 'R$round parcial';
  }

  @override
  String standingsRoundLabel(int round) {
    return 'Ronda $round';
  }

  @override
  String standingsRoundLabelPartial(int round) {
    return 'Ronda $round (parcialmente puntuada)';
  }

  @override
  String standingsRoundSemantic(int round) {
    return 'Ronda $round';
  }

  @override
  String get standingsScoreCell => 'Puntuación';

  @override
  String standingsStatusMoreRounds(int count) {
    return 'Faltan puntuaciones en $count rondas más';
  }

  @override
  String get standingsStatusNotFinal =>
      'algunas puntuaciones aún no son definitivas.';

  @override
  String get standingsStatusOpenScoring => 'Abrir Puntuación';

  @override
  String standingsStatusProvisionalHint(int round) {
    return ' Desactiva Provisional para imprimir las rondas 1 a $round como Oficiales.';
  }

  @override
  String standingsStatusReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pilotos tienen',
      one: 'piloto tiene',
    );
    return '$count $_temp0 una puntuación en revisión';
  }

  @override
  String standingsStatusRoundMissing(int round, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'puntuaciones',
      one: 'puntuación',
    );
    return 'la ronda $round tiene $count $_temp0 faltantes';
  }

  @override
  String get standingsStatusStale =>
      'estos resultados se calcularon antes del último cambio en las puntuaciones, la configuración o la matriz.';

  @override
  String standingsTableSemantics(int page) {
    return 'Resultados generales, página $page';
  }

  @override
  String get standingsTeam => 'Equipo';

  @override
  String get standingsToRound => 'Hasta la ronda';

  @override
  String get startupInitializing => 'Inicializando el sistema...';

  @override
  String get startupSplashDescription =>
      'Toma efecto la próxima vez que se inicie la aplicación.';

  @override
  String get startupSplashHeading => 'Pantalla de inicio';

  @override
  String get startupSplashSaveFailed =>
      'No se pudo guardar la configuración. Permanece como estaba.';

  @override
  String get startupSplashSwitch => 'Mostrar pantalla de inicio';

  @override
  String get startupStarting => 'Iniciando...';

  @override
  String get startupUpdating => 'Actualizando el sistema...';

  @override
  String get storageDetailClose => 'Aceptar';

  @override
  String storageDetailError(String error) {
    return 'Error: $error';
  }

  @override
  String storageDetailLastObserved(String time) {
    return 'Última observación: $time';
  }

  @override
  String get storageDetailNote =>
      'Aquí es donde este dispositivo guarda los concursos y puntuaciones. Si no está disponible, no se pueden guardar los cambios.';

  @override
  String storageDetailStatus(String status) {
    return 'Estado: $status';
  }

  @override
  String get storageIndicatorName => 'Almacenamiento local';

  @override
  String storageIndicatorTooltip(String name, String status) {
    return '$name: $status';
  }

  @override
  String get storageNeverObserved => 'Nunca';

  @override
  String get storageRetry => 'Reintentar ahora';

  @override
  String get storageStatusAvailable => 'Disponible';

  @override
  String get storageStatusChecking => 'Comprobando';

  @override
  String get storageStatusUnavailable => 'No disponible';

  @override
  String get submissionConflictAcknowledge => 'Confirmar';

  @override
  String get submissionConflictAcknowledgeTooltip =>
      'Marcar como revisado. La entrada se conserva en el registro.';

  @override
  String submissionConflictTheirs(String name, String time, String values) {
    return 'Introducido por $name · $time: $values';
  }

  @override
  String submissionConflictTheirsUnknown(String time, String values) {
    return 'Entrada de piloto o ayudante · $time: $values';
  }

  @override
  String submissionConflictWhere(String pilot, int round, String group) {
    return '$pilot · Ronda $round, grupo $group';
  }

  @override
  String submissionConflictYours(String values) {
    return 'Su puntuación: $values';
  }

  @override
  String get submissionConflictsIntro =>
      'Un piloto o ayudante introdujo para estos vuelos una puntuación distinta de la suya. La suya prevalece. Confirme cada una cuando la haya revisado; se conserva en el registro.';

  @override
  String get submissionConflictsLoadFailed =>
      'No se pudieron leer los conflictos de entradas.';

  @override
  String submissionConflictsTitle(int count) {
    return 'Conflictos de entradas ($count)';
  }

  @override
  String get syncBack => 'Atrás';

  @override
  String get syncChecking => 'Comprobando…';

  @override
  String get syncConflictsLoading => 'Cargando…';

  @override
  String get syncConflictsNone => 'Ninguno. Nada espera su decisión.';

  @override
  String get syncConflictsToDecide => 'Conflictos por decidir';

  @override
  String get syncDecideLater => 'Decidir más tarde';

  @override
  String syncDecisionFailed(String problem) {
    return 'Decisión enviada. La sincronización posterior falló ($problem), por lo que esta pantalla se actualizará después de la próxima sincronización exitosa.';
  }

  @override
  String get syncDecisionSaved => 'Decisión guardada.';

  @override
  String get syncEdit => 'Editar';

  @override
  String get syncKeepAccepted => 'Mantener valor aceptado';

  @override
  String get syncKeepEdited => 'Mantener valor editado';

  @override
  String get syncLastSynced => 'Última sincronización';

  @override
  String get syncLocalOnlyText =>
      'Este concurso es solo local. No tiene copia de seguridad remota y no se sincroniza hasta que se vincule a una cuenta.';

  @override
  String get syncNotSyncedYet => 'Aún no sincronizado';

  @override
  String get syncNow => 'Sincronizar ahora';

  @override
  String get syncRefusedByService => 'Rechazado por el servicio';

  @override
  String get syncRefusedDismiss => 'Descartar';

  @override
  String get syncRefusedDismissAll => 'Descartar todo';

  @override
  String syncRefusedDismissedAt(String time) {
    return 'Descartado $time';
  }

  @override
  String syncRefusedDismissedTitle(int count) {
    return 'Descartados ($count)';
  }

  @override
  String get syncRefusedFinalExplain =>
      'El servicio nunca las aceptará. No cuentan como que requieren su atención.';

  @override
  String get syncRefusedFinalHeading => 'No se puede corregir';

  @override
  String get syncRefusedFinalRow => 'Rechazados, sin solución';

  @override
  String get syncRefusedLoading => 'Cargando…';

  @override
  String get syncRefusedNone =>
      'Ninguno. El servicio aceptó todos los cambios a los que ha respondido.';

  @override
  String get syncRefusedReplaced =>
      'Sustituido por un cambio posterior aceptado';

  @override
  String get syncRefusedScorePromotion => 'Marcar como oficial';

  @override
  String get syncRefusedTitle => 'Cambios que el servicio rechazó';

  @override
  String syncResolveTitle(String entityType) {
    return 'Resolver conflicto de $entityType';
  }

  @override
  String get syncReview => 'Revisar';

  @override
  String syncSemanticsLabel(String status) {
    return 'Sincronización: $status';
  }

  @override
  String get syncStatusChecking => 'Comprobando…';

  @override
  String get syncStatusConflicts => 'Conflictos de sincronización';

  @override
  String get syncStatusFailed => 'Error de sincronización';

  @override
  String get syncStatusLocalOnly => 'Solo local';

  @override
  String get syncStatusNotSynced => 'Aún no sincronizado';

  @override
  String get syncStatusPending => 'Cambios pendientes';

  @override
  String get syncStatusRefused => 'Cambios rechazados';

  @override
  String get syncStatusSuccessful => 'Sincronización exitosa';

  @override
  String get syncStatusSyncing => 'Sincronizando…';

  @override
  String get syncSyncing => 'Sincronizando…';

  @override
  String get syncTitle => 'Sincronización';

  @override
  String get syncTooltipAction => 'Haga clic para sincronizar ahora';

  @override
  String syncTooltipAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios requieren su atención',
      one: '1 cambio requiere su atención',
    );
    return '$_temp0';
  }

  @override
  String syncTooltipLastSynced(String time) {
    return 'Última sincronización $time';
  }

  @override
  String get syncTooltipLocalOnly =>
      'Este dato solo está en este dispositivo y no tiene copia de seguridad.';

  @override
  String syncTooltipPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios esperando para ser enviados',
      one: '1 cambio esperando para ser enviado',
    );
    return '$_temp0';
  }

  @override
  String syncTooltipRefusedFinal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios rechazados no se pueden corregir',
      one: '1 cambio rechazado no se puede corregir',
    );
    return '$_temp0';
  }

  @override
  String get syncUnrecoverableWarning =>
      'Los cambios realizados después de la última sincronización exitosa no se pueden recuperar si se pierde esta instalación.';

  @override
  String get syncUseCompeting => 'Usar cambio en conflicto';

  @override
  String get syncWaitingForNewerService => 'Esperando un servicio más nuevo';

  @override
  String get syncWaitingToSend => 'Esperando para ser enviado';

  @override
  String get syncWindowsOnly =>
      'La sincronización solo se usa en la aplicación de Windows.';

  @override
  String get taskChange => 'Cambiar';

  @override
  String taskChangeLabel(int round) {
    return 'Cambiar la tarea de la ronda $round';
  }

  @override
  String get taskChoose => 'Elegir tarea';

  @override
  String taskChooseLabel(int round) {
    return 'Elegir tarea para la ronda $round';
  }

  @override
  String taskEach(String time) {
    return '$time cada uno';
  }

  @override
  String get taskFixed => 'Fija: esta ronda tiene puntuaciones';

  @override
  String get taskFlyOffWarning =>
      'Las reglas de F3K definen la Tarea M para los desempates. Aun así, puedes usarla.';

  @override
  String get taskForFlyOffs => 'Para desempates';

  @override
  String taskHideDescription(int round) {
    return 'Ocultar la descripción de la tarea de la ronda $round';
  }

  @override
  String taskLaunches(String launches) {
    return '$launches lanzamientos';
  }

  @override
  String taskListAnd(String first, String last) {
    return '$first y $last';
  }

  @override
  String taskListBefore(int round, String task) {
    return 'Antes de estas, la ronda $round vuela $task';
  }

  @override
  String get taskListComplete => 'Cada ronda tiene una tarea';

  @override
  String get taskListEmptyHint =>
      'Elige una tarea para cada ronda o deja que «Sugerir tareas» las complete al azar. En cualquier caso, después puedes cambiar cualquier ronda.';

  @override
  String taskListFixedCount(int count) {
    return '$count fijas';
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
      other: 'Tareas de las rondas $first a $last',
      one: 'Tarea de la ronda $first',
    );
    return '$_temp0';
  }

  @override
  String get taskListRangeComplete => 'Cada ronda de aquí tiene una tarea';

  @override
  String taskListStatus(int done, int rounds, int missing) {
    return '$done de $rounds rondas tienen tarea · pendientes: $missing';
  }

  @override
  String taskListTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tareas · $count rondas',
      one: 'Tareas · 1 ronda',
    );
    return '$_temp0';
  }

  @override
  String get taskMissing => 'Sin tarea aún';

  @override
  String taskMissingError(int round) {
    return 'Elige una tarea para la ronda $round';
  }

  @override
  String taskPickerIntro(int round) {
    return 'Cada grupo de la ronda $round vuela esta tarea. Elegirla no cambia quién vuela con quién.';
  }

  @override
  String taskPickerTitle(int round) {
    return 'Tarea para la ronda $round';
  }

  @override
  String taskReplaceBody(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Las rondas $rounds recibirán nuevas tareas aleatorias.',
      one: 'La ronda $rounds recibirá una nueva tarea aleatoria.',
    );
    return '$_temp0';
  }

  @override
  String get taskReplaceCancel => 'Conservar mis tareas';

  @override
  String get taskReplaceConfirm => 'Reemplazar tareas';

  @override
  String taskReplaceKeepsFixed(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Las rondas $rounds tienen puntuaciones y conservan sus tareas.',
      one: 'La ronda $rounds tiene puntuaciones y conserva su tarea.',
    );
    return '$_temp0';
  }

  @override
  String taskReplaceKeepsFlyOff(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Las rondas $rounds conservan la Tarea M.',
      one: 'La ronda $rounds conserva la Tarea M.',
    );
    return '$_temp0';
  }

  @override
  String taskReplaceTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Reemplazar $count tareas?',
      one: '¿Reemplazar 1 tarea?',
    );
    return '$_temp0';
  }

  @override
  String taskRound(int round) {
    return 'Ronda $round';
  }

  @override
  String taskSameAs(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Misma tarea que las rondas contiguas $rounds',
      one: 'Misma tarea que la ronda contigua $rounds',
    );
    return '$_temp0';
  }

  @override
  String taskShowDescription(int round) {
    return 'Mostrar la descripción de la tarea de la ronda $round';
  }

  @override
  String get taskSuggest => 'Sugerir tareas';

  @override
  String get taskSuggestAgain => 'Sugerir de nuevo';

  @override
  String taskSuggested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas sugeridas. Puedes cambiar cualquier ronda.',
      one: '1 tarea sugerida. Puedes cambiar cualquier ronda.',
    );
    return '$_temp0';
  }

  @override
  String taskTooFewDifferent(int count, int rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Solo $count tareas diferentes en $rounds rondas',
      one: 'Solo 1 tarea en $rounds rondas',
    );
    return '$_temp0';
  }

  @override
  String get taskTooFewDifferentBody =>
      'Las reglas de F3K piden al menos cinco tareas diferentes en una competición preliminar. Puedes continuar, por ejemplo, en una competición de club.';

  @override
  String get taskTooFewRounds => 'Menos de 5 rondas';

  @override
  String get taskTooFewRoundsBody =>
      'Una competición preliminar de F3K debería tener 5 rondas o más. Un desempate puede tener menos. Aun así, puedes continuar.';

  @override
  String taskUpTo(String time) {
    return 'hasta $time';
  }

  @override
  String get taskUse => 'Usar esta tarea';

  @override
  String taskUsedIn(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usada en las rondas $rounds',
      one: 'Usada en la ronda $rounds',
    );
    return '$_temp0';
  }

  @override
  String get taskVariant => 'Variante';

  @override
  String taskWorkingTime(String time) {
    return 'Tiempo de trabajo $time';
  }

  @override
  String get teamCaseIgnored =>
      ' · equipo existente, sin distinguir mayúsculas';

  @override
  String get teamClearSubtitle =>
      'Borrar el nombre. El piloto sigue sin asignar.';

  @override
  String teamCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participantes',
      one: '1 participante',
    );
    return '$_temp0';
  }

  @override
  String teamCreate(String name) {
    return 'Crear equipo “$name”';
  }

  @override
  String get teamNew => 'Nuevo equipo';

  @override
  String get teamUnassigned => 'Sin asignar';

  @override
  String get textSizeDefault => 'Predeterminado';

  @override
  String get textSizeDescription =>
      'Haz que el texto sea más grande en este dispositivo. Esto se guarda para tu cuenta y no se comparte con otros dispositivos. La configuración de tamaño de texto propia de tu dispositivo sigue aplicándose encima.';

  @override
  String get textSizeExtraLarge => 'Extra grande';

  @override
  String get textSizeHeading => 'Tamaño del texto';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizePreview => 'Ejemplo: Ronda 3, Grupo B, Piloto 12';

  @override
  String get textSizeSaveFailed =>
      'No se pudo guardar el tamaño del texto. Se aplicará hasta que cierres la aplicación.';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeSaveFailed =>
      'No se pudo guardar el tema. Se aplicará hasta que cierres la aplicación.';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get timeZoneDescription =>
      'Las horas que se muestran en la aplicación, como cuándo se guardó o sincronizó algo por última vez, usan esta zona horaria. Las horas que ven los pilotos siempre usan la zona horaria propia del concurso. Esto sigue tu cuenta.';

  @override
  String get timeZoneDeviceButton => 'Usar la zona horaria de este dispositivo';

  @override
  String get timeZoneFollowsDevice => 'Siguiendo a este dispositivo.';

  @override
  String get timeZoneHeading => 'Zona horaria';

  @override
  String get timeZoneSaveFailed =>
      'No se pudo guardar la zona horaria. Se aplicará hasta que cierres la aplicación.';

  @override
  String unsyncedWarningBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios han',
      one: '1 cambio ha',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'no se pueden',
      one: 'no se puede',
    );
    return '$_temp0 no sido enviados al servicio. Si continúa, $_temp1 recuperar.';
  }

  @override
  String get unsyncedWarningCancel => 'Cancelar';

  @override
  String get unsyncedWarningContinue => 'Continuar de todos modos';

  @override
  String get unsyncedWarningTitle => 'Los cambios no se han sincronizado';

  @override
  String get viewerBackToContests => 'Volver a Competiciones';

  @override
  String get viewerBackToReports => 'Volver a Informes';

  @override
  String get viewerBuildingPages => 'Creando páginas…';

  @override
  String get viewerClearFilters => 'Restablecer filtros';

  @override
  String get viewerCloseReport => 'Cerrar informe';

  @override
  String get viewerCopyLink => 'Copiar enlace';

  @override
  String get viewerCrowdedLead => 'Aglomerado.';

  @override
  String get viewerDataLoadFailedLead =>
      'No se pudieron cargar las puntuaciones de estas rondas.';

  @override
  String get viewerDataLoadFailedText =>
      'La hoja sigue mostrando las últimas rondas que se cargaron.';

  @override
  String get viewerDataUnavailableBody =>
      'No se pudieron cargar desde este dispositivo ni desde el servidor. Tus filtros se mantienen.';

  @override
  String get viewerDataUnavailableTitle =>
      'No se pueden leer las puntuaciones de este informe';

  @override
  String get viewerDone => 'Hecho';

  @override
  String get viewerFilterOptions => 'Filtros y opciones';

  @override
  String get viewerFiltersButton => 'Filtros';

  @override
  String viewerFiltersSummary(String summary) {
    return 'Filtros · $summary';
  }

  @override
  String viewerGenerated(String time) {
    return 'Generado $time';
  }

  @override
  String get viewerHideScreenMarks =>
      'Ocultar marcas solo de pantalla y etiquetas de salto de página';

  @override
  String get viewerLoadingLabel => 'Cargando datos de la competición…';

  @override
  String get viewerNoPages => 'Sin páginas';

  @override
  String get viewerNotFoundBody =>
      'Puede haber sido eliminado, o el enlace apunta a una competición a la que ya no tienes acceso. No hay nada que imprimir.';

  @override
  String get viewerNotFoundTitle => 'No se puede encontrar esta competición';

  @override
  String get viewerNothingToPrint => 'Nada que imprimir';

  @override
  String get viewerNothingToShow => 'Nada que mostrar';

  @override
  String get viewerOfficialDefault =>
      'Todas las puntuaciones son oficiales, no hay revisiones abiertas y las clasificaciones están actualizadas. Las páginas impresas no llevan sello.';

  @override
  String get viewerOfficialLead => 'Oficial.';

  @override
  String get viewerOffline => 'Sin conexión.';

  @override
  String get viewerOfflineLocalOnly =>
      'Generado a partir de datos de este dispositivo.';

  @override
  String viewerOfflinePending(int count, String change) {
    return 'Generado a partir de los datos de este dispositivo. $count$change aún no sincronizados.';
  }

  @override
  String get viewerOpenSync => 'Abrir Sincronización';

  @override
  String get viewerOrientation => 'Orientación';

  @override
  String viewerOrientationDefault(String orientation) {
    return 'El valor predeterminado de este informe es $orientation.';
  }

  @override
  String get viewerOutdatedLead => 'Desactualizado.';

  @override
  String get viewerOutdatedText =>
      'Las puntuaciones, la matriz o la configuración cambiaron después de que se generara este informe. La hoja no ha cambiado.';

  @override
  String get viewerOverflowTooltip => 'Configuración de página y más';

  @override
  String viewerPageBreak(int page) {
    return 'Salto de página · Página $page';
  }

  @override
  String get viewerPageGroup => 'Página';

  @override
  String viewerPageIndicator(int page, int count) {
    return 'Página $page de $count';
  }

  @override
  String viewerPageOf(int page, int count) {
    return 'Página $page de $count';
  }

  @override
  String get viewerPageSetup => 'Configuración de página…';

  @override
  String viewerPageWindow(String title, String name) {
    return '$title — $name';
  }

  @override
  String get viewerPagesToPrint => 'Páginas a imprimir';

  @override
  String viewerPagesToPrintAll(int count, String word) {
    return 'Todas las $count$word. Escribe 1 o 2-4 para imprimir solo algunas.';
  }

  @override
  String viewerPagesToPrintHint(int count) {
    return 'Todas las $count';
  }

  @override
  String viewerPagesToPrintSome(int count, int total, String word) {
    return '$count de $total$word se imprimirán.';
  }

  @override
  String get viewerPanelSubtitle =>
      'Los cambios actualizan la hoja de inmediato.';

  @override
  String get viewerPanelSummarySeparator => ' · ';

  @override
  String get viewerPaper => 'Papel';

  @override
  String get viewerPdfUnavailableLead =>
      'Este navegador no puede imprimir ni guardar PDF.';

  @override
  String get viewerPdfUnavailableText =>
      'Copia el enlace y ábrelo en un navegador que pueda imprimir.';

  @override
  String get viewerPreliminaryDefault =>
      'Algunas puntuaciones no son definitivas.';

  @override
  String get viewerPreliminaryLead => 'Preliminar:';

  @override
  String get viewerPrint => 'Imprimir';

  @override
  String get viewerPrintAsShown =>
      'Las páginas blancas se imprimen exactamente como se muestran. Todo lo que las rodea es solo de pantalla.';

  @override
  String get viewerPrintAsShownCompact =>
      'Las páginas blancas se imprimen como se muestran';

  @override
  String get viewerPrintFailedLead => 'No se pudo imprimir.';

  @override
  String get viewerPrintFailedText =>
      'El sistema informó de un error de impresora. Tus filtros y opciones no han cambiado.';

  @override
  String get viewerPrintPreview => 'Vista previa de impresión';

  @override
  String get viewerPrintPreviewLegend =>
      'Vista previa de impresión: las páginas blancas son exactamente lo que se imprime.';

  @override
  String viewerPrintTitle(String title, String name) {
    return '$title – $name';
  }

  @override
  String get viewerPrintingUnavailableLead =>
      'La impresión no está disponible aquí.';

  @override
  String get viewerPrintingUnavailableText =>
      'Guarda como PDF e imprime o envía el archivo por correo electrónico desde otro dispositivo.';

  @override
  String get viewerRefresh => 'Actualizar';

  @override
  String get viewerReportPages => 'Páginas del informe';

  @override
  String get viewerReportWord => 'Informe';

  @override
  String get viewerResetFilters => 'Restablecer filtros y opciones';

  @override
  String viewerResultStampSemantics(String text) {
    return 'Resultado $text';
  }

  @override
  String get viewerSaveAsPdf => 'Guardar como PDF';

  @override
  String get viewerSetupPrintingUnavailable => 'Impresión no disponible';

  @override
  String viewerSetupSummary(String setup, int count, String word) {
    return '$setup · $count$word';
  }

  @override
  String viewerSheetPageLabel(String reportName, int page, int count) {
    return '$reportName, página $page de $count';
  }

  @override
  String get viewerShortcutPrint => 'Ctrl+P';

  @override
  String get viewerStampNotFinal => 'No definitivo · puntuaciones incompletas';

  @override
  String get viewerStatusOfficial => 'OFICIAL';

  @override
  String get viewerStatusPreliminary => 'PRELIMINAR';

  @override
  String get viewerTryAgain => 'Reintentar';

  @override
  String get viewerUnavailableBody =>
      'Las puntuaciones de este informe no se pudieron cargar desde este dispositivo ni desde el servidor. Tus filtros se mantienen.';

  @override
  String get viewerUnavailableTitle =>
      'No se pueden leer los datos de la competición';

  @override
  String get viewerUnknownReportBody =>
      'El enlace no coincide con ninguno de los informes de la competición. No hay nada que imprimir.';

  @override
  String get viewerUnknownReportTitle => 'Este informe no existe';

  @override
  String get viewerZoom => 'Zoom';

  @override
  String viewerZoomFitPrefix(String percent) {
    return 'Ajustar · $percent';
  }

  @override
  String get viewerZoomFitSwitchTo =>
      'Zoom: ajustar al ancho. Cambiar al 100 por ciento.';

  @override
  String viewerZoomFixedSwitchTo(String percent) {
    return 'Zoom $percent. Cambiar a ajustar al ancho.';
  }

  @override
  String get viewerZoomIn => 'Acercar';

  @override
  String get viewerZoomOut => 'Alejar';

  @override
  String get welcomeNoticeAcknowledge =>
      'Entiendo que no hay garantía y que los desarrolladores no son responsables de los problemas en los concursos.';

  @override
  String get welcomeNoticeContinue => 'Empezar';

  @override
  String get welcomeNoticeDisclaimer =>
      'RC Soar Score se ofrece «tal cual», sin garantía de ningún tipo. No se puede responsabilizar a los desarrolladores de ningún problema en un concurso, incluida la pérdida de datos o las puntuaciones incorrectas.';

  @override
  String get welcomeNoticeIntro =>
      'Gracias por probar RC Soar Score. La aplicación todavía es muy nueva y agradecemos tus comentarios: cuéntanos qué funciona bien y qué no.';

  @override
  String get welcomeNoticeTitle => 'Te damos la bienvenida a RC Soar Score';

  @override
  String windowTitleContest(String app, String contest) {
    return '$app: $contest';
  }

  @override
  String get wizardAddParticipant => 'Añadir participante';

  @override
  String get wizardAddParticipantTitle => 'Añadir participante';

  @override
  String get wizardAddScoringPilots =>
      'agregue al menos 2 pilotos de puntuación.';

  @override
  String wizardAddedAsPilot(String name) {
    return '$name se ha añadido como Piloto.';
  }

  @override
  String wizardAddedAsPilotShort(String name) {
    return '$name añadido como Piloto.';
  }

  @override
  String get wizardAfterCreate => 'Después de crear';

  @override
  String get wizardAfterCreateDraw =>
      '«Crear concurso y sortear matriz» además sortea la matriz de vuelo y luego abre el área de trabajo.';

  @override
  String get wizardAfterCreatePage =>
      '«Crear concurso» abre la página de configuración del concurso.';

  @override
  String get wizardAfterCreatePrivate =>
      'Permanece sin publicar y privado hasta que lo publiques.';

  @override
  String wizardAfterCreateReview(String discipline) {
    return 'Revisa las anulaciones de disciplina de $discipline y los ajustes restantes allí.';
  }

  @override
  String get wizardAllPilots => 'Todos los pilotos';

  @override
  String get wizardAllowed => 'Permitido';

  @override
  String wizardAlreadyInContest(String name) {
    return '$name ya está en el concurso.';
  }

  @override
  String wizardAndMore(int count) {
    return ' y $count más';
  }

  @override
  String get wizardAvoided => 'Evitado';

  @override
  String get wizardBack => 'Atrás';

  @override
  String get wizardBackToBack => 'Permitir vuelos consecutivos';

  @override
  String get wizardBackToBackDesc =>
      'Un piloto puede volar el último grupo de una ronda y el primer grupo de la siguiente.';

  @override
  String get wizardBackToBackFairness => 'La equidad del sorteo disminuye';

  @override
  String get wizardBackToBackFairnessBody =>
      'Mantener a los pilotos fuera de vuelos consecutivos limita cómo el sorteo puede mezclar a los pilotos, por lo que algunas combinaciones se repiten con más frecuencia.';

  @override
  String get wizardBackToBackTooSmall =>
      'Este concurso es demasiado pequeño para la restricción';

  @override
  String wizardBackToBackTooSmallBody(int groups, String plural) {
    return 'Con $groups grupo$plural, un piloto en el último grupo de una ronda también volaría en el primer grupo de la siguiente. Use al menos 3 grupos o permita vuelos consecutivos.';
  }

  @override
  String get wizardBulkClear => 'Limpiar selección';

  @override
  String get wizardBulkEditLabel =>
      'Editar en lote participantes seleccionados';

  @override
  String get wizardBulkRemove => 'Eliminar';

  @override
  String get wizardBulkSetClass => 'Establecer clase';

  @override
  String wizardBulkSetClassTitle(int count) {
    return 'Establecer clase para $count';
  }

  @override
  String get wizardBulkSetRole => 'Establecer rol';

  @override
  String wizardBulkSetRoleTitle(int count) {
    return 'Establecer rol para $count';
  }

  @override
  String get wizardBulkSetTeam => 'Establecer equipo';

  @override
  String wizardBulkSetTeamTitle(int count) {
    return 'Establecer equipo para $count';
  }

  @override
  String get wizardCancel => 'Cancelar';

  @override
  String wizardCannotCreate(String reason) {
    return 'No se puede crear aún: $reason';
  }

  @override
  String wizardChangeDisciplineBody(String current, String target) {
    return 'Algunos valores establecidos para $current no se aplican a $target y se limpiarán:';
  }

  @override
  String wizardChangeDisciplineCancel(String discipline) {
    return 'Mantener $discipline';
  }

  @override
  String get wizardChangeDisciplineConfirm => 'Cambiar y limpiar';

  @override
  String get wizardChangeDisciplineFootnote =>
      'Los detalles, los participantes y las opciones de sorteo permanecen como están.';

  @override
  String get wizardChangeDisciplineFootnoteDraw =>
      'Los detalles, los participantes y las demás opciones de sorteo se mantienen como están.';

  @override
  String get wizardChangeDisciplineGroupScore =>
      'Modo de puntuación por grupo y precisión, restablecido a los nuevos valores predeterminados';

  @override
  String wizardChangeDisciplineLanding(String discipline) {
    return 'Tabla de bonificación por aterrizaje de $discipline';
  }

  @override
  String wizardChangeDisciplineLanes(String discipline) {
    return 'Pistas aleatorias: $discipline se vuela sin pistas de lanzamiento';
  }

  @override
  String wizardChangeDisciplineRules(String discipline, String rules) {
    return 'Reglas específicas de $discipline ($rules)';
  }

  @override
  String wizardChangeDisciplineSeeded(String discipline) {
    return 'Sorteo con sembrado: $discipline siempre se sortea Hombre contra Hombre';
  }

  @override
  String wizardChangeDisciplineTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Las tareas que elegiste para $count rondas',
      one: 'La tarea que elegiste para 1 ronda',
    );
    return '$_temp0';
  }

  @override
  String wizardChangeDisciplineTasksStep(String discipline) {
    return 'El paso de Tareas, que $discipline no tiene';
  }

  @override
  String wizardChangeDisciplineTitle(String discipline) {
    return '¿Cambiar la disciplina a $discipline?';
  }

  @override
  String wizardChangedFrom(String value) {
    return 'Cambiado de $value';
  }

  @override
  String get wizardChooseEndDate => 'Elija la fecha de finalización';

  @override
  String get wizardChoosePilots => 'Elegir pilotos';

  @override
  String wizardChoosePilotsBody(int selected, int total) {
    return 'Cada piloto se copia con su clase. $selected de $total seleccionados.';
  }

  @override
  String get wizardChoosePilotsTitle => 'Elija pilotos para copiar';

  @override
  String get wizardChooseStartDate => 'Elija la fecha de inicio';

  @override
  String get wizardCityLabel => 'Ciudad';

  @override
  String wizardClassSet(String value, int count) {
    return 'Clase establecida en $value para $count participantes.';
  }

  @override
  String get wizardClasses => 'Clases';

  @override
  String get wizardColumnClass => 'Clase';

  @override
  String get wizardColumnEmail => 'Correo electrónico';

  @override
  String get wizardColumnModels => 'Modelos';

  @override
  String get wizardColumnName => 'Nombre';

  @override
  String get wizardColumnOptional => 'opcional';

  @override
  String get wizardColumnPilotNo => 'N.º de piloto';

  @override
  String get wizardColumnProvisional => 'provisional';

  @override
  String get wizardColumnRequired => 'obligatorio';

  @override
  String get wizardColumnRole => 'Rol';

  @override
  String get wizardColumnTeam => 'Equipo';

  @override
  String get wizardColumnsPreview => 'Columnas en la paso de Participantes';

  @override
  String get wizardConstraints => 'Restricciones';

  @override
  String get wizardContestDetails => 'Detalles del concurso';

  @override
  String get wizardContestNameLabel => 'Nombre del concurso *';

  @override
  String get wizardContestParticipantsLabel => 'Participantes del concurso';

  @override
  String get wizardContestsLoadFailed => 'No se pudieron cargar los concursos.';

  @override
  String get wizardContinueDraft => '¿Continuar con tu borrador?';

  @override
  String wizardContinueDraftBody(String when) {
    return 'Has iniciado un concurso que aún no se ha creado$when. Continúalo o empieza de nuevo y elimínalo.';
  }

  @override
  String get wizardContinueDraftButton => 'Continuar borrador';

  @override
  String wizardCopyAllPilots(int count) {
    return 'Todos los $count';
  }

  @override
  String get wizardCopyCopiesLabel => 'Copia';

  @override
  String get wizardCopyFromContest => 'Copiar de un concurso existente';

  @override
  String get wizardCopyModeAllPilots => 'Configuración + todos los pilotos';

  @override
  String get wizardCopyModeAllPilotsDesc =>
      'Cada piloto del concurso de origen, con su clase.';

  @override
  String get wizardCopyModeConfiguration => 'Solo configuración';

  @override
  String get wizardCopyModeConfigurationDesc =>
      'Disciplina, opciones, puntuación y ajustes de sorteo.';

  @override
  String get wizardCopyModeLabel => 'Modo de copia';

  @override
  String get wizardCopyModeNone => 'No copiar';

  @override
  String get wizardCopyModeNoneDesc =>
      'Comience con una configuración en blanco y sin pilotos.';

  @override
  String get wizardCopyModeSelectedPilots =>
      'Configuración + pilotos seleccionados';

  @override
  String get wizardCopyModeSelectedPilotsDesc =>
      'Elija algunos pilotos, con su clase, por ejemplo para un desempate.';

  @override
  String get wizardCopyNeverBrings =>
      'Copiar nunca trae puntuaciones, la matriz de vuelos, el historial de publicación, las invitaciones o el historial de auditoría.';

  @override
  String get wizardCopyNone => 'Ninguno';

  @override
  String get wizardCopyNotCopied => 'No copiado';

  @override
  String get wizardCopyNotCopiedValue =>
      'Equipos, modelos, participantes de no vuelo, puntuaciones, matriz, historial de publicación, invitaciones, historial de auditoría';

  @override
  String get wizardCopyPerPilot => 'Por piloto';

  @override
  String get wizardCopyPerPilotValue => 'Participación y clase';

  @override
  String get wizardCopyPilotsLabel => 'Pilotos';

  @override
  String get wizardCopySourceLabel => 'Fuente';

  @override
  String get wizardCopySourceSection => 'Fuente de copia';

  @override
  String get wizardCopySummaryLabel => 'Resumen de copia';

  @override
  String get wizardCopySummaryTitle => 'RESUMEN DE COPIA';

  @override
  String get wizardCountryLabel => 'País';

  @override
  String get wizardCreateContest => 'Crear concurso';

  @override
  String get wizardCreateContestAndDraw => 'Crear concurso y sortear matriz';

  @override
  String get wizardCreatedAnnouncement => 'Concurso creado.';

  @override
  String get wizardCreatedUnpublished => 'Creado sin publicar y privado';

  @override
  String get wizardCreatedUnpublishedBody =>
      'Nadie fuera del equipo del concurso puede verlo. Lo publica más tarde desde la página de configuración del concurso.';

  @override
  String get wizardCreating => 'Creando concurso…';

  @override
  String get wizardCreatingAnnouncement => 'Creando concurso.';

  @override
  String get wizardCreatingContest =>
      'El concurso se está creando. Espere a que termine.';

  @override
  String get wizardDateHint => 'MMM D, YYYY';

  @override
  String get wizardDates => 'Fechas';

  @override
  String get wizardDetails => 'Detalles';

  @override
  String get wizardDetailsFieldContestName => 'Nombre del concurso';

  @override
  String get wizardDetailsFieldEndDate => 'Fecha de finalización';

  @override
  String get wizardDetailsFieldStartDate => 'Fecha de inicio';

  @override
  String get wizardDetailsFieldVenue => 'Sede / anfitrión';

  @override
  String get wizardDiscardDraft => '¿Descartar tu borrador?';

  @override
  String wizardDiscardDraftBody(String when) {
    return 'Un borrador guardado$when no se puede abrir con esta versión de la aplicación. Descártelo para comenzar un nuevo concurso.';
  }

  @override
  String get wizardDiscardDraftButton => 'Descartar borrador';

  @override
  String wizardDisciplineChanged(String discipline) {
    return 'Disciplina cambiada a $discipline. Se limpiaron los valores incompatibles.';
  }

  @override
  String get wizardDisciplineDefault => 'predeterminado';

  @override
  String get wizardDisciplineNote =>
      'Estos son valores predeterminados iniciales. Puede anular los tiempos de tarea, las bonificaciones por aterrizaje y las reglas después de que se crea el concurso, en la página de configuración del concurso.';

  @override
  String get wizardDisciplineSection => 'Disciplina';

  @override
  String get wizardDisciplineUnsupported => 'Aún no se admite';

  @override
  String get wizardDraftExplanation =>
      'Un borrador a la vez. Se conserva en este dispositivo y no se lista con los concursos.';

  @override
  String get wizardDraftKeptNote =>
      'La configuración en proceso se conserva hasta que se cierre la aplicación o se cree el concurso.';

  @override
  String get wizardDraftNotDeleted =>
      'Concurso creado, pero no se pudo eliminar su borrador guardado. Es posible que se le ofrezca de nuevo; elija Comenzar de nuevo.';

  @override
  String get wizardDraftNotSaved => 'Borrador no guardado';

  @override
  String get wizardDraftNotSavedBody =>
      'Sus últimos cambios no se guardaron. Todo lo que ingresó sigue en la pantalla.';

  @override
  String get wizardDraftSaved => 'Borrador guardado.';

  @override
  String wizardDraftSavedAt(String time) {
    return 'Borrador guardado $time';
  }

  @override
  String wizardDraftSavedDot(String time) {
    return 'Borrador guardado · $time';
  }

  @override
  String get wizardDrawMode => 'Modo de sorteo';

  @override
  String wizardDrawModeFixed(String discipline) {
    return '$discipline siempre se sortea Hombre contra Hombre.';
  }

  @override
  String get wizardDrawModeManOnMan => 'Hombre contra Hombre';

  @override
  String get wizardDrawModeManOnManDesc =>
      'Grupos aleatorios en cada ronda, mezclados para que los pilotos se encuentren con tantos otros como sea posible.';

  @override
  String get wizardDrawModeSeeded => 'Hombre contra Hombre con sembrado';

  @override
  String get wizardDrawModeSeededDesc =>
      'Después de las rondas con sembrado, los pilotos con puntuaciones similares vuelan juntos.';

  @override
  String wizardDrawModeUnavailable(String reason) {
    return 'No disponible mientras la protección de equipos esté activada. $reason Desactive la protección de equipos para elegirlo.';
  }

  @override
  String get wizardDrawModeWhyExclusive =>
      'Los sorteos con sembrado colocan a los pilotos según su clasificación, por lo que no pueden mantener a los compañeros de equipo en grupos separados.';

  @override
  String get wizardDropAfterRound => 'Eliminación después de la ronda';

  @override
  String get wizardDropAfterRoundDesc =>
      'Una vez que se completan tantas rondas, la peor ronda de cada piloto se excluye.';

  @override
  String get wizardDropDisabled => 'Desactivado';

  @override
  String get wizardDropOne => 'Uno eliminado';

  @override
  String get wizardDropTwo => 'Dos eliminados';

  @override
  String get wizardDroppedRoundsDesc =>
      'Peores rondas excluidas de la puntuación total de cada piloto.';

  @override
  String get wizardDroppedRoundsLabel => 'Rondas eliminadas';

  @override
  String get wizardDroppedRoundsNeedFixing =>
      'Las rondas eliminadas necesitan corrección';

  @override
  String get wizardEdit => 'Editar';

  @override
  String get wizardEnabledOptions => 'Opciones activadas';

  @override
  String get wizardEndDateHelp => 'Fecha de fin';

  @override
  String get wizardEndDateLabel => 'Fecha de finalización *';

  @override
  String get wizardF3kRuleGroups => 'Al menos 5 pilotos en un grupo';

  @override
  String get wizardF3kRuleTasks =>
      '14 tareas entre las que elegir, de la A a la N; una por ronda';

  @override
  String get wizardF3kRuleTimes =>
      'Los tiempos se registran a 0,1 s y nunca se redondean hacia arriba';

  @override
  String get wizardF3kTask =>
      'Planeadores lanzados a mano. En cada ronda se vuela una tarea diferente, como último vuelo o los cinco vuelos más largos.';

  @override
  String get wizardF3kTime =>
      '10:00 Tiempo de trabajo en la mayoría de las tareas · 1 decimal';

  @override
  String wizardFewPilotsBanner(int count) {
    return 'Solo $count pilotos con puntaje';
  }

  @override
  String get wizardFewPilotsBannerBody =>
      'Puedes continuar. Con menos de 3 pilotos, usa 1 grupo por ronda.';

  @override
  String get wizardFewer => 'Menos';

  @override
  String wizardFieldsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count campos necesitan atención antes de continuar',
      one: '1 campo necesita atención antes de continuar',
    );
    return '$_temp0';
  }

  @override
  String wizardFieldsNeedAttentionSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count campos necesitan atención',
      one: '1 campo necesita atención',
    );
    return '$_temp0';
  }

  @override
  String get wizardFirstDropLabel => 'Primera eliminación después de la ronda';

  @override
  String get wizardFromSource => 'Desde la fuente';

  @override
  String wizardGoToStep(String title) {
    return 'Ir a $title';
  }

  @override
  String get wizardGroupScoreLabel => 'Puntuación por grupo';

  @override
  String get wizardGroupScoreNormalized => 'Normalizado';

  @override
  String get wizardGroupScoreNormalizedDesc =>
      'Normalizado: puntos de vuelo más bonificación por aterrizaje, normalizado a 1000 en cada grupo.';

  @override
  String get wizardGroupScoreRaw => 'Bruto';

  @override
  String get wizardGroupScoreRawDesc =>
      'Bruto: puntos de vuelo más bonificación por aterrizaje, no normalizado.';

  @override
  String get wizardGroupScoreTime => 'Tiempo';

  @override
  String get wizardGroupScoreTimeDesc =>
      'Tiempo: el tiempo de vuelo se normaliza a 1000 en cada grupo, luego se agrega la bonificación por aterrizaje.';

  @override
  String wizardGroupScoreTraditional(String discipline) {
    return 'Ya no es un concurso tradicional de $discipline';
  }

  @override
  String wizardGroupScoreTraditionalBody(String discipline, String mode) {
    return '$discipline usa $mode puntuación por grupo por defecto.';
  }

  @override
  String get wizardGroupSettingsBlocked =>
      'Los ajustes de grupo están bloqueados';

  @override
  String get wizardGroupsAndRounds => 'Grupos y rondas';

  @override
  String get wizardGroupsPerRound => 'Grupos por ronda';

  @override
  String wizardGroupsRange(int min, int max, int scoring) {
    return 'Entre $min y $max para $scoring pilotos de puntuación.';
  }

  @override
  String get wizardIfOn => 'Si está activado: ';

  @override
  String get wizardInParticipants => 'En Participantes: ';

  @override
  String get wizardIntroDetailsCopySource =>
      'Nombre del concurso e indique dónde se celebra. También puede comenzar desde un concurso anterior.';

  @override
  String get wizardIntroDiscipline =>
      'Elija una disciplina. Establece la tarea predeterminada, la bonificación por aterrizaje y las reglas de puntuación.';

  @override
  String get wizardIntroDrawOptions =>
      'Configure cómo se agrupan los pilotos. Usted traza la matriz después de que se crea el concurso.';

  @override
  String get wizardIntroParticipantOptions =>
      'Active solo lo que este concurso necesita. Cada opción agrega columnas a la etapa de Participantes.';

  @override
  String get wizardIntroParticipants =>
      'Agregue pilotos y asistentes. Cada piloto de puntuación necesita las columnas marcadas con *.';

  @override
  String get wizardIntroScoringPublication =>
      'Revise los valores predeterminados de esta disciplina y cambie lo que este concurso haga de manera diferente.';

  @override
  String get wizardIntroSummaryCreate =>
      'Revise cada sección y luego cree el concurso.';

  @override
  String get wizardIntroTasks =>
      'Elige qué se vuela en cada ronda. Todos los grupos de una ronda vuelan la misma tarea. La tarea nunca cambia quién vuela con quién.';

  @override
  String get wizardKeepEditing => 'Seguir editando';

  @override
  String get wizardKeepTeams => 'Mantener equipos';

  @override
  String get wizardKeyboardHelp =>
      'Tab mueve entre celdas · Enter confirma y baja · Espacio selecciona una fila · Esc cierra un menú';

  @override
  String get wizardLanding => 'Aterrizaje';

  @override
  String get wizardLandingLabel => 'Aterrizaje';

  @override
  String get wizardLaneMode => 'Modo de pista';

  @override
  String get wizardLaneModeDesc =>
      'Si los pilotos obtienen una pista de lanzamiento dentro de su grupo.';

  @override
  String wizardLaneModeFixed(String discipline) {
    return '$discipline se vuela sin pistas de lanzamiento.';
  }

  @override
  String get wizardLaneNone => 'Ninguna';

  @override
  String get wizardLaneRandom => 'Aleatorio';

  @override
  String get wizardLanes => 'Carriles';

  @override
  String get wizardLeave => 'Salir';

  @override
  String get wizardLeaveBody =>
      'Su borrador se guarda en este dispositivo. Puede completarlo más tarde desde Concursos.';

  @override
  String get wizardLeaveErrors =>
      'Los campos con errores en esta etapa necesitan corrección antes de que se pueda crear el concurso.';

  @override
  String get wizardLeaveSaveFailed =>
      'No se pudieron guardar sus últimos cambios y se perderán.';

  @override
  String get wizardLeaveTitle => '¿Salir del nuevo concurso?';

  @override
  String get wizardLeftMessage =>
      'Salió del asistente. Su borrador se ha guardado.';

  @override
  String get wizardLoadingSource =>
      'Cargando configuración y lista de pilotos…';

  @override
  String get wizardLocation => 'Ubicación';

  @override
  String get wizardMatrixNotDrawn => 'La matriz no se traza aquí';

  @override
  String get wizardMatrixNotDrawnBody =>
      'Después de crear el concurso, trace la matriz desde la configuración del concurso. Usará estos ajustes.';

  @override
  String get wizardMinPilotsBanner => 'Añade al menos 2 pilotos con puntaje';

  @override
  String get wizardMinPilotsBannerBody =>
      'Un concurso necesita 2 o más pilotos con puntaje. Los roles no voladores no cuentan.';

  @override
  String wizardMinimumGroups(int min, int team) {
    return 'Mínimo $min: la protección de equipos mantiene a los $team pilotos de su equipo más grande en grupos separados.';
  }

  @override
  String get wizardModels => 'Modelos';

  @override
  String wizardModelsEntered(int count) {
    return '$count introducidos; los pilotos sin uno están bien';
  }

  @override
  String wizardModelsEnteredSimple(int count) {
    return '$count introducidos';
  }

  @override
  String get wizardMore => 'Más';

  @override
  String get wizardName => 'Nombre';

  @override
  String get wizardNeedsAtLeast2 => 'Necesita al menos 2 pilotos con puntaje';

  @override
  String wizardNeedsAttention(String title) {
    return '$title necesita atención.';
  }

  @override
  String wizardNeedsFixing(int count) {
    return 'Necesita corrección ($count)';
  }

  @override
  String wizardNeedsFixingFilter(int count) {
    return 'Necesita corrección ($count)';
  }

  @override
  String get wizardNewContest => 'Nuevo concurso';

  @override
  String wizardNext(String title) {
    return 'Siguiente: $title';
  }

  @override
  String get wizardNoContests => 'Aún no hay concursos para copiar.';

  @override
  String get wizardNoLaneAssignment => 'Sin asignación de carril';

  @override
  String wizardNoMatch(String query) {
    return 'Nadie en este concurso coincide con “$query”.';
  }

  @override
  String get wizardNoParticipants => 'Aún no hay participantes';

  @override
  String get wizardNoParticipantsBody =>
      'Busca personas por nombre o correo electrónico arriba, o añade a alguien nuevo. El concurso necesita al menos 2 pilotos con puntaje.';

  @override
  String get wizardNoParticipantsHelp =>
      'Busca personas por nombre o correo electrónico arriba, o añade a alguien nuevo. El concurso necesita al menos 2 pilotos con puntaje.';

  @override
  String get wizardNoPilotsChosen => 'Aún no se han elegido pilotos';

  @override
  String get wizardNonFlying => 'No voladores';

  @override
  String wizardNonFlyingCount(int count) {
    return '$count no voladores';
  }

  @override
  String get wizardNoneAssigned => 'Ninguno asignado aún';

  @override
  String get wizardNotCopying => 'No se está copiando';

  @override
  String get wizardNotCreated => 'El concurso no se creó';

  @override
  String wizardNotCreatedBody(String error) {
    return '$error Todo lo que ingresó se conserva en el borrador.';
  }

  @override
  String get wizardOff => 'Desactivado';

  @override
  String wizardOfflineNote(String local) {
    return 'Está sin conexión. Los concursos públicos se pueden buscar cuando vuelva a estar en línea. $local siguen disponibles.';
  }

  @override
  String get wizardOn => 'Activado';

  @override
  String get wizardOnThisDevice => 'En este dispositivo';

  @override
  String get wizardOptionClassesDesc =>
      'Puntúe a los pilotos en clases como Open o Sportsman.';

  @override
  String get wizardOptionClassesEffect =>
      'Agrega una columna de Clase obligatoria para cada piloto de puntuación.';

  @override
  String get wizardOptionClassesTitle => 'Clases';

  @override
  String get wizardOptionModelsDesc =>
      'Registre los modelos que vuela cada piloto.';

  @override
  String get wizardOptionModelsEffect =>
      'Agrega una columna de Modelos para los pilotos de puntuación.';

  @override
  String get wizardOptionModelsNote =>
      'Agregue modelos en cualquier momento. Un piloto sin modelo nunca retrasa el concurso.';

  @override
  String get wizardOptionModelsTitle => 'Modelos de piloto';

  @override
  String get wizardOptionPilotNumbersDesc =>
      'Asigne a cada piloto un número para este concurso.';

  @override
  String get wizardOptionPilotNumbersEffect =>
      'Agrega una columna de No. de piloto. Los números se asignan en el primer sorteo.';

  @override
  String get wizardOptionPilotNumbersNote =>
      'Cualquier número mostrado antes del primer sorteo se etiqueta como provisional.';

  @override
  String get wizardOptionPilotNumbersTitle => 'Números de piloto del concurso';

  @override
  String get wizardOptionRolesDesc =>
      'Incluya personas que no vuelan, como cronometristas y el CD.';

  @override
  String get wizardOptionRolesEffect =>
      'Agrega una columna de Rol. Las personas nuevas comienzan como Piloto. Los roles de no vuelo no tienen filas de puntuación.';

  @override
  String get wizardOptionRolesTitle => 'Roles del concurso';

  @override
  String get wizardOptionTeamsDesc =>
      'Agrupe a los pilotos en equipos para una puntuación por equipo.';

  @override
  String get wizardOptionTeamsEffect =>
      'Agrega una columna de Equipo. Escriba un nombre para crear un equipo. Los pilotos sin equipo no están asignados. La protección de equipos se vuelve disponible en Opciones de sorteo.';

  @override
  String get wizardOptionTeamsTitle => 'Equipos';

  @override
  String get wizardOptional => 'Opcional';

  @override
  String get wizardParticipantsLabel => 'Participantes del concurso';

  @override
  String wizardParticipantsNeedFixing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participantes necesitan corrección.',
      one: '1 participante necesita corrección.',
    );
    return '$_temp0';
  }

  @override
  String wizardParticipantsNeedFixingBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participantes necesitan corrección antes de continuar',
      one: '1 participante necesita corrección antes de continuar',
    );
    return '$_temp0';
  }

  @override
  String get wizardParticipantsPublication => 'Participantes y publicación';

  @override
  String wizardParticipantsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participantes eliminados de este concurso.',
      one: '1 participante eliminado de este concurso.',
    );
    return '$_temp0';
  }

  @override
  String get wizardParticipantsSection => 'Participantes';

  @override
  String get wizardParticipantsStepLabel => 'Opciones de participantes';

  @override
  String get wizardPeople => 'Personas';

  @override
  String wizardPeopleCount(int count) {
    return '$count personas';
  }

  @override
  String get wizardPilots => 'Pilotos';

  @override
  String wizardPilotsCount(int count) {
    return '$count pilotos';
  }

  @override
  String wizardPilotsCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilotos',
      one: '1 piloto',
    );
    return '$_temp0';
  }

  @override
  String get wizardPilotsPerGroup => 'Pilotos por grupo';

  @override
  String wizardPilotsPerGroupBlocked(int groups, int max) {
    return 'con $groups grupos, algunos tendrían menos de 2 pilotos de puntuación. Use $max o menos.';
  }

  @override
  String wizardPilotsPerGroupCount(
    int scoring,
    int groups,
    String plural,
    int min,
    int max,
  ) {
    return '$scoring pilotos de puntuación en $groups grupo$plural · grupo más pequeño $min, más grande $max';
  }

  @override
  String wizardPilotsPerGroupCountNoGroups(int scoring) {
    return '$scoring pilotos de puntuación';
  }

  @override
  String get wizardPilotsPerGroupEnter1 => 'ingrese al menos 1 grupo.';

  @override
  String get wizardPilotsPerGroupOk =>
      'cada grupo tiene al menos 2 pilotos de puntuación.';

  @override
  String wizardPilotsPerGroupProtection(int min, int team) {
    return 'la protección de equipos necesita al menos $min grupos. Su equipo más grande tiene $team pilotos de puntuación.';
  }

  @override
  String get wizardPilotsPerGroupProtectionOff =>
      'La protección de equipos está desactivada, por lo que los compañeros de equipo pueden compartir un grupo.';

  @override
  String get wizardPilotsPerGroupTitle =>
      'PILOTOS POR GRUPO · SE ACTUALIZA MIENTRAS EDITA';

  @override
  String wizardPilotsSelected(int chosen, int total) {
    return '$chosen de $total pilotos seleccionados';
  }

  @override
  String get wizardPlatformDefault => 'Predeterminado de la plataforma';

  @override
  String get wizardPrecisionDesc =>
      'Cifras mostradas y almacenadas después del punto decimal.';

  @override
  String wizardPrecisionExample(String result) {
    return 'Ejemplo: 987.4567 → $result';
  }

  @override
  String get wizardPrecisionLabel => 'Precisión decimal de la puntuación total';

  @override
  String get wizardProtectionImpossible =>
      'La protección de equipos no es posible con estos equipos';

  @override
  String wizardProtectionImpossibleBody(int team, int pilots, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max grupos',
      one: '1 grupo',
    );
    return 'Tu equipo más grande tiene $team pilotos con puntaje, así que necesita $team grupos. $pilots pilotos con puntaje llenan como máximo $_temp0 de 2 o más. Desactiva la protección de equipos, cambia los equipos o añade pilotos.';
  }

  @override
  String get wizardPublic => 'Público';

  @override
  String get wizardPublicNeedsConnection => 'Público (requiere conexión)';

  @override
  String wizardPublicUnavailable(String local) {
    return 'La búsqueda de concursos públicos aún no está disponible. Copie de $local por ahora.';
  }

  @override
  String get wizardPublicUpdateAutomatic => 'Automático';

  @override
  String get wizardPublicUpdateAutomaticDesc =>
      'Los resultados públicos se actualizan a medida que se ingresan las puntuaciones.';

  @override
  String get wizardPublicUpdateDesc =>
      'Cuándo se actualizan los resultados públicos una vez que el concurso se publica.';

  @override
  String get wizardPublicUpdateLabel => 'Política de actualización pública';

  @override
  String get wizardPublicUpdateManual => 'Manual';

  @override
  String get wizardPublicUpdateManualDesc =>
      'Los resultados públicos se actualizan solo cuando usted publica.';

  @override
  String get wizardPublicUpdateRoundCompletion => 'Al completar la ronda';

  @override
  String get wizardPublicUpdateRoundCompletionDesc =>
      'Los resultados públicos se actualizan cuando una ronda está completa.';

  @override
  String get wizardRegionLabel => 'Estado / provincia';

  @override
  String get wizardRemoveSource => 'Eliminar fuente';

  @override
  String get wizardRequired => '* Obligatorio';

  @override
  String get wizardResetToDefault => 'Restablecer al predeterminado';

  @override
  String get wizardRetry => 'Reintentar';

  @override
  String get wizardRetrySave => 'Reintentar guardar';

  @override
  String get wizardReviewRequestsDesc =>
      'Permita que los pilotos pidan al director del concurso que revise una puntuación.';

  @override
  String get wizardReviewRequestsLabel =>
      'Solicitudes de revisión de puntuación';

  @override
  String wizardRoleSet(String value, int count) {
    return 'Rol establecido en $value para $count participantes.';
  }

  @override
  String get wizardRoundingDesc =>
      'Qué sucede con los dígitos más allá de la precisión elegida.';

  @override
  String get wizardRoundingLabel => 'Redondeo';

  @override
  String get wizardRoundingRound => 'Redondear';

  @override
  String get wizardRoundingTruncate => 'Truncar';

  @override
  String get wizardRounds => 'Rondas';

  @override
  String get wizardRoundsAppendNote =>
      'Se pueden agregar rondas después de que comience el concurso.';

  @override
  String get wizardRoundsGroups => 'Rondas y grupos';

  @override
  String get wizardRoundsTasksNote =>
      'Cada ronda tendrá una tarea en el siguiente paso.';

  @override
  String wizardRowsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionados',
      one: '1 seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get wizardScoringCard => 'Puntuación';

  @override
  String get wizardScoringPilots => 'Pilotos con puntaje';

  @override
  String wizardScoringPilotsCount(int count) {
    return '$count pilotos con puntaje';
  }

  @override
  String get wizardSecondDropAfterRound =>
      'Segunda eliminación después de la ronda';

  @override
  String get wizardSecondDropDesc =>
      'Una vez que se completan tantas rondas, la segunda peor ronda también se excluye. Debe ser posterior a la primera.';

  @override
  String get wizardSecondDropLater =>
      'La segunda eliminación debe ser posterior a la primera.';

  @override
  String get wizardSeededRounds => 'Rondas con sembrado';

  @override
  String get wizardSeededRoundsAtLeast1 => 'Al menos 1 ronda con sembrado';

  @override
  String get wizardSeededRoundsDesc =>
      'Rondas hombre contra hombre voladas antes de que comience el sembrado. Mínimo 1.';

  @override
  String get wizardSeededUnavailableNote =>
      'No disponible con Hombre contra Hombre con sembrado';

  @override
  String get wizardSeededUnavailableNote2 =>
      'Hombre contra Hombre con sembrado ya no está disponible';

  @override
  String get wizardSeededUnavailableNote2Body =>
      'No se pueden combinar. Desactive esto si desea un sorteo con sembrado.';

  @override
  String wizardSeededUnavailableNoteBody(String reason) {
    return '$reason Elija Hombre contra Hombre para usar la protección de equipos.';
  }

  @override
  String get wizardSelected => 'Seleccionado';

  @override
  String wizardShowing(int shown, int total, String query) {
    return 'Mostrando $shown de $total que coinciden con “$query”';
  }

  @override
  String wizardShowingMatching(int shown, int total, String query) {
    return 'Mostrando $shown de $total que coinciden con “$query”';
  }

  @override
  String wizardSmallGroups(int count, int size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grupos tienen menos de $size pilotos',
      one: '1 grupo tiene menos de $size pilotos',
    );
    return '$_temp0';
  }

  @override
  String wizardSmallGroupsPilots(String discipline, int size, int pilots) {
    return 'Las reglas de $discipline exigen al menos $size en un grupo, y este concurso tiene $pilots pilotos puntuables. Puedes continuar de todos modos.';
  }

  @override
  String wizardSmallGroupsProtection(int minimum, String discipline, int size) {
    return 'La protección de equipos es la causa: necesita al menos $minimum grupos. Las reglas de $discipline exigen al menos $size pilotos en un grupo. Puedes continuar de todos modos, o desactivar la protección de equipos.';
  }

  @override
  String wizardSmallGroupsTooMany(String discipline, int size, int groups) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: 'Con $groups grupos',
      one: 'Con 1 grupo',
    );
    return 'Las reglas de $discipline piden al menos $size pilotos en un grupo. $_temp0, cada grupo tiene suficientes. Aun así, puedes continuar.';
  }

  @override
  String get wizardSourceContest => 'Concurso de origen';

  @override
  String wizardSourceFailed(String name) {
    return 'No se pudo cargar “$name”';
  }

  @override
  String get wizardSourceFailedBody =>
      'El concurso no se cargó. Reintente, o elimine la fuente y continúe sin copiar.';

  @override
  String get wizardSourceRemoved =>
      'Fuente eliminada. Puede continuar sin copiar.';

  @override
  String get wizardStartDateHelp => 'Fecha de inicio';

  @override
  String get wizardStartDateLabel => 'Fecha de inicio *';

  @override
  String get wizardStartFresh => 'Empezar de nuevo';

  @override
  String get wizardStepComplete => 'Completado';

  @override
  String get wizardStepCurrent => 'Paso actual';

  @override
  String get wizardStepCurrentNeedsAttention => 'Actual · necesita atención';

  @override
  String get wizardStepDetailsCopySource => 'Detalles y fuente de copia';

  @override
  String get wizardStepDiscipline => 'Disciplina';

  @override
  String get wizardStepDrawOptions => 'Opciones de sorteo';

  @override
  String wizardStepHeader(int step, int total) {
    return 'PASO $step DE $total';
  }

  @override
  String get wizardStepListLabel => 'Pasos del asistente';

  @override
  String get wizardStepNeedsAttention => 'Necesita atención';

  @override
  String get wizardStepNotStarted => 'No iniciado';

  @override
  String wizardStepOf(int step, int total, String title) {
    return 'Paso $step de $total, $title.';
  }

  @override
  String get wizardStepParticipantOptions => 'Opciones de participantes';

  @override
  String get wizardStepParticipants => 'Participantes';

  @override
  String get wizardStepScoringPublication => 'Puntuación y publicación';

  @override
  String get wizardStepSummaryCreate => 'Resumen y creación';

  @override
  String get wizardStepTasks => 'Tareas';

  @override
  String get wizardStepVisited => 'Visitado';

  @override
  String wizardStepsComplete(int complete, int total) {
    return '$complete de $total pasos completados';
  }

  @override
  String get wizardTask => 'Tarea';

  @override
  String wizardTasksAdded(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Las rondas $rounds necesitan una tarea',
      one: 'La ronda $rounds necesita una tarea',
    );
    return '$_temp0';
  }

  @override
  String get wizardTasksAddedBody =>
      'Has aumentado el número de rondas en «Opciones de sorteo».';

  @override
  String get wizardTasksClear => 'Borrar todas las tareas';

  @override
  String get wizardTasksCleared => 'Se borraron todas las tareas.';

  @override
  String wizardTasksCopied(String contest) {
    return 'Tareas copiadas de $contest';
  }

  @override
  String get wizardTasksCopiedBody =>
      'Comprueba que se ajusten a este concurso. Para un desempate quizá quieras otras.';

  @override
  String get wizardTasksNeedRounds =>
      'Primero introduce un número de rondas válido en «Opciones de sorteo».';

  @override
  String wizardTasksRestored(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tus tareas de las rondas $rounds están de nuevo',
      one: 'Tu tarea de la ronda $rounds está de nuevo',
    );
    return '$_temp0';
  }

  @override
  String get wizardTasksStepAdded =>
      'Añade un paso «Tareas» después de «Opciones de sorteo»';

  @override
  String get wizardTasksUndo => 'Deshacer';

  @override
  String wizardTeamCount(String count) {
    return '$count cuenta para el puntaje del equipo';
  }

  @override
  String get wizardTeamPilotCountHelper =>
      'Los mejores N pilotos por equipo forman la puntuación del equipo.';

  @override
  String get wizardTeamPilotCountLabel =>
      'Pilotos contados para el puntaje del equipo *';

  @override
  String get wizardTeamProtection => 'Protección de equipos';

  @override
  String get wizardTeamProtectionAvailable =>
      'La protección de equipos ahora está disponible en Opciones de sorteo. Mantiene a los compañeros de equipo fuera del mismo grupo.';

  @override
  String wizardTeamProtectionDesc(int count) {
    return 'Mantiene a los compañeros de equipo fuera del mismo grupo. Necesita al menos tantos grupos como pilotos tenga su equipo más grande ($count).';
  }

  @override
  String get wizardTeamProtectionDescOff =>
      'Mantiene a los compañeros de equipo fuera del mismo grupo.';

  @override
  String wizardTeamSet(int count) {
    return 'Equipo establecido para $count participantes.';
  }

  @override
  String get wizardTeams => 'Equipos';

  @override
  String get wizardTeamsClasses => 'Equipos y clases';

  @override
  String get wizardTeamsOffNote => 'Equipos desactivados';

  @override
  String get wizardTeamsOffNoteBody =>
      'Active Equipos en Opciones de participantes para usar la protección de equipos.';

  @override
  String get wizardTeamsTurnedOff =>
      'Equipos desactivados. Se eliminaron las asignaciones de equipo y los no pilotos.';

  @override
  String get wizardTimeLabel => 'Tiempo';

  @override
  String get wizardTimeZoneDefault =>
      'Predeterminados del país, si no, la zona horaria de este dispositivo.';

  @override
  String get wizardTimeZoneLabel => 'Zona horaria';

  @override
  String get wizardTurnOffAndRemove => 'Desactivar y eliminar';

  @override
  String get wizardTurnOffTeams => '¿Desactivar equipos?';

  @override
  String wizardTurnOffTeamsAssignments(
    int count,
    String plural,
    int teams,
    String teamPlural,
  ) {
    return 'Las asignaciones de equipo se eliminan de $count participante$plural ($teams equipo$teamPlural).';
  }

  @override
  String get wizardTurnOffTeamsGroupSize =>
      'Verifique el tamaño del grupo en Opciones de sorteo. La protección de equipos ya no establece un mínimo.';

  @override
  String wizardTurnOffTeamsNonPilots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count participantes que no son pilotos se eliminan del concurso.',
      one: '1 participante que no es piloto se elimina del concurso.',
    );
    return '$_temp0';
  }

  @override
  String get wizardUse => 'Usar';

  @override
  String get wizardUseThesePilots => 'Usar estos pilotos';

  @override
  String get wizardValidationChooseDiscipline => 'Elija una disciplina.';

  @override
  String wizardValidationEndDateBeforeStart(String start) {
    return 'La fecha de finalización no puede ser anterior a la fecha de inicio ($start).';
  }

  @override
  String get wizardValidationEndDateFormat =>
      'Use una fecha como 15 de noviembre de 2026.';

  @override
  String get wizardValidationEnterEndDate =>
      'Ingrese una fecha de finalización.';

  @override
  String get wizardValidationEnterName => 'Ingrese un nombre de concurso.';

  @override
  String get wizardValidationEnterStartDate => 'Ingrese una fecha de inicio.';

  @override
  String get wizardValidationEnterVenue =>
      'Ingrese la sede o el club anfitrión.';

  @override
  String wizardValidationGroupsMax(int max) {
    return 'Use $max o menos para que cada grupo tenga al menos 2 pilotos de puntuación.';
  }

  @override
  String wizardValidationGroupsMin(int min) {
    return 'La protección de equipos necesita al menos $min grupos.';
  }

  @override
  String wizardValidationMustBeAfterRound(int round) {
    return 'Debe ser después de la ronda $round.';
  }

  @override
  String get wizardValidationProtectionImpossible =>
      'Con la protección de equipos no sirve ningún número de grupos. Desactívala, cambia los equipos o añade pilotos.';

  @override
  String wizardValidationRoundsMax(int max) {
    return 'Introduce $max rondas o menos.';
  }

  @override
  String get wizardValidationSeededRounds => 'Ingrese 1 o más.';

  @override
  String get wizardValidationStartDateFormat =>
      'Use una fecha como 14 de noviembre de 2026.';

  @override
  String get wizardValidationWholeNumber =>
      'Ingrese un número entero mayor que 0.';

  @override
  String get wizardVenueHelper =>
      'Nombre del campo o club anfitrión tal como debería aparecer en los resultados.';

  @override
  String get wizardVenueHost => 'Sede / anfitrión';

  @override
  String get wizardVenueLabel => 'Sede / anfitrión *';

  @override
  String get wizardVisibility => 'Visibilidad';

  @override
  String get wizardYourContests => 'Sus concursos';

  @override
  String get workspaceActionRefresh => 'Actualizar';

  @override
  String get workspaceActionUndo => 'Deshacer';

  @override
  String get workspaceAdminLockScope =>
      'Bloquear impide cambios en la configuración, participantes, la matriz y puntuaciones.';

  @override
  String get workspaceAdminLocked => 'Bloqueado';

  @override
  String get workspaceAdminUnlockScope =>
      'Desbloquear permite nuevamente cambios en la configuración, participantes, la matriz y puntuaciones.';

  @override
  String get workspaceAdminUnlocked => 'Desbloqueado';

  @override
  String get workspaceArchiveArchived => 'Archivado';

  @override
  String get workspaceArchiveButton => 'Archivar concurso';

  @override
  String get workspaceArchiveNotArchived => 'No archivado';

  @override
  String get workspaceArchiveScope =>
      'Archivar mueve un concurso fuera del camino en esta instalación.';

  @override
  String get workspaceArchiveUnavailable =>
      'El archivado aún no está disponible: el servidor no tiene una acción de archivado.';

  @override
  String get workspaceAttentionEmptySynced =>
      'Todas las rondas finalizadas tienen todas sus puntuaciones, no hay solicitudes de revisión abiertas y todo se ha sincronizado.';

  @override
  String get workspaceAttentionEmptyText =>
      'Todas las rondas finalizadas tienen todas sus puntuaciones, no hay solicitudes de revisión abiertas.';

  @override
  String get workspaceAttentionIncomplete =>
      'Esta lista puede estar incompleta';

  @override
  String get workspaceAttentionLoading => 'Comprobando qué requiere atención…';

  @override
  String get workspaceAttentionTitle => 'Requiere atención';

  @override
  String get workspaceAttentionUnknown =>
      'No se pudo determinar qué requiere atención';

  @override
  String get workspaceBannerOfflineLocal =>
      'Sin conexión. La puntuación y los otros controles siguen funcionando en este dispositivo y se sincronizan cuando vuelvas a estar en línea. Publicar, visibilidad y deslistado requieren conexión.';

  @override
  String get workspaceBannerOfflineNoLocal =>
      'Sin conexión. Los cambios no se pueden guardar hasta que vuelvas a estar en línea; lo que se muestra en pantalla puede estar desactualizado.';

  @override
  String workspaceBannerStaleChange(String change) {
    return 'Tu cambio a $change no se aplicó. Esta página está desactualizada.';
  }

  @override
  String get workspaceBannerStaleRefresh => 'Actualizar';

  @override
  String get workspaceBannerTryAgain => 'Intentar de nuevo';

  @override
  String workspaceBannerUnreachable(String copyTime) {
    return 'No se puede alcanzar el servidor Soar Score. Mostrando la copia de este dispositivo de $copyTime. La puntuación sigue funcionando aquí y se sincronizará; publicar, visibilidad y deslistado están desactivados hasta que el servidor vuelva.';
  }

  @override
  String get workspaceChecklistLoadFailed =>
      'No se pudo cargar la lista de verificación de configuración.';

  @override
  String get workspaceChecklistLoading =>
      'Cargando la lista de verificación de configuración…';

  @override
  String get workspaceChecklistOptional => 'Opcional';

  @override
  String get workspaceChecklistOptionalNote =>
      'No es necesario para ejecutar el concurso';

  @override
  String get workspaceChecklistTitle =>
      'Lista de verificación de configuración';

  @override
  String get workspaceCompleteAllClear =>
      'Cada vuelo tiene una puntuación y cada ronda ha sido volada.';

  @override
  String get workspaceCompleteBody =>
      'Completar cierra la puntuación de participantes y termina el ocultamiento de resultados. No hay forma de volver a En curso. Las correcciones de puntuación autorizadas siguen siendo posibles.';

  @override
  String get workspaceCompleteButton => 'Completar concurso';

  @override
  String workspaceCompleteFewRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Solo se han volado $count rondas',
      one: 'Solo se ha volado 1 ronda',
      zero: 'No se ha volado ninguna ronda',
    );
    return '$_temp0';
  }

  @override
  String get workspaceCompleteLifecycle =>
      'Ciclo de vida: En curso → Completado';

  @override
  String workspaceCompleteMissingScores(int count, String word) {
    return '• $count$word sin puntuación';
  }

  @override
  String get workspaceCompleteScope =>
      'Completar termina el concurso: la puntuación se cierra y los resultados son definitivos.';

  @override
  String get workspaceCompleteScoresUnknown =>
      'No se pudieron cargar las puntuaciones, por lo que las puntuaciones faltantes y las rondas no voladas no se enumeran.';

  @override
  String get workspaceCompleteStillOpen => 'Aún abierto:';

  @override
  String get workspaceCompleteTitle => '¿Completar concurso?';

  @override
  String workspaceCompleteUnflownRounds(String word, String rounds) {
    return '• $word$rounds no volados';
  }

  @override
  String get workspaceControlAdministration => 'Administración';

  @override
  String get workspaceControlArchive => 'Archivar';

  @override
  String workspaceControlGoesHere(String label) {
    return '$label va aquí';
  }

  @override
  String get workspaceControlLifecycle => 'Ciclo de vida';

  @override
  String get workspaceControlNow => 'Ahora: ';

  @override
  String get workspaceControlPublication => 'Publicación';

  @override
  String get workspaceControlResults => 'Resultados generales';

  @override
  String get workspaceControlScoring => 'Puntuación de participantes';

  @override
  String get workspaceFactsDates => 'Fechas';

  @override
  String get workspaceFactsHost => 'Anfitrión';

  @override
  String get workspaceFactsLocation => 'Ubicación';

  @override
  String get workspaceFactsTimezone => 'Zona horaria';

  @override
  String get workspaceFactsTitle => 'Concurso';

  @override
  String workspaceLoadFailedBody(String message) {
    return '$message Nada ha cambiado.';
  }

  @override
  String get workspaceLoadFailedRetry => 'Intentar de nuevo';

  @override
  String get workspaceLoadFailedTitle => 'No se pudo cargar este concurso';

  @override
  String get workspaceLoadingLabel => 'Cargando concurso';

  @override
  String get workspaceLockBody =>
      'El concurso aún se puede ver y publicar. Bloquear no lo completa ni cierra la puntuación de participantes.';

  @override
  String get workspaceLockButton => 'Bloquear administración';

  @override
  String get workspaceLockConfigItem => '• Configuración del concurso';

  @override
  String get workspaceLockLifecycle =>
      'Administración: Desbloqueado → Bloqueado';

  @override
  String get workspaceLockMatrixItem => '• La matriz y sus asignaciones';

  @override
  String get workspaceLockParticipantsItem => '• Participantes y sus roles';

  @override
  String get workspaceLockRejected =>
      'Mientras está bloqueado, estos cambios se rechazan:';

  @override
  String get workspaceLockScoresItem => '• Puntuaciones';

  @override
  String get workspaceLockTitle => '¿Bloquear administración?';

  @override
  String get workspaceNextStepFailed =>
      'No se pudo determinar el siguiente paso.';

  @override
  String get workspaceNextStepLoading => 'Determinando el siguiente paso…';

  @override
  String get workspaceNextStepUnavailable =>
      'No se pudo cargar parte de la información.';

  @override
  String get workspaceNoApiClient => 'No hay cliente de API disponible.';

  @override
  String get workspaceNotFoundBack => 'Volver a Concursos';

  @override
  String get workspaceNotFoundBody =>
      'Este enlace no coincide con un concurso en este dispositivo o en el servidor. Puede haber sido eliminado, o el enlace está incompleto.';

  @override
  String get workspaceNotFoundTitle => 'Concurso no encontrado';

  @override
  String get workspaceRetry => 'Reintentar';

  @override
  String get workspaceScoringCloseScope =>
      'Cerrar impide que los pilotos y asistentes ingresen sus propias puntuaciones.';

  @override
  String get workspaceScoringClosed => 'Cerrado';

  @override
  String get workspaceScoringOpen => 'Abierto';

  @override
  String get workspaceScoringOpenScope =>
      'Abrir permite que los pilotos y asistentes ingresen sus propias puntuaciones.';

  @override
  String get workspaceSectionActivity => 'Actividad reciente';

  @override
  String get workspaceSectionAttention => 'Requiere atención';

  @override
  String get workspaceSectionChecklist =>
      'Lista de verificación de configuración';

  @override
  String get workspaceSectionControls => 'Controles del concurso';

  @override
  String get workspaceSectionFacts => 'Datos del concurso';

  @override
  String workspaceSectionGoesHere(String label) {
    return '$label va aquí';
  }

  @override
  String get workspaceSectionInvitations => 'Invitaciones piloto';

  @override
  String get workspaceSectionNextStep => 'Siguiente paso';

  @override
  String get workspaceSectionProgress => 'Progreso de la ronda';

  @override
  String get workspaceStatusTitle => 'Estado';

  @override
  String get workspaceSuggestionDismissed =>
      'Sugerencia descartada. Volverá si pasan otras 48 horas sin puntuaciones.';

  @override
  String get workspaceTasksChoose => 'Elegir tareas';

  @override
  String get workspaceTasksLocked =>
      'La administración está bloqueada, así que las tareas no pueden cambiar hasta que la desbloquees.';

  @override
  String get workspaceTasksNeeded =>
      'Cada ronda necesita una tarea antes de poder sortear la matriz. Elígelas en la página Matriz.';

  @override
  String workspaceTasksReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rondas, todas con tarea.',
      one: '1 ronda, con tarea.',
    );
    return '$_temp0';
  }

  @override
  String workspaceTasksRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rondas',
      one: '1 ronda',
    );
    return '$_temp0';
  }

  @override
  String get workspaceTasksThen => 'Después, elige las tareas.';
}
