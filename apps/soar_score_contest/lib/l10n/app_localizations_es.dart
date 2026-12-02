// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appearanceHeading => 'Apariencia';

  @override
  String get appearanceDescription =>
      'Elige un aspecto claro u oscuro o sigue el de tu dispositivo. Esta opción se guarda en este dispositivo para tu cuenta y no se comparte con otros dispositivos.';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeSaveFailed =>
      'No se pudo guardar el tema. Se aplicará hasta que cierres la app.';

  @override
  String get textSizeHeading => 'Tamaño del texto';

  @override
  String get textSizeDescription =>
      'Aumenta el tamaño del texto en este dispositivo. Esta configuración se guarda para tu cuenta y no se comparte con otros dispositivos. La configuración de tamaño de texto propia de tu dispositivo sigue aplicándose encima.';

  @override
  String get textSizeDefault => 'Predeterminado';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizeExtraLarge => 'Extra grande';

  @override
  String get textSizePreview => 'Ejemplo: Ronda 3, Grupo B, Piloto 12';

  @override
  String get textSizeSaveFailed =>
      'No se pudo guardar el tamaño del texto. Se aplicará hasta que cierres la app.';

  @override
  String get startupInitializing => 'Inicializando el sistema...';

  @override
  String get startupStarting => 'Iniciando...';

  @override
  String get startupUpdating => 'Actualizando el sistema...';

  @override
  String get startupSplashHeading => 'Pantalla de inicio';

  @override
  String get startupSplashDescription =>
      'Toma efecto la próxima vez que se inicie la aplicación.';

  @override
  String get startupSplashSwitch => 'Mostrar pantalla de inicio';

  @override
  String get startupSplashSaveFailed =>
      'No se pudo guardar la configuración. Se mantiene como estaba.';

  @override
  String get panelsHeading => 'Paneles';

  @override
  String get panelsDescription =>
      'Los paneles que ocultas o minimizas, como el resumen de la matriz, permanecen así en este dispositivo para tu cuenta, en cada concurso.';

  @override
  String get panelsResetButton =>
      'Restablecer paneles a los valores predeterminados';

  @override
  String get panelsResetDone =>
      'Los paneles han vuelto a sus valores predeterminados.';

  @override
  String get panelsResetSaveFailed =>
      'No se pudo guardar el restablecimiento. Se aplicará hasta que cierre la app.';

  @override
  String get reportOptionsHeading => 'Opciones de informe';

  @override
  String get reportOptionsDescription =>
      'Las opciones de informe se recuerdan cada vez que las cambias. Puedes restablecerlas todas al valor predeterminado.';

  @override
  String get reportOptionsResetButton => 'Restablecer opciones del informe';

  @override
  String get reportOptionsResetDone =>
      'Las opciones de informe se han restablecido a sus valores predeterminados.';

  @override
  String get reportOptionsResetSaveFailed =>
      'No se pudo guardar la restablecer.';

  @override
  String get timeZoneHeading => 'Zona horaria';

  @override
  String get timeZoneDescription =>
      'Las horas que se muestran en la aplicación, como cuándo se guardó o sincronizó algo por última vez, utilizan esta zona horaria. Las horas que ven los pilotos siempre utilizan la zona horaria propia del concurso. Esto sigue tu cuenta.';

  @override
  String get timeZoneDeviceButton => 'Usar la zona horaria de este dispositivo';

  @override
  String get timeZoneFollowsDevice => 'Siguiendo este dispositivo.';

  @override
  String get timeZoneSaveFailed =>
      'No se pudo guardar la zona horaria. Se aplicará hasta que cierre la app.';

  @override
  String get localeHeading => 'Idioma y formatos';

  @override
  String get localeDescription =>
      'Establece el idioma y cómo se escriben las fechas y los números para usted. Esto sigue su cuenta.';

  @override
  String get localeLabel => 'Idioma y formato';

  @override
  String get localeDevice => 'Usar el idioma de este dispositivo';

  @override
  String get localeEnUs => 'Inglés (Estados Unidos)';

  @override
  String get localeSaveFailed =>
      'No se pudo guardar el idioma. Se aplicará hasta que cierre la aplicación.';

  @override
  String get preferencesNeedSignIn =>
      'Inicia sesión para guardar esto en tu cuenta. Se aplicará hasta que cierres la app.';

  @override
  String get fileOperationRetryHint => 'Elige otro lugar e inténtalo de nuevo.';

  @override
  String get cancelButton => 'Cancelar';

  @override
  String get exportContestButton => 'Exportar…';

  @override
  String exportDialogTitle(String name) {
    return 'Exportar $name';
  }

  @override
  String get exportDialogDescription =>
      'Guarda todo el concurso en un archivo .rcsoar, para soporte o como copia de seguridad. No se envía nada a ningún lugar.';

  @override
  String get exportRedactionTitle =>
      'Eliminar direcciones de correo electrónico';

  @override
  String get exportRedactionSubtitle =>
      'Desactívalo para realizar una copia de seguridad completa. Los nombres, los clubes y las puntuaciones se conservan en cualquier caso.';

  @override
  String get exportForSupportTitle => 'Exportar para soporte';

  @override
  String get exportForSupportSubtitle =>
      'Para encontrar un problema. El archivo conserva las direcciones de correo electrónico y todos los demás datos del concurso e incluye el registro de la aplicación y los detalles de esta instalación.';

  @override
  String get exportNotice =>
      'El archivo no está cifrado. Cualquier persona que lo tenga puede leer el concurso. Envíalo solo a personas de confianza.';

  @override
  String get exportSaveButton => 'Guardar archivo…';

  @override
  String exportSaved(String name) {
    return 'Guardado $name';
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
  String get importButton => 'Importar concurso…';

  @override
  String importOpenFailed(String reason) {
    return 'No se pudo abrir el archivo. $reason';
  }

  @override
  String importFileRefused(String name, String reason) {
    return 'No se puede importar $name. $reason';
  }

  @override
  String importFailed(String reason) {
    return 'El concurso no se importó. $reason';
  }

  @override
  String importDialogTitle(String name) {
    return 'Importar $name';
  }

  @override
  String get importConfirmButton => 'Importar';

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
  String get importModeInspectionTitle =>
      'Abrir como copia local para inspección';

  @override
  String get importModeInspectionNotice =>
      'Se conserva solo en este equipo. Nada de lo que hagas con él se envía al servicio, sin importar quién esté iniciado.';

  @override
  String get importModeEditableTitle => 'Importar como copia editable';

  @override
  String get importModeEditableNotice =>
      'Propietario de la cuenta en uso, como un concurso creado aquí. La instalación original puede seguir ejecutando el concurso hasta que se mueva aquí, y la sincronización puede ser rechazada hasta entonces.';

  @override
  String get importDoneInspection =>
      'Importado como copia local. No está sincronizado.';

  @override
  String get importDoneEditable => 'Importado como copia editable.';

  @override
  String get inspectionChipLabel => 'Copia importada, no sincronizada';

  @override
  String get inspectionNotice =>
      'Este concurso se importó para inspección. Permanece en este equipo: nada de su contenido se envía al servicio, sin importar quién esté iniciado en la sesión.';

  @override
  String get shellRoundLabel => 'Ronda';

  @override
  String shellRoundValue(int round, int total) {
    return '$round de $total';
  }

  @override
  String shellRoundGroupValue(int round, int total, String group) {
    return '$round de $total, grupo $group';
  }

  @override
  String get shellRoundNotStarted => 'No iniciado';

  @override
  String get shellRoundFinished => 'Finalizado';

  @override
  String shellRoundSemantics(String label, String value) {
    return '$label: $value. Ir a puntuación';
  }

  @override
  String get alphaNoticeTitle => 'Versión alfa';

  @override
  String get alphaNoticeIntro =>
      'RC Soar Score es una versión preliminar. Lee esto antes de continuar.';

  @override
  String get alphaNoticeStorage =>
      'Los directores del concurso no deben esperar que esta aplicación almacene los datos del concurso a largo plazo. La próxima versión podría requerir restablecer la base de datos.';

  @override
  String get alphaNoticeScoring =>
      'El sistema de puntuación debería ser correcto, pero se deben realizar comprobaciones manuales.';

  @override
  String get alphaNoticeMissing =>
      'Funcionalidades principales, como la autocalificación del piloto y el compartir resultados de concursos, no están terminadas.';

  @override
  String get alphaNoticePrimary =>
      'El software aún se encuentra en una versión inicial y no debe ser su método principal para seguir un concurso y puntuarlo.';

  @override
  String get alphaNoticeAcknowledge =>
      'Entiendo esto y no responsabilizaré a los desarrolladores de la aplicación.';

  @override
  String get alphaNoticeContinue => 'Continuar';

  @override
  String get storageIndicatorName => 'Almacenamiento local';

  @override
  String get storageStatusAvailable => 'Disponible';

  @override
  String get storageStatusChecking => 'Comprobando';

  @override
  String get storageStatusUnavailable => 'No disponible';

  @override
  String storageIndicatorTooltip(String name, String status) {
    return '$name: $status';
  }

  @override
  String storageDetailStatus(String status) {
    return 'Estado: $status';
  }

  @override
  String storageDetailLastObserved(String time) {
    return 'Última observación: $time';
  }

  @override
  String get storageNeverObserved => 'Nunca';

  @override
  String get storageDetailNote =>
      'Dónde este dispositivo guarda los concursos y las puntuaciones. Cuando no está disponible, no se pueden guardar los cambios.';

  @override
  String storageDetailError(String error) {
    return 'Error: $error';
  }

  @override
  String get storageRetry => 'Reintentar ahora';

  @override
  String get storageDetailClose => 'Aceptar';

  @override
  String get syncStatusChecking => 'Comprobando…';

  @override
  String get syncStatusSyncing => 'Sincronizando…';

  @override
  String get syncStatusLocalOnly => 'Solo local';

  @override
  String get syncStatusNotSynced => 'Aún no sincronizado';

  @override
  String get syncStatusSuccessful => 'Sincronización correcta';

  @override
  String get syncStatusPending => 'Cambios pendientes';

  @override
  String get syncStatusFailed => 'Error de sincronización';

  @override
  String get syncStatusConflicts => 'Conflictos de sincronización';

  @override
  String get syncStatusRefused => 'Cambios rechazados';

  @override
  String syncTooltipLastSynced(String time) {
    return 'Última sincronización $time';
  }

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
  String syncTooltipAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios requieren tu atención',
      one: '1 cambio requiere tu atención',
    );
    return '$_temp0';
  }

  @override
  String get syncTooltipLocalOnly =>
      'Este dato solo está en este dispositivo y no se ha realizado una copia de seguridad.';

  @override
  String get syncTooltipAction => 'Haz clic para sincronizar ahora';

  @override
  String get refreshStatusReady => 'Actualizar';

  @override
  String get refreshStatusRefreshing => 'Actualizando';

  @override
  String get refreshStatusFailed => 'Error al actualizar';

  @override
  String refreshTooltipLast(String time) {
    return 'Última actualización $time';
  }

  @override
  String get refreshTooltipAction =>
      'Haz clic para actualizar ahora. La página también se actualiza sola cada pocos minutos cuando hay cambios.';

  @override
  String refreshSemanticsLabel(String status) {
    return 'Actualizar: $status';
  }

  @override
  String syncSemanticsLabel(String status) {
    return 'Sincronizar: $status';
  }

  @override
  String get unsyncedWarningTitle => 'Los cambios no se han sincronizado';

  @override
  String unsyncedWarningBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios no',
      one: '1 cambio no',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'no se pueden recuperar',
      one: 'no se puede recuperar',
    );
    return '$_temp0 han sido enviados al servicio. Si continúas, $_temp1.';
  }

  @override
  String get unsyncedWarningContinue => 'Continuar de todos modos';

  @override
  String get unsyncedWarningCancel => 'Cancelar';

  @override
  String drawProgress(int percent, int seed, int seedCount) {
    return 'Dibujando la matriz: $percent% (semilla $seed de $seedCount)';
  }

  @override
  String get drawProgressStarting => 'Iniciando el sorteo…';

  @override
  String get drawRunningNote =>
      'Puedes cancelar el sorteo. Nada cambiará hasta que termine.';

  @override
  String get drawCancelButton => 'Cancelar dibujo';

  @override
  String get drawCancelling => 'Cancelando…';

  @override
  String get drawCancelled => 'Dibujo cancelado. No se realizó ningún cambio.';

  @override
  String get drawCancelFailed =>
      'No se pudo contactar con el servidor para cancelar. El sorteo sigue en curso. Intente Cancelar de nuevo.';

  @override
  String get matrixAddRoundsButton => 'Añadir rondas';

  @override
  String get matrixRedrawButton => 'Redibujar rondas sin puntuación';

  @override
  String get matrixActionLocked =>
      'La administración está bloqueada. Desbloquee el concurso para agregar o redibujar rondas.';

  @override
  String get matrixActionNotEditable =>
      'Las rondas se pueden agregar o redibujar desde el primer sorteo hasta que la competición esté completa.';

  @override
  String get matrixRedrawAllScored =>
      'Cada ronda tiene puntuaciones, por lo que no hay nada que redibujar.';

  @override
  String matrixRedrawRoundLocked(int round) {
    return 'La ronda $round está bloqueada. Desbloquéala antes de redibujar.';
  }

  @override
  String matrixRedrawGroupLocked(int round) {
    return 'Un grupo de $round rondas está bloqueado. Desbloquéalo antes de redibujar.';
  }

  @override
  String get matrixAddTitle => 'Agregar rondas';

  @override
  String matrixAddIntro(int last) {
    return 'Las nuevas rondas continúan después de la ronda $last. Los pilotos que ya se han enfrentado se mantienen separados, como en el primer sorteo, y el resumen de equidad cuenta todas las rondas. No se sortean los pilotos retirados.';
  }

  @override
  String get matrixRedrawTitle => 'Redibujar rondas sin puntuación';

  @override
  String matrixRedrawIntro(String span) {
    return 'Reemplaza los $span sin puntuar. Las rondas anteriores se mantienen y cuentan para quién ha enfrentado a quién. Los pilotos retirados no se sortean. Cada reordenación utiliza una nueva semilla aleatoria, a menos que establezca una en Avanzado.';
  }

  @override
  String get matrixRoundsToAdd => 'Rondas a añadir';

  @override
  String get matrixRoundsToDraw => 'Rondas para dibujar';

  @override
  String matrixAddRoundsNote(String span) {
    return 'Dibuja $span.';
  }

  @override
  String matrixRedrawRoundsNote(String span) {
    return 'Dibuja $span en lugar de las rondas sin puntuar.';
  }

  @override
  String matrixRedrawRoundsRemoved(String span, String removed) {
    return 'Se dibujan $span. $removed se eliminarán.';
  }

  @override
  String matrixGroupsFromRound(int round) {
    return 'De la ronda $round de la matriz actual.';
  }

  @override
  String get matrixReasonLabel => 'Motivo (opcional)';

  @override
  String get matrixReasonHint => 'Mantenido en el historial de la matriz';

  @override
  String get matrixBackToMatrix => 'Volver a la matriz';

  @override
  String get matrixAddAction => 'Añadir rondas';

  @override
  String get matrixAddActionBusy => 'Añadiendo rondas…';

  @override
  String get matrixRedrawAction => 'Redibujar rondas';

  @override
  String get matrixRedrawActionBusy => 'Redibujando rondas…';

  @override
  String get matrixAddConfirmTitle => '¿Añadir rondas?';

  @override
  String get matrixRedrawConfirmTitle => '¿Repetir rondas sin puntuar?';

  @override
  String matrixConfirmAdds(String span) {
    return 'Añade $span';
  }

  @override
  String matrixConfirmReplaces(String span) {
    return 'Redibuja $span';
  }

  @override
  String matrixConfirmRevision(int revision) {
    return 'Revisión actual de la matriz $revision';
  }

  @override
  String get matrixConfirmAddNote =>
      'Se pueden agregar rondas nuevamente más tarde. Las nuevas rondas se pueden redibujar hasta que tengan puntuaciones.';

  @override
  String get matrixConfirmRedrawNote =>
      'Las rondas reemplazadas no se pueden restaurar. Las rondas con puntuaciones no se modifican.';

  @override
  String get matrixRoundsAdded => 'Rondas añadidas.';

  @override
  String get matrixRoundsRedrawn => 'Rondas redibujadas.';

  @override
  String get matrixRoundsNetworkFailure =>
      'La matriz no se ha modificado y la página tampoco. Sus valores se han conservado.';

  @override
  String get matrixRoundsRejected => 'El servidor no modificó la matriz';

  @override
  String get matrixRoundsConflict =>
      'La matriz cambió en el servidor. Recarga para ver el estado actual. Tus valores se conservan hasta que recargues.';

  @override
  String matrixSeededStatusDone(int rounds) {
    return 'Hombres sembrados contra hombres: $rounds rondas preliminares, todas puntuadas. Una ronda sembrada también requiere puntuaciones oficiales y clasificaciones actuales; el servidor lo verifica al realizar el sorteo.';
  }

  @override
  String matrixSeededStatusWaiting(int rounds, int missing) {
    return 'Hombre contra hombre sembrado: $rounds rondas preliminares, $missing vuelos aún necesitan una puntuación. Una ronda sembrada puede ser sorteada una vez que sean oficiales.';
  }

  @override
  String get matrixSeededOneRound =>
      'Las rondas sembradas se extraen una a la vez.';

  @override
  String matrixDriftBanner(String differences) {
    return '$differences La matriz no ha cambiado. Redibuje las rondas sin puntuar para aplicar estos cambios; las rondas con puntuación conservan su sorteo.';
  }

  @override
  String matrixDriftBannerBlocked(String differences, String reason) {
    return '$differences La matriz no ha cambiado. $reason';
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
  String matrixConfirmPilots(int count) {
    return 'pilotos de puntuación $count';
  }

  @override
  String matrixConfirmGroups(int groups, String sizes) {
    return '$groups grupos por ronda ($sizes pilotos)';
  }

  @override
  String matrixConfirmConfiguration(String revision) {
    return 'Revisión de configuración $revision';
  }

  @override
  String get matrixConfirmCancel => 'Cancelar';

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
  String get activityHeading => 'Actividad reciente';

  @override
  String get activityViewAll => 'Ver todo';

  @override
  String get activityEmpty => 'Aún no ha ocurrido nada';

  @override
  String get activityLoading => 'Cargando actividad reciente…';

  @override
  String get activityFailed => 'No se pudo cargar la actividad reciente.';

  @override
  String get activityRetry => 'Reintentar';

  @override
  String get activityPageIntro =>
      'Todo lo que hicieron los directores del concurso, de lo más reciente a lo más antiguo. Las horas están en la zona horaria del concurso.';

  @override
  String get activityFilterLabel => 'Mostrar';

  @override
  String get activityFilterAll => 'Todo';

  @override
  String get activityFilterContest => 'Concursos y pilotos';

  @override
  String get activityFilterScores => 'Correcciones de puntuaciones';

  @override
  String get activityFilterConfiguration => 'Configuración';

  @override
  String get activityFilterMatrix => 'Matriz';

  @override
  String get activityFilterPublication => 'Publicación';

  @override
  String get activityPageLoading => 'Cargando actividad…';

  @override
  String get activityPageEmpty => 'Aún no ha ocurrido nada';

  @override
  String get activityPageEmptyFiltered => 'No hay actividad de este tipo';

  @override
  String get activityPageEmptyFilteredBody => 'Elige otro tipo o muestra todo.';

  @override
  String get activityPageShowEverything => 'Mostrar todo';

  @override
  String get activityPageFailed => 'No se pudo cargar la actividad';

  @override
  String get activityPageMoreFailed => 'No se pudo cargar más actividad.';

  @override
  String get activityPageOffline =>
      'Estás sin conexión. Se muestra lo que se cargó; Reintentar funciona cuando vuelvas a estar en línea.';

  @override
  String get activityPageIncomplete =>
      'No se pudieron cargar los resultados publicados, por lo que es posible que falten publicaciones en esta lista.';

  @override
  String get activityPageLoadMore => 'Cargar más';

  @override
  String get activityPageEnd => 'Eso es todo';

  @override
  String get activityPageNotFound => 'Este concurso no se encontró';

  @override
  String get activityActorYou => 'Tú';

  @override
  String get activityActorSystem => 'Sistema';

  @override
  String activityActorAccount(String id) {
    return 'Cuenta $id';
  }

  @override
  String activityComplete(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Has completado el concurso. La puntuación de los participantes ha cerrado.',
      'other': 'El concurso se ha completado. La puntuación de los participantes ha cerrado.',
    });
    return '$_temp0';
  }

  @override
  String activityOpenScoring(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Abrieron la puntuación de participantes',
      'other': 'Se abrió la puntuación de participantes',
    });
    return '$_temp0';
  }

  @override
  String activityCloseScoring(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Cerraste la puntuación de los participantes',
      'other': 'Se cerró la puntuación de los participantes',
    });
    return '$_temp0';
  }

  @override
  String activityLock(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Has bloqueado la administración',
      'other': 'La administración fue bloqueada',
    });
    return '$_temp0';
  }

  @override
  String activityUnlock(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Has desbloqueado la administración',
      'other': 'Se ha desbloqueado la administración',
    });
    return '$_temp0';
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
  String activityConfigurationSaved(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Guardaste la configuración del concurso',
      'other': 'Se guardó la configuración del concurso',
    });
    return '$_temp0';
  }

  @override
  String activityMatrixDrawn(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'Tú dibujaste la matriz',
      'other': 'La matriz fue dibujada',
    });
    return '$_temp0';
  }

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
      'you': 'Retiraste $_temp0 de la ronda $round',
      'other': '$_temp1 fue retirado de la ronda $round',
    });
    return '$_temp2';
  }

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
  String get shellNavContests => 'Concursos';

  @override
  String get shellNavParticipants => 'Participantes';

  @override
  String get shellNavRoles => 'Roles';

  @override
  String get shellNavLandings => 'Llegadas';

  @override
  String get shellNavWorkspace => 'Espacio de trabajo';

  @override
  String get shellNavConfiguration => 'Configuración';

  @override
  String get shellNavMatrix => 'Matriz';

  @override
  String get shellNavScoring => 'Puntuación';

  @override
  String get shellNavReports => 'Informes';

  @override
  String get shellNavActivity => 'Actividad';

  @override
  String get shellNavSync => 'Sincronizar';

  @override
  String get shellNavSettings => 'Configuración';

  @override
  String get shellAddParticipant => 'Agregar participante';

  @override
  String get shellNewLanding => 'Nueva llegada';

  @override
  String get shellNewRole => 'Nuevo rol';

  @override
  String get createContestLabel => 'Crear concurso';

  @override
  String get continueConfigurationLabel => 'Continuar configuración';

  @override
  String get shellCollapseNav => 'Contraer la navegación';

  @override
  String get shellExpandNav => 'Expandir la navegación';

  @override
  String get shellCrumbNew => 'Nuevo';

  @override
  String get shellCrumbEdit => 'Editar';

  @override
  String get shellCrumbNewContest => 'Nuevo concurso';

  @override
  String get shellContestFallback => 'Concurso';

  @override
  String get shellAccountSettingsAndSignIn =>
      'Configuración e inicio de sesión';

  @override
  String get shellSignIn => 'Iniciar sesión';

  @override
  String get shellSignOut => 'Cerrar sesión';

  @override
  String get shellSignedIn => 'Sesión iniciada';

  @override
  String shellAccountTooltip(String name) {
    return 'Cuenta: $name';
  }

  @override
  String get shellAccountMenu => 'Menú de cuenta';

  @override
  String get shellNotBuiltDetail =>
      'Esta página aún no se ha creado. Por favor, vuelva a consultarla pronto.';

  @override
  String get shellStatusPanelLabel => 'Estado del concurso';

  @override
  String get shellStatusLifecycle => 'Estado';

  @override
  String get shellStatusScoring => 'Puntuación de participantes';

  @override
  String get shellStatusAdministration => 'Administración';

  @override
  String get shellScoringOpen => 'Abierto';

  @override
  String get shellScoringClosed => 'Cerrado';

  @override
  String get shellAdminLocked => 'Bloqueado';

  @override
  String get shellAdminUnlocked => 'Desbloqueado';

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
  String get lifecycleCreated => 'Creado';

  @override
  String get lifecycleConfiguring => 'Configurando';

  @override
  String get lifecycleReady => 'Listo';

  @override
  String get lifecycleRunning => 'En curso';

  @override
  String get lifecycleCompleted => 'Completado';

  @override
  String windowTitleContest(String app, String contest) {
    return '$app: $contest';
  }

  @override
  String get contestListHeading => 'Concursos';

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
  String contestDateRange(String start, String end) {
    return 'de $start a $end';
  }

  @override
  String get contestsLoadFailed => 'No se pudieron cargar los concursos.';

  @override
  String get contestsLoading => 'Cargando concursos';

  @override
  String get contestsEmpty => 'Aún no hay concursos.';

  @override
  String get modelsCellNone => 'No se han introducido modelos';

  @override
  String get modelsCellNoneTooltip =>
      'Un piloto sin un modelo está bien. Puedes agregar modelos en cualquier momento.';

  @override
  String modelsEditTooltip(String name) {
    return 'Editar modelos de $name';
  }

  @override
  String modelsDialogTitle(String name) {
    return 'Modelos para $name';
  }

  @override
  String get modelsDialogEmpty =>
      'Aún no hay modelos. El concurso puede continuar sin ellos.';

  @override
  String get modelsPickLabel => 'Elige uno de sus modelos';

  @override
  String get modelsPickHint => 'O escribe uno nuevo abajo';

  @override
  String get modelsFieldName => 'Nombre del modelo *';

  @override
  String get modelsFieldManufacturer => 'Fabricante';

  @override
  String get modelsFieldModelId => 'ID del modelo';

  @override
  String get modelsFieldModelIdHelper =>
      'La marca que el piloto puso en el modelo';

  @override
  String get modelsFieldContestId => 'Identificador del concurso';

  @override
  String get modelsFieldContestIdHelper =>
      'Aplicado por usted para este concurso, como un número de serie';

  @override
  String get modelsAddButton => 'Añadir un modelo';

  @override
  String get modelsSaveAdd => 'Agregar modelo';

  @override
  String get modelsSaveEdit => 'Guardar modelo';

  @override
  String get modelsFormCancel => 'Cancelar';

  @override
  String get modelsDone => 'Hecho';

  @override
  String modelsEditEntry(String model) {
    return 'Editar $model';
  }

  @override
  String modelsRemoveEntry(String model) {
    return 'Eliminar $model';
  }

  @override
  String get modelsNameRequired => 'Introduzca un nombre de modelo.';

  @override
  String get modelsDuplicate =>
      'Este piloto ya tiene un modelo con el mismo nombre, fabricante e ID.';

  @override
  String get modelsStale =>
      'Los modelos de este piloto se cambiaron en otro lugar. Cierra esta ventana para actualizarlos y vuelve a intentarlo.';

  @override
  String modelsSaveFailed(String error) {
    return 'No se pudo guardar el modelo. $error';
  }

  @override
  String modelsDetailModelId(String value) {
    return 'ID $value';
  }

  @override
  String modelsDetailContestId(String value) {
    return 'Concurso $value';
  }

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
  String get modelsProfileUnavailable =>
      'No se pudieron cargar los modelos guardados. Aún puedes escribir un modelo.';

  @override
  String get modelsProfileRetry => 'Reintentar';

  @override
  String get matrixPilotActions => 'Acciones del piloto';

  @override
  String get matrixMoveMenu => 'Mover';

  @override
  String get matrixMoveLocked =>
      'La administración está bloqueada. Desbloquee el concurso para mover a un piloto.';

  @override
  String get matrixMoveNotEditable =>
      'Los pilotos pueden moverse una vez que se haya dibujado la matriz y hasta que el concurso esté completo.';

  @override
  String matrixMoveTitle(String name) {
    return 'Mover $name';
  }

  @override
  String matrixMoveFrom(int round, String group) {
    return 'Ahora volando alrededor de $round, grupo $group.';
  }

  @override
  String matrixMoveFromLane(int round, String group, int lane) {
    return 'Ahora volando por la ronda $round, grupo $group, carril $lane.';
  }

  @override
  String get matrixMoveScoredWarning =>
      'Este vuelo tiene una puntuación. Mover al piloto la descartará: la puntuación permanecerá en el historial como un reinicio y ya no se contará. Esta no es la forma estándar de corregir un vuelo, así que verifica que deseas esto antes de continuar.';

  @override
  String get matrixMoveSourceGroupLocked =>
      'El grupo del piloto está bloqueado. Desbloquea el grupo antes de mover al piloto.';

  @override
  String get matrixMoveSourceScoreLocked =>
      'La puntuación del piloto está bloqueada. Desbloquea la puntuación antes de mover al piloto.';

  @override
  String get matrixMoveRound => 'Ronda';

  @override
  String matrixMoveRoundOption(int round) {
    return 'Redondear $round';
  }

  @override
  String get matrixMoveGroupHeading => 'Mover al grupo';

  @override
  String matrixMoveGroupLabel(String group) {
    return 'Grupo $group';
  }

  @override
  String get matrixMoveRecommended => 'Recomendado';

  @override
  String get matrixMoveNotIdeal => 'No es lo ideal';

  @override
  String get matrixMoveReasonHasScores =>
      'Los pilotos de este grupo ya tienen puntuaciones.';

  @override
  String get matrixMoveReasonRoundCompleted =>
      'Parece que esta ronda está completada.';

  @override
  String get matrixMoveReasonTeammate => 'Un compañero vuela en este grupo.';

  @override
  String get matrixMoveBlockCurrent => 'El piloto vuela ahora en este grupo.';

  @override
  String matrixMoveBlockAlready(int round) {
    return 'El piloto ya vuela en este grupo en la ronda $round.';
  }

  @override
  String get matrixMoveBlockGroupLocked =>
      'Este grupo está bloqueado. Desbloquea el grupo primero.';

  @override
  String get matrixMoveBlockRoundLocked =>
      'Esta ronda está bloqueada. Desbloquea la ronda primero.';

  @override
  String get matrixMoveBlockTeam =>
      'La protección del equipo está activada y un compañero vuela en este grupo.';

  @override
  String get matrixMoveLane => 'Carril';

  @override
  String matrixMoveLaneFree(int lane) {
    return 'Carril $lane';
  }

  @override
  String matrixMoveLaneTaken(int lane, String name) {
    return 'Carril $lane, ocupado por $name';
  }

  @override
  String get matrixMoveReasonLabel => 'Motivo';

  @override
  String get matrixMoveReasonHelp =>
      'Obligatorio. Se conserva con el movimiento en el historial.';

  @override
  String get matrixMoveReasonRequired => 'Introduzca un motivo.';

  @override
  String get matrixMoveGroupRequired => 'Elija un grupo para mover al piloto.';

  @override
  String get matrixMoveLaneRequired => 'Elige un carril.';

  @override
  String get matrixMoveCancel => 'Cancelar';

  @override
  String get matrixMoveConfirm => 'Mover piloto';

  @override
  String get matrixMoveConfirmDiscard => 'Descartar puntuación y mover';

  @override
  String get matrixMoveWorking => 'Moviendo…';

  @override
  String get matrixMoveNetwork =>
      'Soar Score no puede conectarse al servidor. No se ha movido nada. Inténtalo de nuevo.';

  @override
  String get matrixMoveChanged =>
      'La matriz o el concurso cambiaron desde que se cargó esta página. No se movió nada. Recargue para ver la matriz actual.';

  @override
  String get matrixMoveReload => 'Recargar';

  @override
  String matrixMoveScoresFailed(String error) {
    return 'No se pudieron verificar las puntuaciones, por lo que el piloto no se movió. $error';
  }

  @override
  String matrixPilotMoved(String name) {
    return '$name se ha movido.';
  }

  @override
  String get matrixMovedLabel => 'Movido';

  @override
  String get matrixMovedHeading => 'Movimientos';

  @override
  String matrixMovedLine(int round, String reason) {
    return 'Ronda $round: $reason';
  }

  @override
  String get matrixMoveSourceRetired =>
      'Este piloto se ha jubilado y no puede ser movido.';

  @override
  String get matrixMoveChecking => 'Comprobando puntuaciones…';

  @override
  String get matrixLoading => 'Cargando matriz…';

  @override
  String get matrixLoadingLabel => 'Cargando matriz';

  @override
  String get matrixLoadFailed => 'No se pudo cargar la matriz.';

  @override
  String get matrixUnavailableTitle => 'Matriz no disponible';

  @override
  String get matrixUnavailableBody =>
      'Soar Score no puede conectarse al servidor, por lo que no se puede mostrar la matriz. Nada en este concurso ha cambiado.';

  @override
  String get matrixDrawn => 'Matriz dibujada.';

  @override
  String get matrixSourceConfiguration => 'configuración del concurso';

  @override
  String get matrixSourceWizard => 'el asistente de nuevo concurso';

  @override
  String get matrixSeededRoundsLabel =>
      'Rondas preliminares con cabezas de serie';

  @override
  String get matrixRoundsLabel => 'Número de rondas';

  @override
  String get matrixGroupsLabel => 'Grupos por ronda';

  @override
  String matrixGroupsErrorLabel(String error) {
    return 'Grupos por ronda: $error';
  }

  @override
  String get matrixNoteNoValue =>
      'La configuración del concurso no tiene valor. Introdúzcalo aquí o establécelo en Configuración.';

  @override
  String matrixNoteFrom(String source, String text) {
    return 'De $source: $text';
  }

  @override
  String matrixNoteEdited(int configured) {
    return 'Difiere del valor sugerido ($configured). Cambiarlo aquí no modifica la configuración del concurso.';
  }

  @override
  String matrixSeededRoundsText(int count) {
    return '$count rondas preliminares con cabeza de serie';
  }

  @override
  String matrixRoundsText(int count) {
    return '$count rondas';
  }

  @override
  String matrixGroupsText(int count) {
    return '$count grupos por ronda';
  }

  @override
  String matrixResetTo(String value) {
    return 'Restablecer a $value';
  }

  @override
  String get matrixEdited => 'Editado';

  @override
  String get matrixOpenConfiguration => 'Abrir configuración';

  @override
  String get matrixReset => 'Restablecer';

  @override
  String get matrixNoMatrixTitle => 'Aún no se ha dibujado ninguna matriz';

  @override
  String get matrixNoMatrixIntro =>
      'No se ha dibujado ninguna matriz de vuelos para esta competición. Dibuja la primera matriz aquí; después puedes añadir rondas y redibujar las rondas sin puntuaciones.';

  @override
  String get matrixDrawFirstTitle => 'Dibujar la primera matriz';

  @override
  String get matrixServerRejected => 'El servidor rechazó el sorteo';

  @override
  String matrixFixFields(int count, String plural) {
    return 'Corrige $count campo$plural antes de dibujar';
  }

  @override
  String get matrixErrorsKept => 'Sus valores se conservan. No se dibujó nada.';

  @override
  String get matrixNetworkTitle => 'No se pudo conectar con el servidor';

  @override
  String get matrixNetworkFirstBody =>
      'La matriz no se dibujó y la página no ha cambiado. Sus valores se conservan.';

  @override
  String get matrixTryAgain => 'Reintentar';

  @override
  String get matrixConflictTitle => 'Este concurso cambió en el servidor';

  @override
  String get matrixConflictFirstBody =>
      'Ya se ha realizado un sorteo para este concurso o ya no es posible realizarlo. Recarga para ver el estado actual. Tus valores se conservan hasta que recargues.';

  @override
  String get matrixReload => 'Recargar';

  @override
  String get matrixActionReload =>
      'Recargue el concurso antes de realizar el sorteo.';

  @override
  String matrixChangeInConfig(String label) {
    return 'Cambiar $label en Configuración';
  }

  @override
  String get matrixChange => 'Cambiar';

  @override
  String get matrixAdvancedTitle => 'Avanzado';

  @override
  String get matrixAdvancedSubtitle =>
      'Semilla aleatoria, intentos por ronda, cantidad de semillas';

  @override
  String get matrixDrawDetails => 'Detalles del sorteo';

  @override
  String get matrixNeedsAttention => 'Requiere atención';

  @override
  String get matrixSeedCopied => 'Semilla aleatoria copiada.';

  @override
  String get matrixJumpFirst => 'Ir al primero';

  @override
  String get matrixAllTeams => 'Todos los equipos';

  @override
  String get matrixFindNameOrNumber => 'Buscar piloto por nombre o número';

  @override
  String get matrixFindName => 'Buscar piloto por nombre';

  @override
  String get matrixClearSearch => 'Borrar búsqueda';

  @override
  String matrixPilotsMatch(int count, String plural, String es) {
    return '$count piloto$plural coincidencia$es';
  }

  @override
  String matrixNoPilotMatches(String query) {
    return 'Ningún piloto coincide con “$query”';
  }

  @override
  String matrixTeamFilterLabel(String name) {
    return 'Equipo: $name';
  }

  @override
  String get matrixClearTeamFilter => 'Borrar filtro de equipo';

  @override
  String get matrixTeamsOutlinedNote =>
      'Los equipos 13 y superiores usan marcadores de contorno. Sus letras siguen siendo únicas.';

  @override
  String get matrixConfigChangedBanner =>
      'La configuración ha cambiado desde este sorteo';

  @override
  String matrixLiveSelected(String name, int rounds) {
    return '$name resaltado en $rounds rondas. Panel del oponente abierto.';
  }

  @override
  String matrixLiveTeamFilter(String name, int count) {
    return 'Mostrando solo $name: $count pilotos en cada ronda.';
  }

  @override
  String matrixLiveMatches(int count) {
    return '$count pilotos coinciden.';
  }

  @override
  String get matrixLiveNoMatches => 'No hay coincidencias de pilotos.';

  @override
  String get matrixGridGroups => 'Grupos';

  @override
  String get matrixGridLabel =>
      'Cuadrícula de matriz, se desplaza en ambas direcciones';

  @override
  String matrixGridUpToPilots(int count) {
    return 'hasta $count pilotos';
  }

  @override
  String matrixGridPilots(int count) {
    return '$count pilotos';
  }

  @override
  String matrixGridCellSemantics(int round, String group, int count) {
    return 'Ronda $round, grupo $group, $count pilotos';
  }

  @override
  String matrixOpponentsOf(String name) {
    return 'Oponentes de $name';
  }

  @override
  String matrixOpponentsCount(int met, int total) {
    return 'Oponentes ($met de $total)';
  }

  @override
  String get matrixOpponentsSub =>
      'Primeros encuentros primero. Las repeticiones están marcadas.';

  @override
  String matrixNeverMeets(int count) {
    return 'Nunca se encuentra ($count)';
  }

  @override
  String get matrixMeetsAll =>
      'Se encuentra con todos los demás pilotos al menos una vez.';

  @override
  String matrixNoGroupWith(String name) {
    return 'Pilotos sin grupo con $name.';
  }

  @override
  String matrixPilotNo(String number) {
    return 'N.º $number';
  }

  @override
  String get matrixNoTeam => 'Sin equipo';

  @override
  String get matrixClearHighlight => 'Quitar resaltado (Esc)';

  @override
  String get matrixSelectAgain =>
      'Seleccione el piloto de nuevo o presione Esc para borrar.';

  @override
  String get matrixOpponentOnce => 'una vez';

  @override
  String matrixOpponentTimes(int count) {
    return '$count veces';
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
  String matrixRowPilot(String number, String name) {
    return 'Piloto $number, $name';
  }

  @override
  String get matrixRowNoTeam => 'sin equipo';

  @override
  String matrixRowLane(int lane) {
    return ', carril $lane';
  }

  @override
  String matrixRowRoundGroup(int round, String group) {
    return ', ronda $round, grupo $group';
  }

  @override
  String get matrixRowHighlighted => ', resaltado';

  @override
  String get matrixRowMatched => ', coincidencia de búsqueda';

  @override
  String matrixRowLaneShort(int lane) {
    return 'C$lane';
  }

  @override
  String matrixRoundTitle(int round) {
    return 'Ronda $round';
  }

  @override
  String get matrixRoundLocked => 'Ronda bloqueada';

  @override
  String matrixDropTooltip(int dropNumber) {
    return 'Descartar $dropNumber: la puntuación más baja de la ronda se descarta una vez que esta ronda esté completa';
  }

  @override
  String matrixDropSemantics(int dropNumber) {
    return 'La caída $dropNumber comienza después de esta ronda';
  }

  @override
  String matrixPilotsOnce(int count) {
    return '$count pilotos, cada uno una vez';
  }

  @override
  String matrixDistinctOf(int distinct, int total) {
    return '$distinct de $total';
  }

  @override
  String get matrixExactlyOnce =>
      'Cada piloto de puntuación aparece exactamente una vez en esta ronda';

  @override
  String get matrixServerPrefix => 'Servidor: ';

  @override
  String get matrixAdvancedSaveFailed =>
      'No se pudo guardar la selección de sección. Se aplicará hasta que cierre la app.';

  @override
  String get matrixSeedLabel => 'Semilla aleatoria';

  @override
  String get matrixSeedHint => 'Elige uno por mí';

  @override
  String get matrixSeedHelp =>
      'La misma semilla y configuración producen la misma matriz. Déjalo en blanco y el servidor elegirá una.';

  @override
  String get matrixAttemptsLabel => 'Intentos por ronda';

  @override
  String get matrixAttemptsHelp =>
      'Grupos que el servidor intenta en cada ronda. Más intentos pueden mejorar la equidad.';

  @override
  String get matrixSeedCountLabel => 'Cantidad de semillas';

  @override
  String get matrixSeedCountHelp =>
      'Iniciales independientes que ejecuta el servidor. Se conserva el resultado más justo.';

  @override
  String get matrixConfigFromTitle => 'Desde la configuración del concurso';

  @override
  String get matrixConfigReadOnlyNote =>
      'Solo lectura aquí. Modifique estos valores en Configuración.';

  @override
  String get matrixValueOn => 'Activado';

  @override
  String get matrixValueOff => 'Desactivado';

  @override
  String get matrixBackToBackLabel => 'Vuelos consecutivos';

  @override
  String get matrixBackToBackOffNote =>
      'Ningún piloto vuela el último grupo de una ronda y el primer grupo de la siguiente.';

  @override
  String get matrixLaneModeLabel => 'Modo de carril';

  @override
  String get matrixLaneRandom => 'Aleatorio';

  @override
  String get matrixLaneNone => 'Ninguno';

  @override
  String get matrixLaneRandomNote =>
      'Cada piloto obtiene un carril en cada grupo.';

  @override
  String get matrixLaneNoneNote => 'A los pilotos no se les asignan carriles.';

  @override
  String get matrixPilotsInDrawLabel => 'Pilotos en el sorteo';

  @override
  String matrixPilotsInDrawValue(int count, String plural) {
    return '$count piloto en sorteo$plural';
  }

  @override
  String matrixNonFlyingExcluded(int count, String plural) {
    return '$count participante no volador$plural excluido.';
  }

  @override
  String get matrixConfigRevisionLabel => 'Revisión de la configuración';

  @override
  String get matrixTeamProtectionNote =>
      'Los compañeros de equipo nunca vuelan en el mismo grupo.';

  @override
  String get matrixTeamProtectionSeededOffNote =>
      'Desactivado porque el orden sembrado está activado.';

  @override
  String matrixSeededPrelimNote(int count) {
    return 'Solo se sortean ahora las rondas preliminares de $count.';
  }

  @override
  String get matrixDrawConfirmTitle => '¿Dibujar la matriz?';

  @override
  String matrixDrawConfirmRounds(int count, String rounds) {
    return '$count $rounds';
  }

  @override
  String get matrixDrawConfirmSeededRounds =>
      'rondas preliminares con cabeza de serie';

  @override
  String get matrixDrawConfirmRoundsWord => 'rondas';

  @override
  String matrixDrawConfirmGroups(int groups, String sizes) {
    return '$groups grupos por ronda ($sizes pilotos)';
  }

  @override
  String get matrixDrawConfirmNumbers =>
      'Los números de piloto del concurso se asignan mediante este sorteo.';

  @override
  String get matrixDrawConfirmWarning =>
      'La matriz no se puede deshacer. Las rondas sin puntuar pueden redibujarse después.';

  @override
  String get matrixDrawConfirmAction => 'Dibujar matriz';

  @override
  String get matrixDrawAction => 'Dibujar matriz';

  @override
  String get matrixDrawActionBusy => 'Dibujando matriz…';

  @override
  String get matrixOpen => 'Abrir';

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
  String get matrixGroupSizesMore => 'Más grupos que pilotos de puntuación';

  @override
  String get matrixGroupSizesEnter =>
      'Introduzca los grupos por ronda para ver los tamaños de grupo.';

  @override
  String matrixGroupLabel(String letter) {
    return 'Grupo $letter';
  }

  @override
  String matrixGroupPilots(int count, String plural) {
    return '$count piloto$plural';
  }

  @override
  String matrixGroupMinimum(int min, String team) {
    return 'Mínimo $min grupos. La protección del equipo mantiene a los compañeros separados, y el equipo más grande$team tiene $min pilotos puntuadores.';
  }

  @override
  String matrixGroupSeeded(int rounds) {
    return 'Hombres sembrados contra hombres: ahora solo se sortean las $rounds rondas preliminares. Las rondas sembradas se sortearán más tarde a partir de los resultados preliminares.';
  }

  @override
  String get matrixSummarySaveFailed =>
      'No se pudo guardar la selección del resumen. Se aplicará hasta que cierres la app.';

  @override
  String get matrixShowSummary => 'Mostrar resumen';

  @override
  String get matrixHideSummary => 'Ocultar resumen';

  @override
  String get matrixFairnessScore => 'PUNTAJE DE IMPARCIALIDAD';

  @override
  String get matrixFairnessScale =>
      'El 0 % es la media de sorteos aleatorios y el 100 % es lo mejor posible.';

  @override
  String get matrixUnmetLabel => 'Oponentes no superados';

  @override
  String get matrixUnmetSub => 'pares que nunca se enfrentan';

  @override
  String get matrixMaxRepeatsLabel => 'Repeticiones máx.';

  @override
  String get matrixMaxRepeatsSub => 'máximo de reuniones de un par';

  @override
  String get matrixLaneUniformityLabel => 'Uniformidad de carril';

  @override
  String get matrixLaneUniformitySub =>
      'dispersión del uso de carriles, cuanto menor sea más uniforme; los carriles son aleatorios dentro de cada grupo';

  @override
  String get matrixFairnessPairsTitle => 'Pares piloto por número de reuniones';

  @override
  String matrixMeanAbsDeviation(String value) {
    return 'Desviación absoluta media $value';
  }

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
    return '$unmet pares no cumplidos · máx. $maxRepeats× · MAD $mad';
  }

  @override
  String get matrixDetailMatrixRevision => 'Revisión de la matriz';

  @override
  String get matrixDetailConfigurationRevision => 'Revisión de configuración';

  @override
  String get matrixDetailAlgorithm => 'Algoritmo';

  @override
  String get matrixDetailRandomSeed => 'Semilla aleatoria';

  @override
  String get matrixDetailDrawn => 'Dibujado';

  @override
  String get matrixCopySeedTooltip => 'Copiar semilla aleatoria';

  @override
  String get workspaceControlLifecycle => 'Ciclo de vida';

  @override
  String get workspaceControlScoring => 'Puntuación de participantes';

  @override
  String get workspaceControlResults => 'Resultados generales';

  @override
  String get workspaceControlAdministration => 'Administración';

  @override
  String get workspaceControlPublication => 'Publicación';

  @override
  String get workspaceControlArchive => 'Archivar';

  @override
  String workspaceControlGoesHere(String label) {
    return '$label va aquí';
  }

  @override
  String get workspaceSectionNextStep => 'Siguiente paso';

  @override
  String get workspaceSectionChecklist => 'Lista de configuración';

  @override
  String get workspaceSectionInvitations => 'Invitaciones piloto';

  @override
  String get workspaceSectionAttention => 'Requiere atención';

  @override
  String get workspaceSectionProgress => 'Progreso de la ronda';

  @override
  String get workspaceSectionControls => 'Controles del concurso';

  @override
  String get workspaceSectionFacts => 'Datos del concurso';

  @override
  String get workspaceSectionActivity => 'Actividad reciente';

  @override
  String workspaceSectionGoesHere(String label) {
    return '$label va aquí';
  }

  @override
  String workspaceBannerStaleChange(String change) {
    return 'Tu cambio en $change no se aplicó. Esta página está desactualizada.';
  }

  @override
  String get workspaceBannerStaleRefresh => 'Actualizar';

  @override
  String workspaceBannerUnreachable(String copyTime) {
    return 'No se puede conectar con el servidor de Soar Score. Se muestra la copia local de este dispositivo desde $copyTime. La puntuación sigue funcionando aquí y se sincronizará; la publicación, la visibilidad y la retirada de la lista están desactivadas hasta que el servidor vuelva a estar disponible.';
  }

  @override
  String get workspaceBannerTryAgain => 'Reintentar';

  @override
  String get workspaceBannerOfflineLocal =>
      'Sin conexión. La puntuación y los demás controles siguen funcionando en este dispositivo y se sincronizarán cuando vuelvas a estar conectado. Publicar, visibilidad y retirada de la lista requieren una conexión.';

  @override
  String get workspaceBannerOfflineNoLocal =>
      'Sin conexión. No se pueden guardar los cambios hasta que vuelvas a estar en línea; lo que aparece en pantalla puede estar desactualizado.';

  @override
  String get workspaceFactsTitle => 'Concurso';

  @override
  String get workspaceFactsDates => 'Fechas';

  @override
  String get workspaceFactsTimezone => 'Zona horaria';

  @override
  String get workspaceFactsHost => 'Host';

  @override
  String get workspaceFactsLocation => 'Ubicación';

  @override
  String get workspaceAttentionLoading => 'Comprobando qué requiere atención…';

  @override
  String get workspaceAttentionTitle => 'Requiere atención';

  @override
  String get workspaceAttentionIncomplete =>
      'Esta lista puede estar incompleta';

  @override
  String get workspaceAttentionUnknown =>
      'Requiere atención no se pudo determinar';

  @override
  String get workspaceRetry => 'Reintentar';

  @override
  String get workspaceChecklistTitle => 'Lista de configuración';

  @override
  String get workspaceChecklistOptional => 'Opcional';

  @override
  String get workspaceChecklistOptionalNote =>
      'No es necesario para ejecutar el concurso';

  @override
  String get workspaceChecklistLoading =>
      'Cargando la lista de verificación de configuración…';

  @override
  String get workspaceChecklistLoadFailed =>
      'No se pudo cargar la lista de configuración.';

  @override
  String get workspaceArchiveArchived => 'Archivado';

  @override
  String get workspaceArchiveNotArchived => 'No archivado';

  @override
  String get workspaceArchiveScope =>
      'El archivo mueve un concurso fuera del camino en esta instalación.';

  @override
  String get workspaceArchiveUnavailable =>
      'La archivación aún no está disponible: el servidor no tiene ninguna acción de archivo.';

  @override
  String get workspaceArchiveButton => 'Archivar concurso';

  @override
  String get workspaceControlNow => 'Ahora: ';

  @override
  String get workspaceCompleteTitle => '¿Competencia completada?';

  @override
  String get workspaceCompleteButton => 'Completar concurso';

  @override
  String get workspaceCompleteLifecycle =>
      'Ciclo de vida: En ejecución → Completado';

  @override
  String get workspaceCompleteBody =>
      'Al completar, se cierra la puntuación de los participantes y se termina el ocultamiento de resultados. No hay forma de volver a En curso. Las correcciones de puntuación autorizadas siguen siendo posibles.';

  @override
  String get workspaceCompleteScoresUnknown =>
      'No se pudieron cargar las puntuaciones, por lo que no se enumeran las puntuaciones faltantes ni las rondas no voladas.';

  @override
  String get workspaceCompleteAllClear =>
      'Cada vuelo tiene una puntuación y cada ronda ha sido volada.';

  @override
  String get workspaceCompleteStillOpen => 'Aún abiertos:';

  @override
  String workspaceCompleteMissingScores(int count, String word) {
    return '• $count $word sin puntuación';
  }

  @override
  String workspaceCompleteUnflownRounds(String word, String rounds) {
    return '• $word $rounds no voladas';
  }

  @override
  String get workspaceNoApiClient => 'No hay cliente de API disponible.';

  @override
  String get workspaceLockTitle => '¿Administración de bloqueo?';

  @override
  String get workspaceLockLifecycle =>
      'Administración: Desbloqueado → Bloqueado';

  @override
  String get workspaceLockRejected =>
      'Mientras está bloqueado, estos cambios se rechazan:';

  @override
  String get workspaceLockConfigItem => '• Configuración del concurso';

  @override
  String get workspaceLockParticipantsItem => '• Participantes y sus roles';

  @override
  String get workspaceLockMatrixItem => '• La matriz y sus asignaciones';

  @override
  String get workspaceLockScoresItem => '• Puntuaciones';

  @override
  String get workspaceLockBody =>
      'El concurso aún puede visualizarse y publicarse. El bloqueo no lo completa ni cierra la puntuación de los participantes.';

  @override
  String get workspaceLockButton => 'Bloquear administración';

  @override
  String get workspaceStatusTitle => 'Estado';

  @override
  String get workspaceScoringOpen => 'Abierto';

  @override
  String get workspaceScoringCloseScope =>
      'Al cerrar, se impide que los pilotos y asistentes ingresen sus propias puntuaciones.';

  @override
  String get workspaceScoringClosed => 'Cerrado';

  @override
  String get workspaceScoringOpenScope =>
      'Al abrir, los pilotos y asistentes pueden ingresar sus propias puntuaciones.';

  @override
  String get workspaceAdminLocked => 'Bloqueado';

  @override
  String get workspaceAdminUnlockScope =>
      'Al desbloquear se permiten nuevamente cambios en la configuración, los participantes, la matriz y las puntuaciones.';

  @override
  String get workspaceAdminUnlocked => 'Desbloqueado';

  @override
  String get workspaceAdminLockScope =>
      'El bloqueo impide cambios en la configuración, los participantes, la matriz y las puntuaciones.';

  @override
  String get workspaceCompleteScope =>
      'Al completar, el concurso termina: la puntuación se cierra y los resultados son definitivos.';

  @override
  String get workspaceActionUndo => 'Deshacer';

  @override
  String get workspaceActionRefresh => 'Actualizar';

  @override
  String get workspaceNextStepUnavailable =>
      'No se pudo cargar parte de la información.';

  @override
  String get workspaceNextStepLoading => 'Calculando el siguiente paso…';

  @override
  String get workspaceNextStepFailed =>
      'No se pudo determinar el siguiente paso.';

  @override
  String get workspaceSuggestionDismissed =>
      'Sugerencia descartada. Volverá si pasan otras 48 horas sin puntuaciones.';

  @override
  String get workspaceLoadingLabel => 'Cargando concurso';

  @override
  String get workspaceLoadFailedTitle => 'No se pudo cargar este concurso';

  @override
  String workspaceLoadFailedBody(String message) {
    return '$message No se ha realizado ningún cambio.';
  }

  @override
  String get workspaceLoadFailedRetry => 'Reintentar';

  @override
  String get workspaceNotFoundTitle => 'Concurso no encontrado';

  @override
  String get workspaceNotFoundBody =>
      'Este enlace no coincide con ningún concurso en este dispositivo o en el servidor. Es posible que haya sido eliminado o que el enlace esté incompleto.';

  @override
  String get workspaceNotFoundBack => 'Volver a los concursos';

  @override
  String get reportsBuiltFrom => 'Los informes se crean a partir de';

  @override
  String get reportsFactLifecycle => 'Ciclo de vida';

  @override
  String get reportsFactCompleted =>
      'Completado · Los resultados son definitivos';

  @override
  String get reportsFactMatrix => 'Matriz';

  @override
  String get reportsFactNoMatrix => 'Sin matriz dibujada';

  @override
  String get reportsFactConfiguration => 'Configuración';

  @override
  String get reportsFactNoneSaved => 'Ninguno guardado';

  @override
  String get reportsFactScoringProgress => 'Progreso de puntuación';

  @override
  String get reportsResultStatusLead =>
      'Las clasificaciones generadas ahora serían';

  @override
  String reportsResultStatusLabel(String status) {
    return 'Estado del resultado: $status';
  }

  @override
  String get reportsOfflineLocalOnly => 'Basado en datos locales.';

  @override
  String reportsOfflinePending(int count, String change) {
    return 'Según los datos locales, $count $change sin sincronizar.';
  }

  @override
  String get reportsOfflineSuffix =>
      'Los informes muestran lo que tiene este dispositivo.';

  @override
  String get reportsOpenSync => 'Abrir sincronización';

  @override
  String get reportsLoadingLabel => 'Cargando informes';

  @override
  String get reportsLoadingText => 'Cargando informes…';

  @override
  String get reportsUnavailableTitle =>
      'No se puede leer los datos de este concurso';

  @override
  String get reportsUnavailableBody =>
      'La lista de informes necesita la matriz y las puntuaciones del concurso, pero no se pudieron cargar desde este dispositivo ni desde el servidor. No se ha cambiado nada.';

  @override
  String get reportsUnavailableRetry => 'Reintentar';

  @override
  String get reportCardOpen => 'Abrir';

  @override
  String get reportCardOpened => 'Abierto en una nueva pestaña';

  @override
  String get reportCardBlocked =>
      'Tu navegador bloqueó la nueva pestaña. Permite las ventanas emergentes para Soar Score o abre el informe aquí y usa Atrás para volver.';

  @override
  String get reportCardOpenHere => 'Abrir aquí';

  @override
  String get reportCardNeedsScores => 'Requiere puntuaciones';

  @override
  String get reportCardNoScoresNeeded => 'No se necesitan puntuaciones';

  @override
  String get reportCardNeedsMatrix => 'Necesita una matriz';

  @override
  String get resultStatusHelpButton => '¿Qué significan estos?';

  @override
  String get resultStatusHelpTitle => 'Estado del resultado';

  @override
  String get resultStatusOfficial =>
      'Todas las rondas hasta la última mostrada están completas: cada piloto tiene una puntuación oficial y no hay revisiones abiertas. Las páginas impresas no llevan sello.';

  @override
  String get resultStatusPreliminary =>
      'Una ronda hasta la última mostrada tiene una puntuación faltante, una puntuación que aún no se ha marcado como oficial o una revisión abierta. Cada página lleva la marca PRELIMINAR.';

  @override
  String get resultStatusHelpFooter =>
      'Cada página impresa repite el estado en su pie de página.';

  @override
  String get viewerSaveAsPdf => 'Guardar como PDF';

  @override
  String get viewerBackToReports => 'Volver a los informes';

  @override
  String get viewerCloseReport => 'Cerrar informe';

  @override
  String get viewerPrint => 'Imprimir';

  @override
  String get viewerPrintPreview => 'Vista previa de impresión';

  @override
  String get viewerPageSetup => 'Configuración de página…';

  @override
  String get viewerResetFilters => 'Restablecer filtros y opciones';

  @override
  String get viewerShortcutPrint => 'Ctrl+P';

  @override
  String get viewerOverflowTooltip => 'Configuración de la página y más';

  @override
  String get viewerOffline => 'Sin conexión.';

  @override
  String get viewerOfflineLocalOnly =>
      'Generado a partir de los datos de este dispositivo.';

  @override
  String viewerOfflinePending(int count, String change) {
    return 'Generado a partir de los datos de este dispositivo. $count $change sin sincronizar.';
  }

  @override
  String get viewerOpenSync => 'Abrir sincronización';

  @override
  String get viewerPageGroup => 'Página';

  @override
  String get viewerPaper => 'Papel';

  @override
  String get viewerOrientation => 'Orientación';

  @override
  String viewerOrientationDefault(String orientation) {
    return 'El valor predeterminado de este informe es $orientation.';
  }

  @override
  String get viewerHideScreenMarks =>
      'Ocultar marcas solo de pantalla y etiquetas de salto de página';

  @override
  String get viewerPagesToPrint => 'Páginas para imprimir';

  @override
  String viewerPagesToPrintHint(int count) {
    return 'Todas $count';
  }

  @override
  String viewerPagesToPrintAll(int count, String word) {
    return 'Total: $count $word. Escribe 1 o 2-4 para imprimir solo algunas.';
  }

  @override
  String viewerPagesToPrintSome(int count, int total, String word) {
    return 'Para imprimir: $count de $total $word.';
  }

  @override
  String get viewerFiltersButton => 'Filtros';

  @override
  String get viewerZoom => 'Zoom';

  @override
  String get viewerZoomOut => 'Alejar';

  @override
  String get viewerZoomIn => 'Acercar';

  @override
  String get viewerZoomFitSwitchTo =>
      'Zoom: ajustar al ancho. Cambiar a 100 por ciento.';

  @override
  String viewerZoomFixedSwitchTo(String percent) {
    return 'Zoom $percent. Cambiar a ajustar al ancho.';
  }

  @override
  String viewerZoomFitPrefix(String percent) {
    return 'Ajustar · $percent';
  }

  @override
  String get viewerLoadingLabel => 'Cargando datos del concurso…';

  @override
  String get viewerBuildingPages => 'Creando páginas…';

  @override
  String get viewerNotFoundTitle => 'No se puede encontrar este concurso';

  @override
  String get viewerNotFoundBody =>
      'Es posible que se haya eliminado o que el enlace apunte a un concurso al que ya no tienes acceso. No hay nada para imprimir.';

  @override
  String get viewerBackToContests => 'Volver a los concursos';

  @override
  String get viewerUnavailableTitle =>
      'No se puede leer los datos del concurso';

  @override
  String get viewerUnavailableBody =>
      'No se pudieron cargar las puntuaciones de este informe desde este dispositivo o el servidor. Se conservan tus filtros.';

  @override
  String get viewerTryAgain => 'Reintentar';

  @override
  String get viewerDataUnavailableTitle =>
      'No se pueden leer las puntuaciones de este informe';

  @override
  String get viewerDataUnavailableBody =>
      'No se pudieron cargar desde este dispositivo o el servidor. Se conservan tus filtros.';

  @override
  String get viewerReportPages => 'Páginas del informe';

  @override
  String viewerPageBreak(int page) {
    return 'Salto de página · Página $page';
  }

  @override
  String viewerPageWindow(String title, String name) {
    return '$title — $name';
  }

  @override
  String get viewerReportWord => 'Informe';

  @override
  String viewerSheetPageLabel(String reportName, int page, int count) {
    return '$reportName, página $page de $count';
  }

  @override
  String viewerPageOf(int page, int count) {
    return 'Página $page de $count';
  }

  @override
  String get viewerStatusOfficial => 'OFICIAL';

  @override
  String get viewerStatusPreliminary => 'PRELIMINAR';

  @override
  String viewerResultStampSemantics(String text) {
    return 'Resultado de $text';
  }

  @override
  String get viewerStampNotFinal => 'No definitivo · puntuaciones incompletas';

  @override
  String get viewerNothingToShow => 'Nada que mostrar';

  @override
  String viewerGenerated(String time) {
    return 'Generado $time';
  }

  @override
  String viewerPrintTitle(String title, String name) {
    return '$title – $name';
  }

  @override
  String get viewerFilterOptions => 'Filtros y opciones';

  @override
  String get viewerDone => 'Hecho';

  @override
  String get viewerOfficialLead => 'Oficial.';

  @override
  String get viewerOfficialDefault =>
      'Todas las puntuaciones son oficiales, no hay revisiones abiertas y la clasificación está actualizada. Las páginas impresas no llevan sello.';

  @override
  String get viewerPreliminaryLead => 'Preliminar:';

  @override
  String get viewerPreliminaryDefault =>
      'Algunas puntuaciones no son definitivas.';

  @override
  String get viewerCrowdedLead => 'Aglomerado.';

  @override
  String get viewerOutdatedLead => 'Desactualizado.';

  @override
  String get viewerOutdatedText =>
      'Las puntuaciones, la matriz o la configuración cambiaron después de que se generó este informe. La hoja no ha cambiado.';

  @override
  String get viewerRefresh => 'Actualizar';

  @override
  String get viewerDataLoadFailedLead =>
      'No se pudieron cargar las puntuaciones de estas rondas.';

  @override
  String get viewerDataLoadFailedText =>
      'La hoja sigue mostrando las últimas rondas que se cargaron.';

  @override
  String get viewerPrintFailedLead => 'No se pudo imprimir.';

  @override
  String get viewerPrintFailedText =>
      'El sistema informó de un error de la impresora. Sus filtros y opciones no han cambiado.';

  @override
  String get viewerPrintingUnavailableLead =>
      'La impresión no está disponible aquí.';

  @override
  String get viewerPdfUnavailableLead =>
      'Este navegador no puede imprimir ni guardar archivos PDF.';

  @override
  String get viewerPrintingUnavailableText =>
      'Guárdalo como PDF y luego imprime o envía el archivo por correo electrónico desde otro dispositivo.';

  @override
  String get viewerPdfUnavailableText =>
      'Copia el enlace y ábrelo en un navegador que pueda imprimir.';

  @override
  String get viewerCopyLink => 'Copiar enlace';

  @override
  String get viewerClearFilters => 'Restablecer filtros';

  @override
  String get viewerPrintPreviewLegend =>
      'Vista previa de impresión: las páginas blancas son exactamente lo que se imprime.';

  @override
  String get viewerPrintAsShownCompact =>
      'Las páginas en blanco se imprimen tal como se muestran';

  @override
  String get viewerPrintAsShown =>
      'Las páginas blancas se imprimen exactamente como se muestran. Todo lo que las rodea es solo de pantalla.';

  @override
  String get viewerNoPages => 'Sin páginas';

  @override
  String viewerPageIndicator(int page, int count) {
    return 'Página $page de $count';
  }

  @override
  String get viewerNothingToPrint => 'Nada para imprimir';

  @override
  String viewerFiltersSummary(String summary) {
    return 'Filtros · $summary';
  }

  @override
  String get viewerUnknownReportTitle => 'Este informe no existe';

  @override
  String get viewerUnknownReportBody =>
      'El enlace no coincide con ninguno de los informes del concurso. No hay nada que imprimir.';

  @override
  String get viewerSetupPrintingUnavailable => 'Impresión no disponible';

  @override
  String viewerSetupSummary(String setup, int count, String word) {
    return '$setup · $count $word';
  }

  @override
  String get viewerPanelSubtitle =>
      'Los cambios actualizan la hoja de inmediato.';

  @override
  String get viewerPanelSummarySeparator => ' · ';

  @override
  String get standingsFilter => 'Filtro';

  @override
  String get standingsFromRound => 'Desde la ronda';

  @override
  String get standingsToRound => 'Hasta la ronda';

  @override
  String get standingsNoRounds => 'Aún no se pueden mostrar rondas.';

  @override
  String standingsRangeText(int to) {
    return 'El rango y el total son la clasificación al final de la ronda $to. Solo se enumeran las rondas con puntuaciones.';
  }

  @override
  String get standingsOptions => 'Opciones';

  @override
  String get standingsPercentage => 'Porcentaje del total';

  @override
  String get standingsPercentageHelp =>
      'Cada total como porcentaje del ganador';

  @override
  String get standingsRaw => 'Puntuación bruta';

  @override
  String get standingsRawHelp =>
      'Total más las rondas descartadas. No es la puntuación de cada ronda.';

  @override
  String get standingsTeam => 'Equipo';

  @override
  String get standingsPilotNumber => 'Número de piloto';

  @override
  String get standingsPilotClass => 'Clase de piloto';

  @override
  String get standingsDetail => 'Detalle';

  @override
  String get standingsFlightDetails => 'Detalles del vuelo';

  @override
  String get standingsFlightDetailsF5J =>
      'Añade el tiempo de vuelo, los puntos de aterrizaje y la altura de lanzamiento bajo cada puntuación de ronda.';

  @override
  String get standingsFlightDetailsF3J =>
      'Añade el tiempo de vuelo y los puntos de aterrizaje bajo cada puntuación de ronda.';

  @override
  String get standingsProvisional => 'Provisional';

  @override
  String standingsRoundLabel(int round) {
    return 'Ronda $round';
  }

  @override
  String standingsRoundLabelPartial(int round) {
    return 'Ronda $round (parcialmente puntuada)';
  }

  @override
  String get standingsProvHelpNone =>
      'Muestra las rondas hasta la última con algún resultado.';

  @override
  String standingsProvHelpPartial(int partial) {
    return 'La ronda $partial está parcialmente puntuada. Muestra las rondas hasta la última con alguna puntuación.';
  }

  @override
  String get standingsProvHelpNoFull =>
      'Aún no hay ninguna ronda completamente puntuada.';

  @override
  String standingsProvHelpFull(int full) {
    return 'Solo las rondas completamente puntuadas (de 1 a $full) son oficiales.';
  }

  @override
  String get standingsKeyHeading => 'Leyenda';

  @override
  String get standingsColRank => 'Puesto';

  @override
  String get standingsColPilot => 'Piloto';

  @override
  String get standingsColTotal => 'Total';

  @override
  String get standingsColPct => '%';

  @override
  String get standingsColPctSemantic => 'Porcentaje de ganador';

  @override
  String get standingsColRaw => 'Crudo';

  @override
  String get standingsColRawSemantic => 'Puntuación bruta';

  @override
  String get standingsColTeam => 'Equipo';

  @override
  String get standingsColNo => 'N.º';

  @override
  String get standingsColNoSemantic => 'Número de piloto';

  @override
  String get standingsColClass => 'Clase';

  @override
  String get standingsColLineSemantic => 'Línea';

  @override
  String standingsRoundColumn(int round) {
    return 'Ronda $round';
  }

  @override
  String standingsRoundColumnPartial(int round) {
    return 'Ronda $round parcial';
  }

  @override
  String standingsRoundSemantic(int round) {
    return 'Ronda $round';
  }

  @override
  String get standingsColPenalty => 'Penalización';

  @override
  String get standingsPenaltySub => 'Deducido del total; no descartado';

  @override
  String standingsTableSemantics(int page) {
    return 'Resultados generales, página $page';
  }

  @override
  String get standingsScoreCell => 'Puntuación';

  @override
  String standingsRankCell(int place) {
    return 'Rango $place';
  }

  @override
  String get standingsNoScore => 'sin puntuación';

  @override
  String standingsDroppedLabel(String score) {
    return 'Ronda descartada, $score';
  }

  @override
  String get standingsReviewChip => 'Revisar';

  @override
  String get standingsReviewChipSemantic => 'Solo pantalla. Revisión abierta.';

  @override
  String matrixRoundLabel(int round) {
    return 'Ronda $round';
  }

  @override
  String matrixRoundLabelNotDrawn(int round) {
    return 'Ronda $round · no sorteada';
  }

  @override
  String get matrixShowAllDrawn => 'Mostrar todas las rondas empatadas';

  @override
  String get matrixShowAllRounds => 'Mostrar todas las rondas';

  @override
  String get matrixColumns => 'Columnas';

  @override
  String get matrixCompactMode => 'Modo compacto';

  @override
  String get matrixCompactHelp => 'Dos columnas por página, texto de 9 pt';

  @override
  String get matrixAdditionalInfo => 'Información adicional del piloto';

  @override
  String get matrixAdditionalUnavailable => 'No disponible en modo compacto';

  @override
  String get matrixAdditionalChosenHelp =>
      'Añade una columna para cada elemento que marque';

  @override
  String get matrixAdditionalDefaultHelp =>
      'Columnas de club, ID de la FAI y ID nacional';

  @override
  String get matrixClub => 'Club';

  @override
  String get matrixFaiId => 'ID de FAI';

  @override
  String get matrixNationalId => 'ID nacional';

  @override
  String get matrixAdditionalKept =>
      'Se mantienen como se establecieron. Se aplican de nuevo cuando el modo Compacto está desactivado.';

  @override
  String matrixTableLabel(int page) {
    return 'Página $page';
  }

  @override
  String matrixTableLabelColumn(int page, int column) {
    return 'Página $page, columna $column';
  }

  @override
  String matrixRoundRow(int ordinal) {
    return 'Ronda $ordinal';
  }

  @override
  String get matrixContinued => ' (continuado)';

  @override
  String matrixGroupRow(String label) {
    return 'Grupo $label';
  }

  @override
  String matrixGroupSize(int size, String word) {
    return '$size $word';
  }

  @override
  String get aboutHeading => 'Acerca de';

  @override
  String get aboutOpenSourceLicences => 'Licencias de código abierto';

  @override
  String get aboutOpenSourceLicencesHint =>
      'Abre la lista en el sitio web de RC Soar Score';

  @override
  String get aboutLicencesOnThisDevice => 'Licencias en este dispositivo';

  @override
  String get aboutLicencesOnThisDeviceHint => 'Funciona sin conexión a la red';

  @override
  String get aboutSourceCode => 'Código fuente (AGPL-3.0)';

  @override
  String get aboutPrivacyPolicy => 'Política de privacidad';

  @override
  String get aboutSupport => 'Obtener soporte';

  @override
  String get aboutTermsOfService => 'Términos de servicio';

  @override
  String get aboutLinkFailed =>
      'No se pudo abrir el enlace. Comprueba tu conexión de red e inténtalo de nuevo.';

  @override
  String get pilotImportButton => 'Importar pilotos desde GliderScore…';

  @override
  String get pilotImportTitle => 'Importar pilotos desde GliderScore';

  @override
  String get pilotImportChoosing =>
      'Elija una base de datos GliderScore (.mdb) para leer los pilotos.';

  @override
  String get pilotImportChooseButton => 'Elegir archivo…';

  @override
  String pilotImportReading(String file) {
    return 'Leyendo $file…';
  }

  @override
  String get pilotImportReviewIntro =>
      'Elige qué pilotos deseas agregar a tus participantes. A los pilotos que ya están en tu lista se les añadirán nuevos detalles; sus nombres nunca se modifican.';

  @override
  String pilotImportNewHeading(int count) {
    return 'Nuevo ($count)';
  }

  @override
  String pilotImportUpdateHeading(int count) {
    return 'Ya está en tu lista ($count)';
  }

  @override
  String pilotImportMaybeHeading(int count) {
    return 'Quizás la misma persona ($count)';
  }

  @override
  String get pilotImportMaybeHint =>
      'El vínculo añade los detalles que faltan desde GliderScore al participante que seleccione. Los nombres y números de registro nunca se sobrescriben.';

  @override
  String pilotImportWillUpdate(String fields) {
    return 'Se actualizará: $fields';
  }

  @override
  String get pilotImportNothingNew => 'Nada nuevo que añadir';

  @override
  String pilotImportLinkedTo(String name) {
    return 'Vinculado a $name';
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
  String get pilotImportFieldFirstName => 'nombre';

  @override
  String get pilotImportFieldLastName => 'apellido';

  @override
  String get pilotImportConflict =>
      'Su correo electrónico y sus números de registro corresponden a personas diferentes en su lista.';

  @override
  String get pilotImportDuplicateInFile =>
      'Parece que otro piloto aparece más arriba en este archivo.';

  @override
  String get pilotImportChoiceSkip => 'Omitir';

  @override
  String get pilotImportChoiceAdd => 'Agregar como nuevo';

  @override
  String pilotImportChoiceUpdate(String name) {
    return 'Enlazar con $name';
  }

  @override
  String get pilotImportFieldEmail => 'correo electrónico';

  @override
  String get pilotImportFieldFai => 'Número de FAI';

  @override
  String get pilotImportFieldNationalId => 'identificación nacional';

  @override
  String get pilotImportFieldClub => 'club';

  @override
  String get pilotImportFieldCity => 'ciudad';

  @override
  String get pilotImportFieldState => 'estado';

  @override
  String get pilotImportFieldCountry => 'país';

  @override
  String pilotImportTestPilots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Se dejaron fuera $count pilotos de prueba de GliderScore (apellido que comienza con ZZ).',
      one: 'Se dejó fuera 1 piloto de prueba de GliderScore (apellido que comienza con ZZ).',
    );
    return '$_temp0';
  }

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
  String pilotImportDroppedDetails(String columns) {
    return 'No se importó porque los participantes no tienen lugar para ellos: $columns.';
  }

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
  String get pilotImportTruncated =>
      'El archivo contiene más pilotos de los que se pudieron leer. Algunos faltan.';

  @override
  String get pilotImportNoPilots =>
      'No se encontraron pilotos en este archivo.';

  @override
  String pilotImportPlan(int added, int updated, int unchanged, int skipped) {
    return '$added para añadir, $updated para actualizar, $unchanged sin cambios, $skipped omitidos';
  }

  @override
  String get pilotImportConfirm => 'Importar';

  @override
  String get pilotImportSaving => 'Guardando pilotos…';

  @override
  String pilotImportDone(int added, int updated, int unchanged, int skipped) {
    return 'Añadidos $added, actualizados $updated, sin cambios $unchanged, omitidos $skipped.';
  }

  @override
  String get pilotImportDoneButton => 'Hecho';

  @override
  String pilotImportFailed(String reason) {
    return 'La importación no funcionó. $reason';
  }

  @override
  String get pilotImportUnavailable =>
      'La importación desde GliderScore no está disponible en este equipo.';

  @override
  String get pilotImportLinkReview =>
      'Esperando su decisión en la sincronización de cuenta: dos dispositivos vincularon este piloto a diferentes participantes.';

  @override
  String get pilotImportLinkReviewPending =>
      'Un piloto en esta importación se vinculó con diferentes participantes en dos dispositivos. Decida el vínculo en Sincronización de cuenta y vuelva a revisarlo.';

  @override
  String get pilotImportManagedElsewhere =>
      'Otro equipo gestiona los enlaces de pilotos de GliderScore recordados para esta cuenta, por lo que esta importación no puede reutilizarlos ni modificarlos. Puede importar sin enlaces recordados: usted confirma cada partido y los enlaces guardados permanecen sin cambios.';

  @override
  String get pilotImportManagedElsewhereNow =>
      'Otro equipo gestiona ahora los enlaces de piloto recordados, por lo que no se guardó nada. Revísalo de nuevo e importa sin enlaces recordados.';

  @override
  String get pilotImportWithoutLinks => 'Importar sin enlaces recordados';

  @override
  String get pilotImportWithoutLinksActive =>
      'Importando sin enlaces recordados: confirme cada coincidencia a continuación. Los enlaces guardados permanecen sin cambios.';

  @override
  String get pilotLinkReviewPick => 'O elige otro participante';

  @override
  String get pilotLinkReviewUsePicked => 'Usar este participante';

  @override
  String get pilotLinkReviewPickRefused =>
      'Ese participante ya no está disponible. Elige otro participante.';

  @override
  String get shellNavAccountSync => 'Sincronización de cuenta';

  @override
  String get accountSyncIntro =>
      'Aquí se encuentran las decisiones que tus dispositivos no pudieron tomar por sí solos.';

  @override
  String pilotLinkReviewTitle(int number) {
    return 'Piloto de GliderScore $number';
  }

  @override
  String get pilotLinkReviewIntro =>
      'Dos dispositivos vincularon este piloto a diferentes participantes. Elige el participante al que está vinculado este piloto en todos los dispositivos.';

  @override
  String pilotLinkReviewKept(String name) {
    return 'El vínculo de la cuenta ahora es: $name';
  }

  @override
  String pilotLinkReviewOther(String name) {
    return 'Enlace desde el otro dispositivo: $name';
  }

  @override
  String get pilotLinkReviewNoParticipant =>
      'un participante que no está en tu lista';

  @override
  String pilotLinkReviewKeep(String name) {
    return 'Conservar $name';
  }

  @override
  String pilotLinkReviewUse(String name) {
    return 'Usar $name';
  }

  @override
  String get pilotLinkReviewChanged =>
      'El enlace de este piloto cambió mientras lo revisabas. La comparación se ha actualizado; decide de nuevo.';

  @override
  String get pilotImportChangedDuringReview =>
      'Tus participantes cambiaron mientras los revisabas. Vuelve a revisar antes de importar.';

  @override
  String get pilotImportChooseAgain => 'Elegir un archivo de nuevo';

  @override
  String get pilotImportReviewAgain => 'Revisar de nuevo';

  @override
  String get shellNavPublication => 'Publicación';

  @override
  String get publicationCardTitle => 'Publicación';

  @override
  String get publicationStateUnpublished => 'Sin publicar';

  @override
  String publicationStatePublished(String visibility) {
    return 'Publicado, $visibility';
  }

  @override
  String get publicationStateUnknown => 'Desconocido';

  @override
  String get publicationStateSignIn => 'Se requiere iniciar sesión';

  @override
  String get publicationSignInReason =>
      'Inicia sesión para publicar. La publicación se realiza a través del servidor alojado.';

  @override
  String get publicationFailSignIn =>
      'Inicia sesión para publicar este concurso.';

  @override
  String get publicationFailSignInExpired =>
      'Tu sesión ha caducado. Inicia sesión de nuevo para publicar este concurso.';

  @override
  String get publicationFailNotSynced =>
      'El servidor aún no tiene este concurso. Espera a que se sincronice y luego vuelve a publicarlo.';

  @override
  String get publicationStateUnavailable => 'No disponible';

  @override
  String get publicationVisibilityUnlisted => 'No listado';

  @override
  String get publicationVisibilityPublic => 'Público';

  @override
  String get publicationVisibilityDelisted => 'No listado';

  @override
  String get publicationScopeUnpublished =>
      'Publicar coloca una copia de los resultados en el sitio público. Se inicia como No listado: solo las personas con el enlace pueden verlo.';

  @override
  String publicationScopePublished(String time) {
    return 'Última publicación $time.';
  }

  @override
  String get publicationPolicyAutomatic =>
      'Actualizaciones públicas: automáticas tras cada puntuación.';

  @override
  String get publicationPolicyRoundCompletion =>
      'Actualizaciones públicas: después de cada ronda completada.';

  @override
  String get publicationPolicyManual =>
      'Actualizaciones públicas: solo cuando publiques.';

  @override
  String get publicationPolicyUnknown =>
      'Actualizaciones públicas: aún no se ha configurado.';

  @override
  String get publicationChangePolicy => 'Cambio de configuración';

  @override
  String get publicationActionPublish => 'Publicar resultados';

  @override
  String get publicationActionUpdate => 'Publicar actualización';

  @override
  String get publicationActionMakePublic => 'Hacer público';

  @override
  String get publicationActionMakeUnlisted => 'Hacer no listado';

  @override
  String get publicationActionOpenPage => 'Abrir página de publicación';

  @override
  String get publicationActionRetry => 'Reintentar';

  @override
  String get publicationNeedsConnection => 'Requiere una conexión.';

  @override
  String get publicationUnavailableReason =>
      'Este servidor no publica concursos.';

  @override
  String get publicationUnknownReason =>
      'No se pudo leer la publicación, por lo que no se muestra su estado.';

  @override
  String get publicationNotCompletedHint =>
      'Puede publicar en cualquier momento. La mayoría de los directores publican una vez que el concurso está completado.';

  @override
  String get publishDialogTitle => '¿Publicar resultados?';

  @override
  String get publishDialogBody =>
      'Esto copia el concurso tal como está ahora al sitio público.';

  @override
  String publishDialogRevision(String revision) {
    return 'Revisión del concurso: $revision';
  }

  @override
  String publishDialogVisibility(String visibility) {
    return 'Visibilidad: $visibility';
  }

  @override
  String get publishDialogConfirm => 'Publicar';

  @override
  String get publicDialogTitle => '¿Hacer públicos los resultados?';

  @override
  String get publicDialogBody =>
      'Los resultados se listarán en el sitio público, donde cualquiera podrá encontrarlos.';

  @override
  String get publicDialogConfirm => 'Hacer público';

  @override
  String get publicationDialogCancel => 'Cancelar';

  @override
  String get publicationPublishedDone => 'Resultados publicados.';

  @override
  String publicationVisibilityDone(String visibility) {
    return 'La visibilidad ahora es $visibility.';
  }

  @override
  String get publicationFailStaleContest =>
      'El concurso ha cambiado desde que abriste esta página. Revísalo y publícalo de nuevo.';

  @override
  String get publicationFailStaleResults =>
      'Los resultados están desactualizados. Recalcula y vuelve a publicarlos.';

  @override
  String get publicationFailNotReady =>
      'El concurso aún no está listo para publicarse.';

  @override
  String get publicationFailDelisted =>
      'Esta publicación fue retirada y ya no se puede modificar.';

  @override
  String get publicationFailUnavailable =>
      'Este servidor no publica concursos.';

  @override
  String get publicationFailNotDirector =>
      'Solo el director del concurso puede publicarlo.';

  @override
  String get publicationFailNetwork =>
      'No se pudo conectar con el servidor. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get publicationFailOther =>
      'La publicación falló. Inténtalo de nuevo.';

  @override
  String publicationStatePublishedDelistPending(String visibility) {
    return 'Publicado, $visibility. Solicitud de deslistado.';
  }

  @override
  String get publicationActionRequestDelisting => 'Solicitar retirada';

  @override
  String get publicationActionWithdrawDelisting =>
      'Retirar solicitud de deslistado';

  @override
  String get delistDialogTitle => '¿Solicitar retirada?';

  @override
  String get delistDialogBody =>
      'El deslistado elimina la publicación de la vista pública. Un administrador del sistema aprueba o deniega la solicitud, y puedes retirarla mientras esté pendiente. Nada en el concurso se vuelve solo lectura mientras haya una solicitud pendiente.';

  @override
  String get delistDialogReasonLabel => 'Motivo (opcional)';

  @override
  String get delistDialogConfirm => 'Solicitar retirada';

  @override
  String get publicationDelistRequestedDone =>
      'Solicitud de deslistado realizada.';

  @override
  String get publicationDelistWithdrawnDone =>
      'Solicitud de retirada de la lista cancelada.';

  @override
  String get publicationFailNotPublic =>
      'Solo se puede solicitar la retirada de una publicación pública.';

  @override
  String get publicationFailNothingPending =>
      'Ya no hay ninguna solicitud de retirada pendiente.';

  @override
  String publicationPageDelistPending(String time) {
    return 'Solicitud de deslistado $time. Un administrador del sistema tomará la decisión.';
  }

  @override
  String get publicationPageHistoryTitle => 'Historial de publicaciones';

  @override
  String publicationPageHistoryEntry(
    String number,
    String revision,
    String time,
  ) {
    return 'Copiar $number, de la revisión del concurso $revision, $time';
  }

  @override
  String get publicationPageHistoryByYou => 'Publicado por ti';

  @override
  String get publicationPageHistoryByDirector => 'Publicado por un director';

  @override
  String get publicationPageHistoryAutomatic => 'Actualizado automáticamente';

  @override
  String get publicationPageHistoryFailed =>
      'No se pudo leer el historial de publicaciones.';

  @override
  String get publicationPageLatestCopy => 'Última copia publicada';

  @override
  String publicationPageCopyNumber(String number) {
    return 'Copiar $number';
  }

  @override
  String publicationPageFromRevision(String revision) {
    return 'Creado a partir de la revisión del concurso $revision';
  }

  @override
  String publicationPagePublishedAt(String time) {
    return 'Publicado $time';
  }

  @override
  String get publicationPageNoCopy => 'Aún no se ha publicado nada.';

  @override
  String get publicationPageLoadFailed => 'No se pudo cargar el concurso.';

  @override
  String get publicationPolicyUnreadable =>
      'Actualizaciones públicas: no se pudo leer la política.';

  @override
  String get resultsCardVisible => 'Visible';

  @override
  String resultsCardHidden(int round, String time) {
    return 'Oculto hasta la ronda $round, termina a las $time';
  }

  @override
  String get resultsCardScopeVisible =>
      'Ocultar elimina las puntuaciones totales y la clasificación del sitio público y de las vistas de los participantes. Las puntuaciones por ronda siguen siendo visibles.';

  @override
  String get resultsCardScopeHidden =>
      'Las puntuaciones generales y las clasificaciones están ocultas en el sitio público y en las vistas de los participantes. El ocultamiento termina automáticamente 24 horas después de activarse o cuando la competición finaliza. Mostrar los resultados lo termina ahora.';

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
  String get resultsCardHide => 'Ocultar resultados';

  @override
  String get resultsCardShow => 'Mostrar resultados';

  @override
  String get resultsCardHideBusy => 'Ocultando…';

  @override
  String get resultsCardShowBusy => 'Mostrando…';

  @override
  String get resultsCardHiddenMessage =>
      'Resultados ocultos. Se mostrarán de nuevo en 24 horas, o cuando los muestres o el concurso finalice.';

  @override
  String get resultsCardShownMessage => 'Los resultados son visibles de nuevo.';

  @override
  String get resultsCardNeedsConnection => 'Requiere una conexión.';

  @override
  String get resultsCardNotRunning =>
      'Los resultados solo se pueden ocultar mientras el concurso esté en curso.';

  @override
  String get resultsCardNoApi => 'No hay un cliente de API disponible.';

  @override
  String get resultsCardWhat => 'ocultar resultados';

  @override
  String get scoreSaveNeedsZeroConfirm =>
      'Confirme el cero anterior para habilitar la fila Guardar.';

  @override
  String get scoreSaveAllZeroTitle => 'Confirmar puntuaciones en cero';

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
  String get scoreSaveAllZeroConfirm => 'Confirmar y guardar';

  @override
  String get scoreSaveAllZeroCancel => 'Volver';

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
  String get competitionImportButton => 'Importar desde GliderScore…';

  @override
  String get competitionImportTitle => 'Importar competiciones de GliderScore';

  @override
  String get competitionImportChoosing => 'Elegir un archivo de GliderScore…';

  @override
  String competitionImportReading(String file) {
    return 'Leyendo $file…';
  }

  @override
  String get competitionImportCancelReading => 'Cancelar';

  @override
  String get competitionImportIntro =>
      'Elija las competiciones que desea importar. Cada una se convierte en un concurso con su configuración, participantes, sorteo y puntuaciones, tal como los mantenía GliderScore. Si importa la misma competición de nuevo, se reemplaza lo que se importó anteriormente.';

  @override
  String get competitionImportNothingImportable =>
      'Este archivo no contiene ninguna competición que se pueda importar.';

  @override
  String get competitionImportSelectAll => 'Seleccionar todo';

  @override
  String get competitionImportSelectNone => 'Seleccionar ninguno';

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
  String get competitionImportWarningTeamNames =>
      'Los equipos se denominan Equipo 1, Equipo 2 y así sucesivamente, porque GliderScore no tiene nombres de equipo. Puedes renombrarlos posteriormente.';

  @override
  String competitionImportWarningOther(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas más: se ajustaron las configuraciones',
      one: '1 nota más: se ajustó una configuración',
    );
    return '$_temp0';
  }

  @override
  String get competitionImportReasonClassNotSupportedYet =>
      'Esta clase aún no se ha importado.';

  @override
  String get competitionImportReasonClassOutOfScope =>
      'Soar Score no admite esta clase.';

  @override
  String get competitionImportReasonClassUnknown =>
      'Esta clase no es conocida.';

  @override
  String get competitionImportReasonConfigMissing =>
      'La configuración de esta competición no se encuentra en el archivo.';

  @override
  String get competitionImportReasonDateMissing =>
      'Esta competición no tiene fecha.';

  @override
  String get competitionImportReasonConfigInvalid =>
      'La configuración de esta competición no es válida.';

  @override
  String get competitionImportReasonNoParticipants =>
      'Nadie en esta competición puede ser importado.';

  @override
  String get competitionImportReasonOther =>
      'Esta competición no se puede importar.';

  @override
  String get competitionImportContinue => 'Continuar';

  @override
  String get competitionImportBack => 'Atrás';

  @override
  String competitionImportChosenCount(int count) {
    return '$count seleccionadas';
  }

  @override
  String get competitionImportConfirmIntro =>
      'Comprueba lo que se escribirá y luego importa.';

  @override
  String competitionImportSummaryContests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count concursos se crearán.',
      one: 'Se creará 1 concurso.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportSummaryPilots(int added, int updated) {
    return 'Se agregarán $added participantes y se actualizarán $updated.';
  }

  @override
  String get competitionImportConfirm => 'Importar';

  @override
  String get competitionImportSaving => 'Importando…';

  @override
  String competitionImportResultSkippedPilots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count participantes quedaron excluidos porque no se eligió un piloto para ellos.',
      one: '1 participante quedó excluido porque no se eligió un piloto para él.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportResultFailed(String name, String reason) {
    return '$name: no importado. $reason';
  }

  @override
  String get competitionImportOpen => 'Abrir';

  @override
  String get competitionImportDoneButton => 'Listo';

  @override
  String get competitionImportFailNoAccount =>
      'No hay ninguna cuenta que posea el concurso.';

  @override
  String get competitionImportFailNotImportable =>
      'Esta competición no se puede importar.';

  @override
  String get competitionImportFailProfileUnavailable =>
      'No hay reglas de puntuación disponibles para esta clase.';

  @override
  String get competitionImportFailConfigInvalid =>
      'Sus ajustes no son válidos para las reglas de puntuación.';

  @override
  String get competitionImportFailProfileMissing =>
      'Un participante que seleccionaste ya no está en tu lista.';

  @override
  String competitionImportFailDrawParticipant(String pilots) {
    return 'Los pilotos que volaron o fueron sorteados no fueron seleccionados en la etapa de pilotos (números de piloto de GliderScore $pilots). Importa de nuevo y añádelos.';
  }

  @override
  String get competitionImportFailOther =>
      'Algo salió mal y no se conservó nada de esta competición.';

  @override
  String competitionImportFailed(String error) {
    return 'La importación falló: $error';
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
  String get competitionImportCompleted => 'Marcar el concurso como completado';

  @override
  String get competitionImportCompletedHint =>
      'Cierra la competición: las rondas se bloquean y las rondas que no se volaron se cancelan. Déjalo desactivado para continuar puntuando en Soar Score.';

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
          '$count vuelos tienen un reinicio de motor que GliderScore no contó. Sus puntuaciones se mantienen.',
      one: '1 vuelo tiene un reinicio de motor que GliderScore no contó. Su puntuación se mantiene.',
    );
    return '$_temp0';
  }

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
      one: '1 vuelo no tiene tiempo, aterrizaje ni penalización y se importa como cero.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningLanding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count valores de aterrizaje no están en la tabla de aterrizaje y se omiten.',
      one:
          '1 valor de aterrizaje no está en la tabla de aterrizaje y se omite.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportTargetReplaces(String name) {
    return 'Importado anteriormente como \"$name\". Al importar, se reemplaza ese concurso y se mantiene su posición en tu lista.';
  }

  @override
  String get competitionImportTargetUnchanged =>
      'Importado anteriormente y el archivo no ha cambiado. No se escribirá nada.';

  @override
  String competitionImportTargetChanges(int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores puntuaciones introducidas',
      one: '1 puntuación introducida',
      zero: 'sin puntuaciones introducidas',
    );
    return 'Cambios en la puntuación Soar desde: $_temp0. La importación las reemplaza.';
  }

  @override
  String get competitionImportTargetSynced =>
      'Este concurso se ha enviado al servidor y aún no se puede reemplazar. Elimínalo para importar la competición de nuevo.';

  @override
  String get competitionImportTargetPublished =>
      'Sus resultados están publicados. Despublíquelos antes de importar de nuevo.';

  @override
  String competitionImportTargetNumberMatch(
    int number,
    String name,
    String date,
  ) {
    return 'Existe un concurso importado del número de competición $number: \"$name\", $date. Esta competición no tiene id para determinar si es la misma.';
  }

  @override
  String competitionImportTargetSame(String name) {
    return 'Es la misma competición: reemplazar \"$name\"';
  }

  @override
  String competitionImportSummaryReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count concursos se reemplazarán.',
      one: '1 concurso se reemplazará.',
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
  String competitionImportSummaryFlights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vuelos puntuados se importarán.',
      one: '1 vuelo puntuado se importará.',
      zero: 'No vuelos puntuados se importarán.',
    );
    return '$_temp0';
  }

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
  String get competitionImportSummaryCheck =>
      'Soar Score recalcula cada vuelo y lo compara con la puntuación de GliderScore. Si difieren, no se conserva nada de esa competición.';

  @override
  String get competitionImportConfirmReplace =>
      'Entiendo que los cambios que hice en estos concursos después de la última importación se reemplazarán.';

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
  String competitionImportResultUnchanged(String name) {
    return '$name: ya está actualizado. No se realizó ningún cambio.';
  }

  @override
  String competitionImportResultRefused(String name, String reason) {
    return '$name: no importado. $reason';
  }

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
  String competitionImportMismatchFlight(int round, int group, int pilot) {
    return 'vuelta $round, grupo $group, piloto $pilot';
  }

  @override
  String get competitionImportReasonReflights =>
      'Esta competición tiene un vuelo de repetición que no cubre a todo el grupo. Esos no se pueden importar.';

  @override
  String competitionImportReasonFlights(String detail) {
    return 'Algunas puntuaciones no se pueden convertir en puntuaciones de Soar Score: $detail';
  }

  @override
  String get competitionImportReasonNoScores =>
      'Las puntuaciones de esta competición no están en el archivo.';

  @override
  String get competitionImportReasonMoved =>
      'Un vuelo se movió a otra ronda en GliderScore. Los vuelos movidos no se pueden importar.';

  @override
  String get competitionImportReasonRounds =>
      'Las rondas o vuelos de esta competición no están en un formato que pueda importarse.';

  @override
  String get competitionImportRefuseSynced =>
      'Este concurso se ha enviado al servidor y aún no puede reemplazarse.';

  @override
  String get competitionImportRefusePublished =>
      'Sus resultados están publicados. Despublíquelos primero.';

  @override
  String get competitionImportRefuseConfirm =>
      'El concurso se modificó en Soar Score. Confirma la sustitución e inténtalo de nuevo.';

  @override
  String get competitionImportRefuseNotRestorable =>
      'El concurso que se va a reemplazar no fue creado mediante una importación.';

  @override
  String importedContestNoteTitle(String date) {
    return 'Importado de GliderScore el $date';
  }

  @override
  String get importedContestNoteBody =>
      'El sorteo, las puntuaciones, los re-vuelos y las retiradas son los que GliderScore tenía cuando se creó el archivo. Importar la competición de nuevo los reemplaza.';

  @override
  String get importedContestNoteNoLanes =>
      'GliderScore no usó carriles, por lo que ninguno está configurado.';

  @override
  String get importedChipLabel => 'Importado de GliderScore';

  @override
  String importedChipTooltip(String date) {
    return 'Importado de GliderScore el $date';
  }

  @override
  String get pilotCardsSendTitle => '¿Enviar invitaciones?';

  @override
  String get pilotCardsSendBody =>
      'Se creará un enlace y un código QR para cada uno de estos pilotos que aún no los tenga, para que las tarjetas puedan incluirlos. Los pilotos con una dirección de correo electrónico registrada también recibirán su enlace por correo.';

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
  String get pilotCardsSendCountNote =>
      ' — uno por piloto, el mismo en cada reimpresión.';

  @override
  String get pilotCardsCancel => 'Cancelar';

  @override
  String get pilotCardsSendConfirm => 'Enviar invitaciones';

  @override
  String get pilotCardsReminderTitle =>
      'Algunas tarjetas se imprimirán sin códigos QR.';

  @override
  String pilotCardsReminderNone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ninguna de estas $count tarjetas tiene un código QR todavía.',
      one: 'Esta tarjeta aún no tiene un código QR.',
    );
    return '$_temp0 Los pilotos que no lo tengan no podrán escanear para ingresar las puntuaciones.';
  }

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
    return '$missing de $_temp0 $_temp1 un código QR todavía. Los pilotos que no lo tienen no pueden escanear para ingresar puntuaciones.';
  }

  @override
  String get pilotCardsReminderUnsynced =>
      'Este concurso no se ha sincronizado, por lo que aún no se pueden generar códigos QR.';

  @override
  String get pilotCardsReminderOffline =>
      'Estás sin conexión, por lo que no se pueden enviar invitaciones ahora. Los códigos QR emitidos anteriormente aún se imprimen.';

  @override
  String get pilotCardsReminderSend => 'Enviar invitaciones e imprimir';

  @override
  String get pilotCardsReminderWithout => 'Imprimir sin códigos QR';

  @override
  String get pilotCardsUnavailableSignIn =>
      'Inicia sesión para enviar invitaciones.';

  @override
  String get pilotCardsUnavailableServer =>
      'Este servidor no emite invitaciones, por lo que no se pueden generar códigos QR.';

  @override
  String get pilotCardsUnavailableLinks =>
      'Algunas invitaciones no se pueden mostrar como códigos QR porque el secreto de invitación del servidor cambió después de que se emitieran.';

  @override
  String get pilotCardsUnavailableVersion =>
      'El envío de invitaciones aún no está disponible en esta versión de la aplicación.';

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
    return 'Creando $_temp0. La impresión está en pausa hasta que los códigos estén listos; puedes seguir cambiando las opciones.';
  }

  @override
  String get pilotCardsFailedLead => 'No se pudieron crear los códigos QR.';

  @override
  String get pilotCardsFailedText =>
      'No se añadieron códigos QR. Compruebe la conexión e inténtelo de nuevo, o imprima sin códigos QR.';

  @override
  String get pilotCardsRetry => 'Reintentar';

  @override
  String get pilotCardsNotLoadedLead => 'Se crearon los códigos QR.';

  @override
  String get pilotCardsNotLoadedText =>
      'No se pudieron cargar los códigos QR, por lo que las tarjetas aún no los muestran. No es necesario crearlos de nuevo: ya existen.';

  @override
  String get pilotCardsLoadCodes => 'Cargar códigos QR';

  @override
  String get pilotCardsSentLead => 'Códigos QR creados.';

  @override
  String get pilotCardsSentText => 'Las tarjetas ahora los contienen.';

  @override
  String get pilotCardsDismiss => 'Descartar';

  @override
  String get pilotCardsLoadFailedLead =>
      'No se pudieron cargar los códigos QR.';

  @override
  String get pilotCardsLoadFailedText =>
      'Las tarjetas se imprimen sin códigos QR hasta que se carguen. Comprueba la conexión y vuelve a intentarlo.';

  @override
  String get pilotCardsUnsyncedLead => 'Aún no hay códigos QR.';

  @override
  String get pilotCardsUnsyncedText =>
      'Este concurso se organizó sin conexión y no se ha sincronizado. Sincronízalo primero para crear códigos QR. Las tarjetas se imprimen sin ellos.';

  @override
  String get pilotCardsOfflineLead => 'Sin conexión.';

  @override
  String get pilotCardsOfflineText =>
      'Conéctate para enviar invitaciones. Los códigos QR ya emitidos aún se imprimen.';

  @override
  String get pilotCardsMissingLead => 'Sin código QR.';

  @override
  String get pilotCardsMissingAll =>
      'Algunas tarjetas no tienen código QR. Envía invitaciones para agregarlas.';

  @override
  String pilotCardsMissingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarjetas no tienen',
      one: '1 tarjeta no tiene',
    );
    return '$_temp0 código QR. Envía invitaciones para agregarlos.';
  }

  @override
  String pilotCardsMissingReason(String reason) {
    return '$reason Aún puedes imprimir sin códigos QR.';
  }

  @override
  String get pilotCardsResendLead => 'Todas las tarjetas tienen un código QR.';

  @override
  String get pilotCardsResendText =>
      'Para volver a enviar por correo el enlace a estos pilotos, envía las invitaciones. No se crea nada nuevo.';

  @override
  String get pilotCardsSendAction => 'Enviar invitaciones';

  @override
  String get invitationsSectionTitle => 'Invitaciones piloto';

  @override
  String get invitationsLoading => 'Cargando invitaciones…';

  @override
  String get invitationsLoadFailed =>
      'No se pudieron cargar las invitaciones. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get invitationsNoPilots =>
      'Añade pilotos a la competición para enviar invitaciones.';

  @override
  String invitationsCoverage(int have, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total pilotos tienen',
      one: '1 piloto tiene',
    );
    return '$have de $_temp0 un código QR. Al enviar se crean los restantes y se envía un correo electrónico a los pilotos que tienen dirección.';
  }

  @override
  String invitationsCoverageAll(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Todos los $total pilotos tienen',
      one: 'El piloto tiene',
    );
    return '$_temp0 un código QR. Imprime las tarjetas de piloto para repartirlas, o vuelve a enviar las invitaciones para mandar de nuevo el enlace por correo electrónico.';
  }

  @override
  String get invitationsOpenCards => 'Abrir tarjetas piloto';

  @override
  String invitationsSendMissing(int count) {
    return 'Enviar invitaciones ($count)';
  }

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
      other: 'Se envió un correo electrónico a $emailed pilotos.',
      one: 'Se envió un correo electrónico a 1 piloto.',
      zero: 'No se envió ningún correo electrónico.',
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
    return '$_temp0. Correos confirmados: $emailed. Sin confirmar: $unknown; puede que se hayan enviado o no, así que compruébalo antes de volver a enviar.';
  }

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
  String get invitationsSendNamesTitle => 'Se enviará a';

  @override
  String get invitationsSendEmailNote =>
      'Los pilotos con una dirección de correo electrónico registrada reciben su enlace desde la dirección de notificaciones. Las respuestas a esa dirección no se leen. El enlace y el código QR funcionan pase lo que pase con el correo.';

  @override
  String invitationsSendAgainNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count de estos pilotos ya recibieron un correo antes y lo recibirán de nuevo.',
      one: '1 de estos pilotos ya recibió un correo antes y lo recibirá de nuevo.',
    );
    return '$_temp0';
  }

  @override
  String get invitationsResultTitle =>
      'No se envió el correo a algunos pilotos';

  @override
  String get invitationsResultLead =>
      'Los enlaces y códigos QR están listos. Copia los enlaces de estos pilotos o imprime sus tarjetas para entregárselos.';

  @override
  String get invitationsResultServiceDown =>
      'No se pudo enviar el correo en este momento, así que no se envió a nadie. Los enlaces y códigos QR están listos: cópialos o imprime las tarjetas, o vuelve a enviar más tarde.';

  @override
  String get invitationsResultNoAddress =>
      'Sin dirección de correo electrónico registrada';

  @override
  String get invitationsResultNotSent => 'Correo no enviado';

  @override
  String get invitationsResultLimit =>
      'Se alcanzó el límite de correos por hora. Vuelve a enviar más tarde';

  @override
  String get invitationsResultUnknown => 'Puede que se haya enviado o no';

  @override
  String get invitationsResultClose => 'Cerrar';

  @override
  String get invitationsSentNotLoadedSnack =>
      'Las invitaciones se crearon, pero no se pudieron cargar de nuevo. Recarga la página para verlas.';

  @override
  String get invitationsSendFailedSnack =>
      'No se pudieron crear las invitaciones. No se envió nada. Inténtalo de nuevo.';

  @override
  String get invitationsMenu => 'Invitaciones';

  @override
  String get invitationsMenuSend => 'Enviar invitaciones';

  @override
  String invitationsMenuSendCount(int count) {
    return 'Enviar invitaciones ($count)';
  }

  @override
  String get invitationsLinkCopied => 'Enlace copiado.';

  @override
  String get invitationsSelectPilots =>
      'Selecciona pilotos para enviar invitaciones.';

  @override
  String get invitationsSelectOne =>
      'Selecciona un piloto para copiar un enlace.';

  @override
  String get invitationsNoLinkYet =>
      'Este piloto aún no tiene invitación. Envíe una primero.';

  @override
  String get invitationsOnlyPilots => 'Solo los pilotos reciben invitaciones.';

  @override
  String get invitationsNotReady => 'Las invitaciones aún se están cargando.';

  @override
  String get invitationsCopyFailed => 'No se pudo copiar el enlace.';

  @override
  String get invitationsOffline =>
      'Estás sin conexión, por lo que no se pueden enviar invitaciones ahora.';

  @override
  String get invitationsServerUnreachable =>
      'No se puede conectar con el servidor, por lo que no se pueden enviar invitaciones ahora.';

  @override
  String get participantActionRemove => 'Eliminar';

  @override
  String get participantActionSend => 'Enviar invitación';

  @override
  String get participantActionCopy => 'Copiar URL de invitación';

  @override
  String get participantActions => 'Acciones del participante';

  @override
  String get participantRemoveHasFlights =>
      'No se pueden eliminar pilotos con vuelos.';

  @override
  String get participantRemoveUnavailable =>
      'No se pueden eliminar participantes de este concurso ahora.';

  @override
  String get scorePilotEntryChip => 'Entrada del piloto';

  @override
  String get scorePilotEntryTooltip => 'Introducido por un piloto o asistente.';

  @override
  String get scorePreviewTooltip =>
      'Vista previa. Se guarda al guardar la fila.';

  @override
  String get scoreIncomplete => 'Incompleto';

  @override
  String get scoreFixToSave => 'Corregir para guardar';

  @override
  String get scoreReviewChip => 'Revisar';

  @override
  String get scoreReviewTooltip =>
      'Hay una solicitud de revisión pendiente. El panel de revisión se incluirá en una versión posterior.';

  @override
  String get scoresBecomeOfficialLabel =>
      'Las puntuaciones se vuelven oficiales';

  @override
  String get scoresBecomeOfficialHelp =>
      'Las puntuaciones enviadas son provisionales hasta que se vuelvan oficiales. Esto no cambia cuando se publican los resultados.';

  @override
  String get scoresBecomeOfficialEndOfRound => 'Al final de la ronda';

  @override
  String get scoresBecomeOfficialEndOfRoundHelp =>
      'Cuando se han enviado todas las puntuaciones de una ronda, el concurso las acepta. Este es el valor predeterminado para un nuevo concurso.';

  @override
  String get scoresBecomeOfficialEndOfGroup => 'Al final del grupo de vuelo';

  @override
  String get scoresBecomeOfficialEndOfGroupHelp =>
      'Cuando se han enviado todas las puntuaciones de un grupo de vuelo, el concurso las acepta.';

  @override
  String get scoresBecomeOfficialManual => 'Manualmente';

  @override
  String get scoresBecomeOfficialManualHelp =>
      'Solo tú puedes hacer oficiales las puntuaciones, un piloto o un grupo a la vez.';

  @override
  String scoringEnteredOfficialCount(int entered, int total, int official) {
    return '$entered de $total ingresados · $official oficiales';
  }

  @override
  String get scoreMarkOfficial => 'Marcar oficial';

  @override
  String scoreMarkOfficialTooltip(String pilot) {
    return 'Aceptar la entrada de $pilot como la puntuación oficial.';
  }

  @override
  String get scoreMarkOfficialMarking => 'Marcando…';

  @override
  String get scoreMarkOfficialEdited =>
      'Guarda o revierte tus ediciones primero.';

  @override
  String get scoreMarkOfficialClosed =>
      'La entrada está cerrada para esta fila.';

  @override
  String get scoreMarkOfficialChanged =>
      'No marcado como oficial: la entrada del piloto o la puntuación cambiaron desde que abriste esta fila. Revisa los valores mostrados y márcalo como oficial de nuevo.';

  @override
  String scoreMarkOfficialRefused(String message) {
    return 'No marcado como oficial: $message';
  }

  @override
  String get scoreMarkOfficialRefusedNoReason =>
      'No marcado como oficial: el servidor lo rechazó.';

  @override
  String get scoreMarkOfficialTryAgain =>
      'No se ha marcado como oficial. El servidor está ocupado o no se pudo conectar. No se realizó ningún cambio; inténtalo de nuevo.';

  @override
  String get scoreMarkOfficialRetry => 'Reintentar';

  @override
  String get scoreMarkOfficialRefresh => 'Actualizar';

  @override
  String get scoreMarkOfficialReloadFailed =>
      'No marcado como oficial: la entrada del piloto o la puntuación cambiaron y no se pudieron leer los valores más recientes. Actualiza para verlos.';

  @override
  String scoreMarkOfficialFailed(String message) {
    return 'No se ha marcado como oficial. $message';
  }

  @override
  String get scoreMarkAllOfficial =>
      'Marcar todas las filas válidas como oficiales';

  @override
  String get scoreMarkAllNoneValid =>
      'Ninguna fila está lista para marcar como oficial. Guarda o revierte las filas editadas, espera a que se complete una guardado en curso o abre primero una revisión.';

  @override
  String scoreMarkAllSkipEdited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas con ediciones no guardadas se omiten.',
      one: '1 fila con ediciones no guardadas se omite.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas con una revisión pendiente quedan excluidas.',
      one: '1 fila con una revisión pendiente queda excluida.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipClosed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas bloqueadas quedan excluidas.',
      one: '1 fila bloqueada queda excluida.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipRetired(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilotos retirados quedan excluidos.',
      one: '1 piloto retirado queda excluido.',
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
  String get scoreMarkAllNothing => 'No se marcó nada como oficial.';

  @override
  String scoreMarkAllChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas se han modificado desde que las abriste.',
      one: '1 fila se ha modificado desde que la abriste.',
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
      one: '1 fila no se marcó; inténtalo de nuevo.',
    );
    return '$_temp0';
  }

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
  String scoreMarkAllSkipWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count filas que ya están esperando para sincronizar se han omitido.',
      one: '1 fila que ya está esperando para sincronizar se ha omitido.',
    );
    return '$_temp0';
  }

  @override
  String get scoreMarkOfficialWaiting =>
      'En cola; el servicio lo decide cuando este dispositivo se sincroniza.';

  @override
  String scoreMarkOfficialQueued(String pilot) {
    return 'Marcar como oficial para $pilot está en cola y se revisará cuando este dispositivo se sincronice.';
  }

  @override
  String get scoreAcceptedAutomatically => 'Oficial · auto';

  @override
  String get scoreAutomaticNote => 'Confírmelo para cerrarlo y revisarlo.';

  @override
  String get scoreAutomaticLocked =>
      'Oficial (automático). Esta puntuación está bloqueada.';

  @override
  String get scoreStatusUnsaved => 'Sin guardar';

  @override
  String get scoreStatusNotEntered => 'No ingresado';

  @override
  String get scoreStatusSubmitted => 'Enviado';

  @override
  String get scoreStatusOfficial => 'Oficial';

  @override
  String get scoreStatusLocked => 'Bloqueado';

  @override
  String get scoreStatusRetired => 'Retirado';

  @override
  String get scoreRoundNotFlown => 'Ronda sin volar';

  @override
  String get scoreRoundInProgress => 'Ronda en curso';

  @override
  String get scoreRoundScored => 'Ronda puntuada';

  @override
  String get scoreOpenForEntry => 'Abierto para participar';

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
  String get scorePickerGoTo => 'Ir a…';

  @override
  String get scoreFlightPenaltyTitle => 'Penalización por vuelo';

  @override
  String get scoreCumulativePenaltyTitle => 'Penalización acumulada';

  @override
  String get scorePenaltyFlightHelp1 => 'Descuentado de ';

  @override
  String get scorePenaltyFlightThisFlight => 'este vuelo';

  @override
  String get scorePenaltyFlightHelp2 => ' (never below 0). ';

  @override
  String get scorePenaltyFlightDropped => 'Descartado';

  @override
  String get scorePenaltyFlightHelp3 => ' si se descarta esta ronda.';

  @override
  String get scorePenaltyCumulativeHelp1 => 'Deducido de la ';

  @override
  String get scorePenaltyCumulativeContestTotal => 'total del concurso';

  @override
  String get scorePenaltyCumulativeHelp2 => '. ';

  @override
  String get scorePenaltyCumulativeNeverDropped => 'Nunca eliminada';

  @override
  String get scorePenaltyCumulativeHelp3 =>
      ', y aún se cuenta si este vuelo se vuelve a realizar.';

  @override
  String get scorePenaltyCumulativeNone => 'Sin penalización acumulada.';

  @override
  String get scorePenaltyCumulativeInvalid =>
      'Un número entero de puntos, 0 o más.';

  @override
  String get scorePenaltyCumulativeRemoved =>
      'Eliminado. La eliminación se registra como una corrección oficial.';

  @override
  String scorePenaltyCumulativeApplied(String count) {
    return 'Aplicado: $count puntos del total del concurso.';
  }

  @override
  String scoreSaveNotSaved(String message) {
    return 'No se ha guardado. $message Tus valores se conservan.';
  }

  @override
  String scoreSaveRefused(String reason) {
    return 'Rechazado: $reason. Se conservan tus valores.';
  }

  @override
  String get scoreSaveRefusedNoReason => 'la entrada no fue aceptada';

  @override
  String get scoreSaveKeepMine => 'Conservar los míos';

  @override
  String get scoreSaveTakeNewer => 'Usar la más reciente';

  @override
  String scoreSaveStaleText(String mine, String newer) {
    return 'Esta fila cambió desde que la abriste. La tuya: $mine. Más reciente: $newer.';
  }

  @override
  String get scoreSaveNothingEntered => 'nada introducido';

  @override
  String get scoreSaveRetry => 'Reintentar';

  @override
  String get scoreSaveRefresh => 'Actualizar';

  @override
  String get scoreConfirmQueuedNote =>
      'La confirmación está en cola; el servicio la decide cuando este dispositivo se sincroniza.';

  @override
  String get scoreConfirm => 'Confirmar';

  @override
  String get scoreConfirming => 'Confirmando…';

  @override
  String scoreConfirmTooltip(String pilot) {
    return 'Confirma la puntuación aceptada automáticamente de $pilot como decisión del director.';
  }

  @override
  String get scoreConfirmWaiting => 'La confirmación está en cola';

  @override
  String get scoreConfirmChanged =>
      'No confirmado: la puntuación cambió desde que abriste esta fila. Revisa los valores mostrados y confirma de nuevo.';

  @override
  String get scoreConfirmReloadFailed =>
      'No confirmado: la puntuación cambió y no se pudieron leer los valores más recientes. Actualiza para verlos.';

  @override
  String scoreConfirmQueued(String pilot) {
    return 'La confirmación para $pilot está en cola y se decidirá cuando este dispositivo se sincronice.';
  }

  @override
  String scoreConfirmRefused(String message) {
    return 'No confirmado: $message';
  }

  @override
  String get scoreConfirmTryAgain =>
      'No se pudo confirmar. El servidor estaba ocupado o no se pudo conectar, por lo que es posible que la confirmación se haya registrado o no. Compruebe la fila y vuelva a intentarlo.';

  @override
  String get scoreHistoryAutomatic => 'Sistema (automático)';

  @override
  String scoreHistoryMadeOfficialBy(String who) {
    return 'Oficializado por $who';
  }

  @override
  String get scoreHistoryDirector => 'Director';

  @override
  String scoreHistorySubmittedBy(String who) {
    return 'Enviado por $who';
  }

  @override
  String get scoreHistoryConfirmed => 'Confirmado por el director';

  @override
  String get scoreAdoptionWaiting => 'El oficial de marca está en cola';

  @override
  String get syncWaitingForNewerService => 'Esperando un servicio más reciente';

  @override
  String get syncRefusedScorePromotion => 'Marcar oficial';

  @override
  String get scoreCheckClose => 'Cerrar';

  @override
  String scoreCheckClean(int count) {
    return 'Todos los $count pilotos ingresados, nada fuera de rango.';
  }

  @override
  String scoreCheckFindings(int findings, int pilots, int checked) {
    return '$findings para revisar en $pilots de $checked pilotos.';
  }

  @override
  String get commonClose => 'Cerrar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonKeepOpen => 'Mantener abierto';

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
  String scoreHistoryTitle(String pilot) {
    return 'Historial de puntuación · $pilot';
  }

  @override
  String get scoreHistoryGroupTitle => 'Historial del grupo';

  @override
  String scoreRetiredFromRound(String pilot, int round) {
    return '$pilot se retiró de la ronda $round.';
  }

  @override
  String scoreReinstated(String pilot) {
    return '$pilot restablecido.';
  }

  @override
  String get scoreNoApiClient => 'No hay un cliente de API disponible.';

  @override
  String get scoreLoadFailed => 'No se pudieron cargar las puntuaciones.';

  @override
  String get scoreLoading => 'Cargando las puntuaciones';

  @override
  String get scoreNoMatrixTitle => 'Este concurso aún no tiene matriz.';

  @override
  String get scoreNoMatrixBody =>
      'Dibuja la matriz primero. Luego, las puntuaciones se pueden ingresar aquí.';

  @override
  String get scoreOpenMatrix => 'Abrir la matriz';

  @override
  String get scoreRefresh => 'Actualizar';

  @override
  String get scoreNoPilotsTitle => 'No hay pilotos en este grupo.';

  @override
  String get scoreNoPilotsBody =>
      'Todos los pilotos asignados aquí están ausentes o jubilados.';

  @override
  String get scoreTimeLabel => 'Tiempo transcurrido (m:ss)';

  @override
  String get scoreHeightLabel => 'Altura de lanzamiento (m)';

  @override
  String get scoreLandingLabel => 'Aterrizaje (pts)';

  @override
  String scorePointsNote(String points) {
    return '$points pts';
  }

  @override
  String get scoreLandingLate => '0 · tarde';

  @override
  String get scoreNoLandingTable => 'Sin tabla de aterrizaje';

  @override
  String scoreLandingBad(String value, String hint) {
    return '$value no está en la tabla de aterrizaje. Usa $hint';
  }

  @override
  String scoreLandingTypeHint(String hint) {
    return 'Introduce puntos de la tabla: $hint';
  }

  @override
  String scoreLandingSelected(String display, int points) {
    return '$display · $points pts';
  }

  @override
  String scoreLandingBand(String display, int points) {
    return '$display · $points';
  }

  @override
  String get scoreFlagLateLanding => 'Aterrizaje tardío';

  @override
  String get scoreFlagMotorRestart => 'Reinicio del motor';

  @override
  String get scoreFlagOutOfBounds => 'Fuera de límites';

  @override
  String get scoreFlagNoAltitude => 'Sin altitud';

  @override
  String get scorePenaltiesLabel => 'Penalizaciones';

  @override
  String scoreFlightPenalty(int count) {
    return '$count vuelo';
  }

  @override
  String get scorePenaltyNone => 'Ninguno';

  @override
  String get scorePenaltyRemoved => 'Eliminado';

  @override
  String scoreCumulativePenalty(int count) {
    return 'total de $count';
  }

  @override
  String get scoreIndicatorsLabel => 'Indicadores';

  @override
  String scoreCheckCount(int count) {
    return 'Comprobación: $count';
  }

  @override
  String scoreRetiredNote(int round) {
    return 'Retirado de la ronda $round';
  }

  @override
  String scoreMoreTooltip(String pilot) {
    return 'Más para $pilot';
  }

  @override
  String get scoreHistoryMenu => 'Historial de puntuaciones';

  @override
  String get scoreDiscardMenu => 'Descartar puntuación';

  @override
  String get scoreDiscardTitle => '¿Descartar la puntuación?';

  @override
  String scoreDiscardMessage(String pilot, int round, int group) {
    return '¿Borrar la puntuación de $pilot en la ronda $round, grupo $group? El vuelo aparecerá sin puntuación.';
  }

  @override
  String get scoreDiscardOfficial =>
      'Esta puntuación se ha marcado como oficial.';

  @override
  String scoreDiscardDone(String pilot) {
    return 'Se descartó la puntuación de $pilot.';
  }

  @override
  String scoreDiscardQueued(String pilot) {
    return 'Se solicitó descartar la puntuación de $pilot. Se borrará cuando el servicio del concurso lo acepte.';
  }

  @override
  String get scoreDiscardFailed =>
      'No se pudo descartar la puntuación. Actualiza e inténtalo de nuevo.';

  @override
  String get scoreRetireMenu =>
      'Retirar al piloto desde esta ronda en adelante';

  @override
  String scoreReinstateMenu(int round) {
    return 'Reinstaurar piloto (retirado de la ronda $round)';
  }

  @override
  String get scoreLockedLater =>
      'Corregir una puntuación bloqueada · Liberación posterior';

  @override
  String get scoreNoTeam => 'Sin equipo';

  @override
  String scorePilotNo(int number) {
    return 'N.º $number';
  }

  @override
  String get scoreRawLabel => 'Puntuación bruta';

  @override
  String get scoreGroupLabel => 'Puntuación del grupo';

  @override
  String get scoreSemUnsaved => 'cambios sin guardar';

  @override
  String get scoreSemNotEntered => 'no ingresado';

  @override
  String get scoreSemSubmitted => 'enviado por un participante';

  @override
  String get scoreSemAcceptedAuto => 'aceptado automáticamente';

  @override
  String get scoreSemOfficial => 'oficial';

  @override
  String get scoreSemLocked => 'bloqueado';

  @override
  String get scoreSemRetired => 'jubilado';

  @override
  String scoreHighLaunch(int height) {
    return '$height m es un lanzamiento alto. ¿Es correcto? Aún puedes guardar.';
  }

  @override
  String get scoreZeroHeight =>
      '0 m no es una altura de lanzamiento. Guardarlo como «Altitud no registrada» puntúa 0.';

  @override
  String get scoreTurnOnNoAltitude => 'Activar Sin altitud registrada';

  @override
  String get scoreLandingHeading => 'Landing';

  @override
  String get scoreLandingFollows =>
      'Sigue el campo Aterrizaje · escribe puntos de la tabla, ↑↓ para avanzar';

  @override
  String get scoreNoLandingTableBand =>
      'El concurso no tiene tabla de aterrizaje. Elija una en la página Configuración.';

  @override
  String get scoreLateLanding => 'Aterrizaje tardío';

  @override
  String get scoreLateLandingNote => 'No se otorga el bono de aterrizaje.';

  @override
  String get scoreMotorRestart => 'Reinicio del motor';

  @override
  String get scoreMotorRestartZero => 'Puntúa 0.';

  @override
  String get scoreMotorRestartNonDroppable =>
      'Obtiene 0 puntos y el cero no se puede descartar.';

  @override
  String get scoreOutOfBounds => 'Fuera de límites';

  @override
  String get scoreOutOfBoundsNote =>
      'Aterrizaje a más de 75 m del marcador. Puntuación: 0.';

  @override
  String get scoreNoAltitude => 'Sin altitud registrada';

  @override
  String get scoreNoAltitudeNote => 'Puntuación 0.';

  @override
  String get scoreSaving => 'Guardando…';

  @override
  String get scoreSaveRow => 'Guardar fila';

  @override
  String get scoreRevert => 'Deshacer';

  @override
  String get scoreEnterHint =>
      'Introduce los movimientos. Introduce en las paradas de penalti y abre el siguiente piloto.';

  @override
  String get scoreZeroWhyBlank =>
      'No se ha introducido nada. Guardando registros: sin vuelo, un cero.';

  @override
  String get scoreZeroWhy => 'Guardando puntuaciones de 0 para este piloto.';

  @override
  String get scoreZeroConfirmed =>
      'Cero confirmado. Guarda la fila para registrarla.';

  @override
  String get scoreConfirmZero => 'Confirmar cero';

  @override
  String get scoreHistoryEmpty => 'Aún no se han introducido puntuaciones.';

  @override
  String scoreHistoryTimesZone(String zone) {
    return 'Las horas están en la zona horaria del concurso ($zone).';
  }

  @override
  String get scoreHistoryAuthorityDirector => 'Director';

  @override
  String get scoreHistoryAuthorityParticipant => 'Participante';

  @override
  String get scoreHistoryAuthorityHelper => 'Asistente';

  @override
  String get scoreHistoryAuthoritySystem => 'Sistema';

  @override
  String get scoreHistoryAuthorityAdmin => 'Administrador';

  @override
  String get scoreHistoryCurrent => 'Actual';

  @override
  String get scoreHistoryReplaced => 'Sustituido';

  @override
  String get scoreHistoryDiscarded => 'Descartada';

  @override
  String get scoreDiscardAuditReason =>
      'Descartada por el director del concurso.';

  @override
  String scoreHistoryDiscardedBy(String actor, String time) {
    return 'Descartada por $actor · $time';
  }

  @override
  String get scoreHistoryNotAdopted => 'No adoptado';

  @override
  String get scoreHistoryPending => 'Esperando decisión';

  @override
  String get scoreHistorySubmission => 'Envío';

  @override
  String scoreHistoryRevision(int revision) {
    return 'Revisión $revision';
  }

  @override
  String scoreHistoryReason(String reason) {
    return 'Motivo: $reason';
  }

  @override
  String scoreToolbarRoundTitle(int current, int total) {
    return 'Ronda $current de $total';
  }

  @override
  String scoreToolbarRoundChoice(int ordinal) {
    return 'Ronda $ordinal';
  }

  @override
  String scoreToolbarGroups(int count) {
    return '$count grupos';
  }

  @override
  String scoreToolbarGroupTitle(String letter, int count) {
    return 'Grupo $letter de $count';
  }

  @override
  String scoreToolbarPilots(int count) {
    return '$count pilotos';
  }

  @override
  String scoreToolbarGroupChoice(String letter) {
    return 'Grupo $letter';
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
    return 'Guardar $_temp0 $count';
  }

  @override
  String get scoreToolbarLock => 'Bloquear…';

  @override
  String get scoreToolbarMoreTooltip => 'Más acciones de grupo';

  @override
  String get scoreToolbarShowFocusOrder => 'Mostrar orden del teclado';

  @override
  String get scoreToolbarGroupHistory => 'Historial del grupo';

  @override
  String get scoreToolbarReflightGroup =>
      'Repetir grupo · Liberación posterior';

  @override
  String get scoreToolbarReflightRound =>
      'Ronda de re-vuelo · Lanzamiento posterior';

  @override
  String get scoreToolbarFirstRound => 'Primera ronda';

  @override
  String get scoreToolbarPrevRound => 'Ronda anterior';

  @override
  String get scoreToolbarNextRound => 'Siguiente ronda';

  @override
  String get scoreToolbarLastRound => 'Última ronda';

  @override
  String get scoreToolbarFirstGroup => 'Primer grupo';

  @override
  String get scoreToolbarPrevGroup => 'Grupo anterior';

  @override
  String get scoreToolbarNextGroup => 'Grupo siguiente';

  @override
  String get scoreToolbarLastGroup => 'Último grupo';

  @override
  String get scoreToolbarScoreCheck => 'Comprobación de puntuación';

  @override
  String get scoreToolbarLockHint =>
      'El bloqueo aún no está disponible en esta versión.';

  @override
  String scorePenaltyRemoveTitleOne(String pilot) {
    return '¿Quitar la penalización de $pilot?';
  }

  @override
  String scorePenaltyRemoveTitleMany(int count) {
    return '¿Eliminar $count penalizaciones?';
  }

  @override
  String get scorePenaltyRemoveBody =>
      'La eliminación es una corrección oficial de la puntuación. Introduzca el motivo para registrarlo.';

  @override
  String get scorePenaltyRemoveReason => 'Motivo de la corrección';

  @override
  String get scorePenaltyRemoveButton => 'Eliminar penalización';

  @override
  String scoreRetireTitle(String pilot) {
    return '¿Retirar $pilot?';
  }

  @override
  String scoreReinstateTitle(String pilot) {
    return '¿Restablecer $pilot?';
  }

  @override
  String scoreRetireBody(String pilot, int round) {
    return '$pilot se retira a partir de la ronda $round. Sus vuelos sin puntuar desde entonces no cuentan como faltantes y la entrada de puntuaciones está cerrada para ellos.';
  }

  @override
  String scoreReinstateBody(String pilot, int round) {
    return '$pilot volverá a volar a partir de la ronda $round. Sus vuelos sin puntuar se contarán nuevamente como ausencias.';
  }

  @override
  String get scoreRetireNoChanges => 'Sin cambios en el número de rondas.';

  @override
  String scoreRetireKeptScores(int count, int round) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count puntuaciones ya ingresadas de la ronda $round permanecen y siguen contando.',
      one:
          '1 puntuación ya ingresada de la ronda $round permanece y sigue contando.',
    );
    return '$_temp0';
  }

  @override
  String get scoreRetireButton => 'Jubilar piloto';

  @override
  String get scoreReinstateButton => 'Restablecer piloto';

  @override
  String get scoreUnsavedTitle => 'Puntuaciones no guardadas';

  @override
  String get scoreUnsavedCloseTitle => '¿Cerrar la puntuación de RC Soar?';

  @override
  String scoreUnsavedBody(int count, String action) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count filas tienen puntuaciones que no se han guardado. ¿Guárdalas antes de $action?',
      one:
          '1 fila tiene puntuaciones que no se han guardado. ¿Guárdalas antes de $action?',
    );
    return '$_temp0';
  }

  @override
  String get scoreUnsavedActionClose => 'cerrar la aplicación';

  @override
  String get scoreUnsavedActionLeave => 'salir de este grupo';

  @override
  String get scoreUnsavedStay => 'Permanecer';

  @override
  String get scoreUnsavedDiscard => 'Descartar';

  @override
  String get wizardStepDetailsCopySource => 'Detalles y origen de copia';

  @override
  String get wizardStepDiscipline => 'Disciplina';

  @override
  String get wizardStepParticipantOptions => 'Opciones de participante';

  @override
  String get wizardStepParticipants => 'Participantes';

  @override
  String get wizardStepScoringPublication => 'Puntuación y publicación';

  @override
  String get wizardStepDrawOptions => 'Opciones de dibujo';

  @override
  String get wizardStepSummaryCreate => 'Resumen y creación';

  @override
  String get wizardIntroDetailsCopySource =>
      'Nombra el concurso e indica dónde se celebra. También puedes empezar desde un concurso anterior.';

  @override
  String get wizardIntroDiscipline =>
      'Elige una disciplina. Define la tarea predeterminada, la bonificación de aterrizaje y las reglas de puntuación.';

  @override
  String get wizardIntroParticipantOptions =>
      'Active solo lo que necesite este concurso. Cada opción añade columnas al paso Participantes.';

  @override
  String get wizardIntroParticipants =>
      'Añada pilotos y asistentes. Cada piloto de puntuación necesita las columnas marcadas con *.';

  @override
  String get wizardIntroScoringPublication =>
      'Revise los valores predeterminados de esta disciplina y cambie lo que este concurso haga de manera diferente.';

  @override
  String get wizardIntroDrawOptions =>
      'Configure cómo se agrupan los pilotos. Dibujas la matriz después de que se cree el concurso.';

  @override
  String get wizardIntroSummaryCreate =>
      'Revise cada sección y luego crea el concurso.';

  @override
  String get wizardDraftNotDeleted =>
      'Concurso creado, pero no se pudo eliminar el borrador guardado. Es posible que se te ofrezca de nuevo; elige Empezar de cero.';

  @override
  String get wizardLeftMessage =>
      'Has salido del asistente. Se ha guardado tu borrador.';

  @override
  String get wizardCreatingContest =>
      'Se está creando el concurso. Espere a que termine.';

  @override
  String get wizardLeaveTitle => '¿Salir del nuevo concurso?';

  @override
  String get wizardLeaveBody =>
      'Tu borrador se guarda en este dispositivo. Puedes terminarlo más tarde desde Concursos.';

  @override
  String get wizardLeaveSaveFailed =>
      'No se pudieron guardar tus últimos cambios y se perderán.';

  @override
  String get wizardLeaveErrors =>
      'Los campos con errores en este paso deben corregirse antes de que se pueda crear el concurso.';

  @override
  String get wizardKeepEditing => 'Seguir editando';

  @override
  String get wizardLeave => 'Salir';

  @override
  String wizardChangeDisciplineTitle(String discipline) {
    return '¿Cambiar la disciplina a $discipline?';
  }

  @override
  String wizardChangeDisciplineBody(String current, String target) {
    return 'Algunos valores configurados para $current no se aplican a $target y se limpiarán:';
  }

  @override
  String wizardChangeDisciplineLanding(String discipline) {
    return '$discipline tabla de bonos de aterrizaje';
  }

  @override
  String wizardChangeDisciplineRules(String discipline, String rules) {
    return 'Reglas específicas de $discipline ($rules)';
  }

  @override
  String get wizardChangeDisciplineGroupScore =>
      'Modo de puntuación por grupo y precisión, restablecido a los nuevos valores predeterminados';

  @override
  String get wizardChangeDisciplineFootnote =>
      'Los detalles, los participantes y las opciones de sorteo permanecen sin cambios.';

  @override
  String wizardChangeDisciplineCancel(String discipline) {
    return 'Mantener $discipline';
  }

  @override
  String get wizardChangeDisciplineConfirm => 'Cambiar y borrar';

  @override
  String wizardDisciplineChanged(String discipline) {
    return 'La disciplina se cambió a $discipline. Se limpiaron los valores incompatibles.';
  }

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
  String get wizardTurnOffTeamsGroupSize =>
      'Compruebe el tamaño del grupo en las opciones de dibujo. La protección de equipos ya no establece un mínimo.';

  @override
  String get wizardKeepTeams => 'Mantener equipos';

  @override
  String get wizardTurnOffAndRemove => 'Desactivar y eliminar';

  @override
  String get wizardTeamsTurnedOff =>
      'Equipos desactivados. Se eliminaron las asignaciones de equipos y los no pilotos.';

  @override
  String get wizardDraftNotSaved => 'Borrador no guardado';

  @override
  String get wizardDraftNotSavedBody =>
      'Tus últimos cambios no se guardaron. Todo lo que ingresaste sigue en pantalla.';

  @override
  String get wizardRetrySave => 'Reintentar guardar';

  @override
  String get wizardDraftSaved => 'Borrador guardado.';

  @override
  String get wizardCancel => 'Cancelar';

  @override
  String get wizardCreatedUnpublished => 'Creado sin publicar y privado';

  @override
  String get wizardCreatedUnpublishedBody =>
      'Nadie fuera del equipo del concurso puede verlo. Lo publicará más tarde desde la página de configuración del concurso.';

  @override
  String get wizardNotCreated => 'El concurso no se creó';

  @override
  String wizardNotCreatedBody(String error) {
    return '$error Todo lo que ingresaste se guarda en el borrador.';
  }

  @override
  String get wizardRetry => 'Reintentar';

  @override
  String get wizardMatrixNotDrawn => 'La matriz no se dibuja aquí';

  @override
  String get wizardMatrixNotDrawnBody =>
      'Después de crear el concurso, dibuja la matriz desde la configuración del concurso. Usará estas configuraciones.';

  @override
  String wizardFieldsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count campos requieren atención antes de continuar',
      one: '1 campo requiere atención antes de continuar',
    );
    return '$_temp0';
  }

  @override
  String get wizardDropAfterRound => 'Soltar después de la ronda';

  @override
  String get wizardSecondDropAfterRound => 'Segunda caída tras la ronda';

  @override
  String get wizardGroupsPerRound => 'Grupos por ronda';

  @override
  String get wizardPreliminaryRounds => 'Rondas preliminares';

  @override
  String get wizardSeededRounds => 'Rondas sembradas';

  @override
  String get wizardTeamPilotCountLabel =>
      'Pilotos contados para la puntuación del equipo *';

  @override
  String wizardStepOf(int step, int total, String title) {
    return 'Paso $step de $total, $title.';
  }

  @override
  String wizardStepHeader(int step, int total) {
    return 'PASO $step DE $total';
  }

  @override
  String wizardNext(String title) {
    return 'Siguiente: $title';
  }

  @override
  String get wizardCreating => 'Creando concurso…';

  @override
  String get wizardCreateContest => 'Crear concurso';

  @override
  String get wizardCreatingAnnouncement => 'Creando concurso.';

  @override
  String get wizardCreatedAnnouncement => 'Concurso creado.';

  @override
  String wizardCannotCreate(String reason) {
    return 'Aún no se puede crear: $reason';
  }

  @override
  String wizardNeedsAttention(String title) {
    return '$title requiere atención.';
  }

  @override
  String get wizardAddScoringPilots =>
      'añada al menos 2 pilotos de puntuación.';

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
  String wizardGoToStep(String title) {
    return 'Ir a $title';
  }

  @override
  String get wizardBack => 'Atrás';

  @override
  String get wizardDetailsFieldContestName => 'Nombre del concurso';

  @override
  String get wizardDetailsFieldVenue => 'Lugar / anfitrión';

  @override
  String get wizardDetailsFieldStartDate => 'Fecha de inicio';

  @override
  String get wizardDetailsFieldEndDate => 'Fecha de finalización';

  @override
  String get wizardValidationEnterName => 'Introduzca un nombre de concurso.';

  @override
  String get wizardValidationEnterVenue =>
      'Introduce el lugar o el club anfitrión.';

  @override
  String get wizardValidationEnterStartDate =>
      'Introduzca una fecha de inicio.';

  @override
  String get wizardValidationStartDateFormat =>
      'Usa una fecha como 14 de noviembre de 2026.';

  @override
  String get wizardValidationEnterEndDate =>
      'Introduzca una fecha de finalización.';

  @override
  String get wizardValidationEndDateFormat =>
      'Usa una fecha como 15 de noviembre de 2026.';

  @override
  String wizardValidationEndDateBeforeStart(String start) {
    return 'La fecha de fin no puede ser anterior a la fecha de inicio ($start).';
  }

  @override
  String get wizardValidationChooseDiscipline => 'Elige una disciplina.';

  @override
  String get wizardValidationWholeNumber =>
      'Introduzca un número entero mayor que 0.';

  @override
  String wizardValidationMustBeAfterRound(int round) {
    return 'Debe ser posterior a la ronda $round.';
  }

  @override
  String wizardValidationGroupsMax(int max) {
    return 'Usa $max o menos para que cada grupo tenga al menos 2 pilotos de puntuación.';
  }

  @override
  String wizardValidationGroupsMin(int min) {
    return 'La protección del equipo requiere al menos $min grupos.';
  }

  @override
  String get wizardValidationSeededRounds => 'Introduce 1 o más.';

  @override
  String get wizardDropDisabled => 'Deshabilitado';

  @override
  String get wizardDropOne => 'Uno descartado';

  @override
  String get wizardDropTwo => 'Dos descartados';

  @override
  String get wizardCopyModeNone => 'No copiar';

  @override
  String get wizardCopyModeNoneDesc =>
      'Comience con una configuración en blanco y sin pilotos.';

  @override
  String get wizardCopyModeConfiguration => 'Solo configuración';

  @override
  String get wizardCopyModeConfigurationDesc =>
      'Disciplina, opciones, puntuación y configuración de sorteos.';

  @override
  String get wizardCopyModeAllPilots => 'Configuración + todos los pilotos';

  @override
  String get wizardCopyModeAllPilotsDesc =>
      'Todos los pilotos del concurso de origen, con su clase.';

  @override
  String get wizardCopyModeSelectedPilots =>
      'Configuración + pilotos seleccionados';

  @override
  String get wizardCopyModeSelectedPilotsDesc =>
      'Selecciona algunos pilotos, con su clase, por ejemplo para un fly-off.';

  @override
  String get wizardOptionTeamsTitle => 'Equipos';

  @override
  String get wizardOptionTeamsDesc =>
      'Agrupe a los pilotos en equipos para obtener una puntuación por equipo.';

  @override
  String get wizardOptionTeamsEffect =>
      'Agrega una columna de equipo. Escribe un nombre para crear un equipo. Los pilotos sin equipo no están asignados. La protección de equipos estará disponible en las opciones de dibujo.';

  @override
  String get wizardOptionPilotNumbersTitle => 'Números de pilotos del concurso';

  @override
  String get wizardOptionPilotNumbersDesc =>
      'Asigna un número a cada piloto para este concurso.';

  @override
  String get wizardOptionPilotNumbersEffect =>
      'Añade una columna de número de piloto. Los números se asignan en el primer sorteo.';

  @override
  String get wizardOptionPilotNumbersNote =>
      'Cualquier número mostrado antes del primer sorteo se etiqueta como provisional.';

  @override
  String get wizardOptionClassesTitle => 'Clases';

  @override
  String get wizardOptionClassesDesc =>
      'Clasifica a los pilotos en clases como Open o Sportsman.';

  @override
  String get wizardOptionClassesEffect =>
      'Agrega una columna de clase obligatoria para cada piloto de puntuación.';

  @override
  String get wizardOptionRolesTitle => 'Roles del concurso';

  @override
  String get wizardOptionRolesDesc =>
      'Incluye a personas que no vuelan, como temporizadores y el CD.';

  @override
  String get wizardOptionRolesEffect =>
      'Añade una columna de rol. Las nuevas personas comienzan como Piloto. Los roles no voladores no tienen filas de puntuación.';

  @override
  String get wizardOptionModelsTitle => 'Modelos piloto';

  @override
  String get wizardOptionModelsDesc =>
      'Registre los modelos que vuela cada piloto.';

  @override
  String get wizardOptionModelsEffect =>
      'Añade una columna de modelos para puntuar pilotos.';

  @override
  String get wizardOptionModelsNote =>
      'Añade modelos en cualquier momento. Un piloto sin modelo nunca retrasa el concurso.';

  @override
  String get wizardDisciplineUnsupported => 'Aún no se admite';

  @override
  String get wizardGroupScoreRaw => 'Bruto';

  @override
  String get wizardGroupScoreNormalized => 'Normalizado';

  @override
  String get wizardGroupScoreTime => 'Tiempo';

  @override
  String get wizardRoundingRound => 'Redondear';

  @override
  String get wizardRoundingTruncate => 'Truncar';

  @override
  String get wizardPublicUpdateAutomatic => 'Automático';

  @override
  String get wizardPublicUpdateRoundCompletion => 'Al completar la ronda';

  @override
  String get wizardPublicUpdateManual => 'Manual';

  @override
  String get wizardPublicUpdateAutomaticDesc =>
      'Los resultados públicos se actualizan a medida que se introducen las puntuaciones.';

  @override
  String get wizardPublicUpdateRoundCompletionDesc =>
      'Los resultados públicos se actualizan cuando una ronda está completa.';

  @override
  String get wizardPublicUpdateManualDesc =>
      'Los resultados públicos se actualizan solo cuando publicas.';

  @override
  String get wizardDrawMode => 'Modo de dibujo';

  @override
  String get wizardDrawModeManOnMan => 'Hombre contra hombre';

  @override
  String get wizardDrawModeManOnManDesc =>
      'Grupos aleatorios en cada ronda, mezclados para que los pilotos se enfrenten a la mayor cantidad de rivales posible.';

  @override
  String get wizardDrawModeSeeded => 'Hombre contra hombre con sembrado';

  @override
  String get wizardDrawModeSeededDesc =>
      'Después de las rondas con siembra, los pilotos con puntuaciones similares vuelan juntos.';

  @override
  String get wizardDrawModeWhyExclusive =>
      'Los sorteos con sembrados asignan a los pilotos según su clasificación, por lo que no pueden mantener a sus compañeros de equipo en grupos separados.';

  @override
  String wizardDrawModeUnavailable(String reason) {
    return 'No disponible mientras la protección del equipo esté activada. $reason Desactiva la protección del equipo para seleccionarlo.';
  }

  @override
  String get wizardGroupsAndRounds => 'Grupos y rondas';

  @override
  String wizardMinimumGroups(int min, int team) {
    return 'Mínimo $min: la protección del equipo mantiene a los $team pilotos de tu equipo más grande en grupos separados.';
  }

  @override
  String wizardGroupsRange(int min, int max, int scoring) {
    return 'Entre $min y $max para pilotos con puntuación de $scoring.';
  }

  @override
  String get wizardRoundsAppendNote =>
      'Se pueden agregar rondas después de que comience el concurso.';

  @override
  String get wizardSeededRoundsDesc =>
      'Rondas de uno contra uno realizadas antes de que comience la clasificación. Mínimo 1.';

  @override
  String get wizardSeededRoundsAtLeast1 => 'Al menos 1 ronda sembrada';

  @override
  String get wizardLaneMode => 'Modo de carril';

  @override
  String get wizardLaneModeDesc =>
      'Si los pilotos obtienen una pista de lanzamiento dentro de su grupo.';

  @override
  String get wizardLaneNone => 'Ninguno';

  @override
  String get wizardLaneRandom => 'Aleatorio';

  @override
  String get wizardTeamProtection => 'Protección del equipo';

  @override
  String wizardTeamProtectionDesc(int count) {
    return 'Mantiene a los compañeros de equipo fuera del mismo grupo. Requiere al menos tantos grupos como pilotos tenga tu equipo más grande ($count).';
  }

  @override
  String get wizardTeamProtectionDescOff =>
      'Mantiene a los compañeros de equipo fuera del mismo grupo.';

  @override
  String get wizardTeamsOffNote => 'Los equipos están desactivados';

  @override
  String get wizardTeamsOffNoteBody =>
      'Activa Teams en las opciones de participantes para usar la protección de equipos.';

  @override
  String get wizardSeededUnavailableNote =>
      'No disponible con Seeded Man on Man';

  @override
  String wizardSeededUnavailableNoteBody(String reason) {
    return '$reason Elige Hombre contra Hombre para usar la protección del equipo.';
  }

  @override
  String get wizardSeededUnavailableNote2 =>
      'El hombre contra hombre sembrado ya no está disponible';

  @override
  String get wizardSeededUnavailableNote2Body =>
      'No se pueden combinar. Desactívalo si deseas un sorteo con semilla.';

  @override
  String get wizardBackToBack => 'Permitir vuelos consecutivos';

  @override
  String get wizardBackToBackDesc =>
      'Un piloto puede volar el último grupo de una ronda y el primer grupo de la siguiente.';

  @override
  String get wizardBackToBackFairness => 'La equidad de los empates disminuye';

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
  String get wizardConstraints => 'Restricciones';

  @override
  String get wizardPilotsPerGroupTitle =>
      'PILOTES POR GRUPO · ACTUALIZACIONES AL EDITAR';

  @override
  String get wizardPilotsPerGroupOk =>
      'cada grupo tiene al menos 2 pilotos de puntuación.';

  @override
  String wizardPilotsPerGroupBlocked(int groups, int max) {
    return 'con $groups grupos, algunos tendrían menos de 2 pilotos puntuadores. Usa $max o menos.';
  }

  @override
  String get wizardPilotsPerGroupEnter1 => 'introduce al menos 1 grupo.';

  @override
  String wizardPilotsPerGroupProtection(int min, int team) {
    return 'La protección del equipo requiere al menos $min grupos. Tu equipo más grande tiene $team pilotos puntuables.';
  }

  @override
  String get wizardPilotsPerGroupProtectionOff =>
      'La protección del equipo está desactivada, por lo que los compañeros de equipo pueden compartir un grupo.';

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
  String get wizardScoringCard => 'Puntuación';

  @override
  String get wizardGroupScoreLabel => 'Puntuación del grupo';

  @override
  String get wizardGroupScoreRawDesc =>
      'Bruto: puntos de vuelo más bonificación por aterrizaje, no normalizado.';

  @override
  String get wizardGroupScoreNormalizedDesc =>
      'Normalizado: puntos de vuelo más bonificación por aterrizaje, normalizado a 1000 en cada grupo.';

  @override
  String get wizardGroupScoreTimeDesc =>
      'Tiempo: el tiempo de vuelo se normaliza a 1000 en cada grupo y luego se añade la bonificación por aterrizaje.';

  @override
  String wizardGroupScoreTraditional(String discipline) {
    return 'Ya no es un concurso tradicional de $discipline';
  }

  @override
  String wizardGroupScoreTraditionalBody(String discipline, String mode) {
    return '$discipline usa $mode puntuación de grupo por defecto.';
  }

  @override
  String get wizardRoundingLabel => 'Redondeo';

  @override
  String get wizardRoundingDesc =>
      'Qué sucede con los dígitos que superan la precisión elegida.';

  @override
  String get wizardPrecisionLabel => 'Precisión decimal de la puntuación total';

  @override
  String get wizardPrecisionDesc =>
      'Dígitos mostrados y almacenados después del punto decimal.';

  @override
  String wizardPrecisionExample(String result) {
    return 'Ejemplo: 987.4567 → $result';
  }

  @override
  String get wizardDroppedRoundsLabel => 'Rondas descartadas';

  @override
  String get wizardDroppedRoundsDesc =>
      'Peores rondas excluidas del total de cada piloto.';

  @override
  String get wizardFirstDropLabel => 'Primera caída tras la ronda';

  @override
  String get wizardDropAfterRoundDesc =>
      'Una vez que se completan estas rondas, la peor ronda de cada piloto se excluye.';

  @override
  String get wizardSecondDropDesc =>
      'Una vez que se completan estas rondas, también se excluye la segunda peor ronda. Debe ser posterior a la primera.';

  @override
  String get wizardSecondDropLater =>
      'La segunda descarga debe ser posterior a la primera.';

  @override
  String get wizardParticipantsPublication => 'Participantes y publicación';

  @override
  String get wizardReviewRequestsLabel =>
      'Solicitudes de revisión de puntuación';

  @override
  String get wizardReviewRequestsDesc =>
      'Permita que los pilotos soliciten al director del concurso que revise una puntuación.';

  @override
  String get wizardPublicUpdateLabel => 'Política de actualización pública';

  @override
  String get wizardPublicUpdateDesc =>
      'Cuando los resultados públicos se actualizan una vez que el concurso se publica.';

  @override
  String get wizardPlatformDefault => 'Predeterminado de la plataforma';

  @override
  String get wizardDisciplineDefault => 'predeterminado';

  @override
  String wizardChangedFrom(String value) {
    return 'Cambiado desde $value';
  }

  @override
  String get wizardResetToDefault => 'Restablecer valores predeterminados';

  @override
  String get wizardFewer => 'Menos';

  @override
  String get wizardMore => 'Más';

  @override
  String get wizardNewContest => 'Nuevo concurso';

  @override
  String wizardStepsComplete(int complete, int total) {
    return '$complete de $total pasos completados';
  }

  @override
  String get wizardDraftKeptNote =>
      'La configuración en proceso se conserva hasta que la aplicación se cierre o el concurso se cree.';

  @override
  String get wizardDisciplineNote =>
      'Estos son los valores predeterminados iniciales. Puede sobrescribir los tiempos de tarea, las bonificaciones por aterrizaje y las reglas después de crear la competición, en la página de configuración de la competición.';

  @override
  String get wizardSelected => 'Seleccionado';

  @override
  String get wizardTimeLabel => 'Hora';

  @override
  String get wizardLandingLabel => 'Aterrizaje';

  @override
  String get wizardContestDetails => 'Detalles del concurso';

  @override
  String get wizardRequired => '* Obligatorio';

  @override
  String get wizardContestNameLabel => 'Nombre del concurso *';

  @override
  String get wizardVenueLabel => 'Sede / anfitrión *';

  @override
  String get wizardVenueHelper =>
      'Nombre del campo o club anfitrión tal como debe aparecer en los resultados.';

  @override
  String get wizardStartDateLabel => 'Fecha de inicio *';

  @override
  String get wizardEndDateLabel => 'Fecha de fin *';

  @override
  String get wizardDateHint => 'MMM D, YYYY';

  @override
  String get wizardChooseStartDate => 'Elija la fecha de inicio';

  @override
  String get wizardChooseEndDate => 'Elija la fecha de finalización';

  @override
  String get wizardCityLabel => 'Ciudad';

  @override
  String get wizardRegionLabel => 'Estado / provincia';

  @override
  String get wizardCountryLabel => 'País';

  @override
  String get wizardTimeZoneLabel => 'Zona horaria';

  @override
  String get wizardTimeZoneDefault =>
      'Valores predeterminados del país; si no, la zona horaria de este dispositivo.';

  @override
  String get wizardCopyFromContest => 'Copiar desde un concurso existente';

  @override
  String get wizardOptional => 'Opcional';

  @override
  String get wizardCopyNeverBrings =>
      'La copia nunca incluye puntuaciones, la matriz de vuelos, el historial de publicaciones, las invitaciones ni el historial de auditoría.';

  @override
  String get wizardSourceContest => 'Concurso de origen';

  @override
  String get wizardRemoveSource => 'Eliminar origen';

  @override
  String get wizardLoadingSource =>
      'Cargando configuración y lista de pilotos…';

  @override
  String wizardSourceFailed(String name) {
    return 'No se pudo cargar “$name”';
  }

  @override
  String get wizardSourceFailedBody =>
      'El concurso no se cargó. Reintenta o elimina la fuente y continúa sin copiar.';

  @override
  String get wizardSourceRemoved =>
      'Fuente eliminada. Puedes continuar sin copiar.';

  @override
  String get wizardCopyModeLabel => 'Modo de copia';

  @override
  String get wizardYourContests => 'Tus concursos';

  @override
  String get wizardOnThisDevice => 'En este dispositivo';

  @override
  String get wizardPublicNeedsConnection => 'Público (requiere conexión)';

  @override
  String get wizardPublic => 'Público';

  @override
  String wizardOfflineNote(String local) {
    return 'Estás sin conexión. Las competiciones públicas se pueden buscar cuando vuelvas a estar en línea. $local siguen disponibles.';
  }

  @override
  String wizardPublicUnavailable(String local) {
    return 'La búsqueda de concursos públicos aún no está disponible. Por ahora, copia desde $local.';
  }

  @override
  String get wizardContestsLoadFailed => 'No se pudieron cargar los concursos.';

  @override
  String get wizardNoContests => 'Aún no hay concursos para copiar.';

  @override
  String get wizardUse => 'Usar';

  @override
  String wizardPilotsSelected(int chosen, int total) {
    return '$chosen de $total pilotos seleccionados';
  }

  @override
  String get wizardNoPilotsChosen => 'Aún no se han seleccionado pilotos';

  @override
  String wizardAndMore(int count) {
    return ' y $count más';
  }

  @override
  String get wizardChoosePilots => 'Elegir pilotos';

  @override
  String get wizardCopySummaryTitle => 'RESUMEN DE COPIA';

  @override
  String get wizardCopySummaryLabel => 'Copiar resumen';

  @override
  String get wizardCopySourceLabel => 'Origen';

  @override
  String get wizardCopyCopiesLabel => 'Copias';

  @override
  String get wizardCopyPilotsLabel => 'Pilotos';

  @override
  String wizardCopyAllPilots(int count) {
    return 'Todos los $count';
  }

  @override
  String get wizardCopyNone => 'Ninguno';

  @override
  String get wizardCopyPerPilot => 'Por piloto';

  @override
  String get wizardCopyPerPilotValue => 'Participación y clase';

  @override
  String get wizardCopyNotCopied => 'No copiado';

  @override
  String get wizardCopyNotCopiedValue =>
      'Equipos, modelos, participantes no voladores, puntuaciones, matriz, historial de publicaciones, invitaciones, historial de auditoría';

  @override
  String get wizardChoosePilotsTitle => 'Elegir pilotos para copiar';

  @override
  String wizardChoosePilotsBody(int selected, int total) {
    return 'Cada piloto se copia con su clase. Se han seleccionado $selected de $total.';
  }

  @override
  String get wizardAllPilots => 'Todos los pilotos';

  @override
  String get wizardUseThesePilots => 'Usar estos pilotos';

  @override
  String get wizardContinueDraft => '¿Continuar con tu borrador?';

  @override
  String get wizardDiscardDraft => '¿Descartar tu borrador?';

  @override
  String wizardContinueDraftBody(String when) {
    return 'Has iniciado un concurso que aún no se ha creado$when. Continúalo o empieza de nuevo y elimínalo.';
  }

  @override
  String wizardDiscardDraftBody(String when) {
    return 'Un borrador guardado$when no se puede abrir con esta versión de la aplicación. Descártalo para iniciar un nuevo concurso.';
  }

  @override
  String get wizardStartFresh => 'Empezar de nuevo';

  @override
  String get wizardDiscardDraftButton => 'Descartar borrador';

  @override
  String get wizardContinueDraftButton => 'Continuar borrador';

  @override
  String get wizardParticipantsStepLabel => 'Opciones de participantes';

  @override
  String get wizardTeamPilotCountHelper =>
      'Los mejores N pilotos por equipo suman puntos al equipo.';

  @override
  String get wizardTeamProtectionAvailable =>
      'La protección de equipos ya está disponible en las opciones de dibujo. Evita que los compañeros de equipo estén en el mismo grupo.';

  @override
  String get wizardColumnsPreview => 'Columnas en la paso Participantes';

  @override
  String get wizardFromSource => 'Desde la fuente';

  @override
  String get wizardInParticipants => 'En participantes: ';

  @override
  String get wizardIfOn => 'Si está activado: ';

  @override
  String get wizardColumnName => 'Nombre';

  @override
  String get wizardColumnEmail => 'Correo electrónico';

  @override
  String get wizardColumnRole => 'Rol';

  @override
  String get wizardColumnClass => 'Clase';

  @override
  String get wizardColumnTeam => 'Equipo';

  @override
  String get wizardColumnPilotNo => 'N.º de piloto';

  @override
  String get wizardColumnModels => 'Modelos';

  @override
  String get wizardColumnRequired => 'obligatorio';

  @override
  String get wizardColumnOptional => 'opcional';

  @override
  String get wizardColumnProvisional => 'provisional';

  @override
  String get wizardAddParticipant => 'Agregar participante';

  @override
  String get wizardAddParticipantTitle => 'Agregar participante';

  @override
  String wizardAlreadyInContest(String name) {
    return '$name ya está en el concurso.';
  }

  @override
  String wizardAddedAsPilot(String name) {
    return '$name se ha añadido como piloto.';
  }

  @override
  String wizardAddedAsPilotShort(String name) {
    return '$name añadido como piloto.';
  }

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
  String get wizardMinPilotsBanner => 'Añada al menos 2 pilotos de puntuación';

  @override
  String get wizardMinPilotsBannerBody =>
      'Un concurso requiere 2 o más pilotos puntuables. Los roles no voladores no cuentan.';

  @override
  String wizardFewPilotsBanner(int count) {
    return 'Solo $count pilotos con puntuación';
  }

  @override
  String get wizardFewPilotsBannerBody =>
      'Puedes continuar. Con menos de 3 pilotos, usa 1 grupo por ronda.';

  @override
  String wizardPeopleCount(int count) {
    return '$count personas';
  }

  @override
  String wizardScoringPilotsCount(int count) {
    return '$count pilotos de puntuación';
  }

  @override
  String wizardNonFlyingCount(int count) {
    return '$count no voladores';
  }

  @override
  String wizardPilotsCount(int count) {
    return '$count pilotos';
  }

  @override
  String wizardNeedsFixingFilter(int count) {
    return 'Necesita corrección ($count)';
  }

  @override
  String wizardTeamSet(int count) {
    return 'Equipo configurado para $count participantes.';
  }

  @override
  String wizardClassSet(String value, int count) {
    return 'Clase establecida como $value para $count participantes.';
  }

  @override
  String wizardRoleSet(String value, int count) {
    return 'Rol configurado como $value para $count participantes.';
  }

  @override
  String wizardShowingMatching(int shown, int total, String query) {
    return 'Mostrando $shown de $total que coinciden con “$query”';
  }

  @override
  String wizardNoMatch(String query) {
    return 'Nadie en este concurso coincide con “$query”.';
  }

  @override
  String get wizardContestParticipantsLabel => 'Participantes del concurso';

  @override
  String get wizardKeyboardHelp =>
      'Tab se mueve entre celdas · Enter confirma y se mueve hacia abajo · Espacio selecciona una fila · Esc cierra un menú';

  @override
  String get wizardNoParticipants => 'Aún no hay participantes';

  @override
  String get wizardNoParticipantsBody =>
      'Busca personas por nombre o correo electrónico arriba, o añade a alguien nuevo. El concurso necesita al menos 2 pilotos de puntuación.';

  @override
  String get wizardVisibility => 'Visibilidad';

  @override
  String get wizardDroppedRoundsNeedFixing =>
      'Las rondas omitidas necesitan corrección';

  @override
  String get wizardLanes => 'Carriles';

  @override
  String get wizardNoLaneAssignment => 'Sin asignación de carril';

  @override
  String get wizardAllowed => 'Permitido';

  @override
  String get wizardAvoided => 'Evitado';

  @override
  String get wizardRoundsGroups => 'Rondas y grupos';

  @override
  String get wizardRounds => 'Rondas';

  @override
  String get wizardGroupSettingsBlocked =>
      'La configuración del grupo está bloqueada';

  @override
  String get wizardPilotsPerGroup => 'Pilotos por grupo';

  @override
  String get wizardDetails => 'Detalles';

  @override
  String get wizardName => 'Nombre';

  @override
  String get wizardDates => 'Fechas';

  @override
  String get wizardVenueHost => 'Lugar / anfitrión';

  @override
  String get wizardLocation => 'Ubicación';

  @override
  String get wizardCopySourceSection => 'Origen de copia';

  @override
  String get wizardNotCopying => 'No se está copiando';

  @override
  String get wizardDisciplineSection => 'Disciplina';

  @override
  String get wizardTask => 'Tarea';

  @override
  String get wizardLanding => 'Landing';

  @override
  String get wizardParticipantsSection => 'Participantes';

  @override
  String get wizardPeople => 'Personas';

  @override
  String get wizardScoringPilots => 'Pilotos de puntuación';

  @override
  String get wizardNonFlying => 'No volador';

  @override
  String get wizardPilots => 'Pilotos';

  @override
  String get wizardNeedsAtLeast2 =>
      'Se necesitan al menos 2 pilotos de puntuación';

  @override
  String get wizardEnabledOptions => 'Opciones habilitadas';

  @override
  String get wizardOn => 'Activado';

  @override
  String get wizardOff => 'Desactivado';

  @override
  String get wizardTeamsClasses => 'Equipos y clases';

  @override
  String get wizardTeams => 'Equipos';

  @override
  String get wizardNoneAssigned => 'Ninguno asignado aún';

  @override
  String get wizardClasses => 'Clases';

  @override
  String get wizardModels => 'Modelos';

  @override
  String wizardModelsEntered(int count) {
    return '$count ingresado; los pilotos sin uno están bien';
  }

  @override
  String wizardModelsEnteredSimple(int count) {
    return '$count ingresados';
  }

  @override
  String get wizardAfterCreate => 'Después de crear';

  @override
  String get wizardAfterCreateConfig =>
      'Se abre la página de configuración del concurso.';

  @override
  String get wizardAfterCreatePrivate =>
      'Permanece sin publicar y privado hasta que lo publiques.';

  @override
  String get wizardAfterCreateMatrix =>
      'No se ha dibujado una matriz de vuelo. El dibujo puede crearse desde la siguiente pantalla.';

  @override
  String wizardAfterCreateReview(String discipline) {
    return 'Revisa las anulaciones de la disciplina $discipline y los ajustes restantes allí.';
  }

  @override
  String get wizardEdit => 'Editar';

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
  String wizardNeedsFixing(int count) {
    return 'Necesita reparación ($count)';
  }

  @override
  String wizardShowing(int shown, int total, String query) {
    return 'Mostrando $shown de $total que coinciden con “$query”';
  }

  @override
  String get wizardParticipantsLabel => 'Participantes del concurso';

  @override
  String get wizardNoParticipantsHelp =>
      'Busca personas por nombre o correo electrónico arriba, o añade a alguien nuevo. El concurso necesita al menos 2 pilotos de puntuación.';

  @override
  String get wizardStepListLabel => 'Pasos del asistente';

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
  String get wizardBulkEditLabel =>
      'Editar en lote a los participantes seleccionados';

  @override
  String get wizardBulkSetTeam => 'Establecer equipo';

  @override
  String wizardBulkSetTeamTitle(int count) {
    return 'Establecer equipo para $count';
  }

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
  String get wizardBulkRemove => 'Eliminar';

  @override
  String get wizardBulkClear => 'Borrar selección';

  @override
  String get wizardStepComplete => 'Completado';

  @override
  String get wizardStepCurrent => 'Paso actual';

  @override
  String get wizardStepCurrentNeedsAttention => 'Actual · requiere atención';

  @override
  String get wizardStepNeedsAttention => 'Requiere atención';

  @override
  String get wizardStepVisited => 'Visitado';

  @override
  String get wizardStepNotStarted => 'No iniciado';

  @override
  String get wizardDraftExplanation =>
      'Un borrador a la vez. Se guarda en este dispositivo y no se incluye en las listas de concursos.';

  @override
  String wizardDraftSavedAt(String time) {
    return 'Borrador guardado $time';
  }

  @override
  String wizardDraftSavedDot(String time) {
    return 'Borrador guardado · $time';
  }

  @override
  String get wizardStartDateHelp => 'Fecha de inicio';

  @override
  String get wizardEndDateHelp => 'Fecha de finalización';

  @override
  String wizardTeamCount(String count) {
    return '$count de cuenta para el puntaje del equipo';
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
  String get rolesTitle => 'Roles';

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
  String get rolesSystemRole => 'Rol del sistema';

  @override
  String get rolesYourRole => 'Tu rol';

  @override
  String get rolesNew => 'Nuevo rol';

  @override
  String get rolesCreate => 'Crear';

  @override
  String get rolesRename => 'Renombrar rol';

  @override
  String get rolesRenameButton => 'Renombrar';

  @override
  String get rolesDeleteTitle => '¿Eliminar rol?';

  @override
  String rolesDeleteBody(String name) {
    return '$name se eliminará de tus roles. Los concursos no se verán afectados.';
  }

  @override
  String get rolesDelete => 'Eliminar';

  @override
  String get rolesLoadFailed => 'No se pudieron cargar los roles.';

  @override
  String get rolesLoading => 'Cargando roles';

  @override
  String get rolesNameLabel => 'Nombre del rol';

  @override
  String get rolesNameError => 'Introduzca un nombre para el rol.';

  @override
  String get rolesBackToRoles => 'Volver a los roles';

  @override
  String rolesDeleteTooltip(String name) {
    return 'Eliminar $name';
  }

  @override
  String get rolesInUseTooltip => 'En uso, no se puede eliminar';

  @override
  String get rolesType => 'Tipo';

  @override
  String get rolesPilot => 'Piloto';

  @override
  String get rolesNonFlier => 'No volador';

  @override
  String get rolesOwner => 'Propietario';

  @override
  String get rolesOwnerSystem => 'Sistema';

  @override
  String get rolesOwnerYou => 'Tú';

  @override
  String get rolesScores => 'Puntuaciones';

  @override
  String get rolesReceivesScores => 'Recibe puntuaciones';

  @override
  String get rolesNoScores => 'Sin puntuaciones';

  @override
  String get rolesPilotExplanation =>
      'El rol de Piloto es fijo. Cada participante comienza como piloto, y solo los pilotos vuelan y reciben puntuaciones, por lo que no se puede renombrar ni eliminar.';

  @override
  String get rolesSystemExplanation =>
      'Este es un rol del sistema compartido por todos los directores, por lo que no se puede renombrar ni eliminar.';

  @override
  String get rolesInUseExplanation =>
      'No se puede eliminar un rol que tienen los participantes. Primero, cambia a esos participantes a otro rol.';

  @override
  String get rolesUsageTitle => 'Dónde se utiliza';

  @override
  String rolesUsageLoadFailed(String error) {
    return 'No se pudo cargar el uso. $error';
  }

  @override
  String get rolesUsageEmpty => 'Aún no hay ningún concurso que use este rol.';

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
  String get landingsTitle => 'Aterrizajes';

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
  String get landingsSystem => 'Sistema';

  @override
  String get landingsYours => 'Tuyo';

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
  String get landingsUnitMeters => 'Metros';

  @override
  String get landingsUnitFeet => 'Pies';

  @override
  String get landingsUnitPoints => 'Puntos';

  @override
  String get landingsLockedSystem =>
      'Las tablas del sistema son de solo lectura y no se pueden eliminar.';

  @override
  String get landingsLockedInUse =>
      'Bloqueado: un concurso utiliza esta tabla, por lo que no se puede eliminar.';

  @override
  String landingsLockedNote(String reason) {
    return '$reason Una tabla nunca cambia; crea una copia para hacer otra diferente.';
  }

  @override
  String get landingsBackToLandings => 'Volver a aterrizajes';

  @override
  String get landingsCreateCopy => 'Crear copia';

  @override
  String landingsDeleteTooltip(String name) {
    return 'Eliminar $name';
  }

  @override
  String get landingsLabelHeading => 'Etiqueta';

  @override
  String get landingsPointsHeading => 'Puntos';

  @override
  String get landingsDeleteConfirmTitle => '¿Eliminar la tabla de aterrizaje?';

  @override
  String landingsDeleteConfirmContent(String name) {
    return '$name se eliminará.';
  }

  @override
  String get landingsDeleteCancel => 'Cancelar';

  @override
  String get landingsDeleteConfirm => 'Eliminar';

  @override
  String get landingsLoadFailed =>
      'No se pudieron cargar las tablas de aterrizaje.';

  @override
  String get landingsLoading => 'Cargando tablas de aterrizaje';

  @override
  String get landingsEmpty => 'Aún no hay tablas de aterrizaje.';

  @override
  String get landingEditorName => 'Nombre';

  @override
  String get landingEditorUnitLabel => 'Qué significan las claves';

  @override
  String get landingEditorEntries => 'Entradas';

  @override
  String get landingEditorAddEntry => 'Agregar entrada';

  @override
  String get landingEditorSave => 'Guardar';

  @override
  String get landingEditorCancel => 'Cancelar';

  @override
  String get landingEditorEntryLabel => 'Etiqueta';

  @override
  String get landingEditorEntryPoints => 'Puntos';

  @override
  String landingEditorRemoveEntry(int n) {
    return 'Eliminar entrada $n';
  }

  @override
  String get landingOpenExternalTitle => 'Abriendo sitio externo';

  @override
  String get landingOpenExternalCancel => 'Cancelar';

  @override
  String get landingOpenExternalOpen => 'Abrir';

  @override
  String landingOpenExternalFailed(String label) {
    return 'No se pudo abrir \"$label\".';
  }

  @override
  String get landingSignIn => 'Iniciar sesión';

  @override
  String get landingCreateAccount => 'Crear cuenta';

  @override
  String get landingCheckingSignIn => 'Comprobando inicio de sesión…';

  @override
  String get landingRetry => 'Reintentar';

  @override
  String get landingContinue => 'Continuar';

  @override
  String get landingSignOut => 'Cerrar sesión';

  @override
  String get landingContinueOffline => 'Continuar sin conexión';

  @override
  String get landingHelp => 'Ayuda';

  @override
  String get landingPublicSite => 'Sitio público del concurso';

  @override
  String landingOpenExternalContent(String label) {
    return 'Está a punto de salir de Soar Score y abrir \"$label\" en una nueva pestaña del navegador. El trabajo local no guardado no se verá afectado.';
  }

  @override
  String get landingSignInUnavailable => 'Inicio de sesión no disponible';

  @override
  String landingSignInUnavailableDetail(String error) {
    return 'El proveedor de identidad no está disponible actualmente: $error.';
  }

  @override
  String landingSignedInAs(String name) {
    return 'Sesión iniciada como $name';
  }

  @override
  String get landingTagline =>
      'Gestiona y puntúa concursos de planeadores a motor.';

  @override
  String get landingOfflineNote =>
      'Los concursos sin conexión permanecen en este dispositivo a menos que los publiques o inicies sesión para habilitar la sincronización.';

  @override
  String get participantsTitle => 'Participantes';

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
  String get participantsSearchHint =>
      'Buscar por nombre, correo electrónico, número de FAI o identificación nacional';

  @override
  String get participantsNoMatch => 'No hay participantes que coincidan.';

  @override
  String get participantsLoadFailed =>
      'No se pudieron cargar los participantes.';

  @override
  String get participantsLoading => 'Cargando participantes';

  @override
  String get participantsEmpty => 'Aún no hay participantes.';

  @override
  String get participantsDeleteTitle => '¿Eliminar participante?';

  @override
  String participantsDeleteContent(String name) {
    return '$name se eliminará de tu lista de participantes.';
  }

  @override
  String get participantsDeleteCancel => 'Cancelar';

  @override
  String get participantsDeleteConfirm => 'Eliminar';

  @override
  String get participantsBackToParticipants => 'Volver a los participantes';

  @override
  String get participantsEdit => 'Editar';

  @override
  String participantsDeleteTooltip(String name) {
    return 'Eliminar $name';
  }

  @override
  String get participantsSectionIdentification => 'Identificación';

  @override
  String get participantsFaiNumber => 'Número de FAI';

  @override
  String get participantsNationalOrgId => 'ID de la organización nacional';

  @override
  String get participantsClub => 'Club';

  @override
  String get participantsSectionLocation => 'Ubicación';

  @override
  String get participantsCity => 'Ciudad';

  @override
  String get participantsState => 'Estado/provincia';

  @override
  String get participantsCountry => 'País';

  @override
  String get participantsSectionContact => 'Contacto';

  @override
  String get participantsEmailPrivate =>
      'Correo electrónico (privado, solo para coincidencias)';

  @override
  String get syncWindowsOnly =>
      'La sincronización solo se usa en la aplicación de Windows.';

  @override
  String get syncTitle => 'Sincronizar';

  @override
  String get syncChecking => 'Comprobando…';

  @override
  String get syncLocalOnlyText =>
      'Este concurso es solo local. No tiene copia de seguridad remota y no se sincroniza hasta que se vincule a una cuenta.';

  @override
  String get syncUnrecoverableWarning =>
      'Los cambios realizados después de la última sincronización exitosa no se pueden recuperar si se pierde esta instalación.';

  @override
  String get syncLastSynced => 'Última sincronización';

  @override
  String get syncNotSyncedYet => 'Aún no sincronizado';

  @override
  String get syncWaitingToSend => 'Esperando para enviarse';

  @override
  String get syncRefusedByService => 'Rechazado por el servicio';

  @override
  String get syncConflictsToDecide => 'Conflictos por resolver';

  @override
  String get syncNow => 'Sincronizar ahora';

  @override
  String get syncSyncing => 'Sincronizando…';

  @override
  String get syncConflictsLoading => 'Cargando…';

  @override
  String get syncConflictsNone => 'Ninguno. Nada está esperando tu decisión.';

  @override
  String get syncReview => 'Revisar';

  @override
  String get syncRefusedTitle => 'Cambios que el servicio rechazó';

  @override
  String get syncRefusedLoading => 'Cargando…';

  @override
  String get syncRefusedNone =>
      'Ninguno. El servicio aceptó todos los cambios a los que ha respondido.';

  @override
  String get syncDecisionSaved => 'Decisión guardada.';

  @override
  String syncDecisionFailed(String problem) {
    return 'Decisión enviada. La sincronización posterior falló ($problem), por lo que esta pantalla se actualizará tras la próxima sincronización exitosa.';
  }

  @override
  String get syncDecideLater => 'Decidir más tarde';

  @override
  String get syncBack => 'Atrás';

  @override
  String get syncKeepEdited => 'Mantener valor editado';

  @override
  String get syncEdit => 'Editar';

  @override
  String get syncUseCompeting => 'Usar cambio en conflicto';

  @override
  String get syncKeepAccepted => 'Mantener valor aceptado';

  @override
  String syncResolveTitle(String entityType) {
    return 'Resolver el conflicto de $entityType';
  }

  @override
  String contestParticipantsAddTitle(String name) {
    return '¿Agregar $name?';
  }

  @override
  String get contestParticipantsAddAfterDrawTitle =>
      '¿Añadir después del sorteo?';

  @override
  String contestParticipantsAddBodyLate(String name) {
    return 'El sorteo ya se ha realizado. $name será añadido al concurso. Colócalo en un grupo desde la página de la Matriz. También es posible realizar un nuevo sorteo.';
  }

  @override
  String contestParticipantsAddBody(String name, String asRole) {
    return '$name se añadirá al concurso$asRole.';
  }

  @override
  String get contestParticipantsAddRoleLabel => 'Rol';

  @override
  String get contestParticipantsAddConfirm => 'Añadir participante';

  @override
  String contestParticipantsRedrawTitle(String name) {
    return '¿Redibujar la matriz con $name?';
  }

  @override
  String contestParticipantsRedrawBody(String name) {
    return 'No se han introducido puntuaciones, por lo que la matriz puede volver a generarse para incluir a $name de forma equitativa. O bien mantener la matriz tal como está: en ese caso, $name se añadirá al último grupo de cada ronda, respetando los tamaños de grupo del concurso y la protección de equipos.';
  }

  @override
  String get contestParticipantsRedrawKeep => 'Conservar la matriz';

  @override
  String get contestParticipantsRedrawDo => 'Reintentar';

  @override
  String contestParticipantsChangeRoleTitle(String name, String roleName) {
    return '¿Cambiar $name a $roleName?';
  }

  @override
  String contestParticipantsChangeRoleBody(
    String roleName,
    String name,
    String verb,
    String classCleared,
  ) {
    return '$roleName es un rol no volador, por lo que $name no $verb filas de puntuación$classCleared.';
  }

  @override
  String get contestParticipantsChangeRoleDrawNote =>
      'Sus lugares en el sorteo se eliminarán al guardar, y será necesario repetir el sorteo.';

  @override
  String get contestParticipantsChangeRoleUndoNote =>
      'Aún puedes deshacer esto antes de guardar.';

  @override
  String get contestParticipantsChangeRoleConfirm => 'Cambiar rol';

  @override
  String contestParticipantsRemoveTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '1 persona',
    );
    return '¿Quitar $_temp0 de este concurso?';
  }

  @override
  String contestParticipantsRemoveBody(String contestName) {
    return 'Esto los elimina solo de $contestName. Sus perfiles guardados se mantienen y puedes volver a añadirlos más tarde.';
  }

  @override
  String contestParticipantsRemoveInDraw(String names, String verb) {
    return '$names $verb en el sorteo. Sus lugares también se eliminarán y será necesario repetir el sorteo.';
  }

  @override
  String contestParticipantsRemoveButton(int count) {
    return 'Eliminar $count';
  }

  @override
  String get contestParticipantsSaveDiscard => 'Descartar cambios';

  @override
  String get contestParticipantsChangeInConfiguration =>
      'Cambio en la configuración.';

  @override
  String contestParticipantsMissingClass(String name) {
    return '$name: introduce una clase';
  }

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
  String get contestParticipantsRowsLocked =>
      'Las filas están bloqueadas hasta que finalice.';

  @override
  String get contestParticipantsStaleTitle =>
      'Alguien modificó a este participante. Actualiza para continuar.';

  @override
  String get contestParticipantsRefresh => 'Actualizar';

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
  String get contestParticipantsShowRow => 'Mostrar fila';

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
  String get contestParticipantsEachSaves =>
      'Cada participante guarda por su cuenta.';

  @override
  String get contestParticipantsNoChanges => 'No hay cambios que guardar.';

  @override
  String get contestParticipantsSaveChanges => 'Guardar cambios';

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
  String contestParticipantsCountNonFlying(int count) {
    return ', $count no voladores';
  }

  @override
  String get contestParticipantsOptionsNone =>
      'No hay opciones de participantes activadas.';

  @override
  String contestParticipantsOptionsOn(String options, String verb) {
    return '$options $verb activadas.';
  }

  @override
  String get contestParticipantsOptionTeams => 'equipos';

  @override
  String get contestParticipantsOptionClasses => 'clases';

  @override
  String get contestParticipantsOptionRoles => 'roles';

  @override
  String get contestParticipantsOptionPilotNumbers => 'números de piloto';

  @override
  String get contestParticipantsOptionPilotModels => 'modelos piloto';

  @override
  String get contestParticipantsReadOnlyText =>
      'Este concurso está completado. No se pueden cambiar los participantes.';

  @override
  String get contestParticipantsLockedTitle =>
      'La administración está bloqueada. Desbloquéala para realizar cambios.';

  @override
  String get contestParticipantsLockedText =>
      'El rol, la clase y el equipo alimentan la matriz, por lo que están desactivados mientras estén bloqueados. Añadir y eliminar personas también está desactivado.';

  @override
  String get contestParticipantsUnlock => 'Desbloquear';

  @override
  String get contestParticipantsMinPilots =>
      'Añada al menos 2 pilotos de puntuación antes del sorteo.';

  @override
  String get contestParticipantsFewPilots =>
      'Con menos de 3 pilotos, usa 1 grupo por ronda.';

  @override
  String contestParticipantsAddFailedTitle(String name) {
    return 'No se pudo agregar $name';
  }

  @override
  String contestParticipantsAddFailedRoom(String failure) {
    return '$failure No se añadió nada. Vuelve a añadirlos una vez que se cambien los grupos.';
  }

  @override
  String contestParticipantsAddFailedRetry(String failure) {
    return '$failure No se añadió nada. Si lo intentas de nuevo, no se añadirán dos veces.';
  }

  @override
  String get contestParticipantsOpenMatrix => 'Abrir Matrix';

  @override
  String get contestParticipantsTryAgain => 'Reintentar';

  @override
  String contestParticipantsPartialRemoved(int removed, int total) {
    return '$removed de $total eliminados';
  }

  @override
  String get contestParticipantsNotRemoved => 'No eliminado';

  @override
  String contestParticipantsRemovedFrom(String names, String verb) {
    return '$names $verb eliminados de este concurso.';
  }

  @override
  String contestParticipantsRefused(String name, String reason) {
    return '$name no fue: $reason';
  }

  @override
  String get contestParticipantsRetireNote =>
      'Para sacar a un piloto con puntuaciones de los resultados, retíralo en Puntuación.';

  @override
  String get contestParticipantsOpenScoring => 'Puntuación abierta';

  @override
  String get contestParticipantsDismiss => 'Descartar';

  @override
  String get contestParticipantsRedoDrawTitle => 'El sorteo debe repetirse';

  @override
  String contestParticipantsRedoDrawText(
    String names,
    String wasWere,
    String hasHave,
  ) {
    return '$names $wasWere en el sorteo y $hasHave sin puntuaciones, por lo que sus lugares fueron eliminados de él. Los grupos no están equilibrados para los pilotos que quedan hasta que la matriz se vuelva a sortear.';
  }

  @override
  String get contestParticipantsRedoDraw => 'Repetir el sorteo';

  @override
  String get contestParticipantsRecalculatedTitle =>
      'Los resultados se recalculan';

  @override
  String contestParticipantsRecalculatedText(String names) {
    return '$names cambió. Todos los resultados se recalcularán.';
  }

  @override
  String contestParticipantsPlacedEverywhere(String name) {
    return '$name está en cada ronda';
  }

  @override
  String contestParticipantsNotPlacedEverywhere(String name) {
    return '$name no está en todas las rondas';
  }

  @override
  String contestParticipantsPlacedInRounds(
    String name,
    int count,
    String roundWord,
  ) {
    return '$name se añadió al último grupo que podía aceptarlos en $count $roundWord.';
  }

  @override
  String contestParticipantsZeroedRounds(
    String rounds,
    String wasWere,
    String where,
  ) {
    return '$rounds $wasWere ya puntuadas, por lo que obtuvieron un cero $where. Corrige las puntuaciones en Puntuación si es necesario.';
  }

  @override
  String contestParticipantsRoundReason(int round, String reason) {
    return 'Ronda $round: $reason.';
  }

  @override
  String get contestParticipantsPlaceFromMatrix =>
      'Colóquelos en esas rondas desde la página de la matriz.';

  @override
  String contestParticipantsUnplacedTitle(String names, String isnt) {
    return '$names $isnt colocados todavía';
  }

  @override
  String get contestParticipantsUnplacedText =>
      'Colóquelos en el último grupo de cada ronda o colóquelos desde la página de la matriz. También es posible un sorteo.';

  @override
  String get contestParticipantsPlaceAllRounds =>
      'Posición en todas las rondas';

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
  String get contestParticipantsMissingClassText =>
      'Los resultados se agrupan por clase. Esto no impide que guardes, dibujes o puntúes.';

  @override
  String get participantsEmptyTitle => 'Aún no hay participantes';

  @override
  String get participantsEmptyText =>
      'Agrega personas que hayas guardado antes o crea una nueva.';

  @override
  String get configSaveTitle => '¿Guardar la configuración?';

  @override
  String get configSaveMatrixHead => 'La matriz dibujada queda desactualizada';

  @override
  String configSaveMatrixText(String names, String revision) {
    return '$names cambiado. La matriz dibujada $revision ya no coincide; redibuje las rondas sin puntuar en la página Matriz.';
  }

  @override
  String configSaveMatrixRevision(int revision) {
    return ' (revisión $revision)';
  }

  @override
  String configSaveOtherText(String names) {
    return 'También se guardará, sin efecto en la matriz ni en los resultados: $names.';
  }

  @override
  String get configSaveConfirm => 'Guardar configuración';

  @override
  String get configBarSaving => 'Guardando configuración…';

  @override
  String get configBarSavingLocked =>
      'La página está bloqueada hasta que se complete el guardado.';

  @override
  String get configBarSaveFailed => 'No se pudo guardar la configuración';

  @override
  String configBarSaveFailedSub(String error) {
    return '$error Se conserva cada valor que ingresaste.';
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
  String get configBarMatrixChip =>
      'Hace que la matriz dibujada quede desactualizada';

  @override
  String get configBarRecalcChip => 'Recalcula todos los resultados';

  @override
  String get configBarNoEffectChip =>
      'Sin efecto en la matriz o los resultados';

  @override
  String configBarFixErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errores',
      one: '1 error',
    );
    return 'Corrige $_temp0 para guardar';
  }

  @override
  String get configBarUnsavedLabel => 'Cambios sin guardar';

  @override
  String get configBarSavingProgress => 'Guardando configuración';

  @override
  String get configBarSaveShort => 'Guardando…';

  @override
  String get configBarRetry => 'Reintentar';

  @override
  String configBarSettingsNeedFixing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count configuraciones necesitan',
      one: '1 configuración necesita',
    );
    return '$_temp0 correcciones antes de que puedas guardar';
  }

  @override
  String configBarErrorItem(String label, String value) {
    return '$label: $value';
  }

  @override
  String get landingPickerTitle => 'Elegir una tabla de aterrizaje';

  @override
  String get landingPickerNote =>
      'Cualquier tabla sirve para cualquier disciplina. Comprueba que la unidad coincide con cómo miden tus puntuadores.';

  @override
  String get landingPickerCreateTable => 'Crear una tabla en Landings';

  @override
  String get landingPickerUse => 'Usar esta tabla';

  @override
  String get landingPickerProfileDefault => 'Perfil predeterminado';

  @override
  String get landingPickerCurrent => 'Actual';

  @override
  String get landingPickerPreview => 'Vista previa';

  @override
  String get configChipUnsaved => 'Sin guardar';

  @override
  String get configChipHouseRule => 'Regla de la casa';

  @override
  String get configChipError => 'Error';

  @override
  String get configSummaryOnly => 'Solo resumen';

  @override
  String configDefaultMatches(String label) {
    return 'Todas las opciones coinciden con $label';
  }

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
  String get configStateScoringOpenDetail =>
      'Los participantes pueden enviar puntuaciones.';

  @override
  String get configStateScoringClosedDetail =>
      'Los participantes no pueden enviar puntuaciones.';

  @override
  String get configStateAdminLockedDetail =>
      'La configuración, los participantes y la matriz son de solo lectura.';

  @override
  String get configStateAdminUnlockedDetail =>
      'El concurso puede administrarse.';

  @override
  String get configChangeInWorkspace => 'Cambiar en el espacio de trabajo';

  @override
  String get configParticipantsScoringPilots => 'Pilotos de puntuación';

  @override
  String get configParticipantsOther => 'Otros participantes';

  @override
  String get configParticipantsTeams => 'Equipos';

  @override
  String configParticipantsMinPilotsNote(int count) {
    return 'Una matriz necesita al menos 2 pilotos de puntuación. Este concurso tiene $count.';
  }

  @override
  String get configOpenParticipants => 'Participantes abiertos';

  @override
  String get configParticipantsEditedThere =>
      'Los participantes se editan allí.';

  @override
  String get configMatrixReadiness => 'Listo para la matriz';

  @override
  String get configGoToMatrix => 'Ir a la matriz';

  @override
  String get configLandingNoTable =>
      'No se ha seleccionado ninguna tabla de aterrizaje. Los evaluadores no pueden registrar bonificaciones de aterrizaje hasta que se configure una.';

  @override
  String get configLandingChoose => 'Elegir tabla';

  @override
  String get configLandingChange => 'Cambiar tabla';

  @override
  String get configLandingHideEntries => 'Ocultar entradas';

  @override
  String get configLandingShowEntries => 'Mostrar entradas';

  @override
  String get configOpenLandings => 'Abrir aterrizajes';

  @override
  String configLandingNotDefault(
    String defaultLabel,
    String name,
    String unit,
  ) {
    return 'No es $defaultLabel ($name). No pasa nada; cualquier tabla sirve para cualquier disciplina. La unidad es $unit.';
  }

  @override
  String configLandingSaved(String name) {
    return 'Guardado: $name';
  }

  @override
  String get configLandingNone => 'Ninguno';

  @override
  String get configLandingOutdatesMatrix =>
      'Guardar hace que la matriz dibujada quede desactualizada.';

  @override
  String get configLandingUnit => 'Unidad';

  @override
  String get configLandingEntries => 'Entradas';

  @override
  String get configLandingPointsRange => 'Rango de puntos';

  @override
  String get commonUndo => 'Deshacer';

  @override
  String get configNoteTeamProtectionSeeded =>
      'No disponible con Seeded Man on Man. Los grupos sembrados se forman por puntuación, por lo que los compañeros de equipo pueden tener que volar juntos.';

  @override
  String get configNoteUseManOnMan => 'Usar hombre contra hombre en su lugar';

  @override
  String configNoteHouseRule(String label, String official, String seconds) {
    return '$label: $official$seconds.';
  }

  @override
  String configNoteResetTo(String label) {
    return 'Restablecer a $label';
  }

  @override
  String configNoteDuration(String display, int seconds) {
    return 'Introducido como minutos:segundos. $display = $seconds s.';
  }

  @override
  String get configNoteTeamProtectionSize =>
      'Los grupos por ronda, configurados en la página de Matriz, deben ser al menos del tamaño del equipo más grande.';

  @override
  String get configNoteNumbersFixed =>
      'Los números asignados en el sorteo no cambian.';

  @override
  String get configNoteDropsChecked =>
      'Verificado contra las rondas extraídas en la página de la Matriz.';

  @override
  String configNoteCleared(String label, String saved) {
    return '$label ($saved) está oculto y se borrará al guardar.';
  }

  @override
  String configNoteSaved(String value) {
    return 'Guardado: $value';
  }

  @override
  String get configNoteRecalculates =>
      'Al guardar se recalculan todos los resultados.';

  @override
  String configNoteExample(String result, String mode) {
    return 'Ejemplo: 987.654 → $result $mode';
  }

  @override
  String get configNoteTruncated => '(truncado)';

  @override
  String get configNoteRounded => '(redondeado)';

  @override
  String get configNoteNoDrops => 'No se descartan rondas.';

  @override
  String configNoteDropOne(String round1) {
    return 'Descartar la peor ronda después de la ronda $round1.';
  }

  @override
  String configNoteDropTwo(String round1, String round2) {
    return 'Descarta la peor ronda después de la ronda $round1 y una segunda después de la ronda $round2.';
  }

  @override
  String get configNoteMotorRestart =>
      'Una ronda con reinicio del motor no se puede descartar (Modo de reinicio del motor: permitido, no se descarta).';

  @override
  String get configBlockedTeamProtection =>
      'No disponible mientras la protección del equipo esté activada. Los grupos sembrados se forman según la puntuación, por lo que los compañeros de equipo pueden tener que volar juntos.';

  @override
  String get configFixTurnOffTeamProtection =>
      'Desactivar la protección del equipo';

  @override
  String contestParticipantsRound(String number) {
    return 'Ronda $number';
  }

  @override
  String contestParticipantsRounds(String numbers) {
    return 'Rondas $numbers';
  }

  @override
  String get contestParticipantsSavingShort => 'Guardando…';

  @override
  String get contestParticipantsSavingProgress => 'Guardando participantes';

  @override
  String contestParticipantsSavedSummary(int saved, int failed) {
    return '$saved guardado(s). $failed no guardado(s). Se conservan los valores introducidos.';
  }

  @override
  String get commonOk => 'Aceptar';

  @override
  String get configKeepEditing => 'Seguir editando';

  @override
  String get configDiscardAndLeave => 'Descartar y salir';

  @override
  String get configCloseAndDiscard => 'Close and discard';

  @override
  String get configLeaveTitle => '¿Salir sin guardar?';

  @override
  String configLeaveBody(
    int count,
    String changes,
    String sections,
    String action,
  ) {
    return 'Tienes $count $changes sin guardar en $sections. $action los descarta.';
  }

  @override
  String get configChangesDiscarded => 'Cambios descartados.';

  @override
  String get configActionClosing => 'Cerrando la aplicación';

  @override
  String get configActionLeaving => 'Salir';

  @override
  String configSavedRevision(int revision, String warning) {
    return 'Configuración guardada como revisión $revision.$warning';
  }

  @override
  String get configDetailsSaved => 'Detalles del concurso guardados.';

  @override
  String get configUpdatedTitle => 'Configuración actualizada';

  @override
  String get configUpdatedText =>
      'Este concurso se modificó desde otro dispositivo. Esta página ahora muestra la última versión. Tus cambios sin guardar se conservan.';

  @override
  String configUpdatedRevision(int revision) {
    return 'La revisión $revision se guardó desde otro dispositivo. Esta página ahora muestra la última versión. Sus cambios sin guardar se conservan; revíselos antes de guardar de nuevo.';
  }

  @override
  String get configLoadFailed => 'No se pudo cargar la configuración.';

  @override
  String get configLoading => 'Cargando la configuración';

  @override
  String get configAdminLockedTitle => 'La administración está bloqueada';

  @override
  String get configAdminLockedBody =>
      'La configuración es de solo lectura mientras la administración está bloqueada. Desbloquéala desde el espacio de trabajo.';

  @override
  String get configGoToWorkspace => 'Ir al espacio de trabajo';

  @override
  String get configCompletedTitle => 'Concurso completado';

  @override
  String get configCompletedBody =>
      'La configuración es de solo lectura. Solo quedan las correcciones de puntuación, y estas se realizan en la página de Puntuación.';

  @override
  String get configNotSavedTitle => 'Configuración no guardada aún';

  @override
  String get configNotSavedBody =>
      'Este concurso no tiene una configuración guardada y su disciplina no se puede elegir en esta página. Vuelve a crear el concurso con el asistente de nuevo concurso para configurarla.';

  @override
  String get configScoringStartedTitle => 'La puntuación ha comenzado';

  @override
  String get configScoringStartedBody =>
      'Los ajustes estructurales, las opciones de disciplina y la tabla de aterrizaje están fijos. Los ajustes de puntuación aún pueden cambiar; al guardarlos se recalculan todos los resultados.';

  @override
  String get configFixedChip => 'Fijo';

  @override
  String configFixedChipSemantics(String reason) {
    return 'Fijo: $reason';
  }

  @override
  String get configLandingKeyHeaderMeters => 'Distancia (m)';

  @override
  String get configLandingKeyHeaderFeet => 'Distancia (pies)';

  @override
  String get configLandingKeyHeaderPoints => 'Clave de aterrizaje';

  @override
  String get configLandingNoEntries => 'Sin entradas';

  @override
  String configLandingPointsRangeValue(int low, int high) {
    return '$low–$high puntos';
  }

  @override
  String configLandingEntriesCount(int count) {
    return '$count entradas';
  }

  @override
  String configLandingEntriesLabel(String name) {
    return '$name entradas';
  }

  @override
  String get cardsPilotsHeading => 'Pilotos';

  @override
  String cardsPilotCount(int count, int total) {
    return '$count de $total seleccionados';
  }

  @override
  String get cardsSearchPilots => 'Buscar pilotos';

  @override
  String cardsSelectShown(int count) {
    return 'Seleccionar $count mostrados';
  }

  @override
  String get cardsSelectAll => 'Seleccionar todo';

  @override
  String get cardsClearShown => 'Borrar mostrados';

  @override
  String get cardsSelectNone => 'Seleccionar ninguno';

  @override
  String get cardsAddTeamHint =>
      'Añade los pilotos de un equipo a la selección';

  @override
  String get cardsAddTeam => 'Añadir un equipo';

  @override
  String get cardsPilotList => 'Lista de pilotos';

  @override
  String get cardsNoPilotsYet => 'Aún no hay pilotos en este concurso.';

  @override
  String cardsNoPilotMatches(String query) {
    return 'No hay pilotos que coincidan con “$query”.';
  }

  @override
  String get cardsRetired => 'Jubilado';

  @override
  String get cardsOptions => 'Opciones';

  @override
  String get cardsGroup => 'Tarjetas';

  @override
  String get cardsIncludeRetired => 'Incluir pilotos retirados';

  @override
  String get cardsIncludeRetiredHelp =>
      'Los pilotos retirados se marcan como «Retirado» en sus tarjetas.';

  @override
  String cardsRetiredLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pilotos',
      one: 'piloto',
    );
    return '$count $_temp0 retirado(s) excluido(s).';
  }

  @override
  String get cardsPrefill => 'Rellenar automáticamente';

  @override
  String get cardsPrefillUnavailable =>
      'Aún no se han introducido puntuaciones.';

  @override
  String get cardsPrefillHelp =>
      'Imprime las puntuaciones ya introducidas para que los pilotos puedan comprobarlas.';

  @override
  String get cardsAutomatic => 'Automático';

  @override
  String get cardsFourPerPage => 'Cuatro por página';

  @override
  String get cardsTwoPerPage => 'Dos por página';

  @override
  String cardsMarginLabel(String label) {
    return 'margen de $label';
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
      '10 mm desde el borde del papel, para una impresora que corta las tarjetas.';

  @override
  String get cardsNoCards => 'Sin tarjetas';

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
  String get cardsUsingFourPerPage => 'Usando cuatro por página';

  @override
  String get cardsUsingTwoPerPage => 'Usando dos por página';

  @override
  String get cardsQuarterPage => 'Tarjetas de página cuartilla';

  @override
  String get cardsRowsUnderEight => 'Las filas serían de menos de 8 mm';

  @override
  String get cardsHalfPage => 'Tarjetas de media página';

  @override
  String get cardsNoRoundsInRange => 'No hay rondas en el rango.';

  @override
  String cardsTooManyRoundsMessage(int max) {
    return 'Este concurso tiene demasiadas rondas para una tarjeta de puntuación. Una tarjeta de media página admite hasta $max rondas con la altura mínima de fila de 8 mm.';
  }

  @override
  String cardsRoundsHalfPage(int rounds, int max) {
    return '$rounds rondas en tarjetas de media página. Ajustan hasta $max.';
  }

  @override
  String cardsRoundsFitFour(int rounds, int max) {
    return '$rounds rondas caben en cuatro por página (hasta $max con filas de 8 mm).';
  }

  @override
  String cardsRoundsNotFour(int rounds, int max) {
    return '$rounds rondas no caben de cuatro por página; usando dos. Cuatro admite hasta $max.';
  }

  @override
  String cardsCardSemantics(String pilot) {
    return 'Tarjeta de puntuación, $pilot';
  }

  @override
  String get cardsScanToEnter => 'Escanea para ingresar las puntuaciones';

  @override
  String get cardsQrLabel =>
      'Código QR, escanéalo para ingresar las puntuaciones';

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
  String get sheetIncludeRetiredHelp =>
      'Los pilotos retirados permanecen en cada ronda, marcados con (R).';

  @override
  String sheetRetiredLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pilotos están',
      one: 'piloto está',
    );
    return '$count retirado $_temp0 excluido de las rondas tras su retiro.';
  }

  @override
  String get sheetPrefillOn =>
      'Imprime las puntuaciones ya introducidas. * marca los valores que aún no son oficiales.';

  @override
  String get sheetPrefillOff =>
      'Imprime las puntuaciones ya introducidas para que la hoja pueda comprobarse en función de ellas.';

  @override
  String get sheetClubHelp =>
      'Desactivado por defecto. Oculto: su ancho se transfiere a las celdas de escritura.';

  @override
  String get sheetValidated => 'Validado';

  @override
  String get sheetValidatedHelp =>
      'Un espacio en blanco para las iniciales o notas de los funcionarios.';

  @override
  String sheetWritingCells(int writing, int across) {
    return 'Escribiendo celdas $writing mm de $across mm a lo largo de la página';
  }

  @override
  String sheetColumnsContinue(int across, int more) {
    String _temp0 = intl.Intl.pluralLogic(
      more,
      locale: localeName,
      other: 'páginas',
      one: 'página',
    );
    return 'Las columnas necesitan más de $across mm en esta página: continúan en $more $_temp0 más para las mismas filas.';
  }

  @override
  String get sheetContinued => ' (Continuado)';

  @override
  String sheetWorkingTime(String time) {
    return 'Tiempo de trabajo $time';
  }

  @override
  String sheetTableBlank(String label) {
    return '$label. Las celdas de puntuación están en blanco para que los oficiales las rellenen.';
  }

  @override
  String sheetTablePrefilled(String label) {
    return '$label. Las puntuaciones ya introducidas se imprimen en las celdas de puntuación; las demás celdas están en blanco para que los árbitros las rellenen.';
  }

  @override
  String get standingsKeyDropped => '* = ronda descartada (sombreada)';

  @override
  String get standingsKeyNoScore => '— = sin puntuación';

  @override
  String standingsKeyPartial(int round, String partial) {
    return 'R$round parcial: $partial';
  }

  @override
  String get standingsKeyFlightDetails =>
      'Detalles del vuelo: tiempo m:ss, puntos de aterrizaje; — = no registrado';

  @override
  String get standingsKeyFlightDetailsHeight =>
      'Detalles del vuelo: tiempo m:ss, puntos de aterrizaje, altura de lanzamiento; — = no registrado';

  @override
  String get standingsKeyPct => 'Pct = total como % del ganador';

  @override
  String get standingsKeyRaw => 'Bruto = total más rondas descartadas';

  @override
  String get standingsKeyPenalty =>
      'Penalización: se descuenta del total, no se elimina';

  @override
  String get standingsKeyTied => 'Los pilotos empatados comparten un puesto';

  @override
  String standingsContinuePage(String text, int page) {
    return '$text continúa en la página $page';
  }

  @override
  String standingsContinuesPage(String text, int page) {
    return '$text continúa en la página $page';
  }

  @override
  String standingsIndicator(int start, int end, String rounds) {
    return 'Pilotos $start a $end · $rounds';
  }

  @override
  String get standingsIndicatorPenalty => ' + Penalización';

  @override
  String get standingsKeyRoundsPenalty => 'Penalización';

  @override
  String get standingsKeyRoundsNone => 'Sin rondas';

  @override
  String standingsKeyRoundsRange(int from, int to) {
    return 'Rondas $from a $to';
  }

  @override
  String standingsStatusRoundMissing(int round, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'puntuaciones',
      one: 'una puntuación',
    );
    return 'la ronda $round tiene $_temp0 $count faltantes';
  }

  @override
  String standingsStatusMoreRounds(int count) {
    return 'Faltan puntuaciones para $count rondas más';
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
  String get standingsStatusStale =>
      'estos resultados se calcularon antes del último cambio en las puntuaciones, la configuración o la matriz.';

  @override
  String get standingsStatusNotFinal =>
      'algunos resultados aún no son definitivos.';

  @override
  String standingsStatusProvisionalHint(int round) {
    return ' Desactive Provisional para imprimir las rondas 1 a $round como Oficiales.';
  }

  @override
  String get standingsStatusOpenScoring => 'Puntuación abierta';

  @override
  String get standingsDetailTime => 'Hora';

  @override
  String get standingsDetailLanding => 'Aterrizaje';

  @override
  String get standingsDetailHeight => 'Altura';

  @override
  String get participantsTableLabel => 'Participantes del concurso';

  @override
  String get participantSelectAll => 'Seleccionar todo';

  @override
  String participantSelect(String name) {
    return 'Seleccionar $name';
  }

  @override
  String get participantNameFlights => 'Tiene vuelos';

  @override
  String participantRoleSemantics(String name) {
    return 'Rol para $name';
  }

  @override
  String participantRoleNotAvailable(String role) {
    return '$role (no disponible: tiene vuelos)';
  }

  @override
  String participantClassSemantics(String name) {
    return 'Clase para $name';
  }

  @override
  String get participantClassNone => 'Sin clase';

  @override
  String get participantClassNotScored => 'Sin puntuación';

  @override
  String get participantClassRequired => 'Obligatorio';

  @override
  String participantTeamSemantics(String name) {
    return 'Equipo de $name';
  }

  @override
  String get participantTeamNone => 'Sin equipo';

  @override
  String get participantStatusNonFlying => 'No volador';

  @override
  String participantNeeds(String issues) {
    return 'Necesita $issues';
  }

  @override
  String get participantReady => 'Listo';

  @override
  String get participantColumnPilotNo => 'N.º de piloto';

  @override
  String get participantColumnRole => 'Rol';

  @override
  String get participantColumnClass => 'Clase *';

  @override
  String get participantColumnTeam => 'Equipo';

  @override
  String get participantColumnModels => 'Modelos';

  @override
  String get participantColumnStatus => 'Estado';

  @override
  String get participantColumnEmail => 'Correo electrónico';

  @override
  String get participantColumnName => 'Nombre';

  @override
  String get participantBulkNothing => 'Nada introducido aún';

  @override
  String get participantBulkSelectionHasFlights =>
      'La selección contiene un piloto con vuelos.';

  @override
  String get participantLeaveTitle => '¿Salir con cambios sin guardar?';

  @override
  String participantLeaveBody(int count, String plural, String action) {
    return 'Tienes cambios sin guardar en $count participante$plural. $action los descartará.';
  }

  @override
  String get participantLeaveClosing => 'Cerrando la aplicación';

  @override
  String get participantLeaveLeaving => 'Salir';

  @override
  String get participantStay => 'Permanecer';

  @override
  String get participantDiscardAndLeave => 'Descartar y salir';

  @override
  String get participantThisContest => 'este concurso';

  @override
  String get participantNoApi => 'No hay un cliente de API disponible.';

  @override
  String get participantLoadFailed =>
      'No se pudieron cargar los participantes.';

  @override
  String get participantLoading => 'Cargando los participantes';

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
  String get teamCaseIgnored => ' · equipo existente, caso ignorado';

  @override
  String teamCreate(String name) {
    return 'Crear equipo “$name”';
  }

  @override
  String get teamNew => 'Nuevo equipo';

  @override
  String get teamClearSubtitle =>
      'Borrar el nombre. El piloto queda sin asignar.';

  @override
  String get teamUnassigned => 'Sin asignar';

  @override
  String get searchHint =>
      'Introduzca un nombre o correo electrónico para buscar o filtrar';

  @override
  String get searchClear => 'Borrar búsqueda';

  @override
  String get searchOnline =>
      'En línea: también encuentra pilotos del directorio por correo electrónico exacto, número FAI o identificación nacional';

  @override
  String get searchOffline => 'Sin conexión: buscando solo en tus perfiles';

  @override
  String get searchProfiles => 'Buscando tus perfiles de participante';

  @override
  String get searchHeaderRemote => 'Agregar desde el directorio y tus perfiles';

  @override
  String get searchHeaderProfiles => 'Agregar desde perfiles guardados';

  @override
  String get searchLoading => 'Cargando personas…';

  @override
  String get searchNoClub => 'Sin club';

  @override
  String searchEmailPrefix(String status) {
    return 'Correo: $status';
  }

  @override
  String get searchAlready => 'Ya está en este concurso';

  @override
  String get searchRemote => 'Directorio';

  @override
  String get searchDirectoryLookup =>
      'Buscar en el directorio por correo electrónico exacto, número FAI o ID nacional';

  @override
  String searchDirectoryResults(String text) {
    return 'Resultados del directorio para “$text”';
  }

  @override
  String searchDirectoryNone(String text) {
    return 'Nadie en el directorio coincide exactamente con “$text”.';
  }

  @override
  String get searchDirectoryFailed =>
      'No se pudo buscar en el directorio. Inténtalo de nuevo.';

  @override
  String get searchDirectoryOffline =>
      'Solo se puede buscar en el directorio con conexión';

  @override
  String get searchDirectoryRateLimited =>
      'Demasiadas búsquedas en el directorio en poco tiempo. Espera unos minutos e inténtalo de nuevo.';

  @override
  String searchDirectoryId(String id) {
    return 'ID $id';
  }

  @override
  String searchDirectorySharedId(String id) {
    return 'Comparte el ID $id con otro piloto';
  }

  @override
  String directoryCopyFailed(String name) {
    return 'No se pudo añadir a $name desde el directorio. Inténtalo de nuevo.';
  }

  @override
  String get searchYourProfiles => 'Tus perfiles';

  @override
  String get participantEditorCancel => 'Cancelar';

  @override
  String get participantEditorSaveAnother => 'Guardar y añadir otro';

  @override
  String get participantEditorSaving => 'Guardando…';

  @override
  String get participantEditorUnsaved => 'Cambios sin guardar';

  @override
  String get participantEditorChooseOption =>
      'Elija una opción anterior para continuar.';

  @override
  String get participantEditorResolveConflict =>
      'Resuelva el conflicto anterior para guardar.';

  @override
  String get participantEditorSaveChanges => 'Guardar cambios';

  @override
  String get participantEditorAddToContest => 'Añadir al concurso';

  @override
  String get participantEditorAddTitle => 'Agregar participante';

  @override
  String get participantEditorNoClub => 'Sin club';

  @override
  String get participantEditorReuseDetails =>
      'Los detalles se reutilizan en cada concurso al que los agregue.';

  @override
  String get participantEditorKeepClubLocation =>
      'Mantener el club y la ubicación para el siguiente participante';

  @override
  String get participantEditorKeepClubLocationSub =>
      'Se usa con Guardar y añadir otro, por lo que una fila de pilotos de un club solo necesita configurarlos una vez.';

  @override
  String get participantEditorLoadFailedTitle =>
      'No se pudo cargar este participante';

  @override
  String get participantEditorBackToWizard =>
      'Volver a la configuración del concurso';

  @override
  String get participantEditorSaveFailedTitle => 'No se pudo guardar';

  @override
  String get participantEditorSaveFailedTry => 'Reintentar';

  @override
  String get participantEditorSaveFailedKept =>
      'No se guardó nada y tus entradas se conservan, por lo que es seguro intentarlo de nuevo.';

  @override
  String participantEditorAddedSnack(String name) {
    return '$name añadido';
  }

  @override
  String get participantEditorDiscardTitle => '¿Descartar los cambios?';

  @override
  String get participantEditorDiscardClosing =>
      'Al cerrar la app se perderán los cambios no guardados de este participante.';

  @override
  String get participantEditorDiscardBody =>
      'Sus cambios no guardados se perderán.';

  @override
  String get participantEditorKeepEditing => 'Seguir editando';

  @override
  String get participantEditorDiscardAndClose => 'Cerrar y descartar';

  @override
  String get participantEditorDiscard => 'Descartar';

  @override
  String get participantEditorStaleTitle =>
      'Este participante se modificó en otro lugar desde que lo abriste.';

  @override
  String participantEditorStaleBody(String fields, String verb) {
    return '$fields $verb modificados en otro lugar. No se guardó nada y tus ediciones se conservan.';
  }

  @override
  String get participantEditorWas => 'fue';

  @override
  String get participantEditorWere => 'were';

  @override
  String get participantEditorReloadLatest => 'Recargar su versión';

  @override
  String get participantEditorReviewStart => 'Revisar diferencias';

  @override
  String participantEditorKeptTitle(String name) {
    return 'Club y ubicación conservados de $name.';
  }

  @override
  String get participantEditorClearKept => 'Borrarlos';

  @override
  String get participantEditorLoading => 'Cargando participante';

  @override
  String get participantEditorLoadingText => 'Cargando participante…';

  @override
  String get participantEditorCountry => 'País';

  @override
  String get participantEditorDuplicateLead =>
      'Se requiere una decisión. No se ha guardado nada.';

  @override
  String get participantEditorDuplicateTitle =>
      'Ya existe alguien con este correo electrónico';

  @override
  String get participantEditorDuplicateCompare =>
      'Compare los dos y elige. La coincidencia no distingue entre mayúsculas y minúsculas.';

  @override
  String get participantEditorDuplicateExisting => 'Participante existente';

  @override
  String get participantEditorDuplicateEntered => 'Lo que ingresaste';

  @override
  String get participantEditorUseExisting => 'Usar participante existente';

  @override
  String participantEditorDuplicateAdds(String name) {
    return 'Añade $name a este concurso. No se crea nada nuevo y lo que escribiste aquí no se guarda.';
  }

  @override
  String participantEditorDuplicateOpens(String name) {
    return 'Abre $name. No se crea nada nuevo y lo que escribiste aquí no se guarda.';
  }

  @override
  String get participantEditorChangeEmail => 'Cambiar el correo electrónico';

  @override
  String participantEditorDuplicateNote(String name) {
    return 'Dos participantes no pueden compartir un correo electrónico. Vuelve e introduce uno diferente para $name.';
  }

  @override
  String get participantEditorThisPerson => 'esta persona';

  @override
  String participantEditorEmailPrefix(String letter) {
    return 'Correo electrónico oculto, comienza con $letter';
  }

  @override
  String get participantEditorNoName => 'Sin nombre';

  @override
  String get participantEditorNoLocation => 'Sin ubicación';

  @override
  String get participantEditorReviewTitle => 'Revisar diferencias';

  @override
  String get participantEditorReviewBody =>
      'Elige el valor que se conservará para cada campo que difiera. Los campos que modificaste comienzan con tu versión; los campos que solo ellos modificaron comienzan con la suya.';

  @override
  String get participantEditorReviewReload => 'Recargar su versión';

  @override
  String get participantEditorReviewApply => 'Guardar con estas opciones';

  @override
  String get participantEditorReviewYourVersion => 'Tu versión';

  @override
  String get participantEditorReviewTheirVersion => 'Su versión';

  @override
  String get participantEditorReviewBlank => '(vacío)';

  @override
  String get discardRecoveryTitle => 'Entrada de puntuación sin terminar';

  @override
  String get discardRecoveryMessage =>
      'Una entrada de puntuación sin terminar impide descartar esta puntuación. ¿Cancelar esa entrada y descartar la puntuación? Si el resto de la entrada llega más tarde, se registrará como un conflicto.';

  @override
  String get discardRecoveryConfirm => 'Cancelar la entrada y descartar';

  @override
  String get discardRecoveryQueued =>
      'La solicitud para descartar está en cola.';

  @override
  String get discardRecoveryFailed =>
      'No se pudo solicitar el descarte. Actualiza e inténtalo de nuevo.';

  @override
  String get discardedScoreWriteExplanation =>
      'Esta entrada llegó después de que se descartara la puntuación. Conserva el estado aceptado para mantener el descarte. Si se necesita una puntuación, introdúcela en la página de puntuación.';

  @override
  String participantEditorStorage(String storage) {
    return 'Almacenamiento: $storage';
  }
}
