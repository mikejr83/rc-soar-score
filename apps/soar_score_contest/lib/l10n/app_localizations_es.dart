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
      'Aquí esperan las decisiones que tus dispositivos no pudieron tomar por sí solos.';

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
      'other': 'El concurso fue completado. Se cerró la puntuación de participantes.',
    });
    return '$_temp0';
  }

  @override
  String activityConfigurationSaved(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Guardaste la configuración del concurso',
      'other': 'La configuración del concurso fue guardada',
    });
    return '$_temp0';
  }

  @override
  String get activityEmpty => 'Aún no ha pasado nada';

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
      'other': 'La administración fue bloqueada',
    });
    return '$_temp0';
  }

  @override
  String activityMatrixDrawn(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Dibujaste la matriz',
      'other': 'La matriz fue dibujada',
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
      'Estás sin conexión. Mostrando lo que se cargó; Reintentar funciona cuando vuelvas a estar en línea.';

  @override
  String get activityPageShowEverything => 'Mostrar todo';

  @override
  String activityPilotReinstated(String actor, String pilot) {
    String _temp0 = intl.Intl.selectLogic(pilot, {
      'none': 'un piloto',
      'other': 'el piloto $pilot',
    });
    String _temp1 = intl.Intl.selectLogic(pilot, {
      'none': 'Un piloto',
      'other': 'El piloto $pilot',
    });
    String _temp2 = intl.Intl.selectLogic(actor, {
      'you': 'Rehabilitaste a $_temp0',
      'other': '$_temp1 fue rehabilitado',
    });
    return '$_temp2';
  }

  @override
  String activityPilotRetired(String actor, String pilot, int round) {
    String _temp0 = intl.Intl.selectLogic(pilot, {
      'none': 'un piloto',
      'other': 'el piloto $pilot',
    });
    String _temp1 = intl.Intl.selectLogic(pilot, {
      'none': 'Un piloto',
      'other': 'El piloto $pilot',
    });
    String _temp2 = intl.Intl.selectLogic(actor, {
      'you': 'Retiraste a $_temp0 de la ronda $round',
      'other': '$_temp1 fue retirado de la ronda $round',
    });
    return '$_temp2';
  }

  @override
  String activityPublication(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Actualizaste los resultados publicados',
      'other': 'Los resultados publicados fueron actualizados',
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
      'you': 'Corregiste una puntuación para $_temp0 en la ronda $round',
      'other': 'Se corrigió una puntuación para $_temp1 en la ronda $round',
    });
    return '$_temp2';
  }

  @override
  String activityUnlock(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Desbloqueaste la administración',
      'other': 'La administración fue desbloqueada',
    });
    return '$_temp0';
  }

  @override
  String get activityViewAll => 'Ver todo';

  @override
  String get alphaNoticeAcknowledge =>
      'Lo entiendo y no haré responsables a los desarrolladores de la aplicación.';

  @override
  String get alphaNoticeContinue => 'Continuar';

  @override
  String get alphaNoticeIntro =>
      'RC Soar Score es una versión temprana. Lea esto antes de continuar.';

  @override
  String get alphaNoticeMissing =>
      'Funcionalidades principales como la autopuntuación del piloto y el intercambio de resultados de la competición no se han completado.';

  @override
  String get alphaNoticePrimary =>
      'El software sigue en una versión temprana y no debe ser su método principal para seguir una competición y puntuar.';

  @override
  String get alphaNoticeScoring =>
      'El sistema de puntuación debería ser correcto, pero se deben realizar comprobaciones manuales.';

  @override
  String get alphaNoticeStorage =>
      'Los directores de la competición no deben esperar que esta aplicación almacene datos de la competición a largo plazo. La próxima versión podría requerir reiniciar la base de datos.';

  @override
  String get alphaNoticeTitle => 'Versión alfa';

  @override
  String get appearanceDescription =>
      'Elige un aspecto claro u oscuro, o sigue el de tu dispositivo. Esto se guarda en este dispositivo para tu cuenta y no se comparte con otros dispositivos.';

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
  String get cardsClearShown => 'Desmarcar mostrados';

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
      'Los pilotos retirados están marcados como “Retirado” en sus tarjetas.';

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
  String get cardsMarginWide => 'Amplio';

  @override
  String get cardsMarginWideHelp =>
      '10 mm desde el borde del papel, para una impresora que recorta las tarjetas.';

  @override
  String get cardsNoCards => 'Sin tarjetas';

  @override
  String cardsNoPilotMatches(String query) {
    return 'Ningún piloto coincide con “$query”.';
  }

  @override
  String get cardsNoPilotsYet => 'Aún no hay pilotos en esta competición.';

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
  String get cardsPrefill => 'Precarga';

  @override
  String get cardsPrefillHelp =>
      'Imprime las puntuaciones ya introducidas para que los pilotos puedan verificarlas.';

  @override
  String get cardsPrefillUnavailable =>
      'Aún no se han introducido puntuaciones.';

  @override
  String get cardsQrLabel => 'Código QR, escanear para ingresar puntuaciones';

  @override
  String get cardsQuarterPage => 'Tarjetas de un cuarto de página';

  @override
  String get cardsRetired => 'Retirado';

  @override
  String cardsRetiredLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pilotos están',
      one: 'piloto está',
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
  String get cardsScanToEnter => 'Escanear para ingresar puntuaciones';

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
    return 'Esta competición tiene demasiadas rondas para una tarjeta de puntuación. Una tarjeta de media página admite hasta $max rondas con la altura mínima de fila de 8 mm.';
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
  String get commonOk => 'OK';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonUndo => 'Deshacer';

  @override
  String get competitionImportBack => 'Atrás';

  @override
  String get competitionImportButton => 'Importar de GliderScore…';

  @override
  String get competitionImportCancelReading => 'Cancelar';

  @override
  String get competitionImportChoosing => 'Elige un archivo de GliderScore…';

  @override
  String competitionImportChosenCount(int count) {
    return '$count seleccionadas';
  }

  @override
  String get competitionImportCompleted => 'Marcar el concurso como Completado';

  @override
  String get competitionImportCompletedHint =>
      'Cierra el concurso: las rondas se bloquean y las rondas que no se volaron se cancelan. Déjalo desmarcado para continuar puntuando en Soar Score.';

  @override
  String get competitionImportConfirm => 'Importar';

  @override
  String get competitionImportConfirmIntro =>
      'Revisa lo que se escribirá y luego importa.';

  @override
  String get competitionImportConfirmReplace =>
      'Entiendo que lo que cambié en estos concursos después de la última importación será reemplazado.';

  @override
  String get competitionImportContinue => 'Continuar';

  @override
  String get competitionImportDoneButton => 'Hecho';

  @override
  String competitionImportFailComparison(int count, String flights) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vuelos',
      one: '1 vuelo',
    );
    return 'Soar Score no pudo reproducir las puntuaciones de GliderScore para $_temp0, por lo que no se conservó nada de esta competición. Primero: $flights.';
  }

  @override
  String get competitionImportFailConfigInvalid =>
      'Sus configuraciones no son válidas para las reglas de puntuación.';

  @override
  String competitionImportFailDrawParticipant(String pilots) {
    return 'Los pilotos que volaron o fueron sorteados no fueron elegidos en el paso de piloto (números de piloto de GliderScore $pilots). Importa de nuevo y agrégalos.';
  }

  @override
  String get competitionImportFailNoAccount =>
      'No hay una cuenta que posea el concurso.';

  @override
  String get competitionImportFailNotImportable =>
      'Esta competición no puede ser importada.';

  @override
  String get competitionImportFailOther =>
      'Algo salió mal y nada de esta competición se conservó.';

  @override
  String get competitionImportFailProfileMissing =>
      'Un participante que elegiste ya no está en tu lista.';

  @override
  String get competitionImportFailProfileUnavailable =>
      'No hay reglas de puntuación disponibles para esta clase.';

  @override
  String competitionImportFailed(String error) {
    return 'La importación falló: $error';
  }

  @override
  String get competitionImportIntro =>
      'Elige las competiciones a importar. Cada una se convierte en un concurso con sus ajustes, participantes, sorteo y puntuaciones, tal como GliderScore las mantuvo por última vez. Importar la misma competencia de nuevo reemplaza lo que se importó antes.';

  @override
  String competitionImportMismatchFlight(int round, int group, int pilot) {
    return 'vuelta $round, grupo $group, piloto $pilot';
  }

  @override
  String get competitionImportNothingImportable =>
      'Este archivo no tiene ninguna competencia que se pueda importar.';

  @override
  String get competitionImportOpen => 'Abrir';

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
      'Las configuraciones de esta competición no son válidas.';

  @override
  String get competitionImportReasonConfigMissing =>
      'Faltan las configuraciones de esta competición en el archivo.';

  @override
  String get competitionImportReasonDateMissing =>
      'Esta competición no tiene fecha.';

  @override
  String competitionImportReasonFlights(String detail) {
    return 'Algunas puntuaciones no se pueden convertir en puntuaciones de Soar Score: $detail';
  }

  @override
  String get competitionImportReasonMoved =>
      'Un vuelo fue movido a otra vuelta en GliderScore. Los vuelos movidos no se pueden importar.';

  @override
  String get competitionImportReasonNoParticipants =>
      'Nadie en esta competición puede ser importado.';

  @override
  String get competitionImportReasonNoScores =>
      'Las puntuaciones de esta competición no están en el archivo.';

  @override
  String get competitionImportReasonOther =>
      'Esta competición no puede ser importada.';

  @override
  String get competitionImportReasonReflights =>
      'Esta competición tiene un revuelo que no cubre un grupo completo. Esos no se pueden importar.';

  @override
  String get competitionImportReasonRounds =>
      'Las vueltas o vuelos de esta competición no están en un formato que se pueda importar.';

  @override
  String get competitionImportRefuseConfirm =>
      'El concurso fue cambiado en Soar Score. Confirma el reemplazo e inténtalo de nuevo.';

  @override
  String get competitionImportRefuseNotRestorable =>
      'El concurso a reemplazar no fue creado por una importación.';

  @override
  String get competitionImportRefusePublished =>
      'Sus resultados están publicados. Despublícalos primero.';

  @override
  String get competitionImportRefuseSynced =>
      'Este concurso se ha enviado al servidor y aún no se puede reemplazar.';

  @override
  String competitionImportResultFailed(String name, String reason) {
    return '$name: no importado. $reason';
  }

  @override
  String competitionImportResultRefused(String name, String reason) {
    return '$name: no importado. $reason';
  }

  @override
  String competitionImportResultReplaced(String name, int flights) {
    String _temp0 = intl.Intl.pluralLogic(
      flights,
      locale: localeName,
      other: '$flights vuelos puntuados.',
      one: '1 vuelo puntuado.',
      zero: 'Sin vuelos puntuados.',
    );
    return '$name: reemplazado con el contenido del archivo. $_temp0';
  }

  @override
  String competitionImportResultRestored(String name, int flights) {
    String _temp0 = intl.Intl.pluralLogic(
      flights,
      locale: localeName,
      other: '$flights vuelos puntuados.',
      one: '1 vuelo puntuado.',
      zero: 'Sin vuelos puntuados.',
    );
    return '$name: importado. $_temp0';
  }

  @override
  String competitionImportResultSkippedPilots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count participantes fueron excluidos porque no se eligió un piloto para ellos.',
      one: '1 participante fue excluido porque no se eligió un piloto para él.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportResultUnchanged(String name) {
    return '$name: ya está actualizado. No se cambió nada.';
  }

  @override
  String competitionImportRowDetails(String date, String className, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participantes',
      one: '1 participante',
    );
    return '$date · $className · $_temp0';
  }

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
  String get competitionImportSaving => 'Importando…';

  @override
  String get competitionImportSelectAll => 'Seleccionar todo';

  @override
  String get competitionImportSelectNone => 'Seleccionar ninguno';

  @override
  String get competitionImportSummaryCheck =>
      'Soar Score recalcula cada vuelo y lo compara con la puntuación de GliderScore. Si uno difiere, no se conserva nada de esa competición.';

  @override
  String competitionImportSummaryCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count concursos se marcarán como Completados.',
      one: '1 concurso se marcará como Completado.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportSummaryContests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se crearán $count concursos.',
      one: 'Se creará 1 concurso.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportSummaryFlights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vuelos puntuados serán importados.',
      one: '1 vuelo puntuado será importado.',
      zero: 'No se importarán vuelos puntuados.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportSummaryPilots(int added, int updated) {
    return 'Se agregarán $added participantes y se actualizarán $updated.';
  }

  @override
  String competitionImportSummaryReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count concursos serán reemplazados.',
      one: '1 concurso será reemplazado.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportSummaryUnchanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count concursos ya están actualizados.',
      one: '1 concurso ya está actualizado.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportTargetChanges(int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores puntuaciones introducidas',
      one: '1 puntuación introducida',
      zero: 'sin puntuaciones introducidas',
    );
    return 'Cambiado en Soar Score desde: $_temp0. La importación las reemplaza.';
  }

  @override
  String competitionImportTargetNumberMatch(
    int number,
    String name,
    String date,
  ) {
    return 'Existe un concurso importado del número de competición $number: \"$name\", $date. Esta competición no tiene id para saber si es la misma.';
  }

  @override
  String get competitionImportTargetPublished =>
      'Sus resultados están publicados. Despublícalos antes de importar de nuevo.';

  @override
  String competitionImportTargetReplaces(String name) {
    return 'Importado antes como \"$name\". Importar reemplaza ese concurso y conserva su lugar en tu lista.';
  }

  @override
  String competitionImportTargetSame(String name) {
    return 'Es la misma competición: reemplazar \"$name\"';
  }

  @override
  String get competitionImportTargetSynced =>
      'Este concurso se ha enviado al servidor y aún no se puede reemplazar. Elimínalo para importar el concurso de nuevo.';

  @override
  String get competitionImportTargetUnchanged =>
      'Importado anteriormente y el archivo no ha cambiado. No se escribirá nada.';

  @override
  String get competitionImportTitle => 'Importar competiciones de GliderScore';

  @override
  String competitionImportWarningLanding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count valores de aterrizaje no están en la tabla de aterrizaje y se excluyen.',
      one: '1 valor de aterrizaje no está en la tabla de aterrizaje y se excluye.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningOther(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas más: se ajustaron configuraciones',
      one: '1 nota más: se ajustó una configuración',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningReflights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count re-vuelos se importan como grupos extra después de los grupos regulares de sus rondas.',
      one: '1 re-vuelo se importa como un grupo extra después de los grupos regulares de su ronda.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningRestart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count vuelos tienen un reinicio de motor que GliderScore no contó. Sus puntuaciones se conservan.',
      one: '1 vuelo tiene un reinicio de motor que GliderScore no contó. Su puntuación se conserva.',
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
      'Los equipos se llaman Equipo 1, Equipo 2, etc., porque GliderScore no tiene nombres de equipo. Puedes renombrarlos después.';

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
  String get configActionLeaving => 'Salida';

  @override
  String get configAdminLockedBody =>
      'La configuración es de solo lectura mientras la administración está bloqueada. Desbócala desde el Espacio de trabajo.';

  @override
  String get configAdminLockedTitle => 'Administración bloqueada';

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
  String get configBarMatrixChip => 'Desactualiza la matriz dibujada';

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
      other: '$count configuraciones necesitan',
      one: '1 configuración necesita',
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
      'La configuración es de solo lectura. Solo quedan correcciones de puntuación, y estas se realizan en la página de Puntuación.';

  @override
  String get configCompletedTitle => 'Concurso completado';

  @override
  String configDefaultMatches(String label) {
    return 'Cada opción coincide con el $label';
  }

  @override
  String get configDetailsSaved => 'Detalles del concurso guardados.';

  @override
  String get configDiscardAndLeave => 'Descartar y salir';

  @override
  String get configFixTurnOffTeamProtection =>
      'Desactivar la protección del equipo';

  @override
  String get configFixedChip => 'Fijo';

  @override
  String configFixedChipSemantics(String reason) {
    return 'Fijo: $reason';
  }

  @override
  String get configGoToMatrix => 'Ir a la matriz';

  @override
  String get configGoToWorkspace => 'Ir al Espacio de trabajo';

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
      'No se ha elegido ninguna tabla de aterrizaje. Los jueces no pueden registrar bonificaciones de aterrizaje hasta que se establezca una.';

  @override
  String get configLandingNone => 'Ninguna';

  @override
  String configLandingNotDefault(
    String defaultLabel,
    String name,
    String unit,
  ) {
    return 'No es la $defaultLabel ($name). No pasa nada; cualquier tabla funciona para cualquier disciplina. La unidad es $unit.';
  }

  @override
  String get configLandingOutdatesMatrix =>
      'Al guardar, la matriz dibujada quedará desactualizada.';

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
    return 'Tienes ${count}SMART_ARB_PH_1__ sin guardar en $sections. $action los descarta.';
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
      'Este concurso no tiene una configuración guardada y su disciplina no puede elegirse en esta página. Crea el concurso de nuevo con el asistente de Nuevo concurso para establecerla.';

  @override
  String get configNotSavedTitle => 'Configuración aún no guardada';

  @override
  String configNoteCleared(String label, String saved) {
    return '$label ($saved) está oculto y se borrará al guardar.';
  }

  @override
  String configNoteDropOne(String round1) {
    return 'Descartar la peor ronda después de la ronda $round1.';
  }

  @override
  String configNoteDropTwo(String round1, String round2) {
    return 'Descartar la peor ronda después de la ronda $round1, y una segunda después de la ronda $round2.';
  }

  @override
  String get configNoteDropsChecked =>
      'Verificado contra las rondas dibujadas en la página de la Matriz.';

  @override
  String configNoteDuration(String display, int seconds) {
    return 'Introducido como minutos:segundos. $display = $seconds s.';
  }

  @override
  String configNoteExample(String result, String mode) {
    return 'Ejemplo: 987.654 → ${result}SMART_ARB_PH_1__';
  }

  @override
  String configNoteHouseRule(String label, String official, String seconds) {
    return '$label: ${official}SMART_ARB_PH_2__.';
  }

  @override
  String get configNoteMotorRestart =>
      'Una ronda con reinicio del motor no se puede descartar (Modo de reinicio del motor: Permitido, no descartado).';

  @override
  String get configNoteNoDrops => 'No se descartan rondas.';

  @override
  String get configNoteNumbersFixed =>
      'Los números asignados en el sorteo no cambian.';

  @override
  String get configNoteRecalculates =>
      'Al guardar, se recalculan todos los resultados.';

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
      'No disponible con Hombres contra Hombres sembrados. Los grupos sembrados se forman por puntuación, por lo que los compañeros de equipo pueden tener que volar juntos.';

  @override
  String get configNoteTeamProtectionSize =>
      'Los grupos por ronda, configurados en la página de la Matriz, deben ser al menos del tamaño del equipo más grande.';

  @override
  String get configNoteTruncated => '(truncado)';

  @override
  String get configNoteUseManOnMan => 'Usar Hombres contra Hombres en su lugar';

  @override
  String get configOpenLandings => 'Abrir aterrizajes';

  @override
  String get configOpenParticipants => 'Abrir participantes';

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
      'Los ajustes estructurales, las opciones de disciplina y la tabla de aterrizaje están fijos. Los ajustes de puntuación aún pueden cambiar; al guardarlos se recalculan todos los resultados.';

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
  String configUpdatedRevision(int revision) {
    return 'La revisión $revision se guardó desde otro dispositivo. Esta página ahora muestra la versión más reciente. Tus cambios sin guardar se conservan; revísalos antes de guardar de nuevo.';
  }

  @override
  String get configUpdatedText =>
      'Este concurso se modificó desde otro dispositivo. Esta página ahora muestra la versión más reciente. Tus cambios sin guardar se conservan.';

  @override
  String get configUpdatedTitle => 'Configuración actualizada';

  @override
  String contestDateRange(String start, String end) {
    return 'De $start a $end';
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
    return 'El sorteo ya se ha realizado. $name se añadirá al concurso. Colócalos en un grupo desde la página de la Matriz. También es posible un nuevo sorteo.';
  }

  @override
  String get contestParticipantsAddConfirm => 'Añadir participante';

  @override
  String contestParticipantsAddFailedRetry(String failure) {
    return '$failure No se añadió nada. Volver a intentarlo no los añadirá dos veces.';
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
      'Cambiar en Configuración.';

  @override
  String contestParticipantsChangeRoleBody(
    String roleName,
    String name,
    String verb,
    String classCleared,
  ) {
    return '$roleName es un rol no volador, por lo que ${name}SMART_ARB_PH_2__ filas de puntuación$classCleared.';
  }

  @override
  String get contestParticipantsChangeRoleConfirm => 'Cambiar rol';

  @override
  String get contestParticipantsChangeRoleDrawNote =>
      'Sus lugares en el sorteo se eliminarán al guardar, y el sorteo necesitará redarse.';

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
      'El rol, la clase y el equipo alimentan la matriz, por lo que están desactivados mientras está bloqueado. Añadir y quitar personas también está desactivado.';

  @override
  String get contestParticipantsLockedTitle =>
      'La administración está bloqueada. Desbloquéala para hacer cambios.';

  @override
  String get contestParticipantsMinPilots =>
      'Añade al menos 2 pilotos de puntuación antes del sorteo.';

  @override
  String contestParticipantsMissingClass(String name) {
    return '$name: introducir una clase';
  }

  @override
  String get contestParticipantsMissingClassText =>
      'Los resultados se agrupan por clase. Esto no impide guardar, sortear o puntuar.';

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
      'No hay opciones de participantes activadas.';

  @override
  String contestParticipantsOptionsOn(String options, String verb) {
    return '${options}SMART_ARB_PH_1__ activadas.';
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
    return '$name se añadió al último grupo que podía aceptarlos en ${count}SMART_ARB_PH_2__.';
  }

  @override
  String get contestParticipantsReadOnlyText =>
      'Este concurso está completado. No se pueden cambiar los participantes.';

  @override
  String contestParticipantsRecalculatedText(String names) {
    return '$names cambiado. Todos los resultados se recalcularán.';
  }

  @override
  String get contestParticipantsRecalculatedTitle =>
      'Los resultados se recalculan';

  @override
  String get contestParticipantsRedoDraw => 'Rehacer el sorteo';

  @override
  String contestParticipantsRedoDrawText(
    String names,
    String wasWere,
    String hasHave,
  ) {
    return '${names}SMART_ARB_PH_1__ en el sorteo y $hasHave sin puntuaciones, por lo que sus lugares fueron eliminados de él. Los grupos no están equilibrados para los pilotos que quedan hasta que la matriz se vuelva a sortear.';
  }

  @override
  String get contestParticipantsRedoDrawTitle => 'El sorteo necesita rehacerse';

  @override
  String contestParticipantsRedrawBody(String name) {
    return 'No se han introducido puntuaciones, por lo que la matriz puede volver a sortearse para incluir a $name de forma justa. O mantener la matriz tal como está: $name se añadirá entonces al último grupo de cada ronda, dentro de los tamaños de grupo del concurso y la protección de equipos.';
  }

  @override
  String get contestParticipantsRedrawDo => 'Volver a sortear';

  @override
  String get contestParticipantsRedrawKeep => 'Mantener la matriz';

  @override
  String contestParticipantsRedrawTitle(String name) {
    return '¿Volver a sortear la matriz con $name?';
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
    return '${names}SMART_ARB_PH_1__ en el sorteo. Sus lugares en él también se eliminarán, y el sorteo necesitará redarse.';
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
    return '${names}SMART_ARB_PH_1__ eliminados de este concurso.';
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
    return '$saved guardados. $failed no guardados. Se conservan los valores introducidos.';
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
      'Alguien cambió a este participante. Actualiza para continuar.';

  @override
  String get contestParticipantsTryAgain => 'Intentar de nuevo';

  @override
  String get contestParticipantsUnlock => 'Desbloquear';

  @override
  String get contestParticipantsUnplacedText =>
      'Colócalos en el último grupo de cada ronda, o colócalos desde la página de Matriz. También es posible un nuevo sorteo.';

  @override
  String contestParticipantsUnplacedTitle(String names, String isnt) {
    return '${names}SMART_ARB_PH_1__ colocados aún';
  }

  @override
  String contestParticipantsUnsavedChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participantes',
      one: '1 participante',
    );
    return 'Cambios no guardados en $_temp0';
  }

  @override
  String contestParticipantsZeroedRounds(
    String rounds,
    String wasWere,
    String where,
  ) {
    return '${rounds}SMART_ARB_PH_1__ ya puntuaron, por lo que recibieron un cero $where. Corrige las puntuaciones en Puntuación si es necesario.';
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
  String get createContestLabel => 'Crear concurso';

  @override
  String get delistDialogBody =>
      'La retirada elimina la publicación de la vista pública. Un administrador del sistema aprueba o deniega la solicitud, y puedes retirarla mientras esté pendiente. Nada en el concurso se vuelve de solo lectura mientras haya una solicitud pendiente.';

  @override
  String get delistDialogConfirm => 'Solicitar retirada';

  @override
  String get delistDialogReasonLabel => 'Motivo (opcional)';

  @override
  String get delistDialogTitle => '¿Solicitar retirada?';

  @override
  String directoryCopyFailed(String name) {
    return 'No se pudo añadir $name desde el directorio. Inténtalo de nuevo.';
  }

  @override
  String get discardRecoveryConfirm => 'Cancelar entrada y descartar';

  @override
  String get discardRecoveryFailed =>
      'No se pudo solicitar el descarte. Actualiza e inténtalo de nuevo.';

  @override
  String get discardRecoveryMessage =>
      'Una entrada de puntuación incompleta impide descartar esta puntuación. ¿Cancelar esa entrada y descartar la puntuación? Si el resto de la entrada llega más tarde, se registrará como un conflicto.';

  @override
  String get discardRecoveryQueued => 'Solicitud de descarte en cola.';

  @override
  String get discardRecoveryTitle => 'Entrada de puntuación incompleta';

  @override
  String get discardedScoreWriteExplanation =>
      'Esta entrada llegó después de que se descartara la puntuación. Mantén el estado aceptado para preservar el descarte. Si se necesita una puntuación, introdúcela en la página de puntuación.';

  @override
  String get drawCancelButton => 'Cancelar dibujo';

  @override
  String get drawCancelFailed =>
      'No se pudo contactar al servidor para cancelar. El dibujo sigue en ejecución. Inténtalo de nuevo.';

  @override
  String get drawCancelled => 'Dibujo cancelado. No se cambió nada.';

  @override
  String get drawCancelling => 'Cancelando…';

  @override
  String drawProgress(int percent, int seed, int seedCount) {
    return 'Dibujando la matriz: $percent% (semilla $seed de $seedCount)';
  }

  @override
  String get drawProgressStarting => 'Iniciando el dibujo…';

  @override
  String get drawRunningNote =>
      'Puedes cancelar el dibujo. Nada cambia hasta que termine.';

  @override
  String get exportContestButton => 'Exportar…';

  @override
  String get exportDialogDescription =>
      'Guarda todo el concurso en un archivo .rcsoar, para soporte técnico o como copia de seguridad. No se envía nada a ningún lugar.';

  @override
  String exportDialogTitle(String name) {
    return 'Exportar $name';
  }

  @override
  String get exportFailed => 'No se pudo exportar el concurso.';

  @override
  String exportFailedWithReason(String reason) {
    return 'No se pudo exportar el concurso. $reason';
  }

  @override
  String exportFileSaveFailed(String reason) {
    return 'No se pudo guardar el concurso en un archivo. $reason';
  }

  @override
  String get exportForSupportSubtitle =>
      'Para encontrar un problema. El archivo conserva las direcciones de correo electrónico y todos los demás datos del concurso e incluye el registro de la aplicación y los detalles de esta instalación.';

  @override
  String get exportForSupportTitle => 'Exportar para soporte técnico';

  @override
  String get exportNotice =>
      'El archivo no está cifrado. Cualquier persona que lo tenga puede leer el concurso. Envíelo solo a personas de confianza.';

  @override
  String get exportRedactionSubtitle =>
      'Desactive esto para una copia de seguridad completa. Los nombres, clubes y puntuaciones se conservan de todos modos.';

  @override
  String get exportRedactionTitle =>
      'Eliminar direcciones de correo electrónico';

  @override
  String get exportSaveButton => 'Guardar archivo…';

  @override
  String exportSaved(String name) {
    return 'Se guardó $name';
  }

  @override
  String get fileOperationRetryHint => 'Elija otro lugar e inténtelo de nuevo.';

  @override
  String get importButton => 'Importar concurso…';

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
      'Importado como copia local. No se sincroniza.';

  @override
  String importFailed(String reason) {
    return 'No se importó el concurso. $reason';
  }

  @override
  String importFileRefused(String name, String reason) {
    return 'No se puede importar $name. $reason';
  }

  @override
  String get importModeEditableNotice =>
      'Pertenece a la cuenta en uso, como un concurso creado aquí. La instalación original puede seguir ejecutando el concurso hasta que se mueva aquí, y la sincronización puede rechazarse hasta entonces.';

  @override
  String get importModeEditableTitle => 'Importar como copia editable';

  @override
  String get importModeInspectionNotice =>
      'Se conserva solo en este equipo. Nada de lo que haga con él se envía al servicio, sin importar quién esté iniciado en sesión.';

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
    return 'Exportado $exportedAt. $_temp0, $_temp1, $_temp2. Se eliminaron las direcciones de correo electrónico.';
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
    return 'Exportado $exportedAt desde $source. $_temp0, $_temp1, $_temp2. Se eliminaron las direcciones de correo electrónico.';
  }

  @override
  String get importedChipLabel => 'Importado de GliderScore';

  @override
  String importedChipTooltip(String date) {
    return 'Importado de GliderScore el $date';
  }

  @override
  String get importedContestNoteBody =>
      'El sorteo, las puntuaciones, los revuelos y las retiradas son como los mantenía GliderScore cuando se creó el archivo. Importar la competición de nuevo los reemplaza.';

  @override
  String get importedContestNoteNoLanes =>
      'GliderScore no usó carriles, por lo que no se establecen ninguno.';

  @override
  String importedContestNoteTitle(String date) {
    return 'Importado de GliderScore el $date';
  }

  @override
  String get inspectionChipLabel => 'Copia importada, no sincronizada';

  @override
  String get inspectionNotice =>
      'Este concurso se importó para inspección. Permanece en este equipo: nada de su contenido se envía al servicio, sin importar quién esté iniciado en sesión.';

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
    return '$have de $_temp0 un código QR. Al enviar, se crean los restantes y se envía el enlace por correo electrónico a los pilotos que tienen una dirección.';
  }

  @override
  String invitationsCoverageAll(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Todos los $total pilotos tienen',
      one: 'El piloto tiene',
    );
    return '$_temp0 un código QR. Imprime las tarjetas de piloto para distribuirlas, o vuelve a enviar para reenviar el enlace por correo electrónico.';
  }

  @override
  String get invitationsLinkCopied => 'Enlace copiado.';

  @override
  String get invitationsLoadFailed =>
      'No se pudieron cargar las invitaciones. Comprueba la conexión e inténtalo de nuevo.';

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
      'Agrega pilotos al concurso para enviar invitaciones.';

  @override
  String get invitationsNotReady => 'Las invitaciones aún se están cargando.';

  @override
  String get invitationsOffline =>
      'Está sin conexión, por lo que no se pueden enviar invitaciones ahora.';

  @override
  String get invitationsOnlyPilots => 'Solo los pilotos reciben invitaciones.';

  @override
  String get invitationsOpenCards => 'Abrir tarjetas de piloto';

  @override
  String get invitationsResultClose => 'Cerrar';

  @override
  String get invitationsResultLead =>
      'Los enlaces y códigos QR están listos. Copie los enlaces de estos pilotos o imprima sus tarjetas para entregarlas.';

  @override
  String get invitationsResultLimit =>
      'Se alcanzó el límite horario de correos electrónicos. Vuelva a enviar más tarde';

  @override
  String get invitationsResultNoAddress =>
      'No hay dirección de correo electrónico registrada';

  @override
  String get invitationsResultNotSent => 'Correo electrónico no enviado';

  @override
  String get invitationsResultServiceDown =>
      'No se pudo enviar el correo electrónico ahora, por lo que nadie recibió un correo electrónico. Los enlaces y códigos QR están listos: cópielos o imprima las tarjetas, o envíe de nuevo más tarde.';

  @override
  String get invitationsResultTitle =>
      'Algunos pilotos no recibieron un correo electrónico';

  @override
  String get invitationsResultUnknown => 'Es posible que se haya enviado o no';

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
  String get invitationsSectionTitle => 'Invitaciones a pilotos';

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
          '$count de estos pilotos recibieron un correo electrónico antes y volverán a recibirlo.',
      one: '1 de estos pilotos recibió un correo electrónico antes y volverá a recibirlo.',
    );
    return '$_temp0';
  }

  @override
  String get invitationsSendEmailNote =>
      'A los pilotos con una dirección de correo electrónico registrada se les enviará su enlace desde la dirección de notificaciones. Las respuestas a esa dirección no se leerán. El enlace y el código QR funcionan sin importar lo que ocurra con el correo electrónico.';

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
          '$count pilotos no tienen dirección de correo electrónico registrada.',
      one: '1 piloto no tiene dirección de correo electrónico registrada.',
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
      other: '$emailed pilotos recibieron un correo electrónico.',
      one: '1 piloto recibió un correo electrónico.',
      zero: 'Nadie recibió un correo electrónico.',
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
    return '$_temp0. $emailed confirmados por correo electrónico, $unknown no confirmados: es posible que hayan recibido un correo electrónico o no, así que compruebe antes de enviar de nuevo.';
  }

  @override
  String get invitationsServerUnreachable =>
      'No se puede acceder al servidor, por lo que no se pueden enviar invitaciones ahora.';

  @override
  String get landingCheckingSignIn => 'Verificando inicio de sesión…';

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
      'Cualquier tabla sirve para cualquier disciplina. Verifique que la unidad coincida con cómo miden sus jueces.';

  @override
  String get landingPickerPreview => 'Vista previa';

  @override
  String get landingPickerProfileDefault => 'Predeterminado del perfil';

  @override
  String get landingPickerTitle => 'Elija una tabla de aterrizaje';

  @override
  String get landingPickerUse => 'Usar esta tabla';

  @override
  String get landingPublicSite => 'Sitio público de concursos';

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
  String get landingTagline =>
      'Gestiona y puntúa concursos de planeadores a motor.';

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
    return '$name será eliminada.';
  }

  @override
  String get landingsDeleteConfirmTitle => '¿Eliminar tabla de aterrizajes?';

  @override
  String landingsDeleteTooltip(String name) {
    return 'Eliminar $name';
  }

  @override
  String get landingsEmpty => 'Aún no hay tablas de aterrizaje.';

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
  String get landingsLoading => 'Cargando tablas de aterrizaje';

  @override
  String get landingsLockedInUse =>
      'Bloqueada: un concurso utiliza esta tabla, por lo que no se puede eliminar.';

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
      'No se pudo guardar el idioma. Se aplicará hasta que cierre la aplicación.';

  @override
  String get matrixActionLocked =>
      'La administración está bloqueada. Desbloquea la competición para añadir o redibujar rondas.';

  @override
  String get matrixActionNotEditable =>
      'Las rondas se pueden añadir o redibujar desde el primer dibujo hasta que la competición esté completa.';

  @override
  String get matrixActionReload =>
      'Recarga el concurso antes de realizar la matriz.';

  @override
  String get matrixAddAction => 'Añadir rondas';

  @override
  String get matrixAddActionBusy => 'Añadiendo rondas…';

  @override
  String get matrixAddConfirmTitle => '¿Añadir rondas?';

  @override
  String matrixAddIntro(int last) {
    return 'Las nuevas rondas continúan después de la ronda $last. Los pilotos que ya se han enfrentado se mantienen separados como en el primer dibujo, y el resumen de equidad cuenta todas las rondas. Los pilotos retirados no se dibujan.';
  }

  @override
  String get matrixAddRoundsButton => 'Añadir rondas';

  @override
  String matrixAddRoundsNote(String span) {
    return 'Dibuja $span.';
  }

  @override
  String get matrixAddTitle => 'Añadir rondas';

  @override
  String get matrixAdditionalChosenHelp =>
      'Añade una columna para cada elemento que marques';

  @override
  String get matrixAdditionalDefaultHelp =>
      'Columnas de Club, ID FAI e ID Nacional';

  @override
  String get matrixAdditionalInfo => 'Información adicional del piloto';

  @override
  String get matrixAdditionalKept =>
      'Se mantienen como se configuraron. Se aplican de nuevo cuando el modo compacto está desactivado.';

  @override
  String get matrixAdditionalUnavailable => 'No disponible en modo compacto';

  @override
  String get matrixAdvancedSaveFailed =>
      'No se pudo guardar la selección de la sección. Se aplicará hasta que cierre la aplicación.';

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
      'Ningún piloto vuela en el último grupo de una ronda y en el primer grupo de la siguiente.';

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
      'La configuración ha cambiado desde este sorteo';

  @override
  String get matrixConfigFromTitle => 'Desde la configuración del concurso';

  @override
  String get matrixConfigReadOnlyNote =>
      'Solo lectura aquí. Cambie estos en Configuración.';

  @override
  String get matrixConfigRevisionLabel => 'Revisión de la configuración';

  @override
  String get matrixConfirmAddNote =>
      'Las rondas se pueden volver a agregar más tarde. Las nuevas rondas se pueden redibujar hasta que tengan puntuaciones.';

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
    return '$count pilotos puntuadores';
  }

  @override
  String get matrixConfirmRedrawNote =>
      'Las rondas reemplazadas no se pueden restaurar. Las rondas con puntuaciones no se tocan.';

  @override
  String matrixConfirmReplaces(String span) {
    return 'Redibuja $span';
  }

  @override
  String matrixConfirmRevision(int revision) {
    return 'Revisión actual de la matriz $revision';
  }

  @override
  String get matrixConflictFirstBody =>
      'Ya se ha realizado una matriz para este concurso, o el concurso ya no se puede realizar. Recarga para ver el estado actual. Tus valores se mantienen hasta que recargues.';

  @override
  String get matrixConflictTitle => 'Este concurso ha cambiado en el servidor';

  @override
  String get matrixContinued => ' (continuación)';

  @override
  String get matrixCopySeedTooltip => 'Copiar semilla aleatoria';

  @override
  String get matrixDetailAlgorithm => 'Algoritmo';

  @override
  String get matrixDetailConfigurationRevision =>
      'Revisión de la configuración';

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
      'Los números de los pilotos del concurso se asignan mediante este sorteo.';

  @override
  String matrixDrawConfirmRounds(int count, String rounds) {
    return '${count}SMART_ARB_PH_1__';
  }

  @override
  String get matrixDrawConfirmRoundsWord => 'rondas';

  @override
  String get matrixDrawConfirmSeededRounds => 'rondas preliminares con semilla';

  @override
  String get matrixDrawConfirmTitle => '¿Sortear la matriz?';

  @override
  String get matrixDrawConfirmWarning =>
      'La matriz no se puede deshacer. Las rondas sin puntuar pueden volver a sortearse después.';

  @override
  String get matrixDrawDetails => 'Detalles de la matriz';

  @override
  String get matrixDrawFirstTitle => 'Realizar la primera matriz';

  @override
  String get matrixDrawn => 'Matriz generada.';

  @override
  String matrixDriftBanner(String differences) {
    return '$differences La matriz no ha cambiado. Redibuje las rondas sin puntuar para aplicar estos cambios; las rondas con puntuaciones conservan su dibujo.';
  }

  @override
  String matrixDriftBannerBlocked(String differences, String reason) {
    return '$differences La matriz no ha cambiado. $reason';
  }

  @override
  String matrixDropSemantics(int dropNumber) {
    return 'El descarte $dropNumber comienza después de esta ronda';
  }

  @override
  String matrixDropTooltip(int dropNumber) {
    return 'Descartar $dropNumber: la puntuación más baja de la ronda se descarta una vez que esta ronda esté completa';
  }

  @override
  String get matrixEdited => 'Editado';

  @override
  String get matrixErrorsKept =>
      'Tus valores se conservan. No se ha realizado ninguna matriz.';

  @override
  String get matrixExactlyOnce =>
      'Cada piloto de puntuación aparece exactamente una vez en esta ronda';

  @override
  String get matrixFaiId => 'ID FAI';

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
    return '$unmet parejas no encontradas · máx $maxRepeats× · DAM $mad';
  }

  @override
  String get matrixFairnessPairsTitle =>
      'Parejas de pilotos por número de encuentros';

  @override
  String get matrixFairnessScale =>
      'El 0% es el promedio de sorteos aleatorios, el 100% es lo mejor posible.';

  @override
  String get matrixFairnessScore => 'PUNTAJE DE EQUIDAD';

  @override
  String get matrixFindName => 'Buscar piloto por nombre';

  @override
  String get matrixFindNameOrNumber => 'Buscar piloto por nombre o número';

  @override
  String matrixFixFields(int count, String plural) {
    return 'Corrige $count campo$plural antes de realizar la matriz';
  }

  @override
  String matrixGridCellSemantics(int round, String group, int count) {
    return 'Ronda $round, grupo $group, $count pilotos';
  }

  @override
  String get matrixGridGroups => 'Grupos';

  @override
  String get matrixGridLabel =>
      'Matriz de cuadrícula, se desplaza en ambas direcciones';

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
    return 'Clasificados hombre contra hombre: solo se sortean ahora las $rounds rondas preliminares. Las rondas clasificadas se sortearán más tarde a partir de los resultados preliminares.';
  }

  @override
  String matrixGroupSize(int size, String word) {
    return '${size}SMART_ARB_PH_1__';
  }

  @override
  String get matrixGroupSizesEnter =>
      'Introduce los grupos por ronda para ver los tamaños de grupo.';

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
  String get matrixJumpFirst => 'Ir al primero';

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
  String get matrixLiveNoMatches => 'No hay coincidencias de pilotos.';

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
  String get matrixMaxRepeatsLabel => 'Repeticiones máximas';

  @override
  String get matrixMaxRepeatsSub => 'máximo de encuentros de una pareja';

  @override
  String matrixMeanAbsDeviation(String value) {
    return 'Desviación absoluta media $value';
  }

  @override
  String get matrixMeetsAll =>
      'Se encuentra con todos los demás pilotos al menos una vez.';

  @override
  String matrixMoveBlockAlready(int round) {
    return 'El piloto ya vuela en este grupo en la ronda $round.';
  }

  @override
  String get matrixMoveBlockCurrent =>
      'El piloto vuela actualmente en este grupo.';

  @override
  String get matrixMoveBlockGroupLocked =>
      'Este grupo está bloqueado. Desbloquea el grupo primero.';

  @override
  String get matrixMoveBlockRoundLocked =>
      'Esta ronda está bloqueada. Desbloquea la ronda primero.';

  @override
  String get matrixMoveBlockTeam =>
      'La protección de equipo está activada y un compañero de equipo vuela en este grupo.';

  @override
  String get matrixMoveCancel => 'Cancelar';

  @override
  String get matrixMoveChanged =>
      'La matriz o la competición han cambiado desde que se cargó esta página. No se ha movido nada. Recarga para ver la matriz actual.';

  @override
  String get matrixMoveChecking => 'Comprobando puntuaciones…';

  @override
  String get matrixMoveConfirm => 'Mover piloto';

  @override
  String get matrixMoveConfirmDiscard => 'Descartar puntuación y mover';

  @override
  String matrixMoveFrom(int round, String group) {
    return 'Ahora vuela en la ronda $round, grupo $group.';
  }

  @override
  String matrixMoveFromLane(int round, String group, int lane) {
    return 'Ahora vuela en la ronda $round, grupo $group, carril $lane.';
  }

  @override
  String get matrixMoveGroupHeading => 'Mover al grupo';

  @override
  String matrixMoveGroupLabel(String group) {
    return 'Grupo $group';
  }

  @override
  String get matrixMoveGroupRequired => 'Elige un grupo para mover al piloto.';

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
      'La administración está bloqueada. Desbloquea el concurso para mover un piloto.';

  @override
  String get matrixMoveMenu => 'Mover';

  @override
  String get matrixMoveNetwork =>
      'Soar Score no puede conectar con el servidor. No se ha movido nada. Inténtalo de nuevo.';

  @override
  String get matrixMoveNotEditable =>
      'Los pilotos se pueden mover una vez que se ha realizado el sorteo y hasta que el concurso esté completo.';

  @override
  String get matrixMoveNotIdeal => 'No ideal';

  @override
  String get matrixMoveReasonHasScores =>
      'Los pilotos de este grupo ya tienen puntuaciones.';

  @override
  String get matrixMoveReasonHelp =>
      'Obligatorio. Se conserva con el movimiento en el historial.';

  @override
  String get matrixMoveReasonLabel => 'Motivo';

  @override
  String get matrixMoveReasonRequired => 'Introduce un motivo.';

  @override
  String get matrixMoveReasonRoundCompleted =>
      'Esta ronda parece estar completada.';

  @override
  String get matrixMoveReasonTeammate =>
      'Un compañero de equipo vuela en este grupo.';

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
      'Este vuelo tiene una puntuación. Mover al piloto la descartará: la puntuación se quedará en el historial como un reinicio y ya no contará. Esta no es la forma estándar de corregir un vuelo, así que comprueba que quieres esto antes de continuar.';

  @override
  String matrixMoveScoresFailed(String error) {
    return 'No se pudieron verificar las puntuaciones, por lo que el piloto no se ha movido. $error';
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
      'La matriz no se ha realizado y la página no ha cambiado. Tus valores se conservan.';

  @override
  String get matrixNetworkTitle => 'No se pudo conectar con el servidor';

  @override
  String matrixNeverMeets(int count) {
    return 'Nunca se encuentra con ($count)';
  }

  @override
  String matrixNoGroupWith(String name) {
    return 'Pilotos en ningún grupo con $name.';
  }

  @override
  String get matrixNoMatrixIntro =>
      'No se ha realizado ninguna matriz de vuelo para este concurso. Realiza la primera matriz aquí; después puedes añadir rondas y volver a realizar las rondas sin puntuaciones.';

  @override
  String get matrixNoMatrixTitle => 'Aún no se ha realizado ninguna matriz';

  @override
  String matrixNoPilotMatches(String query) {
    return 'No hay coincidencias de pilotos para “$query”';
  }

  @override
  String get matrixNoTeam => 'Sin equipo';

  @override
  String matrixNonFlyingExcluded(int count, String plural) {
    return '$count participante$plural no volador excluido.';
  }

  @override
  String matrixNoteEdited(int configured) {
    return 'Difiere del valor sugerido ($configured). Cambiarlo aquí no modifica la configuración del concurso.';
  }

  @override
  String matrixNoteFrom(String source, String text) {
    return 'De $source: $text';
  }

  @override
  String get matrixNoteNoValue =>
      'La configuración del concurso no tiene valor. Introdúcelo aquí o establécelo en Configuración.';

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
      'Primero los más frecuentes. Las repeticiones están marcadas.';

  @override
  String get matrixPilotActions => 'Acciones del piloto';

  @override
  String matrixPilotMoved(String name) {
    return '$name ha sido movido.';
  }

  @override
  String matrixPilotNo(String number) {
    return 'N.º $number';
  }

  @override
  String get matrixPilotsInDrawLabel => 'Pilotos en el sorteo';

  @override
  String matrixPilotsInDrawValue(int count, String plural) {
    return '$count piloto$plural de puntuación';
  }

  @override
  String matrixPilotsMatch(int count, String plural, String es) {
    return '$count piloto$plural coincidencia$es';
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
  String get matrixReasonHint => 'Se conserva en el historial de la matriz';

  @override
  String get matrixReasonLabel => 'Motivo (opcional)';

  @override
  String get matrixRedrawAction => 'Redibujar rondas';

  @override
  String get matrixRedrawActionBusy => 'Redibujando rondas…';

  @override
  String get matrixRedrawAllScored =>
      'Todas las rondas tienen puntuación, por lo que no hay nada que redibujar.';

  @override
  String get matrixRedrawButton => 'Redibujar rondas sin puntuar';

  @override
  String get matrixRedrawConfirmTitle => '¿Redibujar rondas sin puntuar?';

  @override
  String matrixRedrawGroupLocked(int round) {
    return 'Un grupo de la ronda $round está bloqueado. Desbloquéalo antes de redibujar.';
  }

  @override
  String matrixRedrawIntro(String span) {
    return 'Reemplaza las $span sin puntuar. Las rondas anteriores permanecen como están y cuentan para quién se ha enfrentado a quién. Los pilotos retirados no se dibujan. Cada redibujado usa una nueva semilla aleatoria a menos que la configures en Avanzado.';
  }

  @override
  String matrixRedrawRoundLocked(int round) {
    return 'La ronda $round está bloqueada. Desbóquela antes de redibujar.';
  }

  @override
  String matrixRedrawRoundsNote(String span) {
    return 'Dibuja $span en lugar de las rondas sin puntuar.';
  }

  @override
  String matrixRedrawRoundsRemoved(String span, String removed) {
    return 'Dibuja $span. $removed se eliminarán.';
  }

  @override
  String get matrixRedrawTitle => 'Redibujar rondas sin puntuar';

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
  String get matrixRoundsAdded => 'Rondas agregadas.';

  @override
  String get matrixRoundsConflict =>
      'La matriz cambió en el servidor. Recargue para ver el estado actual. Sus valores permanecen hasta que recargue.';

  @override
  String get matrixRoundsLabel => 'Número de rondas';

  @override
  String get matrixRoundsNetworkFailure =>
      'La matriz no se modificó y la página no ha cambiado. Sus valores se conservan.';

  @override
  String get matrixRoundsRedrawn => 'Rondas redibujadas.';

  @override
  String get matrixRoundsRejected => 'El servidor no modificó la matriz';

  @override
  String matrixRoundsText(int count) {
    return '$count rondas';
  }

  @override
  String get matrixRoundsToAdd => 'Rondas a añadir';

  @override
  String get matrixRoundsToDraw => 'Rondas a dibujar';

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
      'Inicios independientes que ejecuta el servidor. Se conserva el resultado más justo.';

  @override
  String get matrixSeedCountLabel => 'Cantidad de semillas';

  @override
  String get matrixSeedHelp =>
      'La misma semilla y configuración producen la misma matriz. Déjelo en blanco y el servidor elegirá una.';

  @override
  String get matrixSeedHint => 'Elige una por mí';

  @override
  String get matrixSeedLabel => 'Semilla aleatoria';

  @override
  String get matrixSeededOneRound =>
      'Las rondas con sembrados se dibujan una a la vez.';

  @override
  String matrixSeededPrelimNote(int count) {
    return 'Solo se sortean ahora las $count rondas preliminares.';
  }

  @override
  String get matrixSeededRoundsLabel => 'Rondas preliminares con sembrado';

  @override
  String matrixSeededRoundsText(int count) {
    return '$count rondas preliminares con sembrado';
  }

  @override
  String matrixSeededStatusDone(int rounds) {
    return 'Hombre contra hombre con sembrados: $rounds rondas preliminares, todas puntuadas. Una ronda con sembrados también necesita puntuaciones oficiales y clasificaciones actuales; el servidor verifica esto cuando se dibuja.';
  }

  @override
  String matrixSeededStatusWaiting(int rounds, int missing) {
    return 'Hombre contra hombre con sembrados: $rounds rondas preliminares, $missing vuelos aún necesitan una puntuación. Una ronda con sembrados se puede dibujar una vez que sean oficiales.';
  }

  @override
  String get matrixSelectAgain =>
      'Selecciona el piloto de nuevo o pulsa Esc para borrar.';

  @override
  String get matrixServerPrefix => 'Servidor: ';

  @override
  String get matrixServerRejected => 'El servidor rechazó la matriz';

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
      'No se pudo guardar la elección del resumen. Se aplicará hasta que cierres la aplicación.';

  @override
  String matrixTableLabel(int page) {
    return 'Página $page';
  }

  @override
  String matrixTableLabelColumn(int page, int column) {
    return 'Página $page, columna $column';
  }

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
      'Los equipos 13 y superiores usan marcadores con contorno. Sus letras siguen siendo únicas.';

  @override
  String get matrixTryAgain => 'Intentar de nuevo';

  @override
  String get matrixUnavailableBody =>
      'Soar Score no puede conectar con el servidor, por lo que no se puede mostrar la matriz. Nada de esta competición ha cambiado.';

  @override
  String get matrixUnavailableTitle => 'Matriz no disponible';

  @override
  String get matrixUnmetLabel => 'Oponentes no encontrados';

  @override
  String get matrixUnmetSub => 'parejas que nunca se enfrentan';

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
      'Un piloto sin modelo está bien. Puede añadir modelos en cualquier momento.';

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
    return 'Modelos de $name';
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
      'Asignado por ti para este concurso, como un número de serie';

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
      'Los modelos de este piloto se cambiaron en otro lugar. Cierra esta ventana para actualizarlos y vuelve a intentarlo.';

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
      'Los paneles han vuelto a sus valores predeterminados.';

  @override
  String get panelsResetSaveFailed =>
      'No se pudo guardar el restablecimiento. Se aplicará hasta que cierres la aplicación.';

  @override
  String get participantActionCopy => 'Copiar URL de la invitación';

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
  String get participantClassNotScored => 'Sin puntuar';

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
  String get participantEditorAddTitle => 'Añadir participante';

  @override
  String get participantEditorAddToContest => 'Añadir a la competición';

  @override
  String participantEditorAddedSnack(String name) {
    return '$name añadido';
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
      'Tus cambios no guardados se perderán.';

  @override
  String get participantEditorDiscardClosing =>
      'Cerrar la aplicación perderá tus cambios no guardados de este participante.';

  @override
  String get participantEditorDiscardTitle => '¿Descartar cambios?';

  @override
  String participantEditorDuplicateAdds(String name) {
    return 'Añade $name a este concurso. No se crea nada nuevo y lo que ingresaste aquí no se guarda.';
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
      'Se necesita una decisión. No se ha guardado nada.';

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
      'Usado por Guardar y añadir otro, por lo que una fila de pilotos de un club solo necesita una vez.';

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
      'Los detalles se reutilizan en cada competición a la que los añadas.';

  @override
  String get participantEditorReviewApply => 'Guardar con estas opciones';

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
  String get participantEditorSaveAnother => 'Guardar y añadir otro';

  @override
  String get participantEditorSaveChanges => 'Guardar cambios';

  @override
  String get participantEditorSaveFailedKept =>
      'No se guardó nada y tus entradas se conservan, por lo que es seguro intentarlo de nuevo.';

  @override
  String get participantEditorSaveFailedTitle => 'No se pudo guardar';

  @override
  String get participantEditorSaveFailedTry => 'Intentar de nuevo';

  @override
  String get participantEditorSaving => 'Guardando…';

  @override
  String participantEditorStaleBody(String fields, String verb) {
    return '${fields}SMART_ARB_PH_1__ cambiado en otro lugar. No se guardó nada y tus ediciones se conservan.';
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
      'Sin correo electrónico en el perfil';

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
  String get participantLeaveLeaving => 'Salida';

  @override
  String get participantLeaveTitle => '¿Salir con cambios sin guardar?';

  @override
  String get participantLoadFailed =>
      'No se pudieron cargar los participantes.';

  @override
  String get participantLoading => 'Cargando los participantes';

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
      'No se pueden eliminar participantes de esta competición ahora.';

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
  String get participantThisContest => 'este concurso';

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
  String get participantsEmptyText =>
      'Añade personas que hayas guardado antes, o crea una nueva.';

  @override
  String get participantsEmptyTitle => 'Aún no hay participantes';

  @override
  String get participantsFaiNumber => 'Número FAI';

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
  String get pilotCardsCancel => 'Cancelar';

  @override
  String get pilotCardsDismiss => 'Descartar';

  @override
  String get pilotCardsFailedLead => 'No se pudieron crear los códigos QR.';

  @override
  String get pilotCardsFailedText =>
      'No se agregaron códigos QR. Comprueba la conexión e inténtalo de nuevo, o imprime sin códigos QR.';

  @override
  String get pilotCardsLoadCodes => 'Cargar códigos QR';

  @override
  String get pilotCardsLoadFailedLead =>
      'No se pudieron cargar los códigos QR.';

  @override
  String get pilotCardsLoadFailedText =>
      'Las tarjetas se imprimen sin códigos QR hasta que se carguen. Comprueba la conexión y reintenta.';

  @override
  String get pilotCardsMissingAll =>
      'Algunas tarjetas no tienen código QR. Envía invitaciones para agregarlos.';

  @override
  String pilotCardsMissingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarjetas tienen',
      one: '1 tarjeta tiene',
    );
    return '$_temp0 un código QR. Envía invitaciones para agregarlos.';
  }

  @override
  String get pilotCardsMissingLead => 'Sin código QR.';

  @override
  String pilotCardsMissingReason(String reason) {
    return '$reason Aún puedes imprimir sin códigos QR.';
  }

  @override
  String get pilotCardsNotLoadedLead => 'Se crearon los códigos QR.';

  @override
  String get pilotCardsNotLoadedText =>
      'No se pudieron cargar los códigos QR, por lo que las tarjetas aún no los muestran. No es necesario crearlos de nuevo: ya existen.';

  @override
  String get pilotCardsOfflineLead => 'Sin conexión.';

  @override
  String get pilotCardsOfflineText =>
      'Conéctate para enviar invitaciones. Los códigos QR emitidos anteriormente aún se imprimen.';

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
    return '$_temp0 Los pilotos sin uno no pueden escanear para introducir puntuaciones.';
  }

  @override
  String get pilotCardsReminderOffline =>
      'Estás sin conexión, por lo que no se pueden enviar invitaciones ahora. Los códigos QR emitidos anteriormente aún se imprimen.';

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
      other: 'no tienen',
      one: 'no tiene',
    );
    return '$missing de $_temp0 $_temp1 un código QR todavía. Los pilotos sin uno no pueden escanear para ingresar puntuaciones.';
  }

  @override
  String get pilotCardsReminderTitle =>
      'Algunas tarjetas se imprimirán sin códigos QR.';

  @override
  String get pilotCardsReminderUnsynced =>
      'Este concurso no se ha sincronizado, por lo que aún no se pueden crear códigos QR.';

  @override
  String get pilotCardsReminderWithout => 'Imprimir sin códigos QR';

  @override
  String get pilotCardsResendLead => 'Todas las tarjetas tienen un código QR.';

  @override
  String get pilotCardsResendText =>
      'Para enviar por correo electrónico el enlace a estos pilotos de nuevo, envía invitaciones. No se crea nada nuevo.';

  @override
  String get pilotCardsRetry => 'Reintentar';

  @override
  String get pilotCardsSendAction => 'Enviar invitaciones';

  @override
  String get pilotCardsSendBody =>
      'Se creará un enlace y un código QR para cada uno de estos pilotos que no tenga ninguno, para que las tarjetas puedan llevarlos. A los pilotos con una dirección de correo electrónico registrada también se les enviará su enlace por correo.';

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
    return 'Creando $_temp0. La impresión está en pausa hasta que los códigos estén listos; puedes seguir cambiando opciones.';
  }

  @override
  String get pilotCardsSentLead => 'Códigos QR creados.';

  @override
  String get pilotCardsSentText => 'Las tarjetas ahora los contienen.';

  @override
  String get pilotCardsUnavailableLinks =>
      'Algunas invitaciones no se pueden mostrar como códigos QR porque el secreto de invitación del servidor cambió después de que se emitieron.';

  @override
  String get pilotCardsUnavailableServer =>
      'Este servidor no emite invitaciones, por lo que no se pueden crear códigos QR.';

  @override
  String get pilotCardsUnavailableSignIn =>
      'Inicia sesión para enviar invitaciones.';

  @override
  String get pilotCardsUnavailableVersion =>
      'El envío de invitaciones aún no está disponible en esta versión de la aplicación.';

  @override
  String get pilotCardsUnsyncedLead => 'Aún no hay códigos QR.';

  @override
  String get pilotCardsUnsyncedText =>
      'Este concurso se organizó sin conexión y no se ha sincronizado. Sincronízalo primero para crear códigos QR. Las tarjetas se imprimen sin ellos.';

  @override
  String get pilotImportButton => 'Importar pilotos desde GliderScore…';

  @override
  String get pilotImportChangedDuringReview =>
      'Tus participantes cambiaron mientras lo revisabas. Vuelve a revisar antes de importar.';

  @override
  String get pilotImportChoiceAdd => 'Añadir como nuevo';

  @override
  String get pilotImportChoiceSkip => 'Omitir';

  @override
  String pilotImportChoiceUpdate(String name) {
    return 'Enlazar a $name';
  }

  @override
  String get pilotImportChooseAgain => 'Elegir un archivo de nuevo';

  @override
  String get pilotImportChooseButton => 'Elegir archivo…';

  @override
  String get pilotImportChoosing =>
      'Elige una base de datos de GliderScore (.mdb) para leer los pilotos.';

  @override
  String get pilotImportConfirm => 'Importar';

  @override
  String get pilotImportConflict =>
      'Su correo electrónico y números de registro coinciden con personas diferentes en su lista.';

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
  String pilotImportDone(int added, int updated, int unchanged, int skipped) {
    return 'Añadidos $added, actualizados $updated, sin cambios $unchanged, omitidos $skipped.';
  }

  @override
  String get pilotImportDoneButton => 'Hecho';

  @override
  String pilotImportDroppedDetails(String columns) {
    return 'No se importó, porque los participantes no tienen lugar para ellos: $columns.';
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
      'Esperando su decisión en Sincronización de cuenta: dos dispositivos enlazaron este piloto con participantes diferentes.';

  @override
  String get pilotImportLinkReviewPending =>
      'Un piloto en esta importación se enlazó con participantes diferentes en dos dispositivos. Decida el enlace en Sincronización de cuenta y vuelva a revisar.';

  @override
  String pilotImportLinkedTo(String name) {
    return 'Enlazado a $name';
  }

  @override
  String get pilotImportManagedElsewhere =>
      'Otro equipo gestiona los enlaces de pilotos de GliderScore recordados para esta cuenta, por lo que esta importación no puede reutilizarlos ni modificarlos. Puede importar sin enlaces recordados: usted confirma cada coincidencia y los enlaces guardados permanecen como están.';

  @override
  String get pilotImportManagedElsewhereNow =>
      'Otro equipo gestiona ahora los enlaces de pilotos recordados, por lo que no se guardó nada. Vuelva a revisar e importe sin enlaces recordados.';

  @override
  String pilotImportMaybeHeading(int count) {
    return 'Posiblemente la misma persona ($count)';
  }

  @override
  String get pilotImportMaybeHint =>
      'Enlazar añade los detalles faltantes de GliderScore al participante que elijas. Los nombres y números de registro nunca se sobrescriben.';

  @override
  String pilotImportNewHeading(int count) {
    return 'Nuevos ($count)';
  }

  @override
  String get pilotImportNoPilots =>
      'No se encontraron pilotos en este archivo.';

  @override
  String get pilotImportNothingNew => 'Nada nuevo que añadir';

  @override
  String pilotImportPlan(int added, int updated, int unchanged, int skipped) {
    return '$added para añadir, $updated para actualizar, $unchanged sin cambios, $skipped omitidos';
  }

  @override
  String pilotImportReading(String file) {
    return 'Leyendo $file…';
  }

  @override
  String get pilotImportReviewAgain => 'Revisar de nuevo';

  @override
  String get pilotImportReviewIntro =>
      'Elige qué pilotos añadir a tus participantes. Los pilotos que ya están en tu lista recibirán cualquier detalle nuevo; sus nombres nunca se cambian.';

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
      'Los detalles de GliderScore han cambiado. Seleccione para aprobar esta importación.';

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
          '$count pilotos de prueba de GliderScore (apellido que comienza por ZZ) se omitieron.',
      one: '1 piloto de prueba de GliderScore (apellido que comienza por ZZ) se omitió.',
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
  String pilotImportUpdateHeading(int count) {
    return 'Ya en tu lista ($count)';
  }

  @override
  String pilotImportWillUpdate(String fields) {
    return 'Se actualizará: $fields';
  }

  @override
  String get pilotImportWithoutLinks => 'Importar sin enlaces recordados';

  @override
  String get pilotImportWithoutLinksActive =>
      'Importando sin enlaces recordados: confirme cada coincidencia a continuación. Los enlaces guardados permanecen como están.';

  @override
  String get pilotLinkReviewChanged =>
      'El vínculo de este piloto cambió mientras lo revisabas. La comparación se ha actualizado; decide de nuevo.';

  @override
  String get pilotLinkReviewIntro =>
      'Dos dispositivos vincularon este piloto a diferentes participantes. Elige el participante al que este piloto está vinculado en todos los dispositivos.';

  @override
  String pilotLinkReviewKeep(String name) {
    return 'Mantener $name';
  }

  @override
  String pilotLinkReviewKept(String name) {
    return 'Vínculo que tiene ahora la cuenta: $name';
  }

  @override
  String get pilotLinkReviewNoParticipant =>
      'un participante que no está en tu lista';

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
    return 'Piloto GliderScore $number';
  }

  @override
  String pilotLinkReviewUse(String name) {
    return 'Usar $name';
  }

  @override
  String get pilotLinkReviewUsePicked => 'Usar este participante';

  @override
  String get preferencesNeedSignIn =>
      'Inicie sesión para guardar esto en su cuenta. Se aplicará hasta que cierre la aplicación.';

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
  String get publicationActionRequestDelisting => 'Solicitar retirada';

  @override
  String get publicationActionRetry => 'Reintentar';

  @override
  String get publicationActionUpdate => 'Publicar actualización';

  @override
  String get publicationActionWithdrawDelisting =>
      'Retirar solicitud de retirada';

  @override
  String get publicationCardTitle => 'Publicación';

  @override
  String get publicationChangePolicy => 'Cambiar en Configuración';

  @override
  String get publicationDelistRequestedDone => 'Retirada solicitada.';

  @override
  String get publicationDelistWithdrawnDone =>
      'Solicitud de retirada retirada.';

  @override
  String get publicationDialogCancel => 'Cancelar';

  @override
  String get publicationFailDelisted =>
      'Esta publicación fue retirada y ya no puede cambiar.';

  @override
  String get publicationFailNetwork =>
      'No se pudo conectar con el servidor. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get publicationFailNotDirector =>
      'Solo el director del concurso puede publicarlo.';

  @override
  String get publicationFailNotPublic =>
      'La retirada solo puede solicitarse para una publicación Pública.';

  @override
  String get publicationFailNotReady =>
      'El concurso aún no está listo para publicarse.';

  @override
  String get publicationFailNotSynced =>
      'El servidor aún no tiene este concurso. Espera a que se sincronice y luego vuelve a publicar.';

  @override
  String get publicationFailNothingPending =>
      'Ya no hay ninguna solicitud de retirada pendiente.';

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
    return 'Retirada solicitada $time. Un administrador del sistema decidirá.';
  }

  @override
  String publicationPageFromRevision(String revision) {
    return 'Creada a partir de la revisión de concurso $revision';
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
      'Actualizaciones públicas: automáticas después de cada puntuación.';

  @override
  String get publicationPolicyManual =>
      'Actualizaciones públicas: solo cuando publiques.';

  @override
  String get publicationPolicyRoundCompletion =>
      'Actualizaciones públicas: después de cada ronda completada.';

  @override
  String get publicationPolicyUnknown =>
      'Actualizaciones públicas: aún no configuradas.';

  @override
  String get publicationPolicyUnreadable =>
      'Actualizaciones públicas: no se pudo leer la política.';

  @override
  String get publicationPublishedDone => 'Resultados publicados.';

  @override
  String publicationScopePublished(String time) {
    return 'Última publicación $time.';
  }

  @override
  String get publicationScopeUnpublished =>
      'Publicar coloca una copia de los resultados en el sitio público. Comienza como No listado: solo las personas con el enlace pueden verlo.';

  @override
  String get publicationSignInReason =>
      'Inicia sesión para publicar. La publicación se realiza a través del servidor alojado.';

  @override
  String publicationStatePublished(String visibility) {
    return 'Publicado, $visibility';
  }

  @override
  String publicationStatePublishedDelistPending(String visibility) {
    return 'Publicado, $visibility. Se solicitó la retirada.';
  }

  @override
  String get publicationStateSignIn => 'Se requiere iniciar sesión';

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
  String get publicationVisibilityDelisted => 'Retirado de la lista';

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
      'Haga clic para actualizar ahora. La página también se actualiza sola cada pocos minutos cuando algo ha cambiado.';

  @override
  String refreshTooltipLast(String time) {
    return 'Última actualización $time';
  }

  @override
  String get reportCardBlocked =>
      'Tu navegador bloqueó la nueva pestaña. Permite las ventanas emergentes para Soar Score, o abre el informe aquí y usa Atrás para volver.';

  @override
  String get reportCardNeedsMatrix => 'Requiere una matriz';

  @override
  String get reportCardNeedsScores => 'Requiere puntuaciones';

  @override
  String get reportCardNoScoresNeeded => 'No se requieren puntuaciones';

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
      'Las opciones de informe han vuelto a sus valores predeterminados.';

  @override
  String get reportOptionsResetSaveFailed =>
      'No se pudo guardar el restablecimiento.';

  @override
  String get reportsBuiltFrom => 'Los informes se generan a partir de';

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
  String get reportsFactNoMatrix => 'No se ha dibujado matriz';

  @override
  String get reportsFactNoneSaved => 'Ninguna guardada';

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
    return 'Basado en datos locales, ${count}SMART_ARB_PH_1__ aún no sincronizados.';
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
  String get reportsResultStatusLead => 'La clasificación generada ahora sería';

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
      'Cada ronda hasta la última ronda mostrada está completa: cada piloto tiene una puntuación oficial y no hay revisiones abiertas. Las páginas impresas no llevan sello.';

  @override
  String get resultStatusPreliminary =>
      'Una ronda hasta la última ronda mostrada tiene una puntuación faltante, una puntuación que aún no se ha marcado como oficial, o una revisión abierta. Cada página lleva el sello PRELIMINAR.';

  @override
  String resultsCardHidden(int round, String time) {
    return 'Oculto hasta la ronda $round, termina a las $time';
  }

  @override
  String get resultsCardHiddenMessage =>
      'Resultados ocultos. Se mostrarán de nuevo después de 24 horas, o cuando los muestres o el concurso se complete.';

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
    return 'Quedan $time antes de que los resultados vuelvan a mostrarse.';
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
      'Las puntuaciones generales y la clasificación están ocultas del sitio público y las vistas de los participantes. El ocultamiento termina por sí solo 24 horas después de activarse, o cuando el concurso se completa. Mostrar los resultados lo termina ahora.';

  @override
  String get resultsCardScopeVisible =>
      'Ocultar elimina las puntuaciones generales y la clasificación del sitio público y las vistas de los participantes. Las puntuaciones de la ronda siguen siendo visibles.';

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
      'Este es un rol del sistema compartido por todos los directores, por lo que no se puede renombrar ni eliminar.';

  @override
  String get rolesSystemRole => 'Rol del sistema';

  @override
  String get rolesTitle => 'Roles';

  @override
  String get rolesType => 'Tipo';

  @override
  String get rolesUsageEmpty => 'Ningún concurso utiliza este rol todavía.';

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
  String get scoreAcceptedAutomatically => 'Oficial · auto';

  @override
  String get scoreAdoptionWaiting => 'Marcar como oficial está en cola';

  @override
  String get scoreAutomaticLocked =>
      'Oficial (auto). Esta puntuación está bloqueada.';

  @override
  String get scoreAutomaticNote => 'Confírmalo para cerrarlo a revisión.';

  @override
  String scoreCheckClean(int count) {
    return 'Todos los $count pilotos ingresados, nada fuera de rango.';
  }

  @override
  String get scoreCheckClose => 'Cerrar';

  @override
  String scoreCheckCount(int count) {
    return 'Verificación: $count';
  }

  @override
  String scoreCheckFindings(int findings, int pilots, int checked) {
    return '$findings para revisar de $pilots de $checked pilotos.';
  }

  @override
  String get scoreConfirm => 'Confirmar';

  @override
  String get scoreConfirmChanged =>
      'No confirmado: la puntuación cambió desde que abriste esta fila. Revisa los valores mostrados y confirma de nuevo.';

  @override
  String scoreConfirmQueued(String pilot) {
    return 'La confirmación para $pilot está en cola y se decidirá cuando este dispositivo se sincronice.';
  }

  @override
  String get scoreConfirmQueuedNote =>
      'La confirmación está en cola; el servicio la decidirá cuando este dispositivo se sincronice.';

  @override
  String scoreConfirmRefused(String message) {
    return 'No confirmado: $message';
  }

  @override
  String get scoreConfirmReloadFailed =>
      'No confirmado: la puntuación cambió y no se pudieron leer los valores más recientes. Actualiza para verlos.';

  @override
  String scoreConfirmTooltip(String pilot) {
    return 'Confirma la puntuación aceptada automáticamente de $pilot como la decisión del director.';
  }

  @override
  String get scoreConfirmTryAgain =>
      'No se pudo confirmar. El servidor estaba ocupado o no se pudo alcanzar, por lo que la confirmación puede o no haberse registrado. Revisa la fila e inténtalo de nuevo.';

  @override
  String get scoreConfirmWaiting => 'La confirmación está en cola';

  @override
  String get scoreConfirmZero => 'Confirmar cero';

  @override
  String get scoreConfirming => 'Confirmando…';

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
      'No se pudo descartar la puntuación. Actualiza e inténtalo de nuevo.';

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
      'Enter avanza. Enter en la penalización guarda y abre el siguiente piloto.';

  @override
  String get scoreFixToSave => 'Corregir para guardar';

  @override
  String get scoreFlagLateLanding => 'Aterrizaje tardío';

  @override
  String get scoreFlagMotorRestart => 'Reinicio del motor';

  @override
  String get scoreFlagNoAltitude => 'Sin altitud';

  @override
  String get scoreFlagOutOfBounds => 'Fuera de límites';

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
    return '$height m es un lanzamiento alto. ¿Es correcto? Aún puedes guardar.';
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
  String get scoreHistoryEmpty => 'Aún no se han ingresado puntuaciones.';

  @override
  String get scoreHistoryGroupTitle => 'Historial del grupo';

  @override
  String scoreHistoryMadeOfficialBy(String who) {
    return 'Oficializado por $who';
  }

  @override
  String get scoreHistoryMenu => 'Historial de puntuaciones';

  @override
  String get scoreHistoryNotAdopted => 'No adoptado';

  @override
  String get scoreHistoryPending => 'Pendiente de decisión';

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
    return '$value no está en la tabla de aterrizaje. Usa $hint';
  }

  @override
  String scoreLandingBand(String display, int points) {
    return '$display · $points';
  }

  @override
  String get scoreLandingFollows =>
      'Sigue el campo Aterrizaje · escribe puntos de la tabla, ↑↓ para cambiar';

  @override
  String get scoreLandingHeading => 'Aterrizaje';

  @override
  String get scoreLandingLabel => 'Aterrizaje (pts)';

  @override
  String get scoreLandingLate => '0 · tarde';

  @override
  String scoreLandingSelected(String display, int points) {
    return '$display · $points pts';
  }

  @override
  String scoreLandingTypeHint(String hint) {
    return 'Escribe los puntos de la tabla: $hint';
  }

  @override
  String get scoreLateLanding => 'Aterrizaje tardío';

  @override
  String get scoreLateLandingNote =>
      'No se otorga bonificación por aterrizaje.';

  @override
  String get scoreLoadFailed => 'No se pudieron cargar las puntuaciones.';

  @override
  String get scoreLoading => 'Cargando las puntuaciones';

  @override
  String get scoreLockedLater =>
      'Corregir puntuación bloqueada · Liberación posterior';

  @override
  String scoreMarkAllChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas cambiaron desde que las abriste.',
      one: '1 fila cambió desde que la abriste.',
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
      'Ninguna fila está lista para marcarse como oficial. Guarda o revierte las filas editadas, espera a que se complete un guardado en curso o abre una revisión primero.';

  @override
  String get scoreMarkAllNothing => 'Nada se marcó como oficial.';

  @override
  String get scoreMarkAllOfficial =>
      'Marcar todas las filas válidas como oficiales';

  @override
  String scoreMarkAllQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas están esperando para sincronizar.',
      one: '1 fila está esperando para sincronizar.',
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
      other: '$count filas no se marcaron; inténtalas de nuevo.',
      one: '1 fila no se marcó; inténtala de nuevo.',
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
      other:
          '$count filas que ya están esperando para sincronizar se excluyen.',
      one: '1 fila que ya está esperando para sincronizar se excluye.',
    );
    return '$_temp0';
  }

  @override
  String get scoreMarkOfficial => 'Marcar como oficial';

  @override
  String get scoreMarkOfficialChanged =>
      'No se marcó como oficial: la entrada del piloto o la puntuación cambió desde que abriste esta fila. Revisa los valores mostrados y márcala como oficial de nuevo.';

  @override
  String get scoreMarkOfficialClosed =>
      'La entrada está cerrada para esta fila.';

  @override
  String get scoreMarkOfficialEdited =>
      'Guarda o revierte tus ediciones primero.';

  @override
  String scoreMarkOfficialFailed(String message) {
    return 'No se marcó como oficial. $message';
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
    return 'No se marcó como oficial: $message';
  }

  @override
  String get scoreMarkOfficialRefusedNoReason =>
      'No se marcó como oficial: el servidor la rechazó.';

  @override
  String get scoreMarkOfficialReloadFailed =>
      'No se marcó como oficial: la entrada del piloto o la puntuación cambió, y no se pudieron leer los valores más recientes. Actualiza para verlos.';

  @override
  String get scoreMarkOfficialRetry => 'Reintentar';

  @override
  String scoreMarkOfficialTooltip(String pilot) {
    return 'Aceptar la entrada de $pilot como la puntuación oficial.';
  }

  @override
  String get scoreMarkOfficialTryAgain =>
      'No se marcó como oficial. El servidor está ocupado o no se pudo contactar. No se cambió nada; inténtalo de nuevo.';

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
      'Puntuación 0, y el cero no se puede descartar.';

  @override
  String get scoreMotorRestartZero => 'Puntuación 0.';

  @override
  String get scoreNoAltitude => 'Sin altitud registrada';

  @override
  String get scoreNoAltitudeNote => 'Puntuación 0.';

  @override
  String get scoreNoApiClient => 'No hay cliente de API disponible.';

  @override
  String get scoreNoLandingTable => 'Sin tabla de aterrizaje';

  @override
  String get scoreNoLandingTableBand =>
      'El concurso no tiene tabla de aterrizaje. Elige una en la página de Configuración.';

  @override
  String get scoreNoMatrixBody =>
      'Dibuja la matriz primero. Luego se podrán ingresar las puntuaciones aquí.';

  @override
  String get scoreNoMatrixTitle => 'Este concurso aún no tiene matriz.';

  @override
  String get scoreNoPilotsBody =>
      'Todos los pilotos asignados aquí están ausentes o retirados.';

  @override
  String get scoreNoPilotsTitle => 'No hay pilotos en este grupo.';

  @override
  String get scoreNoTeam => 'Sin equipo';

  @override
  String get scoreOpenForEntry => 'Abierto para entrada';

  @override
  String get scoreOpenMatrix => 'Abrir la matriz';

  @override
  String get scoreOutOfBounds => 'Fuera de límites';

  @override
  String get scoreOutOfBoundsNote =>
      'Aterrizó a más de 75 m del marcador. Puntuación 0.';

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
  String get scorePenaltyCumulativeRemoved =>
      'Eliminado. La eliminación se registra como una corrección oficial.';

  @override
  String get scorePenaltyFlightDropped => 'Descartado';

  @override
  String get scorePenaltyFlightHelp1 => 'Deducido de ';

  @override
  String get scorePenaltyFlightHelp2 => ' (nunca por debajo de 0). ';

  @override
  String get scorePenaltyFlightHelp3 => ' si esta vuelta se descarta.';

  @override
  String get scorePenaltyFlightThisFlight => 'este vuelo';

  @override
  String get scorePenaltyNone => 'Ninguna';

  @override
  String get scorePenaltyRemoveBody =>
      'La eliminación es una corrección oficial de la puntuación. Introduce el motivo para registrarlo.';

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
  String get scorePenaltyRemoved => 'Eliminada';

  @override
  String get scorePickerGoTo => 'Ir a…';

  @override
  String get scorePilotEntryChip => 'Entrada del piloto';

  @override
  String get scorePilotEntryTooltip =>
      'Introducida por un piloto o un asistente.';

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
      'Vista previa. Se guarda cuando guarda la fila.';

  @override
  String get scoreRawLabel => 'Puntuación bruta';

  @override
  String get scoreRefresh => 'Actualizar';

  @override
  String scoreReinstateBody(String pilot, int round) {
    return '$pilot volverá a volar a partir de la ronda $round. Sus vuelos sin puntuar volverán a contar como faltantes.';
  }

  @override
  String get scoreReinstateButton => 'Reincorporar piloto';

  @override
  String scoreReinstateMenu(int round) {
    return 'Reinstaurar piloto (retirado de la ronda $round)';
  }

  @override
  String scoreReinstateTitle(String pilot) {
    return '¿Reincorporar a $pilot?';
  }

  @override
  String scoreReinstated(String pilot) {
    return '$pilot reinstaurado.';
  }

  @override
  String scoreRetireBody(String pilot, int round) {
    return '$pilot se retira a partir de la ronda $round. Sus vuelos sin puntuar desde entonces no cuentan como faltantes y la entrada de puntuación se cierra para ellos.';
  }

  @override
  String get scoreRetireButton => 'Retirar piloto';

  @override
  String scoreRetireKeptScores(int count, int round) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count puntuaciones ya ingresadas a partir de la ronda $round se mantienen y siguen contando.',
      one:
          '1 puntuación ya ingresada a partir de la ronda $round se mantiene y sigue contando.',
    );
    return '$_temp0';
  }

  @override
  String get scoreRetireMenu => 'Retirar piloto desde esta ronda en adelante';

  @override
  String get scoreRetireNoChanges => 'No hay cambios en el número de rondas.';

  @override
  String scoreRetireTitle(String pilot) {
    return '¿Retirar a $pilot?';
  }

  @override
  String scoreRetiredFromRound(String pilot, int round) {
    return '$pilot se retiró de la ronda $round.';
  }

  @override
  String scoreRetiredNote(int round) {
    return 'Retirado de la ronda $round';
  }

  @override
  String get scoreRevert => 'Deshacer';

  @override
  String get scoreReviewChip => 'Revisar';

  @override
  String get scoreReviewTooltip =>
      'Hay una solicitud de revisión pendiente. El panel de revisión llegará en una versión posterior.';

  @override
  String get scoreRoundInProgress => 'Vuelta en curso';

  @override
  String get scoreRoundNotFlown => 'Vuelta no volada';

  @override
  String get scoreRoundScored => 'Vuelta puntuada';

  @override
  String scoreSaveAllZeroBody(int count, String pilots) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Estas $count filas se guardarán como ceros: $pilots.',
      one: 'Esta fila se guardará como un cero: $pilots.',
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
  String get scoreSaveKeepMine => 'Mantener los míos';

  @override
  String get scoreSaveNeedsZeroConfirm =>
      'Confirma el cero anterior para habilitar Guardar fila.';

  @override
  String scoreSaveNotSaved(String message) {
    return 'No guardado. $message Tus valores se conservan.';
  }

  @override
  String get scoreSaveNothingEntered => 'nada ingresado';

  @override
  String get scoreSaveRefresh => 'Actualizar';

  @override
  String scoreSaveRefused(String reason) {
    return 'Rechazado: $reason. Tus valores se conservan.';
  }

  @override
  String get scoreSaveRefusedNoReason => 'la entrada no fue aceptada';

  @override
  String get scoreSaveRetry => 'Reintentar';

  @override
  String get scoreSaveRow => 'Guardar fila';

  @override
  String scoreSaveStaleText(String mine, String newer) {
    return 'Esta fila cambió desde que la abriste. Tuyo: $mine. Más reciente: $newer.';
  }

  @override
  String get scoreSaveTakeNewer => 'Tomar los más recientes';

  @override
  String scoreSavedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'filas',
      one: 'fila',
    );
    return 'Se guardaron $count $_temp0.';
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
  String get scoreSemNotEntered => 'no ingresado';

  @override
  String get scoreSemOfficial => 'oficial';

  @override
  String get scoreSemRetired => 'retirado';

  @override
  String get scoreSemSubmitted => 'enviado por un participante';

  @override
  String get scoreSemUnsaved => 'cambios no guardados';

  @override
  String get scoreStatusLocked => 'Bloqueado';

  @override
  String get scoreStatusNotEntered => 'No ingresado';

  @override
  String get scoreStatusOfficial => 'Oficial';

  @override
  String get scoreStatusRetired => 'Retirado';

  @override
  String get scoreStatusSubmitted => 'Enviado';

  @override
  String get scoreStatusUnsaved => 'Sin guardar';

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
  String get scoreToolbarMoreTooltip => 'Más acciones de grupo';

  @override
  String get scoreToolbarNextGroup => 'Grupo siguiente';

  @override
  String get scoreToolbarNextRound => 'Ronda siguiente';

  @override
  String scoreToolbarPilots(int count) {
    return '$count pilotos';
  }

  @override
  String get scoreToolbarPrevGroup => 'Grupo anterior';

  @override
  String get scoreToolbarPrevRound => 'Ronda anterior';

  @override
  String get scoreToolbarReflightGroup =>
      'Repetir grupo · Lanzamiento posterior';

  @override
  String get scoreToolbarReflightRound =>
      'Repetir ronda · Lanzamiento posterior';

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
  String get scoreToolbarScoreCheck => 'Verificación de puntuación';

  @override
  String get scoreToolbarShowFocusOrder => 'Mostrar orden del teclado';

  @override
  String get scoreTurnOnNoAltitude => 'Activar Sin altitud registrada';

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
          '$count filas tienen puntuaciones que no están guardadas. ¿Guardarlas antes de $action?',
      one:
          '1 fila tiene puntuaciones que no están guardadas. ¿Guardarlas antes de $action?',
    );
    return '$_temp0';
  }

  @override
  String get scoreUnsavedCloseTitle => '¿Cerrar la puntuación de RC Soar?';

  @override
  String get scoreUnsavedDiscard => 'Descartar';

  @override
  String scoreUnsavedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas sin guardar',
      one: '1 fila sin guardar',
    );
    return '$_temp0';
  }

  @override
  String get scoreUnsavedStay => 'Permanecer';

  @override
  String get scoreUnsavedTitle => 'Puntuaciones no guardadas';

  @override
  String get scoreZeroConfirmed =>
      'Cero confirmado. Guarda la fila para registrarlo.';

  @override
  String get scoreZeroHeight =>
      '0 m no es una altura de lanzamiento. Se guardará como Sin altitud registrada y puntuará 0.';

  @override
  String get scoreZeroWhy => 'Al guardar, este piloto puntuará 0.';

  @override
  String get scoreZeroWhyBlank =>
      'No se ha ingresado nada. Al guardar se registrará Sin vuelo, un cero.';

  @override
  String get scoresBecomeOfficialEndOfGroup => 'Al final del grupo de vuelo';

  @override
  String get scoresBecomeOfficialEndOfGroupHelp =>
      'Cuando se envía la puntuación de cada grupo de vuelo, el concurso las acepta.';

  @override
  String get scoresBecomeOfficialEndOfRound => 'Al final de la ronda';

  @override
  String get scoresBecomeOfficialEndOfRoundHelp =>
      'Cuando se envía la puntuación de cada ronda, el concurso las acepta. Esta es la opción predeterminada para un nuevo concurso.';

  @override
  String get scoresBecomeOfficialHelp =>
      'Las puntuaciones enviadas son preliminares hasta que se vuelvan oficiales. Esto no cambia cuando se publican los resultados.';

  @override
  String get scoresBecomeOfficialLabel =>
      'Las puntuaciones se vuelven oficiales';

  @override
  String get scoresBecomeOfficialManual => 'Manualmente';

  @override
  String get scoresBecomeOfficialManualHelp =>
      'Solo tú haces oficiales las puntuaciones, un piloto o un grupo a la vez.';

  @override
  String scoringEnteredOfficialCount(int entered, int total, int official) {
    return '$entered de $total ingresadas · $official oficiales';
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
    return 'Las columnas necesitan más de $across mm a lo ancho de esta página: continúan en $more $_temp0 para las mismas filas.';
  }

  @override
  String get sheetContinued => ' (Continuado)';

  @override
  String get sheetIncludeRetiredHelp =>
      'Los pilotos retirados permanecen en cada ronda, marcados con (R).';

  @override
  String get sheetPrefillOff =>
      'Imprime las puntuaciones ya ingresadas para que la hoja pueda ser verificada contra ellas.';

  @override
  String get sheetPrefillOn =>
      'Imprime las puntuaciones ya ingresadas. * marca valores que aún no son oficiales.';

  @override
  String sheetRetiredLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pilotos retirados quedan',
      one: 'piloto retirado queda',
    );
    return '$count $_temp0 fuera de las rondas después de su retiro.';
  }

  @override
  String sheetTableBlank(String label) {
    return '$label. Las celdas de puntuación están en blanco para que los oficiales las llenen.';
  }

  @override
  String sheetTablePrefilled(String label) {
    return '$label. Las puntuaciones ya ingresadas se imprimen en las celdas de puntuación; las demás celdas de puntuación están en blanco para que los oficiales las llenen.';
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
    return 'Celdas de escritura de $writing mm de $across mm a lo ancho de la página';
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
  String get shellAddParticipant => 'Agregar participante';

  @override
  String get shellAdminLocked => 'Bloqueado';

  @override
  String get shellAdminUnlocked => 'Desbloqueado';

  @override
  String get shellCollapseNav => 'Contraer navegación';

  @override
  String get shellContestFallback => 'Concurso';

  @override
  String get shellCrumbEdit => 'Editar';

  @override
  String get shellCrumbNew => 'Nuevo';

  @override
  String get shellCrumbNewContest => 'Nuevo concurso';

  @override
  String get shellExpandNav => 'Expandir navegación';

  @override
  String get shellNavAccountSync => 'Sincronización de cuenta';

  @override
  String get shellNavActivity => 'Actividad';

  @override
  String get shellNavConfiguration => 'Configuración';

  @override
  String get shellNavContests => 'Concursos';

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
  String get shellNavSettings => 'Ajustes';

  @override
  String get shellNavSync => 'Sincronización';

  @override
  String get shellNavWorkspace => 'Espacio de trabajo';

  @override
  String get shellNewLanding => 'Nuevo aterrizaje';

  @override
  String get shellNewRole => 'Nuevo rol';

  @override
  String get shellNotBuiltDetail =>
      'Esta página aún no se ha creado. Por favor, vuelva a consultar pronto.';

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
  String get shellStatusPanelLabel => 'Estado del concurso';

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
  String get standingsColRaw => 'Bruto';

  @override
  String get standingsColRawSemantic => 'Puntuación bruta';

  @override
  String get standingsColTeam => 'Equipo';

  @override
  String get standingsColTotal => 'Total';

  @override
  String standingsContinuePage(String text, int page) {
    return '$text continúan en la página $page';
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
      'Añade tiempo de vuelo y puntos de aterrizaje bajo cada puntuación de ronda.';

  @override
  String get standingsFlightDetailsF5J =>
      'Añade tiempo de vuelo, puntos de aterrizaje y altura de lanzamiento bajo cada puntuación de ronda.';

  @override
  String get standingsFromRound => 'Desde la ronda';

  @override
  String standingsIndicator(int start, int end, String rounds) {
    return 'Pilotos $start a $end · $rounds';
  }

  @override
  String get standingsIndicatorPenalty => ' + Penalización';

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
  String get standingsKeyNoScore => '— = sin puntuación';

  @override
  String standingsKeyPartial(int round, String partial) {
    return 'R$round parcial: $partial';
  }

  @override
  String get standingsKeyPct => 'Pct = total como % del ganador';

  @override
  String get standingsKeyPenalty =>
      'Penalización: descontada del total, no descartada';

  @override
  String get standingsKeyRaw => 'Bruto = total más rondas descartadas';

  @override
  String get standingsKeyRoundsNone => 'Sin rondas';

  @override
  String get standingsKeyRoundsPenalty => 'Penalización';

  @override
  String standingsKeyRoundsRange(int from, int to) {
    return 'Rondas $from a $to';
  }

  @override
  String get standingsKeyTied => 'Los pilotos empatados comparten un puesto';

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
      'Cada total como porcentaje del del ganador';

  @override
  String get standingsPilotClass => 'Clase de piloto';

  @override
  String get standingsPilotNumber => 'Número de piloto';

  @override
  String standingsProvHelpFull(int full) {
    return 'Solo las rondas completamente puntuadas (de 1 a $full) son oficiales.';
  }

  @override
  String get standingsProvHelpNoFull =>
      'Aún no hay ninguna ronda completamente puntuada.';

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
    return 'El rango y el total son la clasificación hasta la ronda $to. Solo se enumeran las rondas con puntuaciones.';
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
  String get standingsReviewChip => 'Revisión';

  @override
  String get standingsReviewChipSemantic =>
      'Solo en pantalla. Revisión abierta.';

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
    return 'Ronda $round (puntuación parcial)';
  }

  @override
  String standingsRoundSemantic(int round) {
    return 'Ronda $round';
  }

  @override
  String get standingsScoreCell => 'Puntuación';

  @override
  String standingsStatusMoreRounds(int count) {
    return '$count rondas más tienen puntuaciones faltantes';
  }

  @override
  String get standingsStatusNotFinal =>
      'algunas puntuaciones aún no son definitivas.';

  @override
  String get standingsStatusOpenScoring => 'Abrir puntuación';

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
  String get startupInitializing => 'Inicializando sistema...';

  @override
  String get startupSplashDescription =>
      'Toma efecto la próxima vez que inicies la aplicación.';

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
  String get startupUpdating => 'Actualizando sistema...';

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
      'Donde este dispositivo guarda las competiciones y puntuaciones. Cuando no está disponible, no se pueden guardar los cambios.';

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
  String get syncBack => 'Atrás';

  @override
  String get syncChecking => 'Comprobando…';

  @override
  String get syncConflictsLoading => 'Cargando…';

  @override
  String get syncConflictsNone => 'Ninguno. Nada está esperando tu decisión.';

  @override
  String get syncConflictsToDecide => 'Conflictos por decidir';

  @override
  String get syncDecideLater => 'Decidir más tarde';

  @override
  String syncDecisionFailed(String problem) {
    return 'Decisión enviada. La sincronización posterior falló ($problem), por lo que esta pantalla se actualizará tras la próxima sincronización exitosa.';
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
  String get syncRefusedLoading => 'Cargando…';

  @override
  String get syncRefusedNone =>
      'Ninguno. El servicio aceptó todos los cambios a los que ha respondido.';

  @override
  String get syncRefusedScorePromotion => 'Marcar como oficial';

  @override
  String get syncRefusedTitle => 'Cambios rechazados por el servicio';

  @override
  String syncResolveTitle(String entityType) {
    return 'Resolver conflicto de $entityType';
  }

  @override
  String get syncReview => 'Revisar';

  @override
  String syncSemanticsLabel(String status) {
    return 'Sincronizar: $status';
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
      'Este dato solo está en este dispositivo y no está respaldado.';

  @override
  String syncTooltipPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios pendientes de envío',
      one: '1 cambio pendiente de envío',
    );
    return '$_temp0';
  }

  @override
  String get syncUnrecoverableWarning =>
      'Los cambios realizados después de la última sincronización exitosa no se pueden recuperar si se pierde esta instalación.';

  @override
  String get syncUseCompeting => 'Usar cambio en conflicto';

  @override
  String get syncWaitingForNewerService => 'Esperando un servicio más reciente';

  @override
  String get syncWaitingToSend => 'Esperando para enviarse';

  @override
  String get syncWindowsOnly =>
      'La sincronización solo se usa en la aplicación de Windows.';

  @override
  String get teamCaseIgnored =>
      ' · equipo existente, sin distinguir mayúsculas';

  @override
  String get teamClearSubtitle =>
      'Borrar el nombre. El piloto permanece sin asignar.';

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
      'Aumenta el tamaño del texto en este dispositivo. Esto se guarda para tu cuenta y no se comparte con otros dispositivos. El ajuste de tamaño de texto propio de tu dispositivo sigue aplicándose encima.';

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
      'Las horas que se te muestran en la aplicación, como cuándo se guardó o sincronizó algo por última vez, usan esta zona horaria. Las horas que ven los pilotos siempre usan la zona horaria propia del concurso. Esto sigue tu cuenta.';

  @override
  String get timeZoneDeviceButton => 'Usar la zona horaria de este dispositivo';

  @override
  String get timeZoneFollowsDevice => 'Siguiendo este dispositivo.';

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
      other: '$count cambios no se han',
      one: '1 cambio no se ha',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'no se pueden',
      one: 'no se puede',
    );
    return '$_temp0 enviado al servicio. Si continúas, $_temp1 recuperar.';
  }

  @override
  String get unsyncedWarningCancel => 'Cancelar';

  @override
  String get unsyncedWarningContinue => 'Continuar de todos modos';

  @override
  String get unsyncedWarningTitle => 'Los cambios no se han sincronizado';

  @override
  String get viewerBackToContests => 'Volver a concursos';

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
      'No se pudieron cargar desde este dispositivo o el servidor. Tus filtros se conservan.';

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
  String get viewerLoadingLabel => 'Cargando datos del concurso…';

  @override
  String get viewerNoPages => 'Sin páginas';

  @override
  String get viewerNotFoundBody =>
      'Puede haber sido eliminado o el enlace apunta a un concurso al que ya no tienes acceso. No hay nada que imprimir.';

  @override
  String get viewerNotFoundTitle => 'No se puede encontrar este concurso';

  @override
  String get viewerNothingToPrint => 'Nada que imprimir';

  @override
  String get viewerNothingToShow => 'Nada que mostrar';

  @override
  String get viewerOfficialDefault =>
      'Todas las puntuaciones son oficiales, no hay revisiones abiertas y la clasificación está actualizada. Las páginas impresas no llevan sello.';

  @override
  String get viewerOfficialLead => 'Oficial.';

  @override
  String get viewerOffline => 'Sin conexión.';

  @override
  String get viewerOfflineLocalOnly =>
      'Generado a partir de datos de este dispositivo.';

  @override
  String viewerOfflinePending(int count, String change) {
    return 'Generado a partir de datos de este dispositivo. ${count}SMART_ARB_PH_1__ aún no sincronizados.';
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
    return 'Todas ${count}SMART_ARB_PH_1__. Escribe 1 o 2-4 para imprimir solo algunas.';
  }

  @override
  String viewerPagesToPrintHint(int count) {
    return 'Todas $count';
  }

  @override
  String viewerPagesToPrintSome(int count, int total, String word) {
    return '$count de ${total}SMART_ARB_PH_2__ se imprimirán.';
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
    return '$setup · ${count}SMART_ARB_PH_2__';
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
  String get viewerTryAgain => 'Intentar de nuevo';

  @override
  String get viewerUnavailableBody =>
      'No se pudieron cargar las puntuaciones de este informe desde este dispositivo o el servidor. Tus filtros se conservan.';

  @override
  String get viewerUnavailableTitle =>
      'No se pueden leer los datos del concurso';

  @override
  String get viewerUnknownReportBody =>
      'El enlace no coincide con ninguno de los informes del concurso. No hay nada que imprimir.';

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
  String windowTitleContest(String app, String contest) {
    return '$app: $contest';
  }

  @override
  String get wizardAddParticipant => 'Añadir participante';

  @override
  String get wizardAddParticipantTitle => 'Añadir participante';

  @override
  String get wizardAddScoringPilots =>
      'añade al menos 2 pilotos de puntuación.';

  @override
  String wizardAddedAsPilot(String name) {
    return '$name se ha añadido como piloto.';
  }

  @override
  String wizardAddedAsPilotShort(String name) {
    return '$name añadido como piloto.';
  }

  @override
  String get wizardAfterCreate => 'Después de crear';

  @override
  String get wizardAfterCreateConfig =>
      'Se abre la página de configuración del concurso.';

  @override
  String get wizardAfterCreateMatrix =>
      'No se ha dibujado una matriz de vuelo. El sorteo se puede crear desde la siguiente pantalla.';

  @override
  String get wizardAfterCreatePrivate =>
      'Permanece sin publicar y privado hasta que lo publiques.';

  @override
  String wizardAfterCreateReview(String discipline) {
    return 'Revisa las anulaciones de la disciplina $discipline y los ajustes restantes allí.';
  }

  @override
  String get wizardAllPilots => 'Todos los pilotos';

  @override
  String get wizardAllowed => 'Permitido';

  @override
  String wizardAlreadyInContest(String name) {
    return '$name ya está en la competición.';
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
      'Mantener a los pilotos fuera de vuelos consecutivos limita cómo el sorteo puede mezclar a los pilotos, por lo que algunos enfrentamientos se repiten con más frecuencia.';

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
      'Editar en lote a los participantes seleccionados';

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
  String get wizardChangeDisciplineGroupScore =>
      'Modo de puntuación de grupo y precisión, restablecido a los nuevos valores predeterminados';

  @override
  String wizardChangeDisciplineLanding(String discipline) {
    return 'Tabla de bonificación de aterrizaje de $discipline';
  }

  @override
  String wizardChangeDisciplineRules(String discipline, String rules) {
    return 'Reglas específicas de $discipline ($rules)';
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
  String get wizardChooseEndDate => 'Elegir la fecha de fin';

  @override
  String get wizardChoosePilots => 'Elegir pilotos';

  @override
  String wizardChoosePilotsBody(int selected, int total) {
    return 'Cada piloto se copia con su clase. $selected de $total seleccionados.';
  }

  @override
  String get wizardChoosePilotsTitle => 'Elegir pilotos para copiar';

  @override
  String get wizardChooseStartDate => 'Elegir la fecha de inicio';

  @override
  String get wizardCityLabel => 'Ciudad';

  @override
  String wizardClassSet(String value, int count) {
    return 'Clase establecida como $value para $count participantes.';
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
  String get wizardColumnsPreview => 'Columnas en la etapa de participantes';

  @override
  String get wizardConstraints => 'Restricciones';

  @override
  String get wizardContestDetails => 'Detalles del concurso';

  @override
  String get wizardContestNameLabel => 'Nombre del concurso *';

  @override
  String get wizardContestParticipantsLabel =>
      'Participantes de la competición';

  @override
  String get wizardContestsLoadFailed => 'No se pudieron cargar los concursos.';

  @override
  String get wizardContinueDraft => '¿Continuar con tu borrador?';

  @override
  String wizardContinueDraftBody(String when) {
    return 'Comenzaste un concurso que aún no se ha creado$when. Continúalo o empieza de nuevo y elimínalo.';
  }

  @override
  String get wizardContinueDraftButton => 'Continuar borrador';

  @override
  String wizardCopyAllPilots(int count) {
    return 'Todos los $count';
  }

  @override
  String get wizardCopyCopiesLabel => 'Copias';

  @override
  String get wizardCopyFromContest => 'Copiar de un concurso existente';

  @override
  String get wizardCopyModeAllPilots => 'Configuración + todos los pilotos';

  @override
  String get wizardCopyModeAllPilotsDesc =>
      'Todos los pilotos del concurso de origen, con su clase.';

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
      'Comienza con una configuración en blanco y sin pilotos.';

  @override
  String get wizardCopyModeSelectedPilots =>
      'Configuración + pilotos seleccionados';

  @override
  String get wizardCopyModeSelectedPilotsDesc =>
      'Selecciona algunos pilotos, con su clase, por ejemplo para una repesca.';

  @override
  String get wizardCopyNeverBrings =>
      'Copiar nunca trae puntuaciones, la matriz de vuelo, el historial de publicación, las invitaciones o el historial de auditoría.';

  @override
  String get wizardCopyNone => 'Ninguno';

  @override
  String get wizardCopyNotCopied => 'No copiado';

  @override
  String get wizardCopyNotCopiedValue =>
      'Equipos, modelos, participantes no voladores, puntuaciones, matriz, historial de publicación, invitaciones, historial de auditoría';

  @override
  String get wizardCopyPerPilot => 'Por piloto';

  @override
  String get wizardCopyPerPilotValue => 'Participación y clase';

  @override
  String get wizardCopyPilotsLabel => 'Pilotos';

  @override
  String get wizardCopySourceLabel => 'Origen';

  @override
  String get wizardCopySourceSection => 'Origen de copia';

  @override
  String get wizardCopySummaryLabel => 'Resumen de copia';

  @override
  String get wizardCopySummaryTitle => 'RESUMEN DE COPIA';

  @override
  String get wizardCountryLabel => 'País';

  @override
  String get wizardCreateContest => 'Crear competición';

  @override
  String get wizardCreatedAnnouncement => 'Competición creada.';

  @override
  String get wizardCreatedUnpublished => 'Creado sin publicar y privado';

  @override
  String get wizardCreatedUnpublishedBody =>
      'Nadie fuera del equipo de la competición puede verlo. Lo publicas más tarde desde la página de configuración de la competición.';

  @override
  String get wizardCreating => 'Creando competición…';

  @override
  String get wizardCreatingAnnouncement => 'Creando competición.';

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
  String get wizardDetailsFieldContestName => 'Nombre de la competición';

  @override
  String get wizardDetailsFieldEndDate => 'Fecha de fin';

  @override
  String get wizardDetailsFieldStartDate => 'Fecha de inicio';

  @override
  String get wizardDetailsFieldVenue => 'Sede / anfitrión';

  @override
  String get wizardDiscardDraft => '¿Descartar tu borrador?';

  @override
  String wizardDiscardDraftBody(String when) {
    return 'Un borrador guardado$when no se puede abrir con esta versión de la aplicación. Descártalo para comenzar un nuevo concurso.';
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
      'Estos son los valores predeterminados iniciales. Puede anular los tiempos de tarea, las bonificaciones de aterrizaje y las reglas después de que se cree el concurso, en la página de configuración del concurso.';

  @override
  String get wizardDisciplineSection => 'Disciplina';

  @override
  String get wizardDisciplineUnsupported => 'Aún no se admite';

  @override
  String get wizardDraftExplanation =>
      'Un borrador a la vez. Se guarda en este dispositivo y no se lista con los concursos.';

  @override
  String get wizardDraftKeptNote =>
      'La configuración en proceso se conserva hasta que la aplicación se cierre o se cree el concurso.';

  @override
  String get wizardDraftNotDeleted =>
      'Concurso creado, pero no se pudo eliminar su borrador guardado. Es posible que se le ofrezca de nuevo; elija Comenzar de nuevo.';

  @override
  String get wizardDraftNotSaved => 'Borrador no guardado';

  @override
  String get wizardDraftNotSavedBody =>
      'Tus últimos cambios no se guardaron. Todo lo que ingresaste sigue en pantalla.';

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
  String get wizardDrawModeManOnMan => 'Uno contra uno';

  @override
  String get wizardDrawModeManOnManDesc =>
      'Grupos aleatorios en cada ronda, mezclados para que los pilotos se encuentren con el mayor número de otros posibles.';

  @override
  String get wizardDrawModeSeeded => 'Uno contra uno con sembrado';

  @override
  String get wizardDrawModeSeededDesc =>
      'Después de las rondas con sembrado, los pilotos con puntuaciones similares vuelan juntos.';

  @override
  String wizardDrawModeUnavailable(String reason) {
    return 'No disponible mientras la protección de equipo esté activada. $reason Desactiva la protección de equipo para seleccionarlo.';
  }

  @override
  String get wizardDrawModeWhyExclusive =>
      'Los sorteos con sembrado colocan a los pilotos según su clasificación, por lo que no pueden mantener a los compañeros de equipo en grupos separados.';

  @override
  String get wizardDropAfterRound => 'Descarte tras la ronda';

  @override
  String get wizardDropAfterRoundDesc =>
      'Una vez que se completan este número de rondas, la peor ronda de cada piloto se excluye.';

  @override
  String get wizardDropDisabled => 'Deshabilitado';

  @override
  String get wizardDropOne => 'Uno descartado';

  @override
  String get wizardDropTwo => 'Dos descartados';

  @override
  String get wizardDroppedRoundsDesc =>
      'Peores rondas excluidas de la puntuación total de cada piloto.';

  @override
  String get wizardDroppedRoundsLabel => 'Rondas descartadas';

  @override
  String get wizardDroppedRoundsNeedFixing =>
      'Las rondas descartadas necesitan correcciones';

  @override
  String get wizardEdit => 'Editar';

  @override
  String get wizardEnabledOptions => 'Opciones habilitadas';

  @override
  String get wizardEndDateHelp => 'Fecha de fin';

  @override
  String get wizardEndDateLabel => 'Fecha de fin *';

  @override
  String wizardFewPilotsBanner(int count) {
    return 'Solo $count pilotos de puntuación';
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
  String get wizardFirstDropLabel => 'Primer descarte después de la ronda';

  @override
  String get wizardFromSource => 'Del origen';

  @override
  String wizardGoToStep(String title) {
    return 'Ir a $title';
  }

  @override
  String get wizardGroupScoreLabel => 'Puntuación del grupo';

  @override
  String get wizardGroupScoreNormalized => 'Normalizado';

  @override
  String get wizardGroupScoreNormalizedDesc =>
      'Normalizado: puntos de vuelo más bonificación de aterrizaje, normalizado a 1000 en cada grupo.';

  @override
  String get wizardGroupScoreRaw => 'Bruto';

  @override
  String get wizardGroupScoreRawDesc =>
      'Bruto: puntos de vuelo más bonificación de aterrizaje, no normalizado.';

  @override
  String get wizardGroupScoreTime => 'Tiempo';

  @override
  String get wizardGroupScoreTimeDesc =>
      'Tiempo: el tiempo de vuelo se normaliza a 1000 en cada grupo, luego se añade la bonificación de aterrizaje.';

  @override
  String wizardGroupScoreTraditional(String discipline) {
    return 'Ya no es un concurso tradicional de $discipline';
  }

  @override
  String wizardGroupScoreTraditionalBody(String discipline, String mode) {
    return '$discipline usa puntuación de grupo $mode por defecto.';
  }

  @override
  String get wizardGroupSettingsBlocked =>
      'La configuración de grupos está bloqueada';

  @override
  String get wizardGroupsAndRounds => 'Grupos y rondas';

  @override
  String get wizardGroupsPerRound => 'Grupos por ronda';

  @override
  String wizardGroupsRange(int min, int max, int scoring) {
    return 'Entre $min y $max para $scoring pilotos puntuables.';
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
      'Elija una disciplina. Establece la tarea predeterminada, la bonificación de aterrizaje y las reglas de puntuación.';

  @override
  String get wizardIntroDrawOptions =>
      'Configure cómo se agrupan los pilotos. Realiza el sorteo de la matriz después de que se cree el concurso.';

  @override
  String get wizardIntroParticipantOptions =>
      'Active solo lo que este concurso necesita. Cada opción añade columnas a la etapa de Participantes.';

  @override
  String get wizardIntroParticipants =>
      'Añada pilotos y asistentes. Cada piloto de puntuación necesita las columnas marcadas con *.';

  @override
  String get wizardIntroScoringPublication =>
      'Revise los valores predeterminados de esta disciplina y cambie lo que este concurso haga de manera diferente.';

  @override
  String get wizardIntroSummaryCreate =>
      'Revise cada sección y luego cree el concurso.';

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
  String get wizardLaneMode => 'Modo de carril';

  @override
  String get wizardLaneModeDesc =>
      'Si los pilotos obtienen un carril de lanzamiento dentro de su grupo.';

  @override
  String get wizardLaneNone => 'Ninguno';

  @override
  String get wizardLaneRandom => 'Aleatorio';

  @override
  String get wizardLanes => 'Carriles';

  @override
  String get wizardLeave => 'Abandonar';

  @override
  String get wizardLeaveBody =>
      'Su borrador se conserva en este dispositivo. Puede completarlo más tarde desde Concursos.';

  @override
  String get wizardLeaveErrors =>
      'Los campos con errores en esta etapa necesitan corrección antes de que se pueda crear el concurso.';

  @override
  String get wizardLeaveSaveFailed =>
      'No se pudieron guardar sus últimos cambios y se perderán.';

  @override
  String get wizardLeaveTitle => '¿Abandonar el nuevo concurso?';

  @override
  String get wizardLeftMessage =>
      'Abandonó el asistente. Su borrador se conserva.';

  @override
  String get wizardLoadingSource =>
      'Cargando configuración y lista de pilotos…';

  @override
  String get wizardLocation => 'Ubicación';

  @override
  String get wizardMatrixNotDrawn => 'La matriz no se ha sorteado aquí';

  @override
  String get wizardMatrixNotDrawnBody =>
      'Después de crear la competición, sorte la matriz desde la configuración de la competición. Usará estas configuraciones.';

  @override
  String get wizardMinPilotsBanner => 'Añade al menos 2 pilotos de puntuación';

  @override
  String get wizardMinPilotsBannerBody =>
      'Una competición necesita 2 o más pilotos de puntuación. Los roles no voladores no cuentan.';

  @override
  String wizardMinimumGroups(int min, int team) {
    return 'Mínimo $min: la protección de equipo mantiene a los $team pilotos de tu equipo más grande en grupos separados.';
  }

  @override
  String get wizardModels => 'Modelos';

  @override
  String wizardModelsEntered(int count) {
    return '$count ingresados; los pilotos sin uno están bien';
  }

  @override
  String wizardModelsEnteredSimple(int count) {
    return '$count ingresados';
  }

  @override
  String get wizardMore => 'Más';

  @override
  String get wizardName => 'Nombre';

  @override
  String get wizardNeedsAtLeast2 =>
      'Se necesitan al menos 2 pilotos de puntuación';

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
    return 'Necesita correcciones ($count)';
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
    return 'Nadie en esta competición coincide con “$query”.';
  }

  @override
  String get wizardNoParticipants => 'Aún no hay participantes';

  @override
  String get wizardNoParticipantsBody =>
      'Busca personas por nombre o correo electrónico arriba, o añade a alguien nuevo. La competición necesita al menos 2 pilotos de puntuación.';

  @override
  String get wizardNoParticipantsHelp =>
      'Busca personas por nombre o correo electrónico arriba, o añade a alguien nuevo. El concurso necesita al menos 2 pilotos puntuadores.';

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
  String get wizardNotCopying => 'Sin copia';

  @override
  String get wizardNotCreated => 'La competición no se creó';

  @override
  String wizardNotCreatedBody(String error) {
    return '$error Todo lo que ingresaste se conserva en el borrador.';
  }

  @override
  String get wizardOff => 'Desactivado';

  @override
  String wizardOfflineNote(String local) {
    return 'Estás sin conexión. Los concursos públicos se pueden buscar cuando vuelvas a estar en línea. $local siguen disponibles.';
  }

  @override
  String get wizardOn => 'Activado';

  @override
  String get wizardOnThisDevice => 'En este dispositivo';

  @override
  String get wizardOptionClassesDesc =>
      'Puntúa a los pilotos en clases como Open o Sportsman.';

  @override
  String get wizardOptionClassesEffect =>
      'Añade una columna de Clase obligatoria para cada piloto puntuable.';

  @override
  String get wizardOptionClassesTitle => 'Clases';

  @override
  String get wizardOptionModelsDesc =>
      'Registra los modelos que vuela cada piloto.';

  @override
  String get wizardOptionModelsEffect =>
      'Añade una columna de modelos para puntuar a los pilotos.';

  @override
  String get wizardOptionModelsNote =>
      'Añade modelos en cualquier momento. Un piloto sin un modelo nunca retrasa el concurso.';

  @override
  String get wizardOptionModelsTitle => 'Modelos de piloto';

  @override
  String get wizardOptionPilotNumbersDesc =>
      'Asigna a cada piloto un número para este concurso.';

  @override
  String get wizardOptionPilotNumbersEffect =>
      'Añade una columna de Nº de piloto. Los números se asignan en el primer sorteo.';

  @override
  String get wizardOptionPilotNumbersNote =>
      'Cualquier número mostrado antes del primer sorteo se etiqueta como provisional.';

  @override
  String get wizardOptionPilotNumbersTitle => 'Números de piloto del concurso';

  @override
  String get wizardOptionRolesDesc =>
      'Incluye a personas que no vuelan, como cronometristas y el CD.';

  @override
  String get wizardOptionRolesEffect =>
      'Añade una columna de Rol. Las personas nuevas comienzan como Piloto. Los roles no voladores no tienen filas de puntuación.';

  @override
  String get wizardOptionRolesTitle => 'Roles del concurso';

  @override
  String get wizardOptionTeamsDesc =>
      'Agrupa a los pilotos en equipos para obtener una puntuación de equipo.';

  @override
  String get wizardOptionTeamsEffect =>
      'Añade una columna de Equipo. Escribe un nombre para crear un equipo. Los pilotos sin equipo quedan sin asignar. La protección de equipos se vuelve disponible en las opciones de sorteo.';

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
      other: '$count participantes necesitan correcciones antes de continuar',
      one: '1 participante necesita correcciones antes de continuar',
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
      other: '$count participantes eliminados de esta competición.',
      one: '1 participante eliminado de esta competición.',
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
    return 'con $groups grupos, algunos tendrían menos de 2 pilotos puntuables. Use $max o menos.';
  }

  @override
  String wizardPilotsPerGroupCount(
    int scoring,
    int groups,
    String plural,
    int min,
    int max,
  ) {
    return '$scoring pilotos puntuables en $groups grupo$plural · grupo más pequeño $min, más grande $max';
  }

  @override
  String wizardPilotsPerGroupCountNoGroups(int scoring) {
    return '$scoring pilotos puntuables';
  }

  @override
  String get wizardPilotsPerGroupEnter1 => 'introduzca al menos 1 grupo.';

  @override
  String get wizardPilotsPerGroupOk =>
      'cada grupo tiene al menos 2 pilotos puntuables.';

  @override
  String wizardPilotsPerGroupProtection(int min, int team) {
    return 'la protección de equipo necesita al menos $min grupos. Su equipo más grande tiene $team pilotos puntuables.';
  }

  @override
  String get wizardPilotsPerGroupProtectionOff =>
      'La protección de equipo está desactivada, por lo que los compañeros de equipo pueden compartir un grupo.';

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
      'Dígitos mostrados y almacenados después del punto decimal.';

  @override
  String wizardPrecisionExample(String result) {
    return 'Ejemplo: 987.4567 → $result';
  }

  @override
  String get wizardPrecisionLabel => 'Precisión decimal de la puntuación total';

  @override
  String get wizardPreliminaryRounds => 'Rondas preliminares';

  @override
  String get wizardPublic => 'Público';

  @override
  String get wizardPublicNeedsConnection => 'Público (requiere conexión)';

  @override
  String wizardPublicUnavailable(String local) {
    return 'La búsqueda de concursos públicos aún no está disponible. Copia desde $local por ahora.';
  }

  @override
  String get wizardPublicUpdateAutomatic => 'Automático';

  @override
  String get wizardPublicUpdateAutomaticDesc =>
      'Los resultados públicos se actualizan a medida que se introducen las puntuaciones.';

  @override
  String get wizardPublicUpdateDesc =>
      'Cuándo se actualizan los resultados públicos una vez publicado el concurso.';

  @override
  String get wizardPublicUpdateLabel => 'Política de actualización pública';

  @override
  String get wizardPublicUpdateManual => 'Manual';

  @override
  String get wizardPublicUpdateManualDesc =>
      'Los resultados públicos se actualizan solo cuando los publicas.';

  @override
  String get wizardPublicUpdateRoundCompletion => 'Al completar la ronda';

  @override
  String get wizardPublicUpdateRoundCompletionDesc =>
      'Los resultados públicos se actualizan cuando una ronda está completa.';

  @override
  String get wizardRegionLabel => 'Estado / provincia';

  @override
  String get wizardRemoveSource => 'Eliminar origen';

  @override
  String get wizardRequired => '* Obligatorio';

  @override
  String get wizardResetToDefault => 'Restablecer a predeterminado';

  @override
  String get wizardRetry => 'Reintentar';

  @override
  String get wizardRetrySave => 'Reintentar guardar';

  @override
  String get wizardReviewRequestsDesc =>
      'Permitir que los pilotos pidan al director del concurso que revise una puntuación.';

  @override
  String get wizardReviewRequestsLabel =>
      'Solicitudes de revisión de puntuación';

  @override
  String wizardRoleSet(String value, int count) {
    return 'Rol establecido como $value para $count participantes.';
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
      'Se pueden añadir rondas después de que comience el concurso.';

  @override
  String get wizardRoundsGroups => 'Rondas y grupos';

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
  String get wizardScoringPilots => 'Pilotos de puntuación';

  @override
  String wizardScoringPilotsCount(int count) {
    return '$count pilotos de puntuación';
  }

  @override
  String get wizardSecondDropAfterRound => 'Segundo descarte tras la ronda';

  @override
  String get wizardSecondDropDesc =>
      'Una vez que se completan este número de rondas, la segunda peor ronda también se excluye. Debe ser posterior a la primera.';

  @override
  String get wizardSecondDropLater =>
      'El segundo descarte debe ser posterior al primero.';

  @override
  String get wizardSeededRounds => 'Rondas con cabezas de serie';

  @override
  String get wizardSeededRoundsAtLeast1 => 'Al menos 1 ronda con sembrado';

  @override
  String get wizardSeededRoundsDesc =>
      'Rondas uno contra uno voladas antes de que comience el sembrado. Mínimo 1.';

  @override
  String get wizardSeededUnavailableNote =>
      'No disponible con Uno contra uno con sembrado';

  @override
  String get wizardSeededUnavailableNote2 =>
      'Uno contra uno con sembrado ya no está disponible';

  @override
  String get wizardSeededUnavailableNote2Body =>
      'No se pueden combinar. Desactívalo si quieres un sorteo con sembrado.';

  @override
  String wizardSeededUnavailableNoteBody(String reason) {
    return '$reason Elige Uno contra uno para usar la protección de equipo.';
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
  String get wizardSourceContest => 'Concurso de origen';

  @override
  String wizardSourceFailed(String name) {
    return 'No se pudo cargar “$name”';
  }

  @override
  String get wizardSourceFailedBody =>
      'El concurso no se cargó. Reintente, o elimine el origen y continúe sin copiar.';

  @override
  String get wizardSourceRemoved =>
      'Origen eliminado. Puede continuar sin copiar.';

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
  String get wizardStepCurrentNeedsAttention => 'Actual · requiere atención';

  @override
  String get wizardStepDetailsCopySource => 'Detalles y copiar origen';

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
  String get wizardStepNeedsAttention => 'Requiere atención';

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
  String get wizardStepSummaryCreate => 'Resumen y crear';

  @override
  String get wizardStepVisited => 'Visitado';

  @override
  String wizardStepsComplete(int complete, int total) {
    return '$complete de $total pasos completados';
  }

  @override
  String get wizardTask => 'Tarea';

  @override
  String wizardTeamCount(String count) {
    return '$count cuenta para la puntuación del equipo';
  }

  @override
  String get wizardTeamPilotCountHelper =>
      'Los mejores N pilotos de cada equipo forman la puntuación del equipo.';

  @override
  String get wizardTeamPilotCountLabel =>
      'Pilotos contados para la puntuación del equipo *';

  @override
  String get wizardTeamProtection => 'Protección de equipo';

  @override
  String get wizardTeamProtectionAvailable =>
      'La protección de equipos ahora está disponible en las opciones de sorteo. Mantiene a los compañeros de equipo fuera del mismo grupo.';

  @override
  String wizardTeamProtectionDesc(int count) {
    return 'Mantiene a los compañeros de equipo fuera del mismo grupo. Requiere al menos tantos grupos como pilotos tiene tu equipo más grande ($count).';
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
  String get wizardTeamsOffNote => 'Los equipos están desactivados';

  @override
  String get wizardTeamsOffNoteBody =>
      'Activa Equipos en las opciones de participante para usar la protección de equipo.';

  @override
  String get wizardTeamsTurnedOff =>
      'Equipos desactivados. Se eliminaron las asignaciones de equipos y los no pilotos.';

  @override
  String get wizardTimeLabel => 'Tiempo';

  @override
  String get wizardTimeZoneDefault =>
      'Predeterminado del país, si no, la zona horaria de este dispositivo.';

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
    return 'Las asignaciones de equipos se eliminan de $count participante$plural ($teams equipo$teamPlural).';
  }

  @override
  String get wizardTurnOffTeamsGroupSize =>
      'Comprueba el tamaño del grupo en las opciones de sorteo. La protección de equipos ya no establece un mínimo.';

  @override
  String wizardTurnOffTeamsNonPilots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count participantes que no son pilotos se eliminan de la competición.',
      one: '1 participante que no es piloto se elimina de la competición.',
    );
    return '$_temp0';
  }

  @override
  String get wizardUse => 'Usar';

  @override
  String get wizardUseThesePilots => 'Usar estos pilotos';

  @override
  String get wizardValidationChooseDiscipline => 'Elige una disciplina.';

  @override
  String wizardValidationEndDateBeforeStart(String start) {
    return 'La fecha de fin no puede ser anterior a la fecha de inicio ($start).';
  }

  @override
  String get wizardValidationEndDateFormat =>
      'Usa una fecha como 15 de nov de 2026.';

  @override
  String get wizardValidationEnterEndDate => 'Introduce una fecha de fin.';

  @override
  String get wizardValidationEnterName => 'Introduce un nombre de concurso.';

  @override
  String get wizardValidationEnterStartDate => 'Introduce una fecha de inicio.';

  @override
  String get wizardValidationEnterVenue =>
      'Introduce el lugar o club anfitrión.';

  @override
  String wizardValidationGroupsMax(int max) {
    return 'Usa $max o menos para que cada grupo tenga al menos 2 pilotos puntuables.';
  }

  @override
  String wizardValidationGroupsMin(int min) {
    return 'La protección de equipos necesita al menos $min grupos.';
  }

  @override
  String wizardValidationMustBeAfterRound(int round) {
    return 'Debe ser posterior a la ronda $round.';
  }

  @override
  String get wizardValidationSeededRounds => 'Introduce 1 o más.';

  @override
  String get wizardValidationStartDateFormat =>
      'Usa una fecha como 14 de nov de 2026.';

  @override
  String get wizardValidationWholeNumber =>
      'Introduce un número entero mayor que 0.';

  @override
  String get wizardVenueHelper =>
      'Nombre del campo o club anfitrión tal como debe aparecer en los resultados.';

  @override
  String get wizardVenueHost => 'Sede / organizador';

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
      'Bloquear impide cambios en la configuración, los participantes, la matriz y las puntuaciones.';

  @override
  String get workspaceAdminLocked => 'Bloqueado';

  @override
  String get workspaceAdminUnlockScope =>
      'Desbloquear permite volver a realizar cambios en la configuración, los participantes, la matriz y las puntuaciones.';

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
      'El archivado aún no está disponible: el servidor no tiene una acción de archivo.';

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
      'Sin conexión. La puntuación y los demás controles siguen funcionando en este dispositivo y se sincronizarán cuando vuelvas a estar en línea. La publicación, la visibilidad y la retirada de la lista requieren una conexión.';

  @override
  String get workspaceBannerOfflineNoLocal =>
      'Sin conexión. No se pueden guardar los cambios hasta que vuelvas a estar en línea; lo que se muestra en pantalla puede estar desactualizado.';

  @override
  String workspaceBannerStaleChange(String change) {
    return 'Tu cambio a $change no se aplicó. Esta página está desactualizada.';
  }

  @override
  String get workspaceBannerStaleRefresh => 'Actualizar';

  @override
  String get workspaceBannerTryAgain => 'Reintentar';

  @override
  String workspaceBannerUnreachable(String copyTime) {
    return 'No se puede conectar con el servidor de Soar Score. Se muestra la copia de este dispositivo de $copyTime. La puntuación sigue funcionando aquí y se sincronizará; la publicación, la visibilidad y la retirada de la lista están desactivadas hasta que el servidor vuelva a estar disponible.';
  }

  @override
  String get workspaceChecklistLoadFailed =>
      'No se pudo cargar la lista de configuración.';

  @override
  String get workspaceChecklistLoading => 'Cargando la lista de configuración…';

  @override
  String get workspaceChecklistOptional => 'Opcional';

  @override
  String get workspaceChecklistOptionalNote =>
      'No es necesario para realizar el concurso';

  @override
  String get workspaceChecklistTitle => 'Lista de configuración';

  @override
  String get workspaceCompleteAllClear =>
      'Cada vuelo tiene una puntuación y cada ronda ha sido volada.';

  @override
  String get workspaceCompleteBody =>
      'Completar cierra la puntuación de los participantes y termina el ocultamiento de resultados. No hay forma de volver a En curso. Las correcciones de puntuación autorizadas siguen siendo posibles.';

  @override
  String get workspaceCompleteButton => 'Completar concurso';

  @override
  String get workspaceCompleteLifecycle =>
      'Ciclo de vida: En curso → Completado';

  @override
  String workspaceCompleteMissingScores(int count, String word) {
    return '• ${count}SMART_ARB_PH_1__ sin puntuación';
  }

  @override
  String get workspaceCompleteScope =>
      'Completar finaliza el concurso: se cierra la puntuación y los resultados son definitivos.';

  @override
  String get workspaceCompleteScoresUnknown =>
      'No se pudieron cargar las puntuaciones, por lo que las puntuaciones faltantes y las rondas no voladas no se enumeran.';

  @override
  String get workspaceCompleteStillOpen => 'Aún pendiente:';

  @override
  String get workspaceCompleteTitle => '¿Completar concurso?';

  @override
  String workspaceCompleteUnflownRounds(String word, String rounds) {
    return '• ${word}SMART_ARB_PH_1__ no voladas';
  }

  @override
  String get workspaceControlAdministration => 'Administración';

  @override
  String get workspaceControlArchive => 'Archivo';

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
    return '$message No se ha cambiado nada.';
  }

  @override
  String get workspaceLoadFailedRetry => 'Reintentar';

  @override
  String get workspaceLoadFailedTitle => 'No se pudo cargar este concurso';

  @override
  String get workspaceLoadingLabel => 'Cargando concurso';

  @override
  String get workspaceLockBody =>
      'El concurso aún puede verse y publicarse. Bloquear no lo completa ni cierra la puntuación de los participantes.';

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
      'Mientras esté bloqueado, estos cambios se rechazan:';

  @override
  String get workspaceLockScoresItem => '• Puntuaciones';

  @override
  String get workspaceLockTitle => '¿Bloquear administración?';

  @override
  String get workspaceNextStepFailed =>
      'No se pudo calcular el siguiente paso.';

  @override
  String get workspaceNextStepLoading => 'Calculando el siguiente paso…';

  @override
  String get workspaceNextStepUnavailable =>
      'No se pudo cargar parte de la información.';

  @override
  String get workspaceNoApiClient => 'No hay cliente de API disponible.';

  @override
  String get workspaceNotFoundBack => 'Volver a Concursos';

  @override
  String get workspaceNotFoundBody =>
      'Este enlace no coincide con un concurso en este dispositivo o en el servidor. Puede haber sido eliminado o el enlace está incompleto.';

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
  String get workspaceSectionInvitations => 'Invitaciones a pilotos';

  @override
  String get workspaceSectionNextStep => 'Siguiente paso';

  @override
  String get workspaceSectionProgress => 'Progreso de la ronda';

  @override
  String get workspaceStatusTitle => 'Estado';

  @override
  String get workspaceSuggestionDismissed =>
      'Sugerencia descartada. Volverá a aparecer si pasan otras 48 horas sin puntuaciones.';
}
