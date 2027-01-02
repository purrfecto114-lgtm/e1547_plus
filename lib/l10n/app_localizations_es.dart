// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'e1547';

  @override
  String get failedToLoad => 'No se pudo cargar';

  @override
  String get malformedLink =>
      'Este enlace está mal formado y no se puede abrir.';

  @override
  String get blockedLink =>
      'Este enlace no es un enlace web y no se puede abrir.';

  @override
  String get nothingToSeeHere => 'Nada que ver aquí';

  @override
  String get loading => 'Cargando…';

  @override
  String get actionCancel => 'CANCELAR';

  @override
  String get actionContinue => 'Continuar';

  @override
  String get actionOk => 'OK';

  @override
  String get actionTryAgain => 'Reintentar';

  @override
  String get actionDownload => 'DESCARGAR';

  @override
  String get actionImport => 'IMPORTAR';

  @override
  String get actionExport => 'EXPORTAR';

  @override
  String get actionClear => 'BORRAR';

  @override
  String get actionUndo => 'Deshacer';

  @override
  String get actionRestartNow => 'REINICIAR AHORA';

  @override
  String get failedToLoadSuggestions => 'No se pudieron cargar las sugerencias';

  @override
  String selectionItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get actionAbort => 'Abortar';

  @override
  String get actionSelectAll => 'Seleccionar todo';

  @override
  String fileSavedAs(String name) {
    return 'Archivo guardado como $name';
  }

  @override
  String get copiedToClipboard => 'Copiado al portapapeles';

  @override
  String get saveFile => 'Guardar archivo';

  @override
  String get filterTooltip => 'Filtro';

  @override
  String get rangeInvalidFormat => 'Formato no válido';

  @override
  String get failedToInitialize => 'No se pudo inicializar';

  @override
  String get navHome => 'Inicio';

  @override
  String get navHot => 'Populares';

  @override
  String get navRecommended => 'Recomendado';

  @override
  String get navSearch => 'Buscar';

  @override
  String get navFavorites => 'Favoritos';

  @override
  String get navTimeline => 'Cronología';

  @override
  String get navSubscriptions => 'Suscripciones';

  @override
  String get navBookmarks => 'Marcadores';

  @override
  String get navPools => 'Pools';

  @override
  String get navForum => 'Foro';

  @override
  String get navHistory => 'Historial';

  @override
  String get navTasks => 'Tareas';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get navAbout => 'Acerca de';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get sectionAccount => 'Cuenta';

  @override
  String get sectionUser => 'Usuario';

  @override
  String get sectionSecurity => 'Seguridad';

  @override
  String get sectionStorage => 'Almacenamiento';

  @override
  String get sectionDevelopment => 'Desarrollo';

  @override
  String get settingsBlacklist => 'Lista negra';

  @override
  String get blacklistEnable => 'Activar la lista negra';

  @override
  String get blacklistEnableHint =>
      'Desactivada, la lista negra no oculta nada';

  @override
  String get updaterPendingTitle =>
      'La actualización descargada aún no se ha instalado';

  @override
  String get updaterPendingAction => 'Instalar';

  @override
  String get translationQuotaExhausted =>
      'La cuota diaria del motor de traducción se agotó. Se restablece sola, o cambia a otro motor.';

  @override
  String tagsBlocked(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count etiquetas bloqueadas',
      one: '1 etiqueta bloqueada',
    );
    return '$_temp0';
  }

  @override
  String get settingsFollows => 'Suscripciones';

  @override
  String searchesFollowed(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count búsquedas seguidas',
      one: '1 búsqueda seguida',
    );
    return '$_temp0';
  }

  @override
  String get settingsHistory => 'Historial';

  @override
  String pagesVisited(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas visitadas',
      one: '1 página visitada',
    );
    return '$_temp0';
  }

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeAmoled => 'AMOLED';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeBlue => 'Azul';

  @override
  String get themeSystem => 'Del sistema';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get languageSystemDefault => 'Predeterminado del sistema';

  @override
  String get settingsHandedness => 'Mano preferida';

  @override
  String get handRight => 'Mano derecha';

  @override
  String get handLeft => 'Mano izquierda';

  @override
  String get settingsHandednessHint =>
      'Los botones y las acciones rápidas se acercan a esta mano.';

  @override
  String get thumbnailQuality => 'Calidad de miniaturas';

  @override
  String get settingsQuilt => 'Formato de cuadrícula';

  @override
  String get gridTitle => 'Cuadrícula';

  @override
  String get quiltSquare => 'mosaicos cuadrados';

  @override
  String get quiltVertical => 'mosaicos verticales';

  @override
  String get settingsPostInfo => 'Información de posts';

  @override
  String get settingsEyeCare => 'Recordatorio para los ojos';

  @override
  String get settingsEyeCareSubtitle =>
      'Parpadea con una máscara oscura cada 20 minutos';

  @override
  String get settingsRotateVideos => 'Girar videos según su formato';

  @override
  String get settingsRotateVideosOnHint =>
      'Un video horizontal voltea la pantalla al reproducirse a pantalla completa';

  @override
  String get settingsRotateVideosOffHint =>
      'Los videos se reproducen en la orientación del dispositivo';

  @override
  String get postInfoShown => 'información en los mosaicos';

  @override
  String get postInfoHidden => 'solo imágenes';

  @override
  String get settingsDownloadLocation => 'Carpeta de descargas';

  @override
  String get settingsTranslation => 'Traducción (Beta)';

  @override
  String get translationEnabled => 'Traducir publicaciones y comentarios';

  @override
  String get translationDisclaimer =>
      'Las traducciones son generadas por máquina y pueden ser inexactas o forzadas. No sustituyen al texto original.';

  @override
  String get translationEnabledHint =>
      'Mostrar la descripción y los comentarios en el idioma de la app';

  @override
  String get settingsTranslationService => 'Motor';

  @override
  String get translationServiceGoogle => 'Motor integrado';

  @override
  String get translationServiceCustom => 'Motor propio (compatible con OpenAI)';

  @override
  String get translationServiceDeepl => 'DeepL';

  @override
  String get translationServiceLibreTranslate => 'LibreTranslate';

  @override
  String get translationServiceGemini => 'Gemini';

  @override
  String get translationServiceMicrosoft => 'Microsoft Translator';

  @override
  String get translationServiceMyMemory => 'MyMemory (gratis)';

  @override
  String get translationContactEmail => 'Correo de contacto (opcional)';

  @override
  String get translationMymemoryQuotaHint =>
      'El uso anónimo está limitado a 5000 caracteres al día; un correo lo sube a 50000';

  @override
  String get translationServiceGlm => 'GLM (gratis)';

  @override
  String get translationTranslatePost => 'Traducir esta publicación';

  @override
  String get translationShowOriginal => 'Mostrar el original';

  @override
  String get translationEndpoint => 'Punto de conexión';

  @override
  String get translationModel => 'Modelo';

  @override
  String get translationApiKey => 'Clave de API';

  @override
  String get translationCategoryDescription => 'Descripciones';

  @override
  String get translationCategoryComment => 'Comentarios';

  @override
  String get translationCategoryLabel => 'Etiquetas';

  @override
  String get translationGlmKeyHint =>
      'Una clave de cuenta gratuita de Zhipu: regístrate en open.bigmodel.cn';

  @override
  String get menuSeeAll => 'Ver todo';

  @override
  String get translationApiKeyOptional => 'Clave de API (opcional)';

  @override
  String get translationRegion => 'Región';

  @override
  String get translationFailed => 'Error de traducción';

  @override
  String get translationImportTitle => 'Importar descripciones de etiquetas';

  @override
  String get translationImportDescription =>
      'Elige un archivo JSON de nombres y descripciones de etiquetas.';

  @override
  String get translationImportButton => 'Importar';

  @override
  String get translationImportEmpty =>
      'El archivo no contenía descripciones legibles.';

  @override
  String get translationImportTooLarge =>
      'El archivo es demasiado grande para importar';

  @override
  String translationImportDone(int count) {
    return '$count descripciones importadas.';
  }

  @override
  String get settingsCacheSize => 'Tamaño de la caché';

  @override
  String get cacheSizeSmall => '128 MiB';

  @override
  String get cacheSizeMedium => '256 MiB';

  @override
  String get cacheSizeHuge => '512 MiB';

  @override
  String get cacheSizeLarge => '1 GiB';

  @override
  String get cacheSizeNote =>
      'Valor predeterminado: 256 MiB en móviles y tabletas, y 1 GiB en ordenadores. Elige un tamaño abajo para ajustarlo manualmente; al reducir el límite se liberan de inmediato las entradas sobrantes.';

  @override
  String get settingsClearCache => 'Borrar caché';

  @override
  String get clearCacheBody =>
      'Se eliminan todas las imágenes y archivos en caché y se vuelven a descargar al navegar.';

  @override
  String cacheCleared(String size) {
    return 'Liberados $size';
  }

  @override
  String get settingsUpvoteFavorites => 'Votar favoritos';

  @override
  String get upvoteFavoritesOn => 'voto positivo y favorito';

  @override
  String get upvoteFavoritesOff => 'solo favorito';

  @override
  String get settingsVideoVolume => 'Volumen de vídeo';

  @override
  String get videoMuted => 'silenciado';

  @override
  String get videoWithSound => 'con sonido';

  @override
  String get videoSilent => 'sin audio';

  @override
  String videoSeekSeconds(Object seconds) {
    return '$seconds segundos';
  }

  @override
  String get videoResSource => 'Original';

  @override
  String get videoResNote =>
      'Los vídeos no siempre están disponibles en tamaños estándar; se usa el tamaño más cercano al seleccionado.';

  @override
  String get qualityLow => 'Baja';

  @override
  String get qualityMedium => 'Media';

  @override
  String get qualityHigh => 'Alta';

  @override
  String get settingsAutoLoadVideos => 'Precargar los vídeos vecinos';

  @override
  String get autoLoadVideosOn =>
      'los vídeos junto al que abres se cargan por adelantado';

  @override
  String get autoLoadVideosOff => 'los vídeos se cargan solo al abrirlos';

  @override
  String get autoLoadVideosDialogTitle => '¿Precargar los vídeos vecinos?';

  @override
  String get autoLoadVideosDialogBody =>
      'Al abrir un vídeo también se descargan por completo los vecinos. Esto puede consumir muchos datos en conexiones limitadas.';

  @override
  String get videoQuality => 'Calidad de vídeo';

  @override
  String get videoSpeed => 'Velocidad de reproducción';

  @override
  String get videoPlayback => 'Velocidad y calidad de reproducción';

  @override
  String get settingsSecureDisplay => 'Protección de pantalla';

  @override
  String get secureDisplayOn => 'pantalla protegida';

  @override
  String get secureDisplayOff => 'pantalla visible';

  @override
  String get settingsIncognitoKeyboard => 'Teclado de incógnito';

  @override
  String get enabled => 'activado';

  @override
  String get disabled => 'desactivado';

  @override
  String get settingsPinLock => 'Bloqueo con PIN';

  @override
  String get pinEnabled => 'PIN activado';

  @override
  String get pinDisabled => 'PIN desactivado';

  @override
  String get settingsBiometricLock => 'Bloqueo biométrico';

  @override
  String get biometricsEnabled => 'biometría activada';

  @override
  String get biometricsDisabled => 'biometría desactivada';

  @override
  String get biometricsUnavailable => 'no se encontró hardware biométrico';

  @override
  String get biometricsNotEnrolled =>
      'sensor de huellas encontrado, pero aún no hay huellas registradas';

  @override
  String get biometricsRequiresPin =>
      'configura primero un PIN: el bloqueo biométrico lo usa como respaldo si el sensor falla';

  @override
  String get settingsUpdaterBeta => 'Últimas actualizaciones';

  @override
  String get updaterBetaOn => 'Versiones estables y preliminares';

  @override
  String get updaterBetaOff => 'Solo versiones estables';

  @override
  String get settingsDeveloperMode => 'Modo desarrollador';

  @override
  String get devOptionsShown => 'opciones visibles';

  @override
  String get devOptionsHidden => 'opciones ocultas';

  @override
  String errorsLogged(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errores registrados',
      one: '1 error registrado',
    );
    return '$_temp0';
  }

  @override
  String get settingsDatabase => 'Base de datos';

  @override
  String get databaseExporting => 'Exportando base de datos…';

  @override
  String get databaseExported => 'Base de datos exportada';

  @override
  String get databaseExportFailed => 'No se pudo exportar';

  @override
  String get databaseExport => 'Exportar';

  @override
  String get databaseImporting => 'Importando base de datos…';

  @override
  String databaseInvalidFile(String error) {
    return 'Archivo de base de datos no válido: $error';
  }

  @override
  String databaseImportFailed(String error) {
    return 'No se pudo importar: $error';
  }

  @override
  String get databaseImportTooLarge =>
      'Este archivo es demasiado grande para importarlo.';

  @override
  String get databaseImportTitle => 'Importar base de datos';

  @override
  String get databaseRestartTitle => 'Reinicio necesario';

  @override
  String get databaseRestartBody =>
      'Hay que reiniciar la aplicación para aplicar los cambios.';

  @override
  String get databaseImport => 'Importar';

  @override
  String get lockEnterPin => 'Introduce el PIN';

  @override
  String get lockEnterNewPin => 'Introduce el nuevo PIN';

  @override
  String get lockConfirmNewPin => 'Confirma el nuevo PIN';

  @override
  String get lockFailedAuth => 'Autenticación fallida';

  @override
  String get lockPleaseAuth => 'Autentícate';

  @override
  String get lockRetry => 'Reintentar';

  @override
  String get lockBiometricReason => 'Autentícate para desbloquear.';

  @override
  String get lockBiometricFailure =>
      'Error crítico de autenticación biométrica';

  @override
  String get lockWrongPin => 'PIN incorrecto';

  @override
  String get lockPinMismatch => 'Los PIN no coinciden';

  @override
  String lockPinCooldown(int seconds) {
    return 'Demasiados intentos, inténtalo de nuevo en $seconds s';
  }

  @override
  String get aboutVersion => 'Versión';

  @override
  String get updaterFetching => 'Buscando actualizaciones…';

  @override
  String get updaterCheckFailed =>
      'No se pudo comprobar si hay actualizaciones';

  @override
  String get updaterNewest => 'Tienes la versión más reciente';

  @override
  String updaterNewer(String version) {
    return 'Hay una versión más reciente: $version';
  }

  @override
  String get updaterNewerHeader => 'Hay una versión más reciente: ';

  @override
  String get updaterInstallAction => 'Instalar';

  @override
  String get updaterInstallRetry => 'Reintentar instalación';

  @override
  String get updaterDownloadDone => 'Descarga verificada. ¿Instalar ahora?';

  @override
  String get updaterDownloading => 'Descargando la nueva versión…';

  @override
  String get updaterDownloadTitle => 'Descargando actualización';

  @override
  String get aboutExperimentalPlatform => 'Plataforma experimental';

  @override
  String get aboutExperimentalBody =>
      'Esta plataforma no está soportada. Es posible que haya errores o funciones ausentes.';

  @override
  String get aboutGitHub => 'GitHub';

  @override
  String get aboutIssues => 'Informar de un problema';

  @override
  String get aboutUpstream => 'Proyecto original';

  @override
  String get aboutUpstreamBody => 'Esta es una bifurcación de clragon/e1547';

  @override
  String get aboutDiscord => 'Discord';

  @override
  String get aboutForum => 'Foro';

  @override
  String aboutForumTopic(num id) {
    return 'Tema de e621 #$id';
  }

  @override
  String get aboutWebsite => 'Sitio web';

  @override
  String get aboutKofi => 'Ko-fi';

  @override
  String get aboutEmail => 'Correo';

  @override
  String get aboutPlaystore => 'Play Store';

  @override
  String get aboutDonors => 'Donantes';

  @override
  String get aboutDonorsThanks =>
      '¡Gracias a todos los que hacen posible el desarrollo!';

  @override
  String get aboutDonorsFailed => 'No se pudo cargar la lista de donantes';

  @override
  String get aboutDonorsNotListed => '¿No apareces en la lista? ¡Contáctanos!';

  @override
  String get developerUnlocked => '¡Ahora eres un desarrollador!';

  @override
  String get databaseErrorLoading => 'Error al cargar la base de datos';

  @override
  String get databaseUnknownSize => 'Desconocido';

  @override
  String get databaseExportTitle => 'Exportar base de datos';

  @override
  String get databaseExportSubtitle =>
      'Guardar una copia de seguridad de la base de datos';

  @override
  String get databaseImportSubtitle =>
      'Reemplaza la base de datos actual por la importada';

  @override
  String get databaseImportWarning =>
      'La base de datos actual será reemplazada.\n¡Todos los datos se perderán y no habrá forma de recuperarlos!';

  @override
  String get databaseImportNewerFile =>
      'Este archivo fue creado con una versión más reciente de la aplicación y no se puede importar.';

  @override
  String get databaseImportSanitized =>
      'Por seguridad, los datos de sesión guardados se eliminaron del archivo importado.';

  @override
  String get databaseImportKeepLoginsTitle =>
      '¿Restaurar los inicios de sesión guardados?';

  @override
  String get databaseImportKeepLoginsBody =>
      'Este archivo se desbloqueó con su contraseña, por lo que puede contener los inicios de sesión guardados de la cuenta que lo exportó. ¿Restaurarlos en este dispositivo? Sin ellos, todas las cuentas del archivo permanecerán con la sesión cerrada.';

  @override
  String get databaseImportLoginsRestored =>
      'Se restauraron los inicios de sesión guardados del archivo cifrado.';

  @override
  String databaseImportHostsWarning(String hosts) {
    return 'Atención: el archivo importado contiene cuentas de otros sitios: $hosts';
  }

  @override
  String get databaseImportCancelled => 'Importación cancelada';

  @override
  String get postsTitle => 'Posts';

  @override
  String favoritesOf(String user) {
    return 'Favoritos de $user';
  }

  @override
  String get favoritesUnavailable =>
      'Los favoritos no están disponibles sin iniciar sesión';

  @override
  String get favoriteOrder => 'Orden de favoritos';

  @override
  String get orderAdded => 'por fecha de añadido';

  @override
  String get orderId => 'por ID';

  @override
  String get menuShare => 'Compartir';

  @override
  String get menuDownload => 'Descargar';

  @override
  String get menuBrowse => 'Abrir en el navegador';

  @override
  String get menuEdit => 'Editar';

  @override
  String get menuComment => 'Comentar';

  @override
  String get menuReport => 'Reportar';

  @override
  String get menuFlag => 'Marcar';

  @override
  String get actionOpen => 'Abrir';

  @override
  String get actionFollow => 'Seguir';

  @override
  String get actionUnfollow => 'Dejar de seguir';

  @override
  String get actionMute => 'Silenciar';

  @override
  String get actionNotify => 'Notificaciones';

  @override
  String get actionBookmark => 'A marcadores';

  @override
  String get actionUnbookmark => 'Quitar de marcadores';

  @override
  String get actionBlock => 'Bloquear';

  @override
  String get actionUnblock => 'Desbloquear';

  @override
  String get actionRemove => 'Eliminar';

  @override
  String get actionAdd => 'Añadir';

  @override
  String get actionSubtract => 'Excluir';

  @override
  String get upvoted => 'has votado positivamente esta publicación';

  @override
  String get favorited => 'has marcado esta publicación como favorita';

  @override
  String get tileFollowedArtist => 'Artista seguido';

  @override
  String selectionPost(num id) {
    return 'post #$id';
  }

  @override
  String selectionPostsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts',
      one: '1 post',
    );
    return '$_temp0';
  }

  @override
  String get noPosts => 'No hay posts';

  @override
  String get failedToLoadPosts => 'No se pudieron cargar los posts';

  @override
  String get offlineBanner =>
      'Sin conexión. Se muestran datos guardados en caché.';

  @override
  String get offlineNoData => 'Sin conexión';

  @override
  String postListPageSummary(num count, Object page) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts',
      one: '1 post',
    );
    return 'Página $page · $_temp0';
  }

  @override
  String get postListPageLimit =>
      'Se alcanzó el límite de páginas del servidor. Afina tu búsqueda.';

  @override
  String get postListJumpToPage => 'Ir a la página';

  @override
  String get postListJumpPageLabel => 'Número de página';

  @override
  String postListJumpPageRange(Object max) {
    return 'Introduce un número de página entre 1 y $max';
  }

  @override
  String get loginRequiredVote => '¡Necesitas iniciar sesión para votar!';

  @override
  String get loginRequiredFavorite =>
      '¡Necesitas iniciar sesión para favoritar!';

  @override
  String get loginRequiredEdit =>
      '¡Necesitas iniciar sesión para editar posts!';

  @override
  String get loginRequiredComment => '¡Necesitas iniciar sesión para comentar!';

  @override
  String get loginRequiredReport =>
      '¡Necesitas iniciar sesión para reportar posts!';

  @override
  String get loginRequiredFlag =>
      '¡Necesitas iniciar sesión para marcar posts!';

  @override
  String postsBlocked(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts bloqueados',
      one: '1 post bloqueado',
    );
    return '$_temp0';
  }

  @override
  String get blacklistUpdateFailed => '¡No se pudo actualizar la lista negra!';

  @override
  String get blacklistAddTag => 'Añadir etiqueta';

  @override
  String get blacklistEditTag => 'Editar etiqueta';

  @override
  String get denylistEntryDeleted => 'Entrada de lista negra eliminada';

  @override
  String get denylistPresetAi => 'Bloquear contenido de IA';

  @override
  String get denylistPresetAiAdded => 'Contenido generado por IA bloqueado';

  @override
  String get denylistPresetAiExisting =>
      'La lista negra ya cubre el contenido de IA';

  @override
  String get blacklistEmpty => 'Tu lista negra está vacía';

  @override
  String get blacklistFilterHint => 'Filtrar la lista negra';

  @override
  String get blacklistNoMatch => 'Ninguna entrada coincide con el filtro';

  @override
  String get menuDelete => 'Eliminar';

  @override
  String get filterScore => 'Puntuación';

  @override
  String get filterFavoriteCount => 'Número de favoritos';

  @override
  String get filterSortBy => 'Orden';

  @override
  String get filterNew => 'Nuevos';

  @override
  String get filterRank => 'Rango';

  @override
  String get filterRandom => 'Aleatorio';

  @override
  String get filterDefault => 'Predeterminado';

  @override
  String get filterRating => 'Clasificación';

  @override
  String get filterSafe => 'Seguro';

  @override
  String get filterQuestionable => 'Cuestionable';

  @override
  String get filterExplicit => 'Explícito';

  @override
  String get filterAll => 'Todos';

  @override
  String get filterPool => 'Pool';

  @override
  String get filterHasPool => 'Con pool';

  @override
  String get filterChild => 'Descendiente';

  @override
  String get filterIsChildPost => 'Post descendiente';

  @override
  String get filterParent => 'Ascendente';

  @override
  String get filterIsParentPost => 'Post ascendente';

  @override
  String get filterUploadDate => 'Fecha de subida';

  @override
  String get filterLastDay => 'Último día';

  @override
  String get filterLastWeek => 'Última semana';

  @override
  String get filterLastMonth => 'Último mes';

  @override
  String get filterLastYear => 'Último año';

  @override
  String get filterStatus => 'Estado';

  @override
  String get filterActive => 'Activo';

  @override
  String get filterPending => 'Pendiente';

  @override
  String get filterDeleted => 'Eliminado';

  @override
  String get filterFlagged => 'Marcado';

  @override
  String get filterAny => 'Cualquiera';

  @override
  String get filterFileType => 'Tipo de archivo';

  @override
  String get filterUploader => 'Quien lo subió';

  @override
  String get filterWidth => 'Ancho';

  @override
  String get filterHeight => 'Alto';

  @override
  String get filterTagCount => 'Número de etiquetas';

  @override
  String get filterTrue => 'Sí';

  @override
  String get filterFalse => 'No';

  @override
  String get filterImages => 'Imágenes';

  @override
  String get filterVideos => 'Vídeos';

  @override
  String get filterTitleContains => 'El título contiene';

  @override
  String get filterCategory => 'Categoría';

  @override
  String get filterGeneral => 'Generales';

  @override
  String get filterSiteBugReports =>
      'Informes de errores y peticiones del sitio';

  @override
  String get filterTagWikiProjects => 'Proyectos de etiquetas/wiki y preguntas';

  @override
  String get filterTagAliasSuggestions =>
      'Sugerencias de alias y relaciones de etiquetas';

  @override
  String get filterArtTalk => 'Charla de arte';

  @override
  String get filterOffTopic => 'Tema libre';

  @override
  String get filterE621Tools => 'Herramientas y apps de e621';

  @override
  String get filterNewestFirst => 'Más nuevos primero';

  @override
  String get filterOldestFirst => 'Más antiguos primero';

  @override
  String get filterSticky => 'Fijado';

  @override
  String get filterIsSticky => 'está fijado';

  @override
  String get filterLocked => 'Cerrado';

  @override
  String get filterIsLocked => 'está cerrado';

  @override
  String get filterDescription => 'Descripción';

  @override
  String get filterCreator => 'Creador';

  @override
  String get filterIsActive => 'está activo';

  @override
  String get filterSeries => 'Serie';

  @override
  String get filterCollection => 'Colección';

  @override
  String get filterName => 'Nombre';

  @override
  String get filterCreated => 'Creado';

  @override
  String get filterUpdated => 'Actualizado';

  @override
  String get filterPostCount => 'Número de posts';

  @override
  String postUpdateFailed(num id) {
    return 'No se pudo actualizar el post #$id';
  }

  @override
  String postUpdated(num id) {
    return 'Post #$id actualizado';
  }

  @override
  String get failedToLoadPost => 'No se pudo cargar el post';

  @override
  String get postNotFound => 'Post no encontrado';

  @override
  String get commentsTitle => 'Comentarios';

  @override
  String commentsOfPost(num postId) {
    return 'Comentarios del post #$postId';
  }

  @override
  String get commentOrder => 'Orden de comentarios';

  @override
  String get noComments => 'No hay comentarios';

  @override
  String get failedToLoadComments => 'No se pudieron cargar los comentarios';

  @override
  String commentTitle(num id) {
    return 'Comentario #$id';
  }

  @override
  String get failedToLoadComment => 'No se pudo cargar el comentario';

  @override
  String get commentNotFound => 'Comentario no encontrado';

  @override
  String commentEditorTitle(num postId) {
    return 'Comentario del post #$postId';
  }

  @override
  String get commentSendFailed => '¡No se pudo enviar el comentario!';

  @override
  String get commentSent => '¡Comentario enviado!';

  @override
  String get commentHidden => 'Este comentario está oculto';

  @override
  String commentUpvoteFailed(num id) {
    return 'No se pudo votar positivamente el comentario #$id';
  }

  @override
  String commentDownvoteFailed(num id) {
    return 'No se pudo votar negativamente el comentario #$id';
  }

  @override
  String get commentLoginRequiredEdit =>
      '¡Necesitas iniciar sesión para editar comentarios!';

  @override
  String get commentLoginRequiredReply =>
      '¡Necesitas iniciar sesión para responder comentarios!';

  @override
  String get commentLoginRequiredReport =>
      '¡Necesitas iniciar sesión para reportar comentarios!';

  @override
  String commentCopiedId(num id) {
    return 'ID del comentario #$id copiado';
  }

  @override
  String get warningUserWarned =>
      'El usuario recibió una advertencia por este mensaje';

  @override
  String get warningUserRecorded =>
      'Se dejó constancia en el registro del usuario por este mensaje';

  @override
  String get warningUserBanned => 'El usuario fue baneado por este mensaje';

  @override
  String get repliesTitle => 'Respuestas';

  @override
  String get replyOrder => 'Orden de respuestas';

  @override
  String replyTitle(num id) {
    return 'Respuesta #$id';
  }

  @override
  String get failedToLoadReply => 'No se pudo cargar la respuesta';

  @override
  String get replyNotFound => 'Respuesta no encontrada';

  @override
  String replyEditorTitle(num topicId) {
    return 'Respuesta en el tema #$topicId';
  }

  @override
  String get replySendFailed => '¡No se pudo enviar la respuesta!';

  @override
  String get replySent => '¡Respuesta enviada!';

  @override
  String get replyHidden => 'Esta respuesta está oculta';

  @override
  String get replyLoginRequiredEdit =>
      '¡Necesitas iniciar sesión para editar respuestas!';

  @override
  String get replyLoginRequiredReply =>
      '¡Necesitas iniciar sesión para responder!';

  @override
  String get replyLoginRequiredReport =>
      '¡Necesitas iniciar sesión para reportar respuestas!';

  @override
  String replyCopiedId(num id) {
    return 'ID de la respuesta #$id copiado';
  }

  @override
  String get menuReply => 'Responder';

  @override
  String get menuCopyId => 'Copiar ID';

  @override
  String get menuRefresh => 'Actualizar';

  @override
  String get actionCopy => 'Copiar';

  @override
  String get actionSave => 'Guardar';

  @override
  String get actionShow => 'Mostrar';

  @override
  String get actionHide => 'Ocultar';

  @override
  String get actionCannotBeUndone => 'Esta acción no se puede deshacer.';

  @override
  String get info => 'Información';

  @override
  String wikiTitle(String idOrTitle) {
    return 'Wiki $idOrTitle';
  }

  @override
  String get failedToLoadWiki => 'No se pudo cargar el wiki';

  @override
  String get wikiNotFound => 'Wiki no encontrado';

  @override
  String wikiCopiedId(num id) {
    return 'ID del wiki #$id copiado';
  }

  @override
  String get wikiInfoId => 'ID';

  @override
  String get wikiInfoAlias => 'alias';

  @override
  String get wikiInfoCreated => 'creado';

  @override
  String get wikiInfoUpdated => 'actualizado';

  @override
  String get wikiInfoLocked => 'bloqueado';

  @override
  String get wikiInfoYes => 'sí';

  @override
  String get wikiInfoNo => 'no';

  @override
  String get userSectionAbout => 'Acerca de';

  @override
  String get userSectionInfo => 'Información';

  @override
  String userTitle(String idOrName) {
    return 'Usuario $idOrName';
  }

  @override
  String get failedToLoadUser => 'No se pudo cargar el usuario';

  @override
  String get userNotFound => 'Usuario no encontrado';

  @override
  String get userComission => 'Comisiones';

  @override
  String get userId => 'ID';

  @override
  String get userJoined => 'se unió';

  @override
  String get userRank => 'rango';

  @override
  String get userPosts => 'posts';

  @override
  String get userEdits => 'ediciones';

  @override
  String get userStatus => 'estado';

  @override
  String get userPermissions => 'permisos';

  @override
  String get userFeedback => 'valoraciones';

  @override
  String get userUploadSlots => 'huecos de subida';

  @override
  String get userUploadKarma => 'karma de subidas';

  @override
  String get userNoteEdits => 'ediciones de notas';

  @override
  String get userWikiEdits => 'ediciones del wiki';

  @override
  String get userArtistEdits => 'ediciones de artistas';

  @override
  String get userPoolEdits => 'ediciones de pools';

  @override
  String get userFavorites => 'favoritos';

  @override
  String get userComments => 'comentarios';

  @override
  String get userForum => 'foro';

  @override
  String userCopiedId(num id) {
    return 'ID del usuario #$id copiado';
  }

  @override
  String get logsTitle => 'Registros';

  @override
  String logsTitleDate(String date) {
    return 'Registros – $date';
  }

  @override
  String selectionLogsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '1 registro',
    );
    return '$_temp0';
  }

  @override
  String selectionLogsFilesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos de registro',
      one: '1 archivo de registro',
    );
    return '$_temp0';
  }

  @override
  String get logsLevels => 'Niveles';

  @override
  String get logsRecording => 'Grabación';

  @override
  String get logsVerbose => 'Detalle';

  @override
  String get logsVerboseAll => 'registrar todos los niveles';

  @override
  String logsVerboseMinimum(String level) {
    return '$level y superiores';
  }

  @override
  String get logFilesTitle => 'Archivos de registro';

  @override
  String get failedToLoadLogFiles =>
      '¡No se pudieron cargar los archivos de registro!';

  @override
  String get noLogFiles => '¡No hay archivos de registro disponibles!';

  @override
  String get logsLive => 'En vivo';

  @override
  String get noLogs => 'No hay registros';

  @override
  String get failedToReadLog => 'No se pudo leer el registro';

  @override
  String get noErrorsLogged => 'No hay errores registrados';

  @override
  String logsErrorsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errores',
      one: '1 error',
    );
    return '$_temp0';
  }

  @override
  String get logsAll => 'Todos los registros';

  @override
  String get logsDismissAll => 'Ocultar todos';

  @override
  String logsDeleteTitle(num count) {
    return '¿Eliminar $count archivos de registro?';
  }

  @override
  String get identityAccounts => 'Cuentas';

  @override
  String get identityAdd => 'Añadir cuenta';

  @override
  String get identityEdit => 'Editar cuenta';

  @override
  String get identityRemoveTitle => '¿Eliminar la cuenta?';

  @override
  String get identityRemoveBody =>
      'Todos los datos de esta cuenta se eliminarán para siempre, incluidos el historial y las suscripciones.';

  @override
  String get identityAnonymous => 'Anónimo';

  @override
  String get identityCredentialsRejected =>
      'El sitio rechazó estas credenciales. Comprueba tu usuario y clave de API.';

  @override
  String get identityVerifyUnreachable =>
      'No se pudo contactar al sitio para verificar estas credenciales.';

  @override
  String get identityDuplicate =>
      'Ya tienes una cuenta con este sitio y este nombre de usuario.';

  @override
  String identityLoginFailed(String reason) {
    return 'No se pudo iniciar sesión.\n$reason';
  }

  @override
  String get identityLoginCheckDetails =>
      'Comprueba tu conexión de red y tus datos de acceso';

  @override
  String get identitySite => 'Sitio';

  @override
  String get identityHostRequired => 'Introduce la URL del sitio.';

  @override
  String get identityHostInvalid => 'URL del sitio no válida';

  @override
  String get identityHostReadOnly =>
      'El sitio no se puede cambiar. Añade una cuenta nueva para usar otro sitio.';

  @override
  String get identityUsernameLabel => 'Nombre de usuario';

  @override
  String get identityUsernameRequired => 'Introduce un nombre de usuario.';

  @override
  String get identityApikeyLabel => 'Clave de API';

  @override
  String get identityApikeyHelp => '¿Dónde encuentro mi clave de API?';

  @override
  String get identityApikeyRequired =>
      'Introduce la clave de API.\np. ej. 1ca1d165e973d7f8d35b7deb7a2ae54c';

  @override
  String get identityApikeyInvalid =>
      'Una clave de API es una secuencia de 24 o 32 caracteres de a-z y 0-9\np. ej. 1ca1d165e973d7f8d35b7deb7a2ae54c';

  @override
  String get identitySignupPrompt => '¿Sin cuenta? Regístrate aquí';

  @override
  String get identityHostHint => 'El sitio donde están tu cuenta y tus posts.';

  @override
  String get identityInsecureHostBody =>
      'Esta dirección usa http://, por lo que tu usuario y clave de API viajan sin cifrar por la red. Cualquiera en la misma red podría leerlos. Continúa solo en redes de confianza.';

  @override
  String get identityInsecureHostTitle => '¿Continuar con un sitio inseguro?';

  @override
  String get identitySignIn => 'Iniciar sesión';

  @override
  String get identityGuest => 'Invitado';

  @override
  String get identityLogin => 'Iniciar sesión';

  @override
  String get identityBrowseAnonymously => 'Navegar de forma anónima';

  @override
  String identityConnecting(String host, String username) {
    return 'Conectando a $host como $username…';
  }

  @override
  String identityActivateFailed(Object error) {
    return 'No se pudo activar la cuenta: $error';
  }

  @override
  String traitsActivateFailed(Object error) {
    return 'No se pudieron activar las preferencias: $error';
  }

  @override
  String get failedToLoadIdentities => 'No se pudieron cargar las cuentas';

  @override
  String get onboardingBack => 'Atrás';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String onboardingWelcomeTitle(String app) {
    return 'Bienvenido a $app';
  }

  @override
  String get onboardingWelcomeBody => 'Un navegador de boorus sofisticado.';

  @override
  String get onboardingThemeTitle => 'Elige el aspecto';

  @override
  String get onboardingThemeBody =>
      'Pruébalo sin compromiso. Podrás cambiarlo cuando quieras.';

  @override
  String get onboardingQualityTitle => 'Ajusta tus medios';

  @override
  String get onboardingQualityBody =>
      'Elige cuánto pesan los vídeos y las miniaturas. Podrás cambiarlo luego en los ajustes.';

  @override
  String get onboardingLoginTitle => 'Conecta tu cuenta';

  @override
  String get onboardingLanguageTitle => 'Elige el idioma';

  @override
  String get followAddToSubscriptions => 'Añadir a suscripciones';

  @override
  String get followNoSubscriptions => 'No hay suscripciones';

  @override
  String get followFailedToLoadSubscriptions =>
      'No se pudieron cargar las suscripciones';

  @override
  String get followAddToBookmarks => 'Añadir a marcadores';

  @override
  String get followNoBookmarks => 'No hay marcadores';

  @override
  String get followFailedToLoadBookmarks =>
      'No se pudieron cargar los marcadores';

  @override
  String get followUnseenPosts => 'posts no vistos';

  @override
  String followMarkPostsSeen(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'marcar $count posts como vistos',
      one: 'marcar 1 post como visto',
    );
    return '$_temp0';
  }

  @override
  String get followNoUnseenPosts => 'no hay posts sin ver';

  @override
  String get followShowUnseenFirst => 'no vistos primero';

  @override
  String get followFilteringUnseen => 'mostrando solo no vistos';

  @override
  String get followAllPostsShown => 'mostrando todos los posts';

  @override
  String get followForceSync => 'Forzar sincronización';

  @override
  String get followSyncAllFollows => 'sincronizar todas las suscripciones';

  @override
  String followSyncingFollows(String progress) {
    return 'sincronizando suscripciones… $progress';
  }

  @override
  String get followEditorTitle => 'Editar suscripción';

  @override
  String get followSubscribe => 'Suscribirse';

  @override
  String get followEditPrompt => 'Editar suscripción';

  @override
  String get followTitlePrompt => 'Nombre de la suscripción';

  @override
  String get followMarkAsRead => 'Marcar como visto';

  @override
  String get followDisableNotifications => 'Desactivar notificaciones';

  @override
  String get followEnableNotifications => 'Activar notificaciones';

  @override
  String get followRename => 'Renombrar';

  @override
  String followNewPosts(num count, String label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label: $count posts nuevos',
      one: '1 post nuevo',
    );
    return '$_temp0';
  }

  @override
  String followSelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suscripciones',
      one: '1 suscripción',
    );
    return '$_temp0';
  }

  @override
  String followAlias(String? alias) {
    return 'alias $alias';
  }

  @override
  String historySelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas',
      one: '1 entrada',
    );
    return '$_temp0';
  }

  @override
  String historyEntriesDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas del historial eliminadas',
      one: 'Entrada del historial eliminada',
    );
    return '$_temp0';
  }

  @override
  String get historyClear => 'Borrar historial';

  @override
  String get historyClearSubtitle => 'Eliminar todas las entradas';

  @override
  String get historyClearConfirm => '¿Borrar el historial?';

  @override
  String get historyClearConfirmBody =>
      'Todas las entradas del historial se eliminarán para siempre. Esta acción no se puede deshacer.';

  @override
  String get historyClearAction => 'Borrar';

  @override
  String get historyLimit => 'Límite del historial';

  @override
  String historyLimitEnableBody(String amount, num months) {
    return 'Al activar el límite, se eliminan automáticamente las entradas que superen $amount y las anteriores a $months meses.';
  }

  @override
  String get historyLimitTitle => 'Limitar historial';

  @override
  String historyLimitOn(String amount, num months) {
    return 'Se guardan entradas de los últimos $months meses y como máximo $amount entradas.';
  }

  @override
  String get historyLimitOff => 'historial ilimitado';

  @override
  String get historyEntries => 'Entradas';

  @override
  String get historyType => 'Tipo';

  @override
  String get historyItems => 'Elementos';

  @override
  String get historySearches => 'Búsquedas';

  @override
  String get historyWikis => 'Wikis';

  @override
  String get historyUsers => 'Usuarios';

  @override
  String get historyEmpty => 'El historial está vacío';

  @override
  String get historyFailedToLoad => 'No se pudo cargar el historial';

  @override
  String get historyNoDescription => 'sin descripción';

  @override
  String get historyHotPosts => 'Posts populares';

  @override
  String historyLinkPost(num id) {
    return 'Post #$id';
  }

  @override
  String historyLinkUser(num id) {
    return 'Usuario #$id';
  }

  @override
  String historyLinkWiki(num id) {
    return 'Wiki #$id';
  }

  @override
  String historyLinkUserByName(String id) {
    return 'Usuario $id';
  }

  @override
  String historyLinkWikiByName(String id) {
    return 'Wiki $id';
  }

  @override
  String historySearchQuery(String type, String query) {
    return '$type – $query';
  }

  @override
  String get historyWiki => 'Wiki';

  @override
  String get poolEmpty => 'No hay pools';

  @override
  String get poolFailedToLoadPools => 'No se pudieron cargar los pools';

  @override
  String get poolTitle => 'Nombre del pool';

  @override
  String get poolInfoPosts => 'posts';

  @override
  String get poolInfoId => 'ID';

  @override
  String get poolInfoActivity => 'actividad';

  @override
  String get poolInfoActive => 'activo';

  @override
  String get poolInfoInactive => 'inactivo';

  @override
  String get poolInfoCreated => 'creado';

  @override
  String get poolInfoUpdated => 'actualizado';

  @override
  String poolCopiedId(num id) {
    return 'ID del pool #$id copiado';
  }

  @override
  String poolLink(num id) {
    return 'Pool #$id';
  }

  @override
  String get poolFailedToLoadPool => 'No se pudo cargar el pool';

  @override
  String get poolNotFound => 'Pool no encontrado';

  @override
  String get poolOrder => 'Orden del pool';

  @override
  String get poolOldestFirst => 'Más antiguos primero';

  @override
  String get poolNewestFirst => 'Más nuevos primero';

  @override
  String get poolReaderMode => 'Modo lectura del pool';

  @override
  String get poolReaderLargeImages => 'imágenes grandes';

  @override
  String get poolReaderNormalGrid => 'cuadrícula normal';

  @override
  String get topicsTitle => 'Temas';

  @override
  String get topicHideTagEdits => 'Ocultar ediciones de etiquetas';

  @override
  String get topicTagEditsHidden => 'ocultas';

  @override
  String get topicTagEditsVisible => 'visibles';

  @override
  String topicLink(num id) {
    return 'Tema #$id';
  }

  @override
  String get topicFailedToLoadTopic => 'No se pudo cargar el tema';

  @override
  String get topicNotFound => 'Tema no encontrado';

  @override
  String get topicEmpty => 'No hay temas';

  @override
  String get topicFailedToLoadTopics => 'No se pudieron cargar los temas';

  @override
  String get topicInfoReplies => 'respuestas';

  @override
  String get topicInfoId => 'ID';

  @override
  String topicCopiedId(num id) {
    return 'ID del tema #$id copiado';
  }

  @override
  String get topicInfoLocked => 'cerrado';

  @override
  String get topicInfoYes => 'sí';

  @override
  String get topicInfoNo => 'no';

  @override
  String get topicInfoCreated => 'creado';

  @override
  String get topicInfoUpdated => 'actualizado';

  @override
  String get filterTags => 'Etiquetas';

  @override
  String get loginRequired => 'Necesitas iniciar sesión para esta acción.';

  @override
  String get actionChooseIdentity => 'Elegir cuenta';

  @override
  String get dateToday => 'Hoy';

  @override
  String get dateYesterday => 'Ayer';

  @override
  String detailCommentsButton(num count) {
    return 'Comentarios ($count)';
  }

  @override
  String get detailFile => 'Archivo';

  @override
  String get detailSources => 'Fuentes';

  @override
  String get detailNoSources => 'sin fuentes';

  @override
  String get detailChildren => 'Descendientes';

  @override
  String get detailDeletion => 'Motivo de eliminación';

  @override
  String get detailBlacklisted => 'En la lista negra';

  @override
  String get detailNoArtist => 'sin artista';

  @override
  String detailPoolPosts(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts',
      one: '1 post',
    );
    return '$_temp0';
  }

  @override
  String postCopiedId(num id) {
    return 'ID del post #$id copiado';
  }

  @override
  String postUpvoteFailed(num id) {
    return 'No se pudo votar positivamente el post #$id';
  }

  @override
  String postDownvoteFailed(num id) {
    return 'No se pudo votar negativamente el post #$id';
  }

  @override
  String postAddFavoriteFailed(num id) {
    return 'No se pudo añadir el post #$id a favoritos';
  }

  @override
  String postRemoveFavoriteFailed(num id) {
    return 'No se pudo quitar el post #$id de favoritos';
  }

  @override
  String get editorSection => 'Sección';

  @override
  String get editorQuote => 'Cita';

  @override
  String get editorCode => 'Código';

  @override
  String get editorSpoiler => 'Spoiler';

  @override
  String get editorBold => 'Negrita';

  @override
  String get editorItalic => 'Cursiva';

  @override
  String get editorUnderlined => 'Subrayado';

  @override
  String get editorStrikethrough => 'Tachado';

  @override
  String get editorPreviewPlaceholder => 'Aquí aparecerá tu texto';

  @override
  String get editorWrite => 'Escribir';

  @override
  String get editorPreview => 'Vista previa';

  @override
  String get editorTypeHere => 'Escribe aquí…';

  @override
  String get tagNoTags => 'sin etiquetas';

  @override
  String get tagFailedToLoadTags => 'No se pudieron cargar las etiquetas';

  @override
  String get tagUnableToRetrieveWiki => 'no se pudo obtener el wiki';

  @override
  String get tagNoWikiEntry => 'sin entrada de wiki';

  @override
  String get tagCategoryGeneral => 'Generales';

  @override
  String get tagCategorySpecies => 'Especies';

  @override
  String get tagCategoryCharacter => 'Personajes';

  @override
  String get tagCategoryCopyright => 'Copyright';

  @override
  String get tagCategoryMeta => 'Meta';

  @override
  String get tagCategoryLore => 'Lore';

  @override
  String get tagCategoryArtist => 'Artistas';

  @override
  String get tagCategoryContributor => 'Colaboradores';

  @override
  String get tagCategoryInvalid => 'No válidas';

  @override
  String editDescriptionTitle(num postId) {
    return 'Descripción del post #$postId';
  }

  @override
  String get editDescriptionHint => 'Introduce la descripción del post…';

  @override
  String get editInvalidNumber => 'Formato numérico no válido';

  @override
  String get editInvalidParent => 'Post ascendente no válido';

  @override
  String get editParentIdLabel => 'ID del post ascendente (opcional)';

  @override
  String get editParentIdHint => 'ID del post ascendente';

  @override
  String get editReasonLabel => 'Motivo de la edición (opcional)';

  @override
  String get editReasonHint => '¿Por qué editas este post?';

  @override
  String editSourcesTitle(num postId) {
    return 'Fuentes del post #$postId';
  }

  @override
  String get editTagsHint => 'etiquetas separadas por espacios';

  @override
  String editTagPreviewFailed(String error) {
    return 'Error al cargar la vista previa de la etiqueta: $error';
  }

  @override
  String get editTagStatusNew => 'nueva';

  @override
  String get editTagStatusInvalid => 'no válida';

  @override
  String get editTagStatusEmpty => 'vacía';

  @override
  String get editTagStatusUnderused => 'poco usada';

  @override
  String reportCommentSuccess(num id) {
    return 'Comentario #$id reportado';
  }

  @override
  String reportCommentFailed(num id) {
    return 'No se pudo reportar el comentario #$id';
  }

  @override
  String reportReplySuccess(num id) {
    return 'Respuesta #$id reportada';
  }

  @override
  String reportReplyFailed(num id) {
    return 'No se pudo reportar la respuesta #$id';
  }

  @override
  String reportUserSuccess(num id) {
    return 'Usuario #$id reportado';
  }

  @override
  String reportUserFailed(num id) {
    return 'No se pudo reportar al usuario #$id';
  }

  @override
  String reportPostSuccess(num id) {
    return 'Post #$id reportado';
  }

  @override
  String reportPostFailed(num id) {
    return 'No se pudo reportar el post #$id';
  }

  @override
  String get reportTypeRequired => 'El tipo es obligatorio';

  @override
  String get reportReason => 'Motivo';

  @override
  String get reportReasonRequired => 'El motivo es obligatorio';

  @override
  String get reportSubmitted => 'Reporte enviado';

  @override
  String get reportSubmitFailed => 'No se pudo enviar el reporte';

  @override
  String get reportTypeRating => 'Uso indebido de la clasificación';

  @override
  String get reportTypeFile => 'Archivo malicioso';

  @override
  String get reportTypeSource => 'Fuente maliciosa';

  @override
  String get reportTypeDescription => 'Uso indebido de la descripción';

  @override
  String get reportTypeNote => 'Uso indebido de las notas';

  @override
  String get reportTypeTagging => 'Uso indebido de etiquetas';

  @override
  String get reportTypeRatingBody =>
      'La clasificación de esta obra está mal indicada.';

  @override
  String get reportTypeFileBody =>
      'El archivo contiene código malicioso o un archivo comprimido oculto. No se refiere al contenido de la imagen en sí.';

  @override
  String get reportTypeSourceBody =>
      'Una o más de las fuentes indicadas llevan a páginas maliciosas o a contenido de pago.';

  @override
  String get reportTypeDescriptionBody =>
      'La descripción contiene contenido malicioso o fue alterada con material ofensivo.';

  @override
  String get reportTypeNoteBody =>
      'Las notas de este post son incorrectas, resultan ofensivas o son inadecuadas de algún otro modo.';

  @override
  String get reportTypeTaggingBody =>
      'Una o más etiquetas de este post no son válidas, o se eliminaron etiquetas válidas.';

  @override
  String flagPostSuccess(num id) {
    return 'Post #$id marcado';
  }

  @override
  String flagPostFailed(num id) {
    return 'No se pudo marcar el post #$id';
  }

  @override
  String get flagParentId => 'ID del post ascendente';

  @override
  String get flagParentIdRequired => 'El ID del post ascendente es obligatorio';

  @override
  String get flagParentIdInvalid =>
      'El ID del post ascendente debe ser un número';

  @override
  String get flagTypeUploadingGuidelines => 'No cumple las normas de subida';

  @override
  String get flagTypeYoungHuman =>
      'Personaje humanoide joven en situaciones explícitas';

  @override
  String get flagTypeDnpArtist =>
      'El artista de este post está en la lista de no publicar';

  @override
  String get flagTypePayContent =>
      'Contenido de sitios de pago, comercial o por suscripción';

  @override
  String get flagTypeTrace => 'Calco de la obra de otro artista';

  @override
  String get flagTypePreviouslyDeleted => 'Eliminado anteriormente';

  @override
  String get flagTypeRealPorn => 'Pornografía con personas reales';

  @override
  String get flagTypeCorrupt => 'El archivo está dañado, roto o no funciona';

  @override
  String get flagTypeInferior => 'Duplicado o versión inferior de otro post';

  @override
  String get flagTypeUploadingGuidelinesBody =>
      'Este post no cumple los estándares del sitio, ya sea en valor artístico, calidad de imagen o relevancia.\nLas preferencias personales no cuentan aquí. Si el contenido te desagrada, usa la [[e621:blacklist|lista negra]].';

  @override
  String get flagTypeYoungHumanBody =>
      'Los posts con personajes humanos o humanoides en situaciones sexuales o desnudos explícitos no se permiten en este sitio.';

  @override
  String get flagTypeDnpArtistBody =>
      'Algunos artistas han pedido que no se publiquen sus obras aquí y tienen el estado de [[avoid_posting|no publicar]].\nEste estado puede tener condiciones; consulta [[conditional_dnp]] para más información';

  @override
  String get flagTypePayContentBody =>
      'No alojamos contenido de sitios de pago ni contenido comercial de ningún tipo. Esto incluye filtraciones de Patreon y repeticiones de sitios piratas.';

  @override
  String get flagTypeTraceBody =>
      'Los calcos de obras de otros artistas no se admiten en este sitio. Inspirarse en algo está bien; copiar directamente el trabajo ajeno, no.\nDeja más información en los comentarios o marca el original como post ascendente si existe en este sitio.';

  @override
  String get flagTypePreviouslyDeletedBody =>
      'Los posts normalmente se eliminan por un motivo, y volver a subir contenido eliminado no está permitido.\nDeja más información en los comentarios o marca el post original como ascendente de este.';

  @override
  String get flagTypeRealPornBody =>
      'Los posts con pornografía de personas reales no se permiten en este sitio en absoluto. Sin excepciones.\nTen en cuenta que sí se permiten imágenes con fotografías reales no eróticas.';

  @override
  String get flagTypeCorruptBody =>
      'Algo de este post no funciona bien. Puede ser un vídeo roto o una imagen dañada.\nEn cualquier caso, describe la situación en los comentarios para evitar confusiones.';

  @override
  String get flagTypeInferiorBody =>
      'Ya existe en el sitio una versión mejor de este post.\nEsto incluye imágenes de mayor calidad (más grandes, menos comprimidas), pero también versiones «corregidas» donde el artista arregló errores visuales.\nTen en cuenta que las ediciones y versiones alternativas no entran en esta categoría.';

  @override
  String get taskCancelAll => 'Cancelar todo';

  @override
  String get taskClearDone => 'Quitar terminadas';

  @override
  String get taskClearSelection => 'Deseleccionar';

  @override
  String get taskCancel => 'Cancelar';

  @override
  String get taskDismiss => 'Descartar';

  @override
  String get taskNoTasks => 'No hay tareas';

  @override
  String get taskFailedToLoadTasks => 'No se pudieron cargar las tareas';

  @override
  String taskSelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas',
      one: '1 tarea',
    );
    return '$_temp0';
  }

  @override
  String get taskTabDownloading => 'Descargando';

  @override
  String get taskTabLocal => 'Local';

  @override
  String get taskGroupCanceled => 'Cancelado';

  @override
  String get taskLocalEmpty =>
      'Las descargas completadas guardan aquí una copia lista para compartir';

  @override
  String get taskLocalMissing => 'El archivo en caché ya no está';

  @override
  String get taskClearLocal => 'Vaciar caché local';

  @override
  String get taskShareCache => 'Compartir';

  @override
  String get taskDeleteCache => 'Eliminar';

  @override
  String get taskGroupActive => 'Activas';

  @override
  String get taskGroupFailed => 'Fallidas';

  @override
  String get taskActionDownload => 'descarga';

  @override
  String get taskActionFavorite => 'añadir a favoritos';

  @override
  String get taskActionUnfavorite => 'quitar de favoritos';

  @override
  String get taskDownloadRunning => 'descargando';

  @override
  String get taskFavoriteRunning => 'añadiendo a favoritos';

  @override
  String get taskUnfavoriteRunning => 'quitando de favoritos';

  @override
  String get taskDownloadCompleted => 'descargado';

  @override
  String get taskFavoriteCompleted => 'añadido a favoritos';

  @override
  String get taskUnfavoriteCompleted => 'quitado de favoritos';

  @override
  String taskQueuedTo(String action) {
    return 'en cola para $action';
  }

  @override
  String taskFailedTo(String action) {
    return '$action falló';
  }

  @override
  String taskCanceledAction(String action) {
    return '$action cancelada';
  }

  @override
  String taskTileTitle(String label, num id) {
    return 'Post #$id: $label';
  }

  @override
  String followNotificationBody(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¡$count posts nuevos!',
      one: '¡1 post nuevo!',
    );
    return '$_temp0';
  }

  @override
  String get followNotificationSummary => '¡Posts nuevos!';

  @override
  String get followNotificationHiddenBody =>
      'Tus etiquetas seguidas tienen posts nuevos.';

  @override
  String get followHideNotificationContent =>
      'Ocultar contenido de notificaciones';

  @override
  String get followHideNotificationContentHint =>
      'Se ocultan títulos, vistas previas y miniaturas de las notificaciones';

  @override
  String get notificationStaleIdentity =>
      'Esta notificación pertenece a una cuenta que ya no está en este dispositivo.';

  @override
  String get followChannelName => 'Suscripciones de etiquetas';

  @override
  String get followChannelDescription =>
      'Notificaciones de las etiquetas que sigues';

  @override
  String get hostUnavailableTitle => 'Sitio no disponible';

  @override
  String hostUnavailableBody(String host) {
    return '¡Parece que $host no está disponible!';
  }

  @override
  String get hostUnavailableResolveHint =>
      'Resuelve el problema en la ventana del navegador que se abrirá.\n\nSe guardará la cookie del CAPTCHA de Cloudflare.';

  @override
  String get hostUnavailableResolve => 'Resolver';

  @override
  String hostUnavailableWaitBody(String host) {
    return '\nEspera a que $host resuelva la situación por su parte.';
  }

  @override
  String get downloadChooseFolder => 'Elegir carpeta';

  @override
  String downloadGalleryUnsupportedFormat(String format) {
    return 'La fototeca no admite archivos $format; este archivo no se puede guardar';
  }

  @override
  String get searchFilterTitle => 'Filtros';

  @override
  String get searchFilterQueryLabel => 'Consulta actual:';

  @override
  String get filterSectionSort => 'Orden';

  @override
  String get filterSectionContent => 'Contenido';

  @override
  String get filterSectionTime => 'Fecha y estado';

  @override
  String get filterSectionMedia => 'Multimedia';

  @override
  String get filterSectionOther => 'Otros';

  @override
  String get searchFilterReset => 'Restablecer filtros';

  @override
  String get dtextParsingFailed => 'No se pudo analizar el DText';

  @override
  String get filteredShow => 'Mostrar';

  @override
  String get filteredHide => 'Ocultar';

  @override
  String get selectOptions => 'Seleccionar opciones...';

  @override
  String get databaseNotE1547 =>
      'Este archivo no es una base de datos de e1547.';

  @override
  String get adultGateTitle => 'Un trámite rápido';

  @override
  String get adultGateBody =>
      'Esta aplicación te mete de lleno en e621 y su espejo para todas las edades e926, una comunidad de arte solo para adultos. Confirma que tienes la edad legal donde vives. Nosotros te creemos; los abogados, no tanto.';

  @override
  String get adultGateConfirm => 'Por supuesto — tengo 18 o más';

  @override
  String get adultGateDeny => 'Llévame de vuelta';

  @override
  String get databaseExportPasswordLabel => 'Contraseña (opcional)';

  @override
  String get databaseExportPasswordHint =>
      'Cifra el archivo exportado. Déjalo vacío para exportar sin cifrar.';

  @override
  String get databaseImportEncryptedTitle => 'Base de datos cifrada';

  @override
  String get databaseImportPasswordLabel => 'Contraseña';

  @override
  String get databaseImportWrongPassword =>
      'Contraseña incorrecta o archivo dañado.';

  @override
  String get actionUnlock => 'DESBLOQUEAR';

  @override
  String get editorDiscardTitle => '¿Descartar los cambios?';

  @override
  String get editorDiscardBody => 'Tus cambios no se han enviado.';

  @override
  String get editorDiscardConfirm => 'Descartar';

  @override
  String get editorContinueEditing => 'Seguir editando';

  @override
  String postListGoingToPage(num page) {
    return 'Yendo a la página $page';
  }

  @override
  String get actionRetry => 'Reintentar';

  @override
  String get selectionQueueDownloadsFailed =>
      'No se pudieron encolar las descargas';

  @override
  String get selectionQueueFavoritesFailed =>
      'No se pudieron encolar los favoritos';

  @override
  String get taskBubbleDone => 'Hecho';

  @override
  String get taskBubbleCanceled => 'Cancelado';

  @override
  String taskBubbleFailures(int completed, int failed) {
    return '$completed completadas, $failed fallidas';
  }

  @override
  String get taskBubbleSaving => 'Guardando';

  @override
  String get taskBubbleWorking => 'En curso';

  @override
  String taskFailureRetention(int days) {
    return 'Las tareas fallidas se conservan durante $days días antes de limpiarse.';
  }

  @override
  String get taskErrorHintDirectory =>
      'La carpeta de guardado no existe o es de solo lectura. Elige de nuevo la carpeta de descargas.';

  @override
  String get taskErrorHintAuth =>
      'El servidor rechazó esta cuenta. Comprueba tu inicio de sesión e inténtalo de nuevo.';

  @override
  String get taskErrorHintNetwork =>
      'La transferencia falló. Inténtalo de nuevo cuando la red vuelva.';

  @override
  String get taskErrorHintSaving =>
      'No se pudo guardar en la galería. Comprueba el espacio libre e inténtalo de nuevo.';

  @override
  String get taskErrorHintUnknown =>
      'La tarea falló. Reinténtalo o abre sus detalles.';

  @override
  String get adultGateDeniedBody =>
      'Esta aplicación abre solo para adultos. Nada continúa aquí sin confirmar que tienes la edad legal.';

  @override
  String get refreshCompleted => 'Completado';

  @override
  String get refreshFailed => 'Error al actualizar';

  @override
  String get settingsSwipeToClose => 'Deslizar para cerrar';

  @override
  String get swipeToCloseOn => 'desliza hacia abajo para cerrar';

  @override
  String get swipeToCloseOff => 'botones y gesto atrás';

  @override
  String get postDeleted => 'El post fue eliminado';

  @override
  String get postUnavailable => 'El post no está disponible';

  @override
  String postUnsupportedFiles(Object ext) {
    return 'Los archivos $ext no son compatibles';
  }

  @override
  String get postUnsupportedOpen => 'Abrir';

  @override
  String get thumbnailSize => 'Tamaño de tarjeta';

  @override
  String get tileSmall => 'Pequeño';

  @override
  String get tileMedium => 'Mediano';

  @override
  String get tileLarge => 'Grande';

  @override
  String get settingsLayoutMirror => 'Espejar la disposición';

  @override
  String get settingsLayoutMirrorHint =>
      'Voltea toda la disposición hacia el lado de tu mano preferida. El texto sigue leyéndose en su propia dirección.';

  @override
  String get gridDensity => 'Densidad de la cuadrícula';

  @override
  String get gridDensityAuto => 'Automática';

  @override
  String get gridDensityDense => 'Densa';

  @override
  String get gridDensityLoose => 'Holgada';

  @override
  String get duplicateDownloadTitle => 'Ya descargado';

  @override
  String duplicateDownloadBody(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'las',
      one: 'la',
    );
    return '$count de las obras seleccionadas ya se han descargado antes. ¿Volver a descargar$_temp0?';
  }

  @override
  String get duplicateDownloadDontAsk => 'No volver a preguntar';

  @override
  String get databaseExportBody =>
      'Elige qué contiene la copia de seguridad. Los inicios de sesión solo viajan en un archivo cifrado.';

  @override
  String get databaseExportKeepLogins => 'Inicios de sesión y claves API';

  @override
  String get databaseExportKeepLoginsHint =>
      'Solo se incluyen en un archivo cifrado';

  @override
  String get databaseExportKeepHistory => 'Historial';

  @override
  String get databaseExportKeepFollows => 'Suscripciones';

  @override
  String get databaseExportLoginsNeedPassword =>
      'Los inicios de sesión necesitan una contraseña de cifrado';

  @override
  String get databaseExportPasswordTooShort =>
      'La contraseña debe tener al menos 4 caracteres';

  @override
  String get poolsTitle => 'Pools';

  @override
  String get translationTranslating => 'Traduciendo…';

  @override
  String get updaterInstalling => 'Iniciando el instalador…';

  @override
  String get updaterDownloadRetry => 'Reintentar';

  @override
  String get updaterDownloadConnecting => 'Conectando…';

  @override
  String updaterDownloadCount(String received, String total, String percent) {
    return '$received de $total ($percent)';
  }

  @override
  String updaterDownloadSize(String size) {
    return 'Tamaño de la descarga: $size';
  }

  @override
  String get updaterInstallHandedOver =>
      'El instalador del sistema ha tomado el control — termina la actualización allí.';

  @override
  String get updaterErrorDigest =>
      'La descarga no coincide con la suma de verificación. Puede haberse corrompido en el camino — inténtalo de nuevo.';

  @override
  String get updaterErrorDownload => 'La descarga falló.';

  @override
  String get updaterErrorNetwork => 'La red falló.';

  @override
  String get updaterErrorSignature =>
      'El paquete descargado está firmado con una clave distinta y no puede instalarse sobre esta app.';

  @override
  String get updaterErrorNoInstaller =>
      'No hay ningún instalador de paquetes disponible en este dispositivo.';

  @override
  String get updaterErrorFileMissing =>
      'El archivo descargado ya no está. Descárgalo de nuevo.';

  @override
  String get updaterErrorInstall => 'La instalación falló.';

  @override
  String get sectionRecommendations => 'Recomendaciones';

  @override
  String get sectionDisplay => 'Pantalla e idioma';

  @override
  String get sectionMedia => 'Cuadrícula y multimedia';

  @override
  String get sectionInteractionsDownloads => 'Interacciones y descargas';

  @override
  String get userUploads => 'Subidas';

  @override
  String get loginRequiredReportUser =>
      '¡Necesitas iniciar sesión para reportar usuarios!';

  @override
  String userFavoritesPrivate(String user) {
    return '$user mantiene sus favoritos en privado';
  }

  @override
  String get userSectionFavorites => 'Favoritos';

  @override
  String get settingsClipboardLinkDetection =>
      'Detección de enlaces en el portapapeles';

  @override
  String get settingsClipboardLinkDetectionOn =>
      'Detectar enlaces de e621 en el portapapeles al volver a la app y ofrecer abrirlos';

  @override
  String get settingsClipboardLinkDetectionOff =>
      'Detección de enlaces en el portapapeles desactivada';

  @override
  String clipboardLinkDetected(String link) {
    return 'Enlace detectado: $link';
  }

  @override
  String blockSinglePost(String entry) {
    return 'Bloquear solo esta publicación ($entry)';
  }

  @override
  String blockSelectedPostsConfirm(int count) {
    return '¿Bloquear $count publicaciones seleccionadas?';
  }

  @override
  String blockedPostsCount(int count) {
    return '$count publicación(es) bloqueada(s)';
  }

  @override
  String get blockSelectedPostsFailed =>
      'Error al bloquear las publicaciones seleccionadas';

  @override
  String get artistTagBlockTitle =>
      'Bloquear artistas automáticamente por etiqueta';

  @override
  String get artistTagBlockEnableTitle =>
      'Activar el bloqueo automático de artistas por etiqueta';

  @override
  String get artistTagBlockEnableSubtitle =>
      'Bloquear automáticamente todas las publicaciones de un artista que haya publicado algún tag detonador';

  @override
  String get artistTagBlockTriggersTitle => 'Etiquetas detonadoras';

  @override
  String get artistTagBlockTriggersSubtitle =>
      'p. ej., ai_generated, ai_assisted';

  @override
  String get artistTagBlockAddLabel => 'Añadir etiqueta detonadora';

  @override
  String get artistTagBlockAddHint =>
      'Introduce una etiqueta, p. ej. ai_generated';

  @override
  String artistTagBlockArtistsHeader(int count) {
    return 'Artistas bloqueados automáticamente ($count)';
  }

  @override
  String get cleanupInvalidFavoritesTitle => 'Limpiar favoritos no válidos';

  @override
  String get cleanupInvalidFavoritesSubtitle =>
      'Buscar y eliminar favoritos borrados o no válidos';

  @override
  String get cleanupScanFailed => 'Error al escanear';

  @override
  String get cleanupScanningTitle => 'Escaneando favoritos';

  @override
  String cleanupScanProgress(int pages, int found) {
    return '$pages página(s) escaneada(s), se encontraron $found publicaciones no válidas...';
  }

  @override
  String get cleanupDoneTitle => 'Escaneo completado';

  @override
  String get cleanupNoneFound =>
      'No se encontraron favoritos borrados o no válidos.';

  @override
  String get cleanupConfirmTitle => 'Favoritos no válidos encontrados';

  @override
  String cleanupConfirmBody(int count) {
    return 'Se encontraron $count favoritos borrados o no válidos. ¿Eliminarlos ahora?';
  }

  @override
  String cleanupActionButton(int count) {
    return 'Eliminar ($count)';
  }

  @override
  String cleanupRemovedSnack(int count) {
    return '$count favorito(s) no válido(s) eliminado(s)';
  }

  @override
  String cleanupDeletedNote(int count) {
    return '$count de ellos están borrados y no se pueden volver a marcar.';
  }

  @override
  String cleanupScanPartial(int pages) {
    return 'Solo se verificaron las últimas $pages página(s).';
  }

  @override
  String get settingsEyeCareCountdown => 'Cuenta regresiva de descanso visual';

  @override
  String get settingsEyeCareCountdownSubtitle =>
      'Mostrar el tiempo restante hasta el próximo recordatorio de descanso visual';

  @override
  String get settingsEyeCareInterval => 'Intervalo de recordatorio';

  @override
  String settingsEyeCareIntervalValue(int minutes) {
    return 'Cada $minutes min';
  }

  @override
  String get eyeCareCardTitle => 'Hora de descansar la vista';

  @override
  String eyeCareCardBody(int minutes) {
    return 'Llevas $minutes min mirando la pantalla. Mira a 6 metros de distancia durante 20 segundos y parpadea suavemente.';
  }

  @override
  String get eyeCareCardSnooze => 'Recordar en 5 min';

  @override
  String get eyeCareCardDone => 'Entendido';

  @override
  String get postNoteTitle => 'Nota';

  @override
  String get postNoteHint =>
      'Añade un recordatorio, nota de verificación o comentario...';

  @override
  String get postNoteSave => 'Guardar nota';

  @override
  String get postNoteDelete => 'Eliminar nota';

  @override
  String get postNoteSaved => 'Nota guardada';

  @override
  String get postNoteDeleted => 'Nota eliminada';

  @override
  String get collectionsTitle => 'Colecciones';

  @override
  String get collectionsSubtitle => 'Organiza publicaciones en grupos locales';

  @override
  String get collectionsCreate => 'Nueva colección';

  @override
  String get collectionsRename => 'Renombrar colección';

  @override
  String get collectionsDelete => 'Eliminar colección';

  @override
  String collectionsDeleteConfirm(String name) {
    return '¿Eliminar la colección «$name»? Tus favoritos del sitio no se tocan.';
  }

  @override
  String get collectionsNameHint => 'p. ej., verificación de bugs, favoritos';

  @override
  String get collectionsEmpty => 'Aún no hay colecciones';

  @override
  String collectionsCount(int count) {
    return '$count publicación(es)';
  }

  @override
  String get collectionsAddTo => 'Añadir a colección';

  @override
  String get collectionsUpdated => 'Colecciones actualizadas';

  @override
  String get collectionsRemoveFrom => 'Quitar de la colección';

  @override
  String get collectionsEmptyPosts => 'Esta colección está vacía';

  @override
  String get settingsSearchTooltip => 'Buscar en ajustes';

  @override
  String get settingsSearchHint => 'Buscar ajustes...';

  @override
  String get settingsSearchEmpty => 'No hay ajustes que coincidan';

  @override
  String get settingsRecommendationMode => 'Modo de recomendación';

  @override
  String get recommendationModeFocused => 'Enfocado';

  @override
  String get recommendationModeFocusedDesc =>
      '~70 % de gustos familiares y artistas seguidos (hasta 4 por artista/página)';

  @override
  String get recommendationModeBalanced => 'Equilibrado';

  @override
  String get recommendationModeBalancedDesc =>
      '~50 % de gusto personal + 50 % de descubrimiento (hasta 2 por artista/página)';

  @override
  String get recommendationModeExplore => 'Explorar';

  @override
  String get recommendationModeExploreDesc =>
      '~70 % de descubrimiento sin seguir (hasta 1 por artista/página)';

  @override
  String get settingsRecommendationFilterSeen => 'Ocultar publicaciones vistas';

  @override
  String get settingsRecommendationFilterSeenOn =>
      'Ocultar publicaciones que ya están en el historial local';

  @override
  String get settingsRecommendationFilterSeenOff =>
      'Las publicaciones ya vistas pueden reaparecer';

  @override
  String get translationTempSwitchTitle => 'Cambiar motor temporalmente';

  @override
  String get translationTempSwitchHint =>
      'Aplica solo a esta sesión sin cambiar los ajustes globales';

  @override
  String get translationDefaultBadge => 'Predeterminado';

  @override
  String get translationTempActive => 'temporal';

  @override
  String get translationRestoreDefault => 'Restablecer';

  @override
  String get diagTitle => 'Diagnóstico';

  @override
  String get diagCopyAll => 'Copiar todo el diagnóstico';

  @override
  String get diagSectionApp => 'Aplicación';

  @override
  String get diagSectionSystem => 'Sistema y tiempo de ejecución';

  @override
  String get diagSectionDisplay => 'Pantalla';

  @override
  String get diagSectionPreferences => 'Preferencias clave';

  @override
  String get diagAppName => 'Nombre de la app';

  @override
  String get diagVersion => 'Versión';

  @override
  String get diagPackageName => 'Nombre del paquete';

  @override
  String get diagBuildMode => 'Modo de compilación';

  @override
  String get diagInstallSource => 'Origen de instalación';

  @override
  String get diagDeveloper => 'Desarrollador';

  @override
  String get diagOS => 'Sistema operativo';

  @override
  String get diagOSVersion => 'Versión del sistema';

  @override
  String get diagLocale => 'Región del sistema';

  @override
  String get diagProcessors => 'Núcleos de CPU';

  @override
  String get diagDartVersion => 'Tiempo de ejecución de Dart';

  @override
  String get diagScreenSize => 'Resolución lógica';

  @override
  String get diagPixelRatio => 'Densidad de píxeles';

  @override
  String get diagTextScale => 'Escala de texto';

  @override
  String get diagBrightness => 'Brillo de la plataforma';

  @override
  String get diagPrivacyNote =>
      'Este informe no incluye tokens de cuenta, hashes de PIN ni claves de API de traducción.';

  @override
  String get translationServiceEdge => 'Microsoft Edge (gratis, sin clave)';

  @override
  String get translationDisclaimerTitle => 'Aviso sobre la traducción';

  @override
  String get translationDisclaimerBody =>
      'Al activarlo, el texto de la página actual se envía al servicio de traducción de terceros que elijas. Las traducciones automáticas son solo orientativas y pueden contener errores. Evita traducir información personal sensible.';

  @override
  String get translationDisclaimerDontShowAgain => 'No mostrar de nuevo';

  @override
  String get translationDisclaimerAccept => 'Activar';

  @override
  String get topicCreateTitle => 'Nuevo tema';

  @override
  String get topicCreateFieldTitle => 'Título';

  @override
  String get topicCreateFieldCategory => 'Categoría';

  @override
  String get topicCreateFieldBody => 'Contenido';

  @override
  String get topicCreateTitleRequired => 'El título es obligatorio';

  @override
  String get topicCreateBodyRequired => 'El contenido es obligatorio';

  @override
  String get topicCreateSuccess => 'Tema creado';

  @override
  String get topicCreateFailed => 'Error al crear el tema';

  @override
  String get showMore => 'Mostrar más';

  @override
  String get showLess => 'Mostrar menos';

  @override
  String get edited => '(editado)';

  @override
  String userUploadsOf(String user) {
    return 'Subidas de $user';
  }

  @override
  String get translationEndpointInsecureTitle => 'Endpoint HTTP sin cifrar';

  @override
  String get translationEndpointInsecureBody =>
      'Este endpoint no es https ni está en este dispositivo. Tu clave de API y cada texto traducido viajan sin cifrar por la red.';

  @override
  String get voteUp => 'Votar a favor';

  @override
  String get voteDown => 'Votar en contra';

  @override
  String get actionBackspace => 'Borrar';

  @override
  String onboardingDots(int page, int count) {
    return 'Página $page de $count';
  }

  @override
  String get settingsNotificationsDenied =>
      'Las notificaciones están desactivadas';

  @override
  String get settingsNotificationsDeniedSubtitle =>
      'Se rechazaron las notificaciones de follows y seguirán en silencio hasta que se permitan en los ajustes del sistema.';

  @override
  String get settingsOpenSystemSettings => 'Abrir ajustes del sistema';

  @override
  String get machineTranslatedLanguage => 'traducido automáticamente';

  @override
  String get settingsIncognitoKeyboardStrict =>
      'Modo estricto para teclados antiguos';

  @override
  String get settingsIncognitoKeyboardStrictHint =>
      'Fuerza un teclado de contraseña en los campos de una línea; algunos teclados antiguos ignoran el interruptor de incógnito';

  @override
  String get navUpload => 'Subir';

  @override
  String get uploadPageTitle => 'Subir publicación';

  @override
  String get uploadSignInRequired =>
      'Inicia sesión con una cuenta con clave de API para subir publicaciones';

  @override
  String get uploadSelectFile => 'Seleccionar imagen o vídeo';

  @override
  String get uploadClearFile => 'Quitar archivo';

  @override
  String get uploadRatingSafe => 'Seguro (s)';

  @override
  String get uploadRatingQuestionable => 'Cuestionable (q)';

  @override
  String get uploadRatingExplicit => 'Explícito (e)';

  @override
  String get uploadTagsLabel => 'Etiquetas (separadas por espacios)';

  @override
  String get uploadSourcesLabel => 'Fuentes (una por línea)';

  @override
  String get uploadParentIdLabel => 'ID de publicación padre (opcional)';

  @override
  String get uploadDescriptionLabel => 'Descripción (opcional)';

  @override
  String get uploadAsPending => 'Enviar como pendiente';

  @override
  String get uploadCancelAction => 'Cancelar subida';

  @override
  String get uploadSubmitAction => 'Subir';

  @override
  String get uploadCanceled => 'Subida cancelada';

  @override
  String get uploadErrorNoFile => 'No se ha seleccionado ningún archivo';

  @override
  String get uploadErrorFileMissing => 'El archivo seleccionado no existe';

  @override
  String get uploadErrorFileEmpty => 'El archivo seleccionado está vacío';

  @override
  String get uploadErrorFileTooLarge =>
      'El archivo seleccionado supera el límite de tamaño';

  @override
  String uploadErrorBadExtension(String extension) {
    return 'Extensión de archivo no compatible: .$extension';
  }

  @override
  String get uploadErrorNoTags => 'Se requiere al menos una etiqueta';

  @override
  String uploadErrorBadRating(String rating) {
    return 'Clasificación no válida: $rating';
  }

  @override
  String get uploadErrorBadParentId =>
      'El ID de publicación padre debe ser positivo';

  @override
  String get uploadProcessing =>
      'Subida enviada: seguirá procesándose en el servidor. Consulta su estado en la página de subidas.';

  @override
  String get taskUnhideAction => 'Dejar de ocultar (exportar a la galería)';

  @override
  String get taskUnhideExported => 'Mostrado y exportado a la galería';

  @override
  String get taskUnhideMissing => 'Archivo en caché local no encontrado';

  @override
  String get taskUnhideFailed => 'Error al exportar, inténtalo de nuevo';

  @override
  String get taskSelectAction => 'Seleccionar';

  @override
  String get settingsHideDownloads => 'Ocultar descargas de la galería';

  @override
  String get settingsHideDownloadsOn =>
      'Las descargas se guardan en el almacenamiento privado de la app';

  @override
  String get settingsHideDownloadsOff =>
      'Las descargas se exportan a la galería del sistema';

  @override
  String get taskDeleteCacheTitle => 'Eliminar descarga';

  @override
  String get taskDeleteLocalFile => 'Eliminar también el archivo local';

  @override
  String get taskUnhideExport => 'Mostrar (exportar a la galería)';

  @override
  String get followCategoryAll => 'Todo';

  @override
  String get followCategoryPool => 'Pools';

  @override
  String get followCategorySingle => 'Artistas / Individual';

  @override
  String get followCategoryQuery => 'Consultas de etiquetas';

  @override
  String get downloadNotificationChannel => 'Descargas';

  @override
  String get downloadNotificationCompleted => 'Completado';

  @override
  String get downloadNotificationFailed => 'Error en la descarga';

  @override
  String get settingsDisableFullscreenVideoSwipe =>
      'Desactivar deslizamiento en video a pantalla completa';

  @override
  String get settingsDisableFullscreenVideoSwipeOn =>
      'Evita cambiar accidentalmente a otras publicaciones';

  @override
  String get settingsDisableFullscreenVideoSwipeOff =>
      'Desliza para cambiar de publicación';

  @override
  String get videoLockTooltip => 'Bloquear controles de video';

  @override
  String get videoUnlockTooltip => 'Desbloquear controles de video';

  @override
  String uploadTagsSanitized(String tags) {
    return 'Se eliminaron etiquetas no válidas o duplicadas: $tags';
  }

  @override
  String editorDraftsTooltip(int max) {
    return 'Borradores (hasta $max)';
  }

  @override
  String editorDraftsTitle(int count, int max) {
    return 'Borradores ($count/$max)';
  }

  @override
  String get editorDraftsSaveCurrent => 'Guardar borrador actual';

  @override
  String get editorDraftsEmpty => 'No hay borradores guardados';

  @override
  String get feedbackPromptTitle => '¿Te gusta la aplicación?';

  @override
  String feedbackPromptBody(String appName) {
    return 'Llevas un tiempo usando $appName. Si te resulta útil, considera darle una estrella en GitHub.';
  }

  @override
  String get feedbackPromptSettingsHint =>
      'Siempre puedes enviar comentarios desde la página «Acerca de» en el menú lateral.';

  @override
  String get feedbackPromptNever => 'No volver a mostrar';

  @override
  String get feedbackPromptReportBug => 'Informar error';

  @override
  String get feedbackPromptStar => 'Dar Star en GitHub';

  @override
  String get followEditFailed =>
      '¡No se pudieron actualizar las suscripciones!';

  @override
  String get uploadDraftsTitle => 'Borradores de subida';

  @override
  String get uploadDraftsEmpty => 'No hay borradores guardados';

  @override
  String uploadDraftsCount(int count, int max) {
    return '$count / $max borradores guardados';
  }

  @override
  String get uploadDraftReasonManual => 'Manual';

  @override
  String get uploadDraftReasonPrecheck => 'Revisión';

  @override
  String get uploadDraftReasonQuota => 'Límite alcanzado';

  @override
  String get uploadDraftSavedNotice => 'Guardado en borradores';

  @override
  String get uploadSaveDraftAction => 'Guardar borrador';

  @override
  String get uploadSimulateAction => 'Vista previa';

  @override
  String get uploadSimulateTitle => 'Revisión y vista previa';

  @override
  String get uploadSimulateSubtitle =>
      'Publicación simulada: no se envía al servidor.';

  @override
  String get uploadBackToEditAction => 'Volver';

  @override
  String get uploadPrecheckPassed =>
      'Todas las comprobaciones locales pasaron.';

  @override
  String uploadPrecheckWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avisos',
      one: '1 aviso',
    );
    return '$_temp0';
  }

  @override
  String uploadWarningLowTags(int count, int min) {
    return 'Solo $count etiquetas (se recomiendan al menos $min).';
  }

  @override
  String get uploadWarningMissingSource => 'Sin URL de fuente (recomendado).';

  @override
  String uploadWarningDnpTag(String tags) {
    return 'Etiqueta de lista DNP detectada: $tags';
  }

  @override
  String get uploadPendingShortcutTitle => 'Mis subidas pendientes';

  @override
  String get uploadPendingShortcutSubtitle => 'Buscar user:me status:pending';

  @override
  String get uploadPendingViewAction => 'Pendientes';

  @override
  String uploadQuotaStatus(int pending, int limit) {
    return 'Pendientes: $pending / Límite: $limit';
  }

  @override
  String get uploadQuotaUnlimited => 'Límite de subida: exento';

  @override
  String get uploadQuotaAutoDraftNotice =>
      'Límite alcanzado: guardado automáticamente como borrador.';
}
