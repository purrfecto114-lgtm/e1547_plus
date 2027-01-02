// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'e1547';

  @override
  String get failedToLoad => 'Échec du chargement';

  @override
  String get malformedLink =>
      'Ce lien est mal formé et ne peut pas être ouvert.';

  @override
  String get blockedLink =>
      'Ce lien n\'est pas un lien web et ne peut pas être ouvert.';

  @override
  String get nothingToSeeHere => 'Rien à voir ici';

  @override
  String get loading => 'Chargement...';

  @override
  String get actionCancel => 'ANNULER';

  @override
  String get actionContinue => 'Continuer';

  @override
  String get actionOk => 'OK';

  @override
  String get actionTryAgain => 'Réessayer';

  @override
  String get actionDownload => 'TÉLÉCHARGER';

  @override
  String get actionImport => 'IMPORTER';

  @override
  String get actionExport => 'EXPORTER';

  @override
  String get actionClear => 'VIDER';

  @override
  String get actionUndo => 'Annuler';

  @override
  String get actionRestartNow => 'REDÉMARRER';

  @override
  String get failedToLoadSuggestions => 'Échec du chargement des suggestions';

  @override
  String selectionItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
    );
    return '$_temp0';
  }

  @override
  String get actionAbort => 'Abandonner';

  @override
  String get actionSelectAll => 'Tout sélectionner';

  @override
  String fileSavedAs(String name) {
    return 'Fichier enregistré sous $name';
  }

  @override
  String get copiedToClipboard => 'Copié dans le presse-papiers';

  @override
  String get saveFile => 'Enregistrer le fichier';

  @override
  String get filterTooltip => 'Filtrer';

  @override
  String get rangeInvalidFormat => 'Format invalide';

  @override
  String get failedToInitialize => 'Échec de l\'initialisation';

  @override
  String get navHome => 'Accueil';

  @override
  String get navHot => 'Populaires';

  @override
  String get navRecommended => 'Recommandé';

  @override
  String get navSearch => 'Recherche';

  @override
  String get navFavorites => 'Favoris';

  @override
  String get navTimeline => 'Chronologie';

  @override
  String get navSubscriptions => 'Abonnements';

  @override
  String get navBookmarks => 'Signets';

  @override
  String get navPools => 'Pools';

  @override
  String get navForum => 'Forum';

  @override
  String get navHistory => 'Historique';

  @override
  String get navTasks => 'Tâches';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get navAbout => 'À propos';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get sectionAccount => 'Compte';

  @override
  String get sectionUser => 'Utilisateur';

  @override
  String get sectionSecurity => 'Sécurité';

  @override
  String get sectionStorage => 'Stockage';

  @override
  String get sectionDevelopment => 'Développement';

  @override
  String get settingsBlacklist => 'Liste noire';

  @override
  String get blacklistEnable => 'Activer la liste noire';

  @override
  String get blacklistEnableHint =>
      'Désactivée, la liste noire ne masque plus rien';

  @override
  String get updaterPendingTitle =>
      'La mise à jour téléchargée n\'a pas encore été installée';

  @override
  String get updaterPendingAction => 'Installer';

  @override
  String get translationQuotaExhausted =>
      'Le quota quotidien du moteur de traduction est épuisé. Il se rétablit de lui-même, ou choisissez un autre moteur.';

  @override
  String tagsBlocked(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tags bloqués',
      one: '1 tag bloqué',
    );
    return '$_temp0';
  }

  @override
  String get settingsFollows => 'Abonnements';

  @override
  String searchesFollowed(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recherches suivies',
      one: '1 recherche suivie',
    );
    return '$_temp0';
  }

  @override
  String get settingsHistory => 'Historique';

  @override
  String pagesVisited(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages visitées',
      one: '1 page visitée',
    );
    return '$_temp0';
  }

  @override
  String get settingsTheme => 'Thème';

  @override
  String get themeDark => 'sombre';

  @override
  String get themeAmoled => 'amoled';

  @override
  String get themeLight => 'clair';

  @override
  String get themeBlue => 'bleu';

  @override
  String get themeSystem => 'système';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get languageSystemDefault => 'Langue du système';

  @override
  String get settingsHandedness => 'Main préférée';

  @override
  String get handRight => 'Main droite';

  @override
  String get handLeft => 'Main gauche';

  @override
  String get settingsHandednessHint =>
      'Les boutons et actions rapides passent à portée de cette main.';

  @override
  String get thumbnailQuality => 'Qualité des miniatures';

  @override
  String get settingsQuilt => 'Mosaïque';

  @override
  String get gridTitle => 'Grille';

  @override
  String get quiltSquare => 'tuiles carrées';

  @override
  String get quiltVertical => 'tuiles étendues verticalement';

  @override
  String get settingsPostInfo => 'Infos des posts';

  @override
  String get settingsEyeCare => 'Rappel de repos des yeux';

  @override
  String get settingsEyeCareSubtitle =>
      'Fait clignoter un masque sombre toutes les 20 minutes';

  @override
  String get settingsRotateVideos => 'Pivoter les vidéos selon leur format';

  @override
  String get settingsRotateVideosOnHint =>
      'Une vidéo horizontale fait pivoter l’écran en lecture plein écran';

  @override
  String get settingsRotateVideosOffHint =>
      'Les vidéos suivent l’orientation de l’appareil';

  @override
  String get postInfoShown => 'infos sur les tuiles';

  @override
  String get postInfoHidden => 'tuiles image uniquement';

  @override
  String get settingsDownloadLocation => 'Emplacement de téléchargement';

  @override
  String get settingsTranslation => 'Traduction (Beta)';

  @override
  String get translationEnabled => 'Traduire les publications et commentaires';

  @override
  String get translationDisclaimer =>
      'Les traductions sont générées par machine et peuvent être inexactes ou maladroites. Elles ne remplacent pas le texte original.';

  @override
  String get translationEnabledHint =>
      'Afficher la description et les commentaires dans la langue de l\'application';

  @override
  String get settingsTranslationService => 'Moteur';

  @override
  String get translationServiceGoogle => 'Moteur intégré';

  @override
  String get translationServiceCustom => 'Moteur personnel (compatible OpenAI)';

  @override
  String get translationServiceDeepl => 'DeepL';

  @override
  String get translationServiceLibreTranslate => 'LibreTranslate';

  @override
  String get translationServiceGemini => 'Gemini';

  @override
  String get translationServiceMicrosoft => 'Microsoft Translator';

  @override
  String get translationServiceMyMemory => 'MyMemory (gratuit)';

  @override
  String get translationContactEmail => 'E-mail de contact (facultatif)';

  @override
  String get translationMymemoryQuotaHint =>
      'L\'usage anonyme est plafonné à 5000 caractères par jour ; un e-mail le porte à 50000';

  @override
  String get translationServiceGlm => 'GLM (gratuit)';

  @override
  String get translationTranslatePost => 'Traduire cette publication';

  @override
  String get translationShowOriginal => 'Afficher l\'original';

  @override
  String get translationEndpoint => 'Point de terminaison';

  @override
  String get translationModel => 'Modèle';

  @override
  String get translationApiKey => 'Clé d\'API';

  @override
  String get translationCategoryDescription => 'Descriptions';

  @override
  String get translationCategoryComment => 'Commentaires';

  @override
  String get translationCategoryLabel => 'Étiquettes';

  @override
  String get translationGlmKeyHint =>
      'Une clé de compte Zhipu gratuite — inscrivez-vous sur open.bigmodel.cn';

  @override
  String get menuSeeAll => 'Tout voir';

  @override
  String get translationApiKeyOptional => 'Clé d\'API (facultative)';

  @override
  String get translationRegion => 'Région';

  @override
  String get translationFailed => 'Échec de la traduction';

  @override
  String get translationImportTitle => 'Importer des descriptions de tags';

  @override
  String get translationImportDescription =>
      'Choisissez un fichier JSON de noms et descriptions de tags.';

  @override
  String get translationImportButton => 'Importer';

  @override
  String get translationImportEmpty =>
      'Le fichier ne contenait aucune description lisible.';

  @override
  String get translationImportTooLarge =>
      'Le fichier est trop volumineux pour être importé';

  @override
  String translationImportDone(int count) {
    return '$count descriptions importées.';
  }

  @override
  String get settingsCacheSize => 'Taille du cache';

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
      'Valeur par défaut : 256 MiB sur les téléphones et tablettes, et 1 GiB sur les ordinateurs. Choisissez une taille ci-dessous pour la régler manuellement ; réduire le plafond libère immédiatement les entrées excédentaires.';

  @override
  String get settingsClearCache => 'Vider le cache';

  @override
  String get clearCacheBody =>
      'Toutes les images et fichiers mis en cache sont supprimés et retéléchargés lors de la navigation.';

  @override
  String cacheCleared(String size) {
    return '$size libérés';
  }

  @override
  String get settingsUpvoteFavorites => 'Upvoter les favoris';

  @override
  String get upvoteFavoritesOn => 'upvoter et mettre en favori';

  @override
  String get upvoteFavoritesOff => 'mettre en favori seulement';

  @override
  String get settingsVideoVolume => 'Volume des vidéos';

  @override
  String get videoMuted => 'muet';

  @override
  String get videoWithSound => 'avec le son';

  @override
  String get videoSilent => 'sans audio';

  @override
  String videoSeekSeconds(Object seconds) {
    return '$seconds secondes';
  }

  @override
  String get videoResSource => 'Source';

  @override
  String get videoResNote =>
      'Les vidéos ne sont pas toujours disponibles dans les tailles standard ; la taille la plus proche de la sélection est utilisée.';

  @override
  String get qualityLow => 'Basse';

  @override
  String get qualityMedium => 'Moyenne';

  @override
  String get qualityHigh => 'Haute';

  @override
  String get settingsAutoLoadVideos => 'Précharger les vidéos voisines';

  @override
  String get autoLoadVideosOn =>
      'les vidéos voisines de celle que vous ouvrez se chargent à l\'avance';

  @override
  String get autoLoadVideosOff =>
      'les vidéos se chargent uniquement à l\'ouverture';

  @override
  String get autoLoadVideosDialogTitle => 'Précharger les vidéos voisines ?';

  @override
  String get autoLoadVideosDialogBody =>
      'Ouvrir une vidéo télécharge aussi intégralement les vidéos voisines. Cela peut consommer beaucoup de données sur les connexions limitées.';

  @override
  String get videoQuality => 'Qualité vidéo';

  @override
  String get videoSpeed => 'Vitesse de lecture';

  @override
  String get videoPlayback => 'Vitesse et qualité de lecture';

  @override
  String get settingsSecureDisplay => 'Affichage sécurisé';

  @override
  String get secureDisplayOn => 'écran protégé';

  @override
  String get secureDisplayOff => 'écran visible';

  @override
  String get settingsIncognitoKeyboard => 'Clavier incognito';

  @override
  String get enabled => 'activé';

  @override
  String get disabled => 'désactivé';

  @override
  String get settingsPinLock => 'Verrouillage PIN';

  @override
  String get pinEnabled => 'PIN activé';

  @override
  String get pinDisabled => 'PIN désactivé';

  @override
  String get settingsBiometricLock => 'Verrouillage biométrique';

  @override
  String get biometricsEnabled => 'biométrie activée';

  @override
  String get biometricsDisabled => 'biométrie désactivée';

  @override
  String get biometricsUnavailable =>
      'aucun capteur biométrique trouvé sur cet appareil';

  @override
  String get biometricsNotEnrolled =>
      'capteur d\'empreintes trouvé, mais aucune empreinte enregistrée';

  @override
  String get biometricsRequiresPin =>
      'définissez d\'abord un code PIN : le verrou biométrique y revient si le capteur échoue';

  @override
  String get settingsUpdaterBeta => 'Dernières mises à jour';

  @override
  String get updaterBetaOn => 'Versions stables et préliminaires';

  @override
  String get updaterBetaOff => 'Versions stables uniquement';

  @override
  String get settingsDeveloperMode => 'Mode développeur';

  @override
  String get devOptionsShown => 'options affichées';

  @override
  String get devOptionsHidden => 'options masquées';

  @override
  String errorsLogged(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erreurs enregistrées',
      one: '1 erreur enregistrée',
    );
    return '$_temp0';
  }

  @override
  String get settingsDatabase => 'Base de données';

  @override
  String get databaseExporting => 'Export de la base de données...';

  @override
  String get databaseExported => 'Base de données exportée avec succès';

  @override
  String get databaseExportFailed => 'Échec de l\'export';

  @override
  String get databaseExport => 'Exporter';

  @override
  String get databaseImporting => 'Import de la base de données...';

  @override
  String databaseInvalidFile(String error) {
    return 'Fichier de base de données invalide : $error';
  }

  @override
  String databaseImportFailed(String error) {
    return 'Échec de l\'import : $error';
  }

  @override
  String get databaseImportTooLarge =>
      'Ce fichier est trop volumineux pour être importé.';

  @override
  String get databaseImportTitle => 'Importer une base de données';

  @override
  String get databaseRestartTitle => 'Redémarrage requis';

  @override
  String get databaseRestartBody =>
      'L\'application doit redémarrer pour appliquer les modifications.';

  @override
  String get databaseImport => 'Importer';

  @override
  String get lockEnterPin => 'Saisis le PIN';

  @override
  String get lockEnterNewPin => 'Saisis le nouveau PIN';

  @override
  String get lockConfirmNewPin => 'Confirme le nouveau PIN';

  @override
  String get lockFailedAuth => 'Échec de l\'authentification';

  @override
  String get lockPleaseAuth => 'Merci de t\'authentifier';

  @override
  String get lockRetry => 'Réessayer';

  @override
  String get lockBiometricReason => 'Authentifie-toi pour déverrouiller.';

  @override
  String get lockBiometricFailure =>
      'Échec grave de l\'authentification biométrique';

  @override
  String get lockWrongPin => 'Code PIN incorrect';

  @override
  String get lockPinMismatch => 'Les codes PIN ne correspondent pas';

  @override
  String lockPinCooldown(int seconds) {
    return 'Trop de tentatives, réessayez dans $seconds s';
  }

  @override
  String get aboutVersion => 'Version';

  @override
  String get updaterFetching => 'Recherche de mises à jour...';

  @override
  String get updaterCheckFailed => 'Échec de la vérification des mises à jour';

  @override
  String get updaterNewest => 'Tu as déjà la dernière version';

  @override
  String updaterNewer(String version) {
    return 'Une nouvelle version est disponible : $version';
  }

  @override
  String get updaterNewerHeader => 'Une nouvelle version est disponible : ';

  @override
  String get updaterInstallAction => 'Installer';

  @override
  String get updaterInstallRetry => 'Réessayer l’installation';

  @override
  String get updaterDownloadDone =>
      'Téléchargement vérifié. Installer maintenant ?';

  @override
  String get updaterDownloading => 'Téléchargement de la nouvelle version…';

  @override
  String get updaterDownloadTitle => 'Téléchargement de la mise à jour';

  @override
  String get aboutExperimentalPlatform => 'Plateforme expérimentale';

  @override
  String get aboutExperimentalBody =>
      'Cette plateforme n\'est pas prise en charge. Attends-toi à des bugs et à des fonctionnalités manquantes.';

  @override
  String get aboutGitHub => 'GitHub';

  @override
  String get aboutIssues => 'Signaler un problème';

  @override
  String get aboutUpstream => 'Projet original';

  @override
  String get aboutUpstreamBody =>
      'Cette application est un fork de clragon/e1547';

  @override
  String get aboutDiscord => 'Discord';

  @override
  String get aboutForum => 'Forum';

  @override
  String aboutForumTopic(num id) {
    return 'Sujet e621 #$id';
  }

  @override
  String get aboutWebsite => 'Site web';

  @override
  String get aboutKofi => 'Ko-fi';

  @override
  String get aboutEmail => 'E-mail';

  @override
  String get aboutPlaystore => 'Playstore';

  @override
  String get aboutDonors => 'Donateurs';

  @override
  String get aboutDonorsThanks =>
      'Merci de m\'aider à maintenir le développement !';

  @override
  String get aboutDonorsFailed => 'Échec de la récupération des donateurs';

  @override
  String get aboutDonorsNotListed => 'Pas sur la liste ? Contacte-nous !';

  @override
  String get developerUnlocked => 'Tu es maintenant développeur !';

  @override
  String get databaseErrorLoading =>
      'Erreur de chargement de la base de données';

  @override
  String get databaseUnknownSize => 'Inconnue';

  @override
  String get databaseExportTitle => 'Exporter la base de données';

  @override
  String get databaseExportSubtitle =>
      'Enregistre une copie de sauvegarde de ta base de données';

  @override
  String get databaseImportSubtitle =>
      'Remplace la base de données actuelle par celle importée';

  @override
  String get databaseImportWarning =>
      'Cela remplacera ta base de données actuelle.\nToutes les données seront perdues. C\'est irréversible !';

  @override
  String get databaseImportNewerFile =>
      'Ce fichier a été créé par une version plus récente de l\'application et ne peut pas être importé.';

  @override
  String get databaseImportSanitized =>
      'Par sécurité, les identifiants enregistrés ont été retirés du fichier importé.';

  @override
  String get databaseImportKeepLoginsTitle =>
      'Restaurer les identifiants enregistrés ?';

  @override
  String get databaseImportKeepLoginsBody =>
      'Ce fichier a été déverrouillé avec son mot de passe et peut donc contenir les identifiants enregistrés du compte qui l\'a exporté. Les restaurer sur cet appareil ? Sinon, tous les comptes du fichier restent déconnectés.';

  @override
  String get databaseImportLoginsRestored =>
      'Les identifiants enregistrés du fichier chiffré ont été restaurés.';

  @override
  String databaseImportHostsWarning(String hosts) {
    return 'Attention : le fichier importé contient des comptes sur d\'autres sites : $hosts';
  }

  @override
  String get databaseImportCancelled => 'Import annulé';

  @override
  String get postsTitle => 'Posts';

  @override
  String favoritesOf(String user) {
    return 'Favoris de $user';
  }

  @override
  String get favoritesUnavailable =>
      'Les favoris ne sont pas disponibles pour les utilisateurs anonymes';

  @override
  String get favoriteOrder => 'Ordre des favoris';

  @override
  String get orderAdded => 'ordre d\'ajout';

  @override
  String get orderId => 'ordre par id';

  @override
  String get menuShare => 'Partager';

  @override
  String get menuDownload => 'Télécharger';

  @override
  String get menuBrowse => 'Parcourir';

  @override
  String get menuEdit => 'Modifier';

  @override
  String get menuComment => 'Commenter';

  @override
  String get menuReport => 'Signaler';

  @override
  String get menuFlag => 'Flaguer';

  @override
  String get actionOpen => 'Ouvrir';

  @override
  String get actionFollow => 'Suivre';

  @override
  String get actionUnfollow => 'Ne plus suivre';

  @override
  String get actionMute => 'Ignorer';

  @override
  String get actionNotify => 'Notifier';

  @override
  String get actionBookmark => 'Ajouter aux signets';

  @override
  String get actionUnbookmark => 'Retirer des signets';

  @override
  String get actionBlock => 'Bloquer';

  @override
  String get actionUnblock => 'Débloquer';

  @override
  String get actionRemove => 'Retirer';

  @override
  String get actionAdd => 'Ajouter';

  @override
  String get actionSubtract => 'Soustraire';

  @override
  String get upvoted => 'vous avez voté pour cette publication';

  @override
  String get favorited => 'vous avez mis cette publication en favori';

  @override
  String get tileFollowedArtist => 'Artiste suivi';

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
    );
    return '$_temp0';
  }

  @override
  String get noPosts => 'Aucun post';

  @override
  String get failedToLoadPosts => 'Échec du chargement des posts';

  @override
  String get offlineBanner =>
      'Tu es hors ligne. Affichage des données en cache.';

  @override
  String get offlineNoData => 'Tu es hors ligne';

  @override
  String postListPageSummary(num count, Object page) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts',
      one: '$count post',
    );
    return 'Page $page · $_temp0';
  }

  @override
  String get postListPageLimit =>
      'Tu as atteint la limite de pages du serveur. Merci d\'affiner tes termes de recherche.';

  @override
  String get postListJumpToPage => 'Aller à la page';

  @override
  String get postListJumpPageLabel => 'Numéro de page';

  @override
  String postListJumpPageRange(Object max) {
    return 'Saisissez un numéro de page entre 1 et $max';
  }

  @override
  String get loginRequiredVote => 'Vous devez être connecté pour voter !';

  @override
  String get loginRequiredFavorite =>
      'Vous devez être connecté pour ajouter aux favoris !';

  @override
  String get loginRequiredEdit =>
      'Tu dois être connecté pour modifier des posts !';

  @override
  String get loginRequiredComment => 'Tu dois être connecté pour commenter !';

  @override
  String get loginRequiredReport =>
      'Tu dois être connecté pour signaler des posts !';

  @override
  String get loginRequiredFlag =>
      'Tu dois être connecté pour flaguer des posts !';

  @override
  String postsBlocked(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts bloqués',
      one: '1 post bloqué',
    );
    return '$_temp0';
  }

  @override
  String get blacklistUpdateFailed =>
      'Échec de la mise à jour de la blacklist !';

  @override
  String get blacklistAddTag => 'Ajouter un tag';

  @override
  String get blacklistEditTag => 'Modifier le tag';

  @override
  String get denylistEntryDeleted => 'Entrée de la blacklist supprimée';

  @override
  String get denylistPresetAi => 'Bloquer le contenu IA';

  @override
  String get denylistPresetAiAdded => 'Contenu généré par IA bloqué';

  @override
  String get denylistPresetAiExisting =>
      'La liste noire couvre déjà le contenu IA';

  @override
  String get blacklistEmpty => 'Ta blacklist est vide';

  @override
  String get blacklistFilterHint => 'Filtrer la liste noire';

  @override
  String get blacklistNoMatch => 'Aucune entrée ne correspond au filtre';

  @override
  String get menuDelete => 'Supprimer';

  @override
  String get filterScore => 'Score';

  @override
  String get filterFavoriteCount => 'Nombre de favoris';

  @override
  String get filterSortBy => 'Trier par';

  @override
  String get filterNew => 'Nouveaux';

  @override
  String get filterRank => 'Rang';

  @override
  String get filterRandom => 'Aléatoire';

  @override
  String get filterDefault => 'Par défaut';

  @override
  String get filterRating => 'Notation';

  @override
  String get filterSafe => 'Sûr';

  @override
  String get filterQuestionable => 'Douteux';

  @override
  String get filterExplicit => 'Explicite';

  @override
  String get filterAll => 'Tous';

  @override
  String get filterPool => 'Pool';

  @override
  String get filterHasPool => 'A un pool';

  @override
  String get filterChild => 'Enfant';

  @override
  String get filterIsChildPost => 'Est un post enfant';

  @override
  String get filterParent => 'Parent';

  @override
  String get filterIsParentPost => 'Est un post parent';

  @override
  String get filterUploadDate => 'Date de mise en ligne';

  @override
  String get filterLastDay => 'Dernier jour';

  @override
  String get filterLastWeek => 'Dernière semaine';

  @override
  String get filterLastMonth => 'Dernier mois';

  @override
  String get filterLastYear => 'Dernière année';

  @override
  String get filterStatus => 'Statut';

  @override
  String get filterActive => 'Actif';

  @override
  String get filterPending => 'En attente';

  @override
  String get filterDeleted => 'Supprimé';

  @override
  String get filterFlagged => 'Flagué';

  @override
  String get filterAny => 'Tous';

  @override
  String get filterFileType => 'Type de fichier';

  @override
  String get filterUploader => 'Auteur du téléversement';

  @override
  String get filterWidth => 'Largeur';

  @override
  String get filterHeight => 'Hauteur';

  @override
  String get filterTagCount => 'Nombre de tags';

  @override
  String get filterTrue => 'Vrai';

  @override
  String get filterFalse => 'Faux';

  @override
  String get filterImages => 'Images';

  @override
  String get filterVideos => 'Vidéos';

  @override
  String get filterTitleContains => 'Le titre contient';

  @override
  String get filterCategory => 'Catégorie';

  @override
  String get filterGeneral => 'Général';

  @override
  String get filterSiteBugReports =>
      'Bugs du site & demandes de fonctionnalités';

  @override
  String get filterTagWikiProjects => 'Projets et questions tags/wiki';

  @override
  String get filterTagAliasSuggestions =>
      'Suggestions d\'alias et d\'implications de tags';

  @override
  String get filterArtTalk => 'Discussion artistique';

  @override
  String get filterOffTopic => 'Hors sujet';

  @override
  String get filterE621Tools => 'Outils et applications e621';

  @override
  String get filterNewestFirst => 'Du plus récent';

  @override
  String get filterOldestFirst => 'Du plus ancien';

  @override
  String get filterSticky => 'Épinglé';

  @override
  String get filterIsSticky => 'Est épinglé';

  @override
  String get filterLocked => 'Verrouillé';

  @override
  String get filterIsLocked => 'Est verrouillé';

  @override
  String get filterDescription => 'Description';

  @override
  String get filterCreator => 'Créateur';

  @override
  String get filterIsActive => 'Est actif';

  @override
  String get filterSeries => 'Série';

  @override
  String get filterCollection => 'Collection';

  @override
  String get filterName => 'Nom';

  @override
  String get filterCreated => 'Créé';

  @override
  String get filterUpdated => 'Mis à jour';

  @override
  String get filterPostCount => 'Nombre de posts';

  @override
  String postUpdateFailed(num id) {
    return 'Échec de la mise à jour du post #$id';
  }

  @override
  String postUpdated(num id) {
    return 'Post #$id mis à jour';
  }

  @override
  String get failedToLoadPost => 'Échec du chargement du post';

  @override
  String get postNotFound => 'Post introuvable';

  @override
  String get commentsTitle => 'Commentaires';

  @override
  String commentsOfPost(num postId) {
    return 'Commentaires sur #$postId';
  }

  @override
  String get commentOrder => 'Ordre des commentaires';

  @override
  String get noComments => 'Aucun commentaire';

  @override
  String get failedToLoadComments => 'Échec du chargement des commentaires';

  @override
  String commentTitle(num id) {
    return 'Commentaire #$id';
  }

  @override
  String get failedToLoadComment => 'Échec du chargement du commentaire';

  @override
  String get commentNotFound => 'Commentaire introuvable';

  @override
  String commentEditorTitle(num postId) {
    return 'Commentaire sur #$postId';
  }

  @override
  String get commentSendFailed => 'Échec de l\'envoi du commentaire !';

  @override
  String get commentSent => 'Commentaire envoyé !';

  @override
  String get commentHidden => 'Ce commentaire est masqué';

  @override
  String commentUpvoteFailed(num id) {
    return 'Échec de l\'upvote du commentaire #$id';
  }

  @override
  String commentDownvoteFailed(num id) {
    return 'Échec du downvote du commentaire #$id';
  }

  @override
  String get commentLoginRequiredEdit =>
      'Tu dois être connecté pour modifier des commentaires !';

  @override
  String get commentLoginRequiredReply =>
      'Tu dois être connecté pour répondre aux commentaires !';

  @override
  String get commentLoginRequiredReport =>
      'Tu dois être connecté pour signaler des commentaires !';

  @override
  String commentCopiedId(num id) {
    return 'id du commentaire #$id copié';
  }

  @override
  String get warningUserWarned =>
      'L\'utilisateur a reçu un avertissement pour ce message';

  @override
  String get warningUserRecorded =>
      'L\'utilisateur a reçu une mention à son dossier pour ce message';

  @override
  String get warningUserBanned => 'L\'utilisateur a été banni pour ce message';

  @override
  String get repliesTitle => 'Réponses';

  @override
  String get replyOrder => 'Ordre des réponses';

  @override
  String replyTitle(num id) {
    return 'Réponse #$id';
  }

  @override
  String get failedToLoadReply => 'Échec du chargement de la réponse';

  @override
  String get replyNotFound => 'Réponse introuvable';

  @override
  String replyEditorTitle(num topicId) {
    return 'Réponse sur #$topicId';
  }

  @override
  String get replySendFailed => 'Échec de l\'envoi de la réponse !';

  @override
  String get replySent => 'Réponse envoyée !';

  @override
  String get replyHidden => 'Cette réponse est masquée';

  @override
  String get replyLoginRequiredEdit =>
      'Tu dois être connecté pour modifier des réponses !';

  @override
  String get replyLoginRequiredReply => 'Tu dois être connecté pour répondre !';

  @override
  String get replyLoginRequiredReport =>
      'Tu dois être connecté pour signaler des réponses !';

  @override
  String replyCopiedId(num id) {
    return 'id de la réponse #$id copié';
  }

  @override
  String get menuReply => 'Répondre';

  @override
  String get menuCopyId => 'Copier l\'ID';

  @override
  String get menuRefresh => 'Rafraîchir';

  @override
  String get actionCopy => 'Copier';

  @override
  String get actionSave => 'Enregistrer';

  @override
  String get actionShow => 'Afficher';

  @override
  String get actionHide => 'Masquer';

  @override
  String get actionCannotBeUndone => 'Cette action est irréversible.';

  @override
  String get info => 'Info';

  @override
  String wikiTitle(String idOrTitle) {
    return 'Wiki $idOrTitle';
  }

  @override
  String get failedToLoadWiki => 'Échec du chargement du wiki';

  @override
  String get wikiNotFound => 'Wiki introuvable';

  @override
  String wikiCopiedId(num id) {
    return 'id du wiki #$id copié';
  }

  @override
  String get wikiInfoId => 'id';

  @override
  String get wikiInfoAlias => 'alias';

  @override
  String get wikiInfoCreated => 'créé';

  @override
  String get wikiInfoUpdated => 'mis à jour';

  @override
  String get wikiInfoLocked => 'verrouillé';

  @override
  String get wikiInfoYes => 'oui';

  @override
  String get wikiInfoNo => 'non';

  @override
  String get userSectionAbout => 'À propos';

  @override
  String get userSectionInfo => 'Infos';

  @override
  String userTitle(String idOrName) {
    return 'Utilisateur $idOrName';
  }

  @override
  String get failedToLoadUser => 'Échec du chargement de l\'utilisateur';

  @override
  String get userNotFound => 'Utilisateur introuvable';

  @override
  String get userComission => 'Commission';

  @override
  String get userId => 'id';

  @override
  String get userJoined => 'inscrit';

  @override
  String get userRank => 'rang';

  @override
  String get userPosts => 'posts';

  @override
  String get userEdits => 'modifications';

  @override
  String get userStatus => 'statut';

  @override
  String get userPermissions => 'autorisations';

  @override
  String get userFeedback => 'évaluations';

  @override
  String get userUploadSlots => 'créneaux d’envoi';

  @override
  String get userUploadKarma => 'karma d’envoi';

  @override
  String get userNoteEdits => 'éditions de notes';

  @override
  String get userWikiEdits => 'éditions du wiki';

  @override
  String get userArtistEdits => 'éditions d’artistes';

  @override
  String get userPoolEdits => 'éditions de pools';

  @override
  String get userFavorites => 'favoris';

  @override
  String get userComments => 'commentaires';

  @override
  String get userForum => 'forum';

  @override
  String userCopiedId(num id) {
    return 'id de l\'utilisateur #$id copié';
  }

  @override
  String get logsTitle => 'Journaux';

  @override
  String logsTitleDate(String date) {
    return 'Journaux - $date';
  }

  @override
  String selectionLogsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count journaux',
    );
    return '$_temp0';
  }

  @override
  String selectionLogsFilesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers de journal',
    );
    return '$_temp0';
  }

  @override
  String get logsLevels => 'Niveaux';

  @override
  String get logsRecording => 'Enregistrement';

  @override
  String get logsVerbose => 'Détaillé';

  @override
  String get logsVerboseAll => 'tous les niveaux enregistrés';

  @override
  String logsVerboseMinimum(String level) {
    return '$level et plus';
  }

  @override
  String get logFilesTitle => 'Fichiers de journal';

  @override
  String get failedToLoadLogFiles =>
      'Échec du chargement des fichiers de journal !';

  @override
  String get noLogFiles => 'Aucun fichier de journal disponible !';

  @override
  String get logsLive => 'En direct';

  @override
  String get noLogs => 'Aucun journal';

  @override
  String get failedToReadLog => 'Échec de la lecture du journal';

  @override
  String get noErrorsLogged => 'Aucune erreur enregistrée';

  @override
  String logsErrorsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erreurs',
      one: '1 erreur',
    );
    return '$_temp0';
  }

  @override
  String get logsAll => 'Tous les journaux';

  @override
  String get logsDismissAll => 'Tout ignorer';

  @override
  String logsDeleteTitle(num count) {
    return 'Supprimer $count fichiers de journal ?';
  }

  @override
  String get identityAccounts => 'Comptes';

  @override
  String get identityAdd => 'Ajouter un compte';

  @override
  String get identityEdit => 'Modifier le compte';

  @override
  String get identityRemoveTitle => 'Retirer le compte ?';

  @override
  String get identityRemoveBody =>
      'Toutes ses données seront définitivement supprimées, y compris l\'historique et les abonnements.';

  @override
  String get identityAnonymous => 'Anonyme';

  @override
  String get identityCredentialsRejected =>
      'Le site a refusé ces identifiants. Vérifiez votre nom d\'utilisateur et votre clé d\'API.';

  @override
  String get identityVerifyUnreachable =>
      'Impossible de contacter le site pour vérifier ces identifiants.';

  @override
  String get identityDuplicate =>
      'Tu as déjà une identité avec cet hôte et ce nom d\'utilisateur.';

  @override
  String identityLoginFailed(String reason) {
    return 'Échec de la connexion.\n$reason';
  }

  @override
  String get identityLoginCheckDetails =>
      'Vérifie ta connexion réseau et tes identifiants';

  @override
  String get identitySite => 'Site';

  @override
  String get identityHostRequired => 'Tu dois fournir une URL d\'hôte.';

  @override
  String get identityHostInvalid => 'URL d\'hôte invalide';

  @override
  String get identityHostReadOnly =>
      'Le site ne peut pas être modifié. Ajoute un nouveau compte pour en utiliser un autre.';

  @override
  String get identityUsernameLabel => 'Nom d\'utilisateur';

  @override
  String get identityUsernameRequired =>
      'Tu dois fournir un nom d\'utilisateur.';

  @override
  String get identityApikeyLabel => 'Clé API';

  @override
  String get identityApikeyHelp => 'Où trouver ma clé API ?';

  @override
  String get identityApikeyRequired =>
      'Tu dois fournir une clé API.\np. ex. 1ca1d165e973d7f8d35b7deb7a2ae54c';

  @override
  String get identityApikeyInvalid =>
      'La clé API est une séquence de 24 ou 32 caractères parmi a-z et 0-9\np. ex. 1ca1d165e973d7f8d35b7deb7a2ae54c';

  @override
  String get identitySignupPrompt => 'Pas encore de compte ? Inscris-toi ici';

  @override
  String get identityHostHint => 'Le site qui héberge ton compte et tes posts.';

  @override
  String get identityInsecureHostBody =>
      'Cette adresse utilise http:// : votre identifiant et votre clé d’API circulent non chiffrés sur le réseau. N’importe qui sur le même réseau pourrait les lire. Ne continuez que sur des réseaux de confiance.';

  @override
  String get identityInsecureHostTitle =>
      'Continuer avec un site non sécurisé ?';

  @override
  String get identitySignIn => 'Se connecter';

  @override
  String get identityGuest => 'Invité';

  @override
  String get identityLogin => 'Connexion';

  @override
  String get identityBrowseAnonymously => 'Naviguer anonymement';

  @override
  String identityConnecting(String host, String username) {
    return 'Connexion à $host en tant que $username…';
  }

  @override
  String identityActivateFailed(Object error) {
    return 'Échec de l\'activation de l\'identité : $error';
  }

  @override
  String traitsActivateFailed(Object error) {
    return 'Échec de l\'activation des traits : $error';
  }

  @override
  String get failedToLoadIdentities => 'Échec du chargement des identités';

  @override
  String get onboardingBack => 'Retour';

  @override
  String get onboardingNext => 'Suivant';

  @override
  String onboardingWelcomeTitle(String app) {
    return 'Bienvenue sur $app';
  }

  @override
  String get onboardingWelcomeBody => 'Un navigateur de boorus sophistiqué.';

  @override
  String get onboardingThemeTitle => 'Choisis ton style';

  @override
  String get onboardingThemeBody =>
      'Essaie-en un. Tu pourras toujours changer d\'avis plus tard.';

  @override
  String get onboardingQualityTitle => 'Ajustez vos médias';

  @override
  String get onboardingQualityBody =>
      'Choisissez le poids des vidéos et des miniatures. Vous pourrez changer cela plus tard dans les réglages.';

  @override
  String get onboardingLoginTitle => 'Connecte un compte';

  @override
  String get onboardingLanguageTitle => 'Choisis une langue';

  @override
  String get followAddToSubscriptions => 'Ajouter aux abonnements';

  @override
  String get followNoSubscriptions => 'Aucun abonnement';

  @override
  String get followFailedToLoadSubscriptions =>
      'Échec du chargement des abonnements';

  @override
  String get followAddToBookmarks => 'Ajouter aux signets';

  @override
  String get followNoBookmarks => 'Aucun signet';

  @override
  String get followFailedToLoadBookmarks => 'Échec du chargement des signets';

  @override
  String get followUnseenPosts => 'posts non vus';

  @override
  String followMarkPostsSeen(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'marquer $count posts comme vus',
      one: 'marquer 1 post comme vu',
    );
    return '$_temp0';
  }

  @override
  String get followNoUnseenPosts => 'aucun post non vu';

  @override
  String get followShowUnseenFirst => 'afficher les non-vus en premier';

  @override
  String get followFilteringUnseen => 'filtrage des non-vus';

  @override
  String get followAllPostsShown => 'tous les posts affichés';

  @override
  String get followForceSync => 'Forcer la synchronisation';

  @override
  String get followSyncAllFollows => 'synchroniser tous les abonnements';

  @override
  String followSyncingFollows(String progress) {
    return 'synchronisation des abonnements... $progress';
  }

  @override
  String get followEditorTitle => 'Modifier les abonnements';

  @override
  String get followSubscribe => 'S\'abonner';

  @override
  String get followEditPrompt => 'Modifier l\'abonnement';

  @override
  String get followTitlePrompt => 'Titre de l\'abonnement';

  @override
  String get followMarkAsRead => 'Marquer comme lu';

  @override
  String get followDisableNotifications => 'Désactiver les notifications';

  @override
  String get followEnableNotifications => 'Activer les notifications';

  @override
  String get followRename => 'Renommer';

  @override
  String followNewPosts(num count, String label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label nouveaux posts',
      one: '1 nouveau post',
    );
    return '$_temp0';
  }

  @override
  String followSelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abonnements',
      one: '1 abonnement',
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
      other: '$count entrées',
      one: '1 entrée',
    );
    return '$_temp0';
  }

  @override
  String historyEntriesDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées d\'historique supprimées',
      one: '1 entrée d\'historique supprimée',
    );
    return '$_temp0';
  }

  @override
  String get historyClear => 'Effacer l\'historique';

  @override
  String get historyClearSubtitle => 'Supprimer toutes les entrées';

  @override
  String get historyClearConfirm => 'Effacer l\'historique ?';

  @override
  String get historyClearConfirmBody =>
      'Toutes les entrées de l\'historique seront définitivement supprimées. Cette action est irréversible.';

  @override
  String get historyClearAction => 'Effacer';

  @override
  String get historyLimit => 'Limite d\'historique';

  @override
  String historyLimitEnableBody(String amount, num months) {
    return 'Activer la limite d\'historique signifie que toutes les entrées au-delà de $amount et toutes les entrées de plus de $months mois sont automatiquement supprimées.';
  }

  @override
  String get historyLimitTitle => 'Limiter l\'historique';

  @override
  String historyLimitOn(String amount, num months) {
    return 'Limité aux $months derniers mois ou aux $amount dernières entrées.';
  }

  @override
  String get historyLimitOff => 'l\'historique est illimité';

  @override
  String get historyEntries => 'Entrées';

  @override
  String get historyType => 'Type';

  @override
  String get historyItems => 'Éléments';

  @override
  String get historySearches => 'Recherches';

  @override
  String get historyWikis => 'Wikis';

  @override
  String get historyUsers => 'Utilisateurs';

  @override
  String get historyEmpty => 'Ton historique est vide';

  @override
  String get historyFailedToLoad => 'Échec du chargement de l\'historique';

  @override
  String get historyNoDescription => 'aucune description';

  @override
  String get historyHotPosts => 'Posts populaires';

  @override
  String historyLinkPost(num id) {
    return 'Post #$id';
  }

  @override
  String historyLinkUser(num id) {
    return 'Utilisateur #$id';
  }

  @override
  String historyLinkWiki(num id) {
    return 'Wiki #$id';
  }

  @override
  String historyLinkUserByName(String id) {
    return '$id - Utilisateur';
  }

  @override
  String historyLinkWikiByName(String id) {
    return '$id - Wiki';
  }

  @override
  String historySearchQuery(String type, String query) {
    return '$type - $query';
  }

  @override
  String get historyWiki => 'Wiki';

  @override
  String get poolEmpty => 'Aucun pool';

  @override
  String get poolFailedToLoadPools => 'Échec du chargement des pools';

  @override
  String get poolTitle => 'Titre du pool';

  @override
  String get poolInfoPosts => 'posts';

  @override
  String get poolInfoId => 'id';

  @override
  String get poolInfoActivity => 'activité';

  @override
  String get poolInfoActive => 'actif';

  @override
  String get poolInfoInactive => 'inactif';

  @override
  String get poolInfoCreated => 'créé';

  @override
  String get poolInfoUpdated => 'mis à jour';

  @override
  String poolCopiedId(num id) {
    return 'id du pool #$id copié';
  }

  @override
  String poolLink(num id) {
    return 'Pool #$id';
  }

  @override
  String get poolFailedToLoadPool => 'Échec du chargement du pool';

  @override
  String get poolNotFound => 'Pool introuvable';

  @override
  String get poolOrder => 'Ordre du pool';

  @override
  String get poolOldestFirst => 'Du plus ancien';

  @override
  String get poolNewestFirst => 'Du plus récent';

  @override
  String get poolReaderMode => 'Mode lecture du pool';

  @override
  String get poolReaderLargeImages => 'grandes images';

  @override
  String get poolReaderNormalGrid => 'grille normale';

  @override
  String get topicsTitle => 'Sujets';

  @override
  String get topicHideTagEdits => 'Masquer les modifications de tags';

  @override
  String get topicTagEditsHidden => 'masquées';

  @override
  String get topicTagEditsVisible => 'visibles';

  @override
  String topicLink(num id) {
    return 'Sujet #$id';
  }

  @override
  String get topicFailedToLoadTopic => 'Échec du chargement du sujet';

  @override
  String get topicNotFound => 'Sujet introuvable';

  @override
  String get topicEmpty => 'Aucun sujet';

  @override
  String get topicFailedToLoadTopics => 'Échec du chargement des sujets';

  @override
  String get topicInfoReplies => 'réponses';

  @override
  String get topicInfoId => 'id';

  @override
  String topicCopiedId(num id) {
    return 'id du sujet #$id copié';
  }

  @override
  String get topicInfoLocked => 'verrouillé';

  @override
  String get topicInfoYes => 'oui';

  @override
  String get topicInfoNo => 'non';

  @override
  String get topicInfoCreated => 'créé';

  @override
  String get topicInfoUpdated => 'mis à jour';

  @override
  String get filterTags => 'Tags';

  @override
  String get loginRequired =>
      'Tu dois être connecté pour effectuer cette action.';

  @override
  String get actionChooseIdentity => 'Choisir une identité';

  @override
  String get dateToday => 'Aujourd\'hui';

  @override
  String get dateYesterday => 'Hier';

  @override
  String detailCommentsButton(num count) {
    return 'COMMENTAIRES ($count)';
  }

  @override
  String get detailFile => 'Fichier';

  @override
  String get detailSources => 'Sources';

  @override
  String get detailNoSources => 'aucune source';

  @override
  String get detailChildren => 'Enfants';

  @override
  String get detailDeletion => 'Motif de suppression';

  @override
  String get detailBlacklisted => 'Blacklisté';

  @override
  String get detailNoArtist => 'aucun artiste';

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
    return 'id du post #$id copié';
  }

  @override
  String postUpvoteFailed(num id) {
    return 'Échec de l\'upvote du post #$id';
  }

  @override
  String postDownvoteFailed(num id) {
    return 'Échec du downvote du post #$id';
  }

  @override
  String postAddFavoriteFailed(num id) {
    return 'Échec de l\'ajout du post #$id aux favoris';
  }

  @override
  String postRemoveFavoriteFailed(num id) {
    return 'Échec du retrait du post #$id des favoris';
  }

  @override
  String get editorSection => 'Section';

  @override
  String get editorQuote => 'Citation';

  @override
  String get editorCode => 'Code';

  @override
  String get editorSpoiler => 'Spoiler';

  @override
  String get editorBold => 'Gras';

  @override
  String get editorItalic => 'Italique';

  @override
  String get editorUnderlined => 'Souligné';

  @override
  String get editorStrikethrough => 'Barré';

  @override
  String get editorPreviewPlaceholder => 'ton texte ici';

  @override
  String get editorWrite => 'Écrire';

  @override
  String get editorPreview => 'Aperçu';

  @override
  String get editorTypeHere => 'écris ici...';

  @override
  String get tagNoTags => 'aucun tag';

  @override
  String get tagFailedToLoadTags => 'échec du chargement des tags';

  @override
  String get tagUnableToRetrieveWiki =>
      'impossible de récupérer l\'entrée wiki';

  @override
  String get tagNoWikiEntry => 'aucune entrée wiki';

  @override
  String get tagCategoryGeneral => 'Général';

  @override
  String get tagCategorySpecies => 'Espèce';

  @override
  String get tagCategoryCharacter => 'Personnage';

  @override
  String get tagCategoryCopyright => 'Copyright';

  @override
  String get tagCategoryMeta => 'Meta';

  @override
  String get tagCategoryLore => 'Lore';

  @override
  String get tagCategoryArtist => 'Artiste';

  @override
  String get tagCategoryContributor => 'Contributeur';

  @override
  String get tagCategoryInvalid => 'Invalide';

  @override
  String editDescriptionTitle(num postId) {
    return 'Description de #$postId';
  }

  @override
  String get editDescriptionHint => 'Saisis la description du post...';

  @override
  String get editInvalidNumber => 'Format de nombre invalide';

  @override
  String get editInvalidParent => 'Post parent invalide';

  @override
  String get editParentIdLabel => 'ID du parent (facultatif)';

  @override
  String get editParentIdHint => 'ID du post parent';

  @override
  String get editReasonLabel => 'Motif de modification (facultatif)';

  @override
  String get editReasonHint => 'Pourquoi modifies-tu ce post ?';

  @override
  String editSourcesTitle(num postId) {
    return 'Sources de #$postId';
  }

  @override
  String get editTagsHint => 'tags séparés par des espaces';

  @override
  String editTagPreviewFailed(String error) {
    return 'Erreur de chargement de l\'aperçu des tags : $error';
  }

  @override
  String get editTagStatusNew => 'nouveau';

  @override
  String get editTagStatusInvalid => 'invalide';

  @override
  String get editTagStatusEmpty => 'vide';

  @override
  String get editTagStatusUnderused => 'sous-utilisé';

  @override
  String reportCommentSuccess(num id) {
    return 'Commentaire #$id signalé';
  }

  @override
  String reportCommentFailed(num id) {
    return 'Échec du signalement du commentaire #$id';
  }

  @override
  String reportReplySuccess(num id) {
    return 'Réponse #$id signalée';
  }

  @override
  String reportReplyFailed(num id) {
    return 'Échec du signalement de la réponse #$id';
  }

  @override
  String reportUserSuccess(num id) {
    return 'Utilisateur #$id signalé';
  }

  @override
  String reportUserFailed(num id) {
    return 'Échec du signalement de l\'utilisateur #$id';
  }

  @override
  String reportPostSuccess(num id) {
    return 'Post #$id signalé';
  }

  @override
  String reportPostFailed(num id) {
    return 'Échec du signalement du post #$id';
  }

  @override
  String get reportTypeRequired => 'Le type ne peut pas être vide';

  @override
  String get reportReason => 'Motif';

  @override
  String get reportReasonRequired => 'Le motif ne peut pas être vide';

  @override
  String get reportSubmitted => 'Signalement envoyé';

  @override
  String get reportSubmitFailed => 'Échec de l\'envoi du signalement';

  @override
  String get reportTypeRating => 'Abus de notation';

  @override
  String get reportTypeFile => 'Fichier malveillant';

  @override
  String get reportTypeSource => 'Source malveillante';

  @override
  String get reportTypeDescription => 'Abus de description';

  @override
  String get reportTypeNote => 'Abus de note';

  @override
  String get reportTypeTagging => 'Abus de tags';

  @override
  String get reportTypeRatingBody =>
      'La notation du post a été définie sur une valeur incorrecte.';

  @override
  String get reportTypeFileBody =>
      'Le fichier contient du code malveillant ou une archive de fichiers cachée. Ceci ne concerne pas ce qui est représenté dans l\'image elle-même.';

  @override
  String get reportTypeSourceBody =>
      'Une ou plusieurs sources listées mènent vers des pages malveillantes ou du contenu payant.';

  @override
  String get reportTypeDescriptionBody =>
      'La description contient du contenu malveillant, ou a été modifiée pour inclure du matériel abusif.';

  @override
  String get reportTypeNoteBody =>
      'Les notes de ce post sont erronées, harcelantes ou autrement abusives.';

  @override
  String get reportTypeTaggingBody =>
      'Un ou plusieurs tags de ce post ne sont pas valides, ou un ou plusieurs tags valides ont été retirés de ce post.';

  @override
  String flagPostSuccess(num id) {
    return 'Post #$id flagué';
  }

  @override
  String flagPostFailed(num id) {
    return 'Échec du flag du post #$id';
  }

  @override
  String get flagParentId => 'ID du parent';

  @override
  String get flagParentIdRequired => 'L\'ID du parent ne peut pas être vide';

  @override
  String get flagParentIdInvalid => 'L\'ID du parent doit être un nombre';

  @override
  String get flagTypeUploadingGuidelines =>
      'Ne respecte pas les règles de mise en ligne';

  @override
  String get flagTypeYoungHuman =>
      'Personnage humanoïde mineur dans une situation explicite';

  @override
  String get flagTypeDnpArtist =>
      'L\'artiste de ce post est sur la liste « Ne pas publier »';

  @override
  String get flagTypePayContent =>
      'Contenu payant, commercial ou sur abonnement';

  @override
  String get flagTypeTrace => 'Décalque du travail d\'un autre artiste';

  @override
  String get flagTypePreviouslyDeleted => 'Déjà supprimé auparavant';

  @override
  String get flagTypeRealPorn => 'Pornographie réelle';

  @override
  String get flagTypeCorrupt =>
      'Le fichier est corrompu, endommagé ou défectueux';

  @override
  String get flagTypeInferior =>
      'Doublon ou version inférieure d\'un autre post';

  @override
  String get flagTypeUploadingGuidelinesBody =>
      'Ce post ne répond pas aux standards du site, que ce soit pour sa valeur artistique, sa qualité d\'image, sa pertinence ou autre chose.\nGarde à l\'esprit que tes préférences personnelles n\'ont pas à entrer en ligne de compte. Si le contenu d\'un post te pose problème, utilise simplement [[e621:blacklist|blacklist]].';

  @override
  String get flagTypeYoungHumanBody =>
      'Les posts mettant en scène des personnages humains ou humanoïdes de manière sexuelle ou dans du nu explicite ne sont pas acceptés sur ce site.';

  @override
  String get flagTypeDnpArtistBody =>
      'Certains artistes ont demandé que leurs œuvres ne soient pas publiées sur ce site et ont obtenu le statut [[avoid_posting|Do Not Post]].\nCe statut s\'accompagne parfois de conditions ; voir [[conditional_dnp]] pour plus d\'informations';

  @override
  String get flagTypePayContentBody =>
      'Nous n\'hébergeons aucun contenu paysite ni commercial, d\'aucune sorte. Cela inclut les fuites Patreon, les reposts depuis des sites de piratage, etc.';

  @override
  String get flagTypeTraceBody =>
      'Les images décalquées sur l\'œuvre d\'autres artistes ne sont pas acceptées sur ce site. S\'inspirer d\'une référence, c\'est acceptable, mais copier carrément le travail de quelqu\'un d\'autre ne l\'est pas.\nMerci de laisser plus d\'informations dans les commentaires, ou d\'ajouter simplement l\'œuvre originale comme parent du post si elle est hébergée sur ce site.';

  @override
  String get flagTypePreviouslyDeletedBody =>
      'Les posts sont généralement supprimés pour une bonne raison, et republier du contenu supprimé n\'est pas acceptable.\nMerci de laisser plus d\'informations dans les commentaires, ou d\'ajouter simplement le post original comme parent de ce post.';

  @override
  String get flagTypeRealPornBody =>
      'Les posts contenant de la pornographie réelle ne sont pas acceptés sur ce site. Aucune exception.\nNote que les images contenant des photographies non érotiques sont acceptables.';

  @override
  String get flagTypeCorruptBody =>
      'Quelque chose ne fonctionne pas tout à fait avec ce post. Il peut s\'agir d\'une vidéo cassée ou d\'une image corrompue.\nQuoi qu\'il en soit, pour éviter toute confusion, merci d\'expliquer la situation dans les commentaires.';

  @override
  String get flagTypeInferiorBody =>
      'Une version supérieure de ce post existe déjà sur le site.\nCela peut inclure des images de meilleure qualité visuelle (plus grandes, moins compressées), mais aussi des versions « corrigées », dont les erreurs visuelles ont été prises en compte par l\'artiste.\nNote que les éditions et les versions alternatives ne relèvent pas de cette catégorie.';

  @override
  String get taskCancelAll => 'Tout annuler';

  @override
  String get taskClearDone => 'Effacer les terminées';

  @override
  String get taskClearSelection => 'Effacer la sélection';

  @override
  String get taskCancel => 'Annuler';

  @override
  String get taskDismiss => 'Ignorer';

  @override
  String get taskNoTasks => 'Aucune tâche';

  @override
  String get taskFailedToLoadTasks => 'Échec du chargement des tâches';

  @override
  String taskSelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches',
      one: '1 tâche',
    );
    return '$_temp0';
  }

  @override
  String get taskTabDownloading => 'Téléchargement';

  @override
  String get taskTabLocal => 'Local';

  @override
  String get taskGroupCanceled => 'Annulé';

  @override
  String get taskLocalEmpty =>
      'Les téléchargements terminés gardent ici une copie prête à partager';

  @override
  String get taskLocalMissing => 'Le fichier en cache n\'est plus présent';

  @override
  String get taskClearLocal => 'Vider le cache local';

  @override
  String get taskShareCache => 'Partager';

  @override
  String get taskDeleteCache => 'Supprimer';

  @override
  String get taskGroupActive => 'En cours';

  @override
  String get taskGroupFailed => 'Échouées';

  @override
  String get taskActionDownload => 'téléchargement';

  @override
  String get taskActionFavorite => 'ajout aux favoris';

  @override
  String get taskActionUnfavorite => 'retrait des favoris';

  @override
  String get taskDownloadRunning => 'téléchargement';

  @override
  String get taskFavoriteRunning => 'ajout aux favoris';

  @override
  String get taskUnfavoriteRunning => 'retrait des favoris';

  @override
  String get taskDownloadCompleted => 'téléchargé';

  @override
  String get taskFavoriteCompleted => 'ajouté aux favoris';

  @override
  String get taskUnfavoriteCompleted => 'retiré des favoris';

  @override
  String taskQueuedTo(String action) {
    return '$action en file d\'attente';
  }

  @override
  String taskFailedTo(String action) {
    return '$action échoué';
  }

  @override
  String taskCanceledAction(String action) {
    return '$action annulé';
  }

  @override
  String taskTileTitle(String label, num id) {
    return 'Post #$id : $label';
  }

  @override
  String followNotificationBody(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'a $count nouveaux posts !',
      one: 'a un nouveau post !',
    );
    return '$_temp0';
  }

  @override
  String get followNotificationSummary => 'Nouveaux posts !';

  @override
  String get followNotificationHiddenBody =>
      'Vos étiquettes suivies ont de nouveaux posts.';

  @override
  String get followHideNotificationContent =>
      'Masquer le contenu des notifications';

  @override
  String get followHideNotificationContentHint =>
      'Les titres, aperçus et miniatures des notifications sont masqués';

  @override
  String get notificationStaleIdentity =>
      'Cette notification appartient à un compte qui n\'est plus sur cet appareil.';

  @override
  String get followChannelName => 'Tags suivis';

  @override
  String get followChannelDescription =>
      'Notifications pour les tags que tu suis';

  @override
  String get hostUnavailableTitle => 'Hôte indisponible';

  @override
  String hostUnavailableBody(String host) {
    return 'Il semble que $host ne soit pas disponible !';
  }

  @override
  String get hostUnavailableResolveHint =>
      'Résous le problème dans la fenêtre de navigateur qui va s\'ouvrir.\n\nLes cookies du captcha Cloudflare seront enregistrés.';

  @override
  String get hostUnavailableResolve => 'Résoudre';

  @override
  String hostUnavailableWaitBody(String host) {
    return '\nMerci d\'attendre que $host règle la situation de son côté.';
  }

  @override
  String get downloadChooseFolder => 'Choisir un dossier';

  @override
  String downloadGalleryUnsupportedFormat(String format) {
    return 'La photothèque ne peut pas stocker de fichiers $format ; ce fichier ne peut pas être enregistré';
  }

  @override
  String get searchFilterTitle => 'Filtres';

  @override
  String get searchFilterQueryLabel => 'Requête actuelle :';

  @override
  String get filterSectionSort => 'Tri';

  @override
  String get filterSectionContent => 'Contenu';

  @override
  String get filterSectionTime => 'Date et statut';

  @override
  String get filterSectionMedia => 'Média';

  @override
  String get filterSectionOther => 'Autres';

  @override
  String get searchFilterReset => 'Réinitialiser les filtres';

  @override
  String get dtextParsingFailed => 'Échec de l\'analyse DText';

  @override
  String get filteredShow => 'Afficher';

  @override
  String get filteredHide => 'Masquer';

  @override
  String get selectOptions => 'Sélectionner des options...';

  @override
  String get databaseNotE1547 =>
      'Ce fichier n\'est pas une base de données e1547.';

  @override
  String get adultGateTitle => 'Vérification express';

  @override
  String get adultGateBody =>
      'Cette application vous emmène directement sur e621 et son miroir tous publics e926, une communauté artistique strictement réservée aux adultes. Merci de confirmer que vous avez l\'âge légal là où vous vivez — on vous fait confiance, nos avocats un peu moins.';

  @override
  String get adultGateConfirm => 'Bien sûr — j\'ai 18 ans ou plus';

  @override
  String get adultGateDeny => 'Ramenez-moi en lieu sûr';

  @override
  String get databaseExportPasswordLabel => 'Mot de passe (facultatif)';

  @override
  String get databaseExportPasswordHint =>
      'Chiffrez le fichier exporté. Laissez vide pour un fichier en clair, non chiffré.';

  @override
  String get databaseImportEncryptedTitle => 'Base de données chiffrée';

  @override
  String get databaseImportPasswordLabel => 'Mot de passe';

  @override
  String get databaseImportWrongPassword =>
      'Mot de passe incorrect ou fichier corrompu.';

  @override
  String get actionUnlock => 'DÉVERROUILLER';

  @override
  String get editorDiscardTitle => 'Abandonner les modifications ?';

  @override
  String get editorDiscardBody => 'Vos modifications n\'ont pas été envoyées.';

  @override
  String get editorDiscardConfirm => 'Abandonner';

  @override
  String get editorContinueEditing => 'Continuer l\'édition';

  @override
  String postListGoingToPage(num page) {
    return 'Passage à la page $page';
  }

  @override
  String get actionRetry => 'Réessayer';

  @override
  String get selectionQueueDownloadsFailed =>
      'Échec de la mise en file des téléchargements';

  @override
  String get selectionQueueFavoritesFailed =>
      'Échec de la mise en file des favoris';

  @override
  String get taskBubbleDone => 'Terminé';

  @override
  String get taskBubbleCanceled => 'Annulé';

  @override
  String taskBubbleFailures(int completed, int failed) {
    return '$completed terminées, $failed en échec';
  }

  @override
  String get taskBubbleSaving => 'Enregistrement';

  @override
  String get taskBubbleWorking => 'En cours';

  @override
  String taskFailureRetention(int days) {
    return 'Les tâches échouées sont conservées pendant $days jours avant d\'être nettoyées.';
  }

  @override
  String get taskErrorHintDirectory =>
      'Le dossier d\'enregistrement est absent ou en lecture seule. Choisissez à nouveau le dossier de téléchargement.';

  @override
  String get taskErrorHintAuth =>
      'Le serveur a rejeté ce compte. Vérifiez votre connexion, puis réessayez.';

  @override
  String get taskErrorHintNetwork =>
      'Le transfert a échoué. Réessayez une fois le réseau rétabli.';

  @override
  String get taskErrorHintSaving =>
      'L\'enregistrement dans la galerie a échoué. Vérifiez l\'espace libre, puis réessayez.';

  @override
  String get taskErrorHintUnknown =>
      'Cette tâche a échoué. Réessayez ou ouvrez ses détails.';

  @override
  String get adultGateDeniedBody =>
      'Cette application ne s\'ouvre qu\'aux adultes. Rien ne continue sans confirmer que vous avez l\'âge légal.';

  @override
  String get refreshCompleted => 'Terminé';

  @override
  String get refreshFailed => 'Échec de l\'actualisation';

  @override
  String get settingsSwipeToClose => 'Balayer pour fermer';

  @override
  String get swipeToCloseOn => 'balayer vers le bas pour fermer';

  @override
  String get swipeToCloseOff => 'boutons et geste retour';

  @override
  String get postDeleted => 'Le post a été supprimé';

  @override
  String get postUnavailable => 'Le post n\'est pas disponible';

  @override
  String postUnsupportedFiles(Object ext) {
    return 'Les fichiers $ext ne sont pas pris en charge';
  }

  @override
  String get postUnsupportedOpen => 'Ouvrir';

  @override
  String get thumbnailSize => 'Taille des cartes';

  @override
  String get tileSmall => 'Petit';

  @override
  String get tileMedium => 'Moyen';

  @override
  String get tileLarge => 'Grand';

  @override
  String get settingsLayoutMirror => 'Miroir de la disposition';

  @override
  String get settingsLayoutMirrorHint =>
      'Retournez toute la disposition vers le côté de votre main préférée. Le texte se lit toujours dans son propre sens.';

  @override
  String get gridDensity => 'Densité de la grille';

  @override
  String get gridDensityAuto => 'Automatique';

  @override
  String get gridDensityDense => 'Dense';

  @override
  String get gridDensityLoose => 'Dégagée';

  @override
  String get duplicateDownloadTitle => 'Déjà téléchargé';

  @override
  String duplicateDownloadBody(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les',
      one: 'Le',
    );
    return '$count des œuvres sélectionnées ont déjà été téléchargées. $_temp0 télécharger à nouveau ?';
  }

  @override
  String get duplicateDownloadDontAsk => 'Ne plus demander';

  @override
  String get databaseExportBody =>
      'Choisissez ce que contient la sauvegarde. Les identifiants de connexion ne voyagent que dans un fichier chiffré.';

  @override
  String get databaseExportKeepLogins => 'Connexions et clés API';

  @override
  String get databaseExportKeepLoginsHint =>
      'Uniquement dans un fichier chiffré';

  @override
  String get databaseExportKeepHistory => 'Historique';

  @override
  String get databaseExportKeepFollows => 'Abonnements';

  @override
  String get databaseExportLoginsNeedPassword =>
      'Les connexions nécessitent un mot de passe de chiffrement';

  @override
  String get databaseExportPasswordTooShort =>
      'Le mot de passe doit contenir au moins 4 caractères';

  @override
  String get poolsTitle => 'Pools';

  @override
  String get translationTranslating => 'Traduction…';

  @override
  String get updaterInstalling => 'Démarrage du programme d’installation…';

  @override
  String get updaterDownloadRetry => 'Réessayer';

  @override
  String get updaterDownloadConnecting => 'Connexion…';

  @override
  String updaterDownloadCount(String received, String total, String percent) {
    return '$received sur $total ($percent)';
  }

  @override
  String updaterDownloadSize(String size) {
    return 'Taille du téléchargement : $size';
  }

  @override
  String get updaterInstallHandedOver =>
      'Le programme d’installation du système a pris le relais — terminez la mise à jour là-bas.';

  @override
  String get updaterErrorDigest =>
      'Le téléchargement ne correspond pas à la somme de contrôle. Il a peut-être été corrompu en route — réessaie.';

  @override
  String get updaterErrorDownload => 'Le téléchargement a échoué.';

  @override
  String get updaterErrorNetwork => 'Le réseau a échoué.';

  @override
  String get updaterErrorSignature =>
      'Le paquet téléchargé est signé avec une autre clé et ne peut pas remplacer cette application.';

  @override
  String get updaterErrorNoInstaller =>
      'Aucun programme d’installation de paquets n’est disponible sur cet appareil.';

  @override
  String get updaterErrorFileMissing =>
      'Le fichier téléchargé a disparu. Télécharge-le à nouveau.';

  @override
  String get updaterErrorInstall => 'L’installation a échoué.';

  @override
  String get sectionRecommendations => 'Recommandations';

  @override
  String get sectionDisplay => 'Affichage et langue';

  @override
  String get sectionMedia => 'Grille et médias';

  @override
  String get sectionInteractionsDownloads => 'Interactions et téléchargements';

  @override
  String get userUploads => 'Publications';

  @override
  String get loginRequiredReportUser =>
      'Tu dois être connecté pour signaler des utilisateurs !';

  @override
  String userFavoritesPrivate(String user) {
    return '$user garde ses favoris privés';
  }

  @override
  String get userSectionFavorites => 'Favoris';

  @override
  String get settingsClipboardLinkDetection =>
      'Détection des liens dans le presse-papiers';

  @override
  String get settingsClipboardLinkDetectionOn =>
      'Détecter les liens e621 du presse-papiers au retour dans l\'app et proposer de les ouvrir';

  @override
  String get settingsClipboardLinkDetectionOff =>
      'Détection des liens du presse-papiers désactivée';

  @override
  String clipboardLinkDetected(String link) {
    return 'Lien détecté : $link';
  }

  @override
  String blockSinglePost(String entry) {
    return 'Bloquer uniquement ce post ($entry)';
  }

  @override
  String blockSelectedPostsConfirm(int count) {
    return 'Bloquer $count posts sélectionnés ?';
  }

  @override
  String blockedPostsCount(int count) {
    return '$count post(s) bloqué(s)';
  }

  @override
  String get blockSelectedPostsFailed =>
      'Échec du blocage des posts sélectionnés';

  @override
  String get artistTagBlockTitle =>
      'Bloquer automatiquement les artistes par tag';

  @override
  String get artistTagBlockEnableTitle =>
      'Activer le blocage automatique des artistes par tag';

  @override
  String get artistTagBlockEnableSubtitle =>
      'Bloquer automatiquement tous les posts d’un artiste ayant publié l’un des tags déclencheurs';

  @override
  String get artistTagBlockTriggersTitle => 'Tags déclencheurs';

  @override
  String get artistTagBlockTriggersSubtitle =>
      'p. ex. ai_generated, ai_assisted';

  @override
  String get artistTagBlockAddLabel => 'Ajouter un tag déclencheur';

  @override
  String get artistTagBlockAddHint => 'Saisir un tag, p. ex. ai_generated';

  @override
  String artistTagBlockArtistsHeader(int count) {
    return 'Artistes bloqués automatiquement ($count)';
  }

  @override
  String get cleanupInvalidFavoritesTitle => 'Nettoyer les favoris invalides';

  @override
  String get cleanupInvalidFavoritesSubtitle =>
      'Rechercher et retirer les favoris supprimés ou invalides';

  @override
  String get cleanupScanFailed => 'Échec de la recherche';

  @override
  String get cleanupScanningTitle => 'Analyse des favoris';

  @override
  String cleanupScanProgress(int pages, int found) {
    return '$pages page(s) analysée(s), $found post(s) invalide(s) trouvé(s)...';
  }

  @override
  String get cleanupDoneTitle => 'Recherche terminée';

  @override
  String get cleanupNoneFound => 'Aucun favori supprimé ou invalide trouvé.';

  @override
  String get cleanupConfirmTitle => 'Favoris invalides trouvés';

  @override
  String cleanupConfirmBody(int count) {
    return '$count favori(s) supprimé(s) ou invalide(s) trouvé(s). Les retirer maintenant ?';
  }

  @override
  String cleanupActionButton(int count) {
    return 'Retirer ($count)';
  }

  @override
  String cleanupRemovedSnack(int count) {
    return '$count favori(s) invalide(s) retiré(s)';
  }

  @override
  String cleanupDeletedNote(int count) {
    return '$count d’entre eux sont supprimés et ne peuvent plus être favoris.';
  }

  @override
  String cleanupScanPartial(int pages) {
    return 'Seules les $pages dernière(s) page(s) ont été vérifiées.';
  }

  @override
  String get settingsEyeCareCountdown => 'Compte à rebours de pause oculaire';

  @override
  String get settingsEyeCareCountdownSubtitle =>
      'Afficher le temps restant avant le prochain rappel de pause oculaire';

  @override
  String get settingsEyeCareInterval => 'Intervalle de rappel';

  @override
  String settingsEyeCareIntervalValue(int minutes) {
    return 'Toutes les $minutes min';
  }

  @override
  String get eyeCareCardTitle => 'Temps de reposer vos yeux';

  @override
  String eyeCareCardBody(int minutes) {
    return 'Vous lisez depuis $minutes min. Regardez au loin pendant 20 secondes et clignez doucement des yeux.';
  }

  @override
  String get eyeCareCardSnooze => 'Rappeler dans 5 min';

  @override
  String get eyeCareCardDone => 'Compris';

  @override
  String get postNoteTitle => 'Note';

  @override
  String get postNoteHint =>
      'Ajouter un rappel, une note de vérification ou un commentaire...';

  @override
  String get postNoteSave => 'Enregistrer la note';

  @override
  String get postNoteDelete => 'Supprimer la note';

  @override
  String get postNoteSaved => 'Note enregistrée';

  @override
  String get postNoteDeleted => 'Note supprimée';

  @override
  String get collectionsTitle => 'Collections';

  @override
  String get collectionsSubtitle => 'Organiser les posts en groupes locaux';

  @override
  String get collectionsCreate => 'Nouvelle collection';

  @override
  String get collectionsRename => 'Renommer la collection';

  @override
  String get collectionsDelete => 'Supprimer la collection';

  @override
  String collectionsDeleteConfirm(String name) {
    return 'Supprimer la collection « $name » ? Vos favoris du site restent intacts.';
  }

  @override
  String get collectionsNameHint => 'p. ex. vérif bugs, favoris';

  @override
  String get collectionsEmpty => 'Pas encore de collections';

  @override
  String collectionsCount(int count) {
    return '$count post(s)';
  }

  @override
  String get collectionsAddTo => 'Ajouter à une collection';

  @override
  String get collectionsUpdated => 'Collections mises à jour';

  @override
  String get collectionsRemoveFrom => 'Retirer de la collection';

  @override
  String get collectionsEmptyPosts => 'Cette collection est vide';

  @override
  String get settingsSearchTooltip => 'Rechercher dans les réglages';

  @override
  String get settingsSearchHint => 'Rechercher un réglage...';

  @override
  String get settingsSearchEmpty => 'Aucun réglage correspondant';

  @override
  String get settingsRecommendationMode => 'Mode de recommandation';

  @override
  String get recommendationModeFocused => 'Ciblé';

  @override
  String get recommendationModeFocusedDesc =>
      '~70 % goûts familiers et artistes suivis (jusqu’à 4 par artiste/page)';

  @override
  String get recommendationModeBalanced => 'Équilibré';

  @override
  String get recommendationModeBalancedDesc =>
      '~50 % goûts personnels + 50 % découvertes (jusqu’à 2 par artiste/page)';

  @override
  String get recommendationModeExplore => 'Explorer';

  @override
  String get recommendationModeExploreDesc =>
      '~70 % de découvertes non suivies (jusqu’à 1 par artiste/page)';

  @override
  String get settingsRecommendationFilterSeen => 'Masquer les posts déjà vus';

  @override
  String get settingsRecommendationFilterSeenOn =>
      'Masquer les posts déjà présents dans l’historique local';

  @override
  String get settingsRecommendationFilterSeenOff =>
      'Les posts déjà vus peuvent réapparaître';

  @override
  String get translationTempSwitchTitle => 'Changer de moteur temporairement';

  @override
  String get translationTempSwitchHint =>
      'S\'applique à cette session seulement, sans toucher aux réglages globaux';

  @override
  String get translationDefaultBadge => 'Défaut';

  @override
  String get translationTempActive => 'temporaire';

  @override
  String get translationRestoreDefault => 'Réinitialiser';

  @override
  String get diagTitle => 'Diagnostics';

  @override
  String get diagCopyAll => 'Copier tous les diagnostics';

  @override
  String get diagSectionApp => 'Application';

  @override
  String get diagSectionSystem => 'Système et exécution';

  @override
  String get diagSectionDisplay => 'Affichage';

  @override
  String get diagSectionPreferences => 'Préférences clés';

  @override
  String get diagAppName => 'Nom de l\'application';

  @override
  String get diagVersion => 'Version';

  @override
  String get diagPackageName => 'Nom du paquet';

  @override
  String get diagBuildMode => 'Mode de build';

  @override
  String get diagInstallSource => 'Source d\'installation';

  @override
  String get diagDeveloper => 'Développeur';

  @override
  String get diagOS => 'Système d\'exploitation';

  @override
  String get diagOSVersion => 'Version du système';

  @override
  String get diagLocale => 'Paramètres régionaux';

  @override
  String get diagProcessors => 'Cœurs CPU';

  @override
  String get diagDartVersion => 'Exécution Dart';

  @override
  String get diagScreenSize => 'Résolution logique';

  @override
  String get diagPixelRatio => 'Densité de pixels';

  @override
  String get diagTextScale => 'Échelle du texte';

  @override
  String get diagBrightness => 'Luminosité de la plateforme';

  @override
  String get diagPrivacyNote =>
      'Ce rapport exclut les jetons de compte, les hachés de PIN et les clés d’API de traduction.';

  @override
  String get translationServiceEdge => 'Microsoft Edge (gratuit, sans clé)';

  @override
  String get translationDisclaimerTitle =>
      'Avertissement concernant la traduction';

  @override
  String get translationDisclaimerBody =>
      'Une fois activée, la traduction envoie le texte de la page en cours au service tiers choisi. Les traductions automatiques sont indicatives et peuvent contenir des erreurs. Évitez de traduire des informations personnelles sensibles.';

  @override
  String get translationDisclaimerDontShowAgain => 'Ne plus afficher';

  @override
  String get translationDisclaimerAccept => 'Activer';

  @override
  String get topicCreateTitle => 'Nouveau sujet';

  @override
  String get topicCreateFieldTitle => 'Titre';

  @override
  String get topicCreateFieldCategory => 'Catégorie';

  @override
  String get topicCreateFieldBody => 'Corps';

  @override
  String get topicCreateTitleRequired => 'Le titre est requis';

  @override
  String get topicCreateBodyRequired => 'Le corps est requis';

  @override
  String get topicCreateSuccess => 'Sujet créé';

  @override
  String get topicCreateFailed => 'Échec de la création du sujet';

  @override
  String get showMore => 'Afficher plus';

  @override
  String get showLess => 'Afficher moins';

  @override
  String get edited => '(modifié)';

  @override
  String userUploadsOf(String user) {
    return 'Publications de $user';
  }

  @override
  String get translationEndpointInsecureTitle => 'Endpoint HTTP en clair';

  @override
  String get translationEndpointInsecureBody =>
      'Cet endpoint n\'est ni en https ni sur cet appareil. Votre clé d\'API et chaque texte traduit traversent le réseau en clair.';

  @override
  String get voteUp => 'Voter pour';

  @override
  String get voteDown => 'Voter contre';

  @override
  String get actionBackspace => 'Retour arrière';

  @override
  String onboardingDots(int page, int count) {
    return 'Page $page sur $count';
  }

  @override
  String get settingsNotificationsDenied =>
      'Les notifications sont désactivées';

  @override
  String get settingsNotificationsDeniedSubtitle =>
      'Les notifications des follows ont été refusées et restent silencieuses jusqu\'à ce qu\'elles soient autorisées dans les réglages système.';

  @override
  String get settingsOpenSystemSettings => 'Ouvrir les réglages système';

  @override
  String get machineTranslatedLanguage => 'traduit automatiquement';

  @override
  String get settingsIncognitoKeyboardStrict =>
      'Mode strict pour les anciens claviers';

  @override
  String get settingsIncognitoKeyboardStrictHint =>
      'Force un clavier de mot de passe sur les champs à une ligne ; certains anciens claviers ignorent le commutateur incognito';

  @override
  String get navUpload => 'Téléverser';

  @override
  String get uploadPageTitle => 'Téléverser une publication';

  @override
  String get uploadSignInRequired =>
      'Connecte-toi avec un compte doté d\'une clé d\'API pour téléverser des publications';

  @override
  String get uploadSelectFile => 'Sélectionner une image ou une vidéo';

  @override
  String get uploadClearFile => 'Effacer le fichier';

  @override
  String get uploadRatingSafe => 'Sûr (s)';

  @override
  String get uploadRatingQuestionable => 'Questionnable (q)';

  @override
  String get uploadRatingExplicit => 'Explicite (e)';

  @override
  String get uploadTagsLabel => 'Étiquettes (séparées par des espaces)';

  @override
  String get uploadSourcesLabel => 'Sources (une par ligne)';

  @override
  String get uploadParentIdLabel => 'ID de la publication parente (facultatif)';

  @override
  String get uploadDescriptionLabel => 'Description (facultatif)';

  @override
  String get uploadAsPending => 'Soumettre en attente';

  @override
  String get uploadCancelAction => 'Annuler le téléversement';

  @override
  String get uploadSubmitAction => 'Téléverser';

  @override
  String get uploadCanceled => 'Téléversement annulé';

  @override
  String get uploadErrorNoFile => 'Aucun fichier sélectionné';

  @override
  String get uploadErrorFileMissing => 'Le fichier sélectionné n\'existe pas';

  @override
  String get uploadErrorFileEmpty => 'Le fichier sélectionné est vide';

  @override
  String get uploadErrorFileTooLarge =>
      'Le fichier sélectionné dépasse la limite de taille';

  @override
  String uploadErrorBadExtension(String extension) {
    return 'Extension de fichier non prise en charge : .$extension';
  }

  @override
  String get uploadErrorNoTags => 'Au moins une étiquette est requise';

  @override
  String uploadErrorBadRating(String rating) {
    return 'Classement invalide : $rating';
  }

  @override
  String get uploadErrorBadParentId =>
      'L\'ID de la publication parente doit être positif';

  @override
  String get uploadProcessing =>
      'Téléversement envoyé — il continue d\'être traité sur le serveur. Consulte la page des téléversements pour son état.';

  @override
  String get taskUnhideAction => 'Ne plus masquer (exporter vers la galerie)';

  @override
  String get taskUnhideExported => 'Affiché et exporté vers la galerie';

  @override
  String get taskUnhideMissing => 'Fichier en cache local introuvable';

  @override
  String get taskUnhideFailed => 'Échec de l’exportation, veuillez réessayer';

  @override
  String get taskSelectAction => 'Sélectionner';

  @override
  String get settingsHideDownloads =>
      'Masquer les téléchargements de la galerie';

  @override
  String get settingsHideDownloadsOn =>
      'Les téléchargements restent dans le stockage privé de l\'application';

  @override
  String get settingsHideDownloadsOff =>
      'Les téléchargements sont exportés vers la galerie du système';

  @override
  String get taskDeleteCacheTitle => 'Supprimer le téléchargement';

  @override
  String get taskDeleteLocalFile => 'Supprimer aussi le fichier local';

  @override
  String get taskUnhideExport => 'Afficher (exporter vers la galerie)';

  @override
  String get followCategoryAll => 'Tout';

  @override
  String get followCategoryPool => 'Pools';

  @override
  String get followCategorySingle => 'Artistes / Unique';

  @override
  String get followCategoryQuery => 'Requêtes de tags';

  @override
  String get downloadNotificationChannel => 'Téléchargements';

  @override
  String get downloadNotificationCompleted => 'Terminé';

  @override
  String get downloadNotificationFailed => 'Échec du téléchargement';

  @override
  String get settingsDisableFullscreenVideoSwipe =>
      'Désactiver le balayage en vidéo plein écran';

  @override
  String get settingsDisableFullscreenVideoSwipeOn =>
      'Empêche de passer accidentellement à un autre post';

  @override
  String get settingsDisableFullscreenVideoSwipeOff =>
      'Balayez pour changer de post';

  @override
  String get videoLockTooltip => 'Verrouiller les contrôles vidéo';

  @override
  String get videoUnlockTooltip => 'Déverrouiller les contrôles vidéo';

  @override
  String uploadTagsSanitized(String tags) {
    return 'Balises invalides ou en double supprimées : $tags';
  }

  @override
  String editorDraftsTooltip(int max) {
    return 'Brouillons (jusqu\'à $max)';
  }

  @override
  String editorDraftsTitle(int count, int max) {
    return 'Brouillons ($count/$max)';
  }

  @override
  String get editorDraftsSaveCurrent => 'Enregistrer le brouillon actuel';

  @override
  String get editorDraftsEmpty => 'Aucun brouillon enregistré';

  @override
  String get feedbackPromptTitle => 'L\'application vous plaît ?';

  @override
  String feedbackPromptBody(String appName) {
    return 'Vous utilisez $appName depuis un moment. Si elle vous est utile, pensez à lui mettre une étoile sur GitHub.';
  }

  @override
  String get feedbackPromptSettingsHint =>
      'Vous pouvez toujours envoyer un retour depuis la page « À propos » dans le menu latéral.';

  @override
  String get feedbackPromptNever => 'Ne plus afficher';

  @override
  String get feedbackPromptReportBug => 'Signaler un bug';

  @override
  String get feedbackPromptStar => 'Mettre une étoile';

  @override
  String get followEditFailed => 'Échec de la mise à jour des abonnements';

  @override
  String get uploadDraftsTitle => 'Brouillons d\'envoi';

  @override
  String get uploadDraftsEmpty => 'Aucun brouillon enregistré';

  @override
  String uploadDraftsCount(int count, int max) {
    return '$count / $max brouillons';
  }

  @override
  String get uploadDraftReasonManual => 'Manuel';

  @override
  String get uploadDraftReasonPrecheck => 'Pré-contrôle';

  @override
  String get uploadDraftReasonQuota => 'Limite atteinte';

  @override
  String get uploadDraftSavedNotice => 'Enregistré dans les brouillons';

  @override
  String get uploadSaveDraftAction => 'Enregistrer';

  @override
  String get uploadSimulateAction => 'Aperçu';

  @override
  String get uploadSimulateTitle => 'Pré-contrôle et aperçu';

  @override
  String get uploadSimulateSubtitle =>
      'Publication simulée : rien n\'est envoyé au serveur.';

  @override
  String get uploadBackToEditAction => 'Retour';

  @override
  String get uploadPrecheckPassed =>
      'Toutes les vérifications locales ont réussi.';

  @override
  String uploadPrecheckWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alertes',
      one: '1 alerte',
    );
    return '$_temp0';
  }

  @override
  String uploadWarningLowTags(int count, int min) {
    return 'Seulement $count balises (au moins $min recommandées).';
  }

  @override
  String get uploadWarningMissingSource =>
      'Aucune source indiquée (recommandé).';

  @override
  String uploadWarningDnpTag(String tags) {
    return 'Tag lié au DNP détecté : $tags';
  }

  @override
  String get uploadPendingShortcutTitle => 'Mes envois en attente';

  @override
  String get uploadPendingShortcutSubtitle =>
      'Rechercher user:me status:pending';

  @override
  String get uploadPendingViewAction => 'En attente';

  @override
  String uploadQuotaStatus(int pending, int limit) {
    return 'En attente : $pending / Limite : $limit';
  }

  @override
  String get uploadQuotaUnlimited => 'Limite d\'envoi : exempté';

  @override
  String get uploadQuotaAutoDraftNotice =>
      'Limite atteinte — enregistré automatiquement en brouillon.';
}
