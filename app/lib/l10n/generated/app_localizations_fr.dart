// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get mapStationPromptTitle => 'Votre station à proximité';

  @override
  String get mapStationPromptSubtitle => 'Touchez pour choisir une station';

  @override
  String get crowdRatingLegend => 'Notes des stations';

  @override
  String get crowdGood => 'Bonne note';

  @override
  String get crowdModerate => 'Note moyenne';

  @override
  String get crowdBad => 'Mauvaise note';

  @override
  String crowdStationAlert(String station) {
    return 'Alerte : cette station a une mauvaise note : $station';
  }

  @override
  String crowdBetterStation(String station, String distance) {
    return 'Station mieux notée à proximité : $station ($distance m)';
  }

  @override
  String get crowdNoBetterStation => 'C’est la meilleure station disponible.';

  @override
  String get transportCompareTitle => 'Comparer les transports';

  @override
  String get transportTrain => 'Train';

  @override
  String get transportMetro => 'Métro';

  @override
  String transportCompareFare(String amount, String currency) {
    return 'Tarif vérifié : $amount $currency';
  }

  @override
  String get transportCompareNoFare => 'Prix indisponible';

  @override
  String transportCompareDeparture(String time) {
    return 'Départ : $time';
  }

  @override
  String get transportCompareNoSchedule => 'Aucun horaire vérifié';

  @override
  String transportCompareRecommendation(String mode, String reason) {
    return '[IA] Recommandation : $mode — $reason';
  }

  @override
  String get transportCompareReason =>
      'Tarif vérifié le plus bas avec horaire vérifié';

  @override
  String get stationMetroName => 'Station de métro';

  @override
  String get optionTileMissingTitle => 'Titre manquant';

  @override
  String get homeFromPrompt => 'Depuis où ?';

  @override
  String get homeToPrompt => 'Vers où ?';

  @override
  String get homeLinesTitle => 'Vos lignes';

  @override
  String get homeNearestTitle => 'Station la plus proche';

  @override
  String homeLineStationCount(String count) {
    return '$count stations';
  }

  @override
  String get meetingPointPrompt => 'Choisissez un point de rencontre';

  @override
  String get homeOperationalPressureTitle =>
      'Niveau de pression opérationnelle';

  @override
  String get homePressureLoadFailed =>
      'Les informations de pression sont indisponibles.';

  @override
  String get homePressureLoading => 'Chargement des informations de pression…';

  @override
  String get homePressureLow => 'Pression faible';

  @override
  String get homePressureMedium => 'Pression moyenne';

  @override
  String get homePressureHigh => 'Pression élevée';

  @override
  String get homePressureUnknown => 'Inconnue';

  @override
  String homeScheduledTripsPerHour(String count) {
    return 'Trajets planifiés par heure : $count';
  }

  @override
  String get homePressureDisclaimer =>
      'Estimation basée sur les horaires, et non sur une mesure directe de l’affluence.';

  @override
  String get homeNoLinesAvailable =>
      'Aucune ligne de transport n’est disponible.';

  @override
  String get settingsMyPlaces => 'Mes lieux';

  @override
  String settingsPlacesCount(int count) {
    return '$count lieux';
  }

  @override
  String get mapRegionEgypt => 'Égypte';

  @override
  String get mapFilterMetro => 'Métro';

  @override
  String get mapFilterTrain => 'Train';

  @override
  String get mapFilterMonorail => 'Monorail';

  @override
  String get mapFilterElectricTrain => 'Train électrique léger';

  @override
  String get mapFilterBrt => 'Bus express';

  @override
  String get greaterCairo => 'Grand Caire';

  @override
  String mapPartialStationsNotice(int count) {
    return '$count stations disponibles — d’autres stations bientôt.';
  }

  @override
  String mapNoStationsForType(String mode, String city) {
    return 'Aucune station $mode à $city.';
  }

  @override
  String get mapLegend => 'Légende de la carte';

  @override
  String get mapZoomIn => 'Zoom avant';

  @override
  String get mapZoomOut => 'Zoom arrière';

  @override
  String get mapFullscreen => 'Plein écran';

  @override
  String get mapExitFullscreen => 'Quitter le plein écran';

  @override
  String get appName => 'TransitSync';

  @override
  String get loading => 'Chargement…';

  @override
  String get errorTitle => 'Un problème est survenu';

  @override
  String get errorBody => 'Vérifiez votre connexion internet et réessayez.';

  @override
  String get tripsServerUnavailable =>
      'Le service des trajets ne répond pas. Veuillez réessayer.';

  @override
  String get tripsApiError =>
      'Le service des trajets a renvoyé une erreur. Veuillez réessayer.';

  @override
  String get retry => 'Réessayer';

  @override
  String get retryStations => 'Réessayer';

  @override
  String stationsLoadedCount(int count) {
    return '$count stations chargées';
  }

  @override
  String get homeGreeting => 'Où allez-vous aujourd’hui ?';

  @override
  String get navigationHome => 'Accueil';

  @override
  String get navigationMap => 'Carte';

  @override
  String get navigationPlanTrip => 'Planifier';

  @override
  String get navigationProfile => 'Profil';

  @override
  String get moreTitle => 'Plus';

  @override
  String get mapTilesOfflineCache =>
      'Hors ligne : les tuiles enregistrées s’affichent si elles sont disponibles.';

  @override
  String get mapAutoCacheDescription =>
      'La carte est enregistrée automatiquement pendant la consultation et reste disponible hors ligne dans les zones déjà visitées.';

  @override
  String get mapAutoCacheEnabled =>
      'L’enregistrement automatique de la carte est activé.';

  @override
  String get mapAutoCacheUnavailable =>
      'L’enregistrement automatique hors ligne n’est pas disponible sur cette plateforme.';

  @override
  String get mapClearSaved => 'Effacer la carte enregistrée';

  @override
  String get mapCacheCleared => 'Les tuiles enregistrées ont été effacées.';

  @override
  String get mapCacheClearFailed =>
      'Impossible d’effacer les tuiles enregistrées.';

  @override
  String get mapDownloadArea => 'Télécharger la carte de la zone';

  @override
  String get mapDownloadMinya =>
      'Télécharger la carte de Minya pour une utilisation hors ligne';

  @override
  String get mapOfflineMapStatusTitle => 'État de la carte hors ligne';

  @override
  String mapOfflineMapStatus(int tiles, String megabytes) {
    return 'Carte hors ligne : $tiles tuiles enregistrées · $megabytes Mo';
  }

  @override
  String mapDownloadEstimate(int tiles, String megabytes) {
    return 'Estimation : $tiles tuiles, environ $megabytes Mo (20 Ko par tuile).';
  }

  @override
  String mapDownloadProgress(int percent, int tiles) {
    return '$percent % · $tiles tuiles traitées';
  }

  @override
  String get mapDownloadCancel => 'Annuler';

  @override
  String get mapDownloadProviderUnavailable =>
      'Téléchargement indisponible. Configurez un fournisseur autorisant le stockage et le téléchargement ; les tuiles OSM publiques ne peuvent pas être téléchargées en masse.';

  @override
  String get mapDownloadFailed =>
      'Échec du téléchargement. Vérifiez la connexion et réessayez.';

  @override
  String get mapDownloadCompleted =>
      'La carte de la zone est prête à être utilisée hors ligne.';

  @override
  String get whereTo => 'Planifier un trajet';

  @override
  String get settings => 'Réglages';

  @override
  String get fromLabel => 'De';

  @override
  String get toLabel => 'À';

  @override
  String get leaveAt => 'Quand partez-vous ?';

  @override
  String get leaveNow => 'Maintenant';

  @override
  String get chooseTime => 'Choisir une heure';

  @override
  String get chooseStation => 'Choisir un lieu';

  @override
  String get clearSelection => 'Effacer la sélection';

  @override
  String get searchNoTripsFromStation =>
      'Aucun trajet n’est disponible depuis cette gare.';

  @override
  String get searchNoOriginsToStation =>
      'Aucun trajet n’est disponible vers cette gare.';

  @override
  String get chooseBothPlaces =>
      'Choisissez votre départ et votre destination.';

  @override
  String get searchTrips => 'Chercher des trajets';

  @override
  String get swapPlaces => 'Inverser';

  @override
  String get resultsTitle => 'Vos trajets';

  @override
  String get fastestTag => 'Le plus rapide';

  @override
  String get paretoCheapest => 'Le moins cher';

  @override
  String get paretoGreenest => 'Le plus écologique';

  @override
  String get paretoFastAndCheap => 'Rapide et économique';

  @override
  String aiChatPreferenceLabel(String preference) {
    return 'Préférence : $preference';
  }

  @override
  String resultsRouteSemantics(String category, String duration) {
    return 'Résultat d’itinéraire, $category, $duration';
  }

  @override
  String resultsRouteDuration(String minutes) {
    return '$minutes minutes';
  }

  @override
  String resultsPredictedEta(String minutes) {
    return 'Prévision : $minutes minutes selon votre historique de trajets';
  }

  @override
  String get paretoFewestTransfers => 'Le moins de correspondances';

  @override
  String get paretoBalanced => 'Équilibré';

  @override
  String get noTrips => 'Aucun trajet trouvé. Essayez une autre heure.';

  @override
  String get journeyNoRoute =>
      'Aucun itinéraire n’est disponible pour ce trajet.';

  @override
  String journeyTotalPrice(String price) {
    return 'Prix total : EGP $price';
  }

  @override
  String get journeyPriceUpdated => 'Prix mis à jour';

  @override
  String get journeyOfflinePrice => 'Tarif FINAL hors ligne';

  @override
  String journeyTotalDuration(String duration) {
    return 'Durée totale : $duration';
  }

  @override
  String journeyCarbonEstimate(String amount) {
    return 'Économie estimée de CO2 par rapport à la voiture (à vol d’oiseau) : $amount kg';
  }

  @override
  String journeyTotalCarbonEstimate(String amount) {
    return 'Économie totale estimée de CO2 par rapport à la voiture (à vol d’oiseau) : $amount kg';
  }

  @override
  String get journeyCarbonUnavailable =>
      'Estimation de CO2 indisponible pour ce trajet.';

  @override
  String get journeyFareGuidanceOnly =>
      'Tarif indicatif uniquement ; les horaires et la durée du trajet ne sont pas vérifiés.';

  @override
  String get journeyFareCheckBooking => 'Consultez le site de réservation ENR';

  @override
  String journeyFareFirstClass(String price) {
    return 'Première classe : $price';
  }

  @override
  String journeyFareSecondClass(String price) {
    return 'Deuxième classe : $price';
  }

  @override
  String journeyFareFirstTotal(String price) {
    return 'Total en première classe : EGP $price';
  }

  @override
  String journeyFareSecondTotal(String price) {
    return 'Total en deuxième classe : EGP $price';
  }

  @override
  String get journeyFareFirstTotalUnknown =>
      'Total en première classe indisponible ; consultez le site de réservation ENR.';

  @override
  String get journeyFareSecondTotalUnknown =>
      'Total en deuxième classe indisponible ; consultez le site de réservation ENR.';

  @override
  String get minUnit => 'min';

  @override
  String durationShort(int minutes) {
    return '$minutes min';
  }

  @override
  String waitMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Vous attendez $minutes minutes',
      one: 'Vous attendez 1 minute',
      zero: 'Pas d’attente',
    );
    return '$_temp0';
  }

  @override
  String transfersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changements',
      one: '1 changement',
      zero: 'Sans changement',
    );
    return '$_temp0';
  }

  @override
  String departsAt(String time) {
    return 'Départ à $time';
  }

  @override
  String arriveAt(String time) {
    return 'Arrivée à $time';
  }

  @override
  String get statusLive => 'En direct';

  @override
  String get statusScheduled => 'Selon l’horaire';

  @override
  String get sourceLive => 'en direct';

  @override
  String get sourcePredicted => 'estimé';

  @override
  String get crowdLow => 'Beaucoup de place';

  @override
  String get crowdMedium => 'Quelques places debout';

  @override
  String get crowdHigh => 'Très bondé';

  @override
  String get expectedCrowdingLabel => 'Affluence prévue (selon l’heure)';

  @override
  String get expectedCrowdingLight => 'Faible';

  @override
  String get expectedCrowdingModerate => 'Modérée';

  @override
  String get expectedCrowdingBusy => 'Forte';

  @override
  String get tripTitle => 'Votre trajet';

  @override
  String stepNumber(int n) {
    return 'Étape $n';
  }

  @override
  String get modeMetro => 'Métro';

  @override
  String get modeWalk => 'Marche';

  @override
  String legInstruction(
    String mode,
    String line,
    String origin,
    String destination,
  ) {
    return 'Prenez le $mode $line de $origin à $destination';
  }

  @override
  String walkInstruction(String destination) {
    return 'Marchez jusqu’à $destination';
  }

  @override
  String get rateTitle => 'Comment s’est passé le trajet ?';

  @override
  String get rateThanks => 'Merci ! Cela aide les autres voyageurs.';

  @override
  String get appearance => 'Apparence';

  @override
  String get themeSystem => 'Automatique';

  @override
  String get themeLight => 'Mode jour';

  @override
  String get themeDark => 'Mode nuit';

  @override
  String get language => 'Langue';

  @override
  String get languageSystem => 'Langue de l’appareil';

  @override
  String get languageOptionArabic => 'Arabe';

  @override
  String get languageOptionEnglish => 'Anglais';

  @override
  String get languageOptionFrench => 'Français';

  @override
  String get languageOptionGerman => 'Allemand';

  @override
  String get languageOptionItalian => 'Italien';

  @override
  String get largeText => 'Grand texte';

  @override
  String get largeTextHint => 'Agrandit le texte partout';

  @override
  String get adminTitle => 'Administration TransitSync';

  @override
  String get adminNavTrips => 'Trajets';

  @override
  String get adminNavReports => 'Signalements';

  @override
  String get adminSidebarMissingCoordinates => 'Coordonnées manquantes';

  @override
  String get adminSidebarTrains => 'Trains';

  @override
  String get adminTrainRoutesTitle => 'Trains - horaires et tarifs';

  @override
  String get adminExpandSidebar => 'Développer la barre latérale';

  @override
  String get adminCollapseSidebar => 'Réduire la barre latérale';

  @override
  String get adminWorkspaceLabel => 'ESPACE DE TRAVAIL';

  @override
  String get adminDashboardSearchHint => 'Rechercher dans le tableau de bord…';

  @override
  String get adminLastTrips => 'Derniers trajets';

  @override
  String get adminLastSevenDays => 'Trajets des 7 derniers jours';

  @override
  String get adminNoTripActivity =>
      'Aucun trajet n’a été enregistré au cours des 7 derniers jours.';

  @override
  String get adminDashboardTrendUnavailable => 'Indisponible';

  @override
  String get adminDashboardFirestoreTotal => 'Total depuis Firestore';

  @override
  String get adminDashboardTripCountSource =>
      'Nombre total de documents dans les trajets';

  @override
  String get adminDashboardReportCountSource =>
      'Signalements renvoyés par l’API';

  @override
  String get adminDashboardUserCountUnavailable =>
      'La source du nombre d’utilisateurs n’est pas connectée';

  @override
  String get adminViewAll => 'Tout afficher';

  @override
  String get adminRecordId => 'Identifiant de l’enregistrement';

  @override
  String get adminStationCoordinates => 'Coordonnées';

  @override
  String get adminStatus => 'État';

  @override
  String get adminActions => 'Actions';

  @override
  String get adminStatusActive => 'Actif';

  @override
  String get adminStatusInactive => 'Inactif';

  @override
  String get adminAllOption => 'Tout';

  @override
  String get adminStationSearchHint => 'Rechercher un nom de station';

  @override
  String adminPageOfPages(Object page, Object pages) {
    return 'Page $page sur $pages';
  }

  @override
  String get adminPreviousPage => 'Page précédente';

  @override
  String get adminNextPage => 'Page suivante';

  @override
  String get signIn => 'Se connecter';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get fieldRequired => 'Ce champ est obligatoire';

  @override
  String get navOverview => 'Vue d’ensemble';

  @override
  String get navDemand => 'Demande';

  @override
  String get navLines => 'Lignes';

  @override
  String get navFleet => 'Flotte';

  @override
  String get navPerformance => 'Résultats';

  @override
  String get kpiPassengers => 'Voyageurs aujourd’hui';

  @override
  String get kpiAvgWait => 'Attente moyenne';

  @override
  String get kpiBusyLines => 'Lignes chargées';

  @override
  String get kpiFleetUse => 'Utilisation de la flotte';

  @override
  String get busiestLines => 'Lignes les plus chargées en ce moment';

  @override
  String get demandTitle => 'Voyageurs attendus par heure';

  @override
  String get legendPredicted => 'Prévision';

  @override
  String get legendActual => 'Jusqu’à maintenant';

  @override
  String peakHourLabel(String time) {
    return 'Heure de pointe : $time';
  }

  @override
  String loadPercent(int percent) {
    return 'Rempli à $percent %';
  }

  @override
  String vehiclesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count véhicules',
      one: '1 véhicule',
    );
    return '$_temp0';
  }

  @override
  String get healthNormal => 'Circule normalement';

  @override
  String get healthDelayed => 'Retards';

  @override
  String get fleetTitle => 'Véhicules par ligne';

  @override
  String get fleetNow => 'Actuel';

  @override
  String get fleetSuggested => 'Suggestion TransitSync';

  @override
  String fleetSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count véhicules',
      one: '1 véhicule',
    );
    return 'TransitSync suggère de déplacer $_temp0 entre les lignes.';
  }

  @override
  String get perfTitle => 'TransitSync face à la méthode traditionnelle';

  @override
  String get perfTraditional => 'Traditionnel';

  @override
  String get perfTransitSync => 'TransitSync';

  @override
  String get metricAvgWait => 'Attente moyenne (min)';

  @override
  String get metricUtilization => 'Utilisation des véhicules (%)';

  @override
  String get metricCrowded => 'Heures de lignes bondées';

  @override
  String improvedBy(int percent) {
    return '$percent % mieux';
  }

  @override
  String get modeTrain => 'Train';

  @override
  String get chooseGovernorate => 'Choisir un gouvernorat';

  @override
  String get searchHint => 'Rechercher';

  @override
  String get stationSearchHint => 'Rechercher une station';

  @override
  String get chooseCityHint => 'Choisir une ville';

  @override
  String placesIn(String governorate) {
    return 'Lieux : $governorate';
  }

  @override
  String get noDataForGovernorate =>
      'Pas encore de données de transport pour ce gouvernorat.';

  @override
  String get noData => 'Aucune donnée';

  @override
  String get exploreMap => 'Explorer la carte';

  @override
  String get mapTitle => 'Carte des transports';

  @override
  String get priceNotAvailable => 'Prix non disponible';

  @override
  String trainNumberLabel(String number) {
    return 'Train $number';
  }

  @override
  String get mapRegion => 'Ville';

  @override
  String get mapModes => 'Types de transport';

  @override
  String mapStationCount(int count) {
    return '$count stations';
  }

  @override
  String get mapLimitedCoverage => 'Données limitées';

  @override
  String mapLineCount(int count) {
    return '$count lignes cartographiées';
  }

  @override
  String get mapNoStations =>
      'Aucune station de ces types de transport n’est disponible dans cette zone.';

  @override
  String get stationEnglishOnly => 'Nom disponible uniquement en anglais';

  @override
  String get stationWithoutName => 'Station sans nom';

  @override
  String get mapNoLineRoutes =>
      'Aucun itinéraire de ligne n’est disponible pour cette ville.';

  @override
  String get mapTilesError =>
      'Les tuiles n’ont pas pu charger ; les stations et lignes restent visibles.';

  @override
  String get mapMeetingPointFirstPrompt =>
      'Choisissez le premier point sur la carte.';

  @override
  String get mapMeetingPointSecondPrompt =>
      'Choisissez le deuxième point sur la carte.';

  @override
  String get mapMeetingPointError =>
      'Aucune station de rencontre n’a été trouvée.';

  @override
  String mapMeetingPointDistanceFirst(String distance) {
    return 'Distance depuis le premier point : $distance';
  }

  @override
  String mapMeetingPointDistanceSecond(String distance) {
    return 'Distance depuis le deuxième point : $distance';
  }

  @override
  String mapDistanceKilometers(String distance) {
    return '$distance km';
  }

  @override
  String mapDistanceMeters(int distance) {
    return '$distance m';
  }

  @override
  String mapCompareDistance(String distance) {
    return 'Distance : $distance';
  }

  @override
  String mapCompareWalkingTime(int minutes) {
    return 'Temps de marche estimé : $minutes min';
  }

  @override
  String mapComparePrice(String price) {
    return 'Prix : $price';
  }

  @override
  String get mapStartTrip => 'Démarrer le trajet';

  @override
  String get mapMeetingPointButton => 'Comparer deux points';

  @override
  String get mapOfflineNotice =>
      'Mode hors ligne - les stations restent disponibles.';

  @override
  String get mapOfflineRoadNotice =>
      'Mode hors ligne - les stations restent disponibles ; la carte des rues peut être indisponible.';

  @override
  String get mapReload => 'Recharger la carte';

  @override
  String get mapUnavailable =>
      'Les cartes ne sont pas disponibles sur cet appareil.';

  @override
  String get mapLoadFailure =>
      'La carte n’a pas pu charger. Vérifiez la connexion puis réessayez.';

  @override
  String get mapCancelLoading => 'Annuler le chargement';

  @override
  String get mapLoadCancelled => 'Le chargement de la carte a été annulé.';

  @override
  String get mapPickerSearchHint => 'Rechercher un lieu ou une station...';

  @override
  String get mapPickerSearchFailure => 'La recherche d’adresse a échoué.';

  @override
  String get mapPickerResolvingAddress => 'Recherche de l’adresse...';

  @override
  String get mapPickerConfirm => 'Confirmer le lieu';

  @override
  String get editPlace => 'Modifier le lieu';

  @override
  String get placeNameExample => 'Ex. : salle de sport, grand-mère, cours';

  @override
  String get placeOnMap => 'Emplacement sur la carte';

  @override
  String get placeChooseOnMap => 'Touchez pour choisir un emplacement';

  @override
  String get placeNameRequired => 'Saisissez un nom de lieu.';

  @override
  String placeNameLength(int min, int max) {
    return 'Le nom doit contenir entre $min et $max caractères.';
  }

  @override
  String get placeSelectOnMap => 'Choisissez d’abord le lieu sur la carte.';

  @override
  String get placeOutsideEgypt => 'Choisissez un emplacement en Égypte.';

  @override
  String get placeNotFound => 'Lieu introuvable.';

  @override
  String placeSaved(String name) {
    return '$name a été enregistré.';
  }

  @override
  String get placeDeleteTitle => 'Supprimer le lieu ?';

  @override
  String placeDeleteConfirmation(String name) {
    return 'Voulez-vous vraiment supprimer $name ?';
  }

  @override
  String get placesFixedTitle => 'Lieux fixes';

  @override
  String get emptyCustomPlacesTitle => 'Aucun lieu personnalisé pour l’instant';

  @override
  String get emptyCustomPlacesHint =>
      'Ajoutez votre salle de sport, un cours ou un autre lieu.';

  @override
  String savedPlacesLimit(int count) {
    return 'Vous pouvez enregistrer jusqu’à $count lieux personnalisés.';
  }

  @override
  String get nearbyLocationRequired =>
      'Activez la localisation pour trouver les stations proches.';

  @override
  String get nearbyDistanceUnavailable =>
      'La distance est indisponible tant que la localisation est désactivée.';

  @override
  String preferencesLoadError(String error) {
    return 'Impossible de charger les paramètres : $error';
  }

  @override
  String get mapOsmAttribution => '© contributeurs OpenStreetMap';

  @override
  String get mapSourceOfficial => 'Source officielle';

  @override
  String get mapSourceOpenData => 'Données ouvertes';

  @override
  String get mapSourceOsm => 'OpenStreetMap · communauté';

  @override
  String get mapSourceGoogleMaps => 'Google Maps';

  @override
  String get noSchedulesAvailable =>
      'Aucun horaire vérifié n’est encore disponible ; les résultats de trajet ne peuvent pas être affichés.';

  @override
  String get onboardingTitle => 'Configurer TransitSync';

  @override
  String get onboardingIntro =>
      'Choisissez les options qui facilitent vos trajets. Vous pourrez les modifier dans les paramètres.';

  @override
  String get onboardingLanguageTitle => 'Choisir la langue';

  @override
  String get onboardingTextSizeTitle => 'Choisir la taille du texte';

  @override
  String get textSizeHint =>
      'Visualisez le texte pendant que vous changez sa taille.';

  @override
  String get textPreview =>
      'Des réglages adaptés rendent votre trajet plus clair.';

  @override
  String get textSizeSmall => 'Petite';

  @override
  String get textSizeNormal => 'Normale';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizeVeryLarge => 'Très grande';

  @override
  String get onboardingThemeTitle => 'Choisir l’apparence';

  @override
  String get themePreviewHint =>
      'Prévisualisez l’application ou suivez l’apparence de l’appareil.';

  @override
  String get onboardingWalkingTitle => 'Votre façon de marcher';

  @override
  String get walkingTimeHint =>
      'Ces choix estiment le temps de marche jusqu’à une station ; la distance est approximative.';

  @override
  String get walkingSpeedTitle => 'Allure de marche';

  @override
  String get paceSlow => 'Tranquille';

  @override
  String get paceNormal => 'Normale';

  @override
  String get paceFast => 'Rapide';

  @override
  String get maxWalkingDistanceTitle => 'Marche maximale jusqu’à une station';

  @override
  String walkDistance(int meters) {
    String _temp0 = intl.Intl.pluralLogic(
      meters,
      locale: localeName,
      other: '$meters m',
    );
    return '$_temp0';
  }

  @override
  String get onboardingPlacesTitle => 'Enregistrer des lieux utiles';

  @override
  String get onboardingPlacesHint =>
      'Facultatif : choisissez le domicile ou le travail dans la liste des stations.';

  @override
  String get homePlace => 'Domicile';

  @override
  String get workPlace => 'Travail';

  @override
  String get onboardingLocationTitle => 'Utiliser votre position';

  @override
  String get locationRationale =>
      'La position aide à trouver les stations proches et à suivre la marche. Elle reste sur l’appareil.';

  @override
  String get requestLocation => 'Autoriser la position';

  @override
  String get locationGranted => 'L’autorisation de localisation est prête.';

  @override
  String get locationDenied =>
      'Position indisponible ou autorisation refusée. Vous pouvez choisir une station manuellement.';

  @override
  String get chooseManually => 'Je choisirai manuellement';

  @override
  String get onboardingNext => 'Suivant';

  @override
  String get onboardingSkip => 'Ignorer';

  @override
  String get onboardingFinish => 'Terminer';

  @override
  String get settingsFontSize => 'Taille du texte';

  @override
  String get adminTextScaleSmall => 'Petit';

  @override
  String get adminTextScaleNormal => 'Normal';

  @override
  String get adminTextScaleLarge => 'Grand';

  @override
  String get adminTextScaleExtraLarge => 'Très grand';

  @override
  String get settingsWalking => 'Préférences de marche';

  @override
  String get resetOnboarding => 'Recommencer la configuration';

  @override
  String get offlineBannerText =>
      'Vous êtes hors ligne. Les données enregistrées sont utilisées.';

  @override
  String offlineBannerUpdated(String time) {
    return 'Hors ligne - dernière mise à jour : $time';
  }

  @override
  String get offlineBannerNoUpdate =>
      'Hors ligne - aucune mise à jour enregistrée';

  @override
  String get connectionStatusUnavailable => 'État du réseau indisponible.';

  @override
  String get savedItemsTitle => 'Enregistrés';

  @override
  String get savedItemUnavailable => 'Indisponible dans les données actuelles';

  @override
  String get cancel => 'Annuler';

  @override
  String get savedPlacesTitle => 'Lieux enregistrés';

  @override
  String get savedRoutesTitle => 'Itinéraires enregistrés';

  @override
  String get recentTripsTitle => 'Trajets récents';

  @override
  String get favoritesTitle => 'Stations et lignes favorites';

  @override
  String get addPlace => 'Ajouter un lieu';

  @override
  String get placeName => 'Nom du lieu';

  @override
  String get emptySavedPlaces => 'Aucun lieu enregistré.';

  @override
  String get emptySavedRoutes => 'Aucun itinéraire enregistré.';

  @override
  String get emptyRecentTrips => 'Vos recherches récentes apparaîtront ici.';

  @override
  String get emptyFavorites => 'Aucune station ou ligne favorite.';

  @override
  String get saveRoute => 'Enregistrer l’itinéraire';

  @override
  String get routeSaved => 'Itinéraire enregistré pour un accès hors ligne.';

  @override
  String get clearRecentTrips => 'Effacer les trajets récents';

  @override
  String get deleteItem => 'Supprimer';

  @override
  String get savePlace => 'Enregistrer le lieu';

  @override
  String get nearestStationButton => 'Station la plus proche';

  @override
  String get nearestStationsTitle => 'Stations à proximité';

  @override
  String get modeAll => 'Tout';

  @override
  String get locationServicesDisabled =>
      'Activez la localisation ou choisissez un point sur la carte.';

  @override
  String get locationPositionUnavailable =>
      'Position indisponible. Choisissez un point sur la carte.';

  @override
  String get manualLocationTitle => 'Choisir un lieu sur la carte';

  @override
  String get manualLocationHint =>
      'Touchez la carte pour définir le point de départ.';

  @override
  String get noNearbyStations => 'Aucune station ne correspond à ce filtre.';

  @override
  String distanceEstimate(int meters) {
    return 'Environ $meters m à vol d’oiseau';
  }

  @override
  String walkingDuration(int minutes) {
    return 'Environ $minutes min à pied';
  }

  @override
  String get outsideWalkingRange =>
      'Au-delà de votre distance de marche préférée';

  @override
  String arrivalNotification(String station) {
    return 'Vous êtes arrivé à $station.';
  }

  @override
  String get startWalking => 'Marcher jusqu’à la station';

  @override
  String get stopWalking => 'Arrêter le suivi à pied';

  @override
  String get startTripFromStation => 'Commencer un trajet ici';

  @override
  String get showStationOnMap => 'Afficher sur la carte';

  @override
  String get stationRegionUnavailable =>
      'La zone de la station est inconnue ; choisissez un départ manuellement.';

  @override
  String get mapTilesUnavailable =>
      'Le fond de carte est indisponible hors ligne. Les stations et lignes restent visibles.';

  @override
  String get aiModelComparisonTitle => 'Comparaison WAPE des modèles';

  @override
  String get aiDashboardTitle => 'Analyses IA';

  @override
  String get aiArrivalReportButton => 'Le train est arrivé';

  @override
  String get aiChatWelcome =>
      'Posez une question courte, par exemple : « Maghagha vers Matay » ou « station la plus proche de moi ».';

  @override
  String get aiChatQuickNearest => 'Station la plus proche';

  @override
  String get startJourney => 'Démarrer le trajet';

  @override
  String get aiChatQuickCheapest => 'Trajet le moins cher';

  @override
  String get aiChatQuickFastest => 'Trajet le plus rapide';

  @override
  String aiChatStationSuggestions(String query, String stations) {
    return 'Impossible de trouver « $query ». Vouliez-vous dire : $stations ?';
  }

  @override
  String get aiChatNoFinalRoute =>
      'Aucun trajet vérifié entre ces stations ne figure dans les données.';

  @override
  String get carbonImpactEmptyExplainer =>
      'Enregistrez vos trajets pour voir leur nombre, la distance, les économies et l’impact CO₂.';

  @override
  String get aiChatNeedRoute =>
      'D’où partez-vous et où souhaitez-vous aller ? Indiquez les deux lieux.';

  @override
  String aiChatSinglePlaceDestination(String place) {
    return 'Je prends $place comme destination. D’où partez-vous ?';
  }

  @override
  String aiChatCurrentPlaceNeedsDestination(String place) {
    return 'D’accord, votre point de départ est $place. Où souhaitez-vous aller ?';
  }

  @override
  String aiChatNeedDestination(String place) {
    return 'D’accord, votre point de départ est $place. Indiquez votre destination.';
  }

  @override
  String aiChatRouteEndpoints(String origin, String destination) {
    return 'Départ : $origin · Destination : $destination';
  }

  @override
  String get aiChatRouteDetailsUnavailable =>
      'Aucune donnée vérifiée sur les lignes et correspondances n’est disponible pour ce trajet.';

  @override
  String get aiChatClarifyFareOrTime =>
      'Parlez-vous du tarif ou de l’heure d’arrivée ?';

  @override
  String get aiChatNearestLocationRequired =>
      'Pour trouver la station réellement la plus proche, autorisez l’accès à votre position actuelle.';

  @override
  String aiChatNearestStation(String station, String distance) {
    return 'Station la plus proche selon les données de l’application : $station, à environ $distance m à vol d’oiseau.';
  }

  @override
  String get aiChatNearestUnavailable =>
      'Les données disponibles sur les stations ne suffisent pas pour trouver la plus proche.';

  @override
  String get aiChatLineStatusUnavailable =>
      'Aucune donnée vérifiée en temps réel sur la ligne n’est disponible. Je ne peux pas confirmer le service ni proposer une alternative sans données fiables.';

  @override
  String get aiArrivalReportSuccess =>
      'Merci, votre signalement d’arrivée réelle a été envoyé.';

  @override
  String get aiArrivalReportFailure =>
      'Envoi impossible. Vérifiez la connexion et réessayez.';

  @override
  String get aiDelayReportButton => 'Signaler un retard';

  @override
  String get aiDelayReportTitle => 'Signaler un retard de train';

  @override
  String get aiDelayMinutesLabel => 'Retard en minutes';

  @override
  String get aiDelayReportSuccess =>
      'Merci, votre signalement de retard a été envoyé.';

  @override
  String get aiReportSubmit => 'Envoyer le signalement';

  @override
  String aiBestModel(String model) {
    return 'WAPE le plus faible pour cette période : $model';
  }

  @override
  String get aiTestPeriod => 'Test';

  @override
  String get aiValidationPeriod => 'Validation';

  @override
  String get aiForecastCapacityTitle => 'Demande prévue vs capacité';

  @override
  String get aiForecastUnavailable =>
      'Aucun fichier de prévision horaire ou de capacité n’a été fourni.';

  @override
  String aiForecastRunId(String runId) {
    return 'Exécution : $runId';
  }

  @override
  String aiForecastModelVersion(String model, String version) {
    return 'Modèle : $model · $version';
  }

  @override
  String aiForecastGeneratedAt(String date) {
    return 'Généré le : $date';
  }

  @override
  String aiForecastWape(String value) {
    return 'WAPE : $value';
  }

  @override
  String get aiForecastPredictionsTitle => 'Prévisions';

  @override
  String aiForecastLine(String lineId) {
    return 'Ligne : $lineId';
  }

  @override
  String aiForecastTargetStart(String date) {
    return 'Heure cible : $date';
  }

  @override
  String aiForecastHorizonHours(String hours) {
    return 'Horizon : $hours heures';
  }

  @override
  String aiForecastPredictedPassengers(String count) {
    return 'Passagers prévus : $count';
  }

  @override
  String aiForecastCongestion(String level) {
    return 'Congestion relative : $level';
  }

  @override
  String aiForecastConfidence(String value) {
    return 'Confiance : $value';
  }

  @override
  String get aiForecastRealBadge => 'Données réelles';

  @override
  String get aiForecastDisclaimer =>
      'Les niveaux de congestion sont des estimations relatives, pas des mesures d’occupation réelle.';

  @override
  String get aiForecastCongestionLow => 'Faible';

  @override
  String get aiForecastCongestionMedium => 'Moyenne';

  @override
  String get aiForecastCongestionHigh => 'Élevée';

  @override
  String get aiHeatmapTitle => 'Carte thermique horaire de la demande';

  @override
  String get aiHourlyUnavailable =>
      'Les prévisions par ligne et par heure ne sont pas encore disponibles.';

  @override
  String get aiRouteFilter => 'Ligne';

  @override
  String get aiPeriodFilter => 'Période d’évaluation';

  @override
  String aiTrainPeriod(String start, String end) {
    return 'Période d’entraînement : $start – $end';
  }

  @override
  String aiPeakHour(String hour, String passengers) {
    return '$hour · $passengers passagers';
  }

  @override
  String aiAveragePerHour(String value) {
    return 'Moyenne horaire : $value';
  }

  @override
  String aiMaxHour(String value) {
    return 'Maximum en une heure : $value';
  }

  @override
  String get comparisonTitle => 'Traditionnel vs TransitSync';

  @override
  String get transparencyTitle => 'Transparence des données';

  @override
  String get sourceBreakdownTitle => 'Enregistrements de transport par source';

  @override
  String sourceCountPercent(String count, String percent) {
    return '$count enregistrements · $percent %';
  }

  @override
  String get sourceBreakdownNote =>
      'Les pourcentages comptent le champ source des stations, lignes et itinéraires ; ils ne représentent pas les passagers.';

  @override
  String get sourceLicenseTitle => 'Sources et licences';

  @override
  String get sourceAttribution => 'Attribution';

  @override
  String get shareTrip => 'Partager le trajet';

  @override
  String shareOrigin(String place) {
    return 'Départ : $place';
  }

  @override
  String shareDestination(String place) {
    return 'Arrivée : $place';
  }

  @override
  String shareModes(String modes) {
    return 'Modes : $modes';
  }

  @override
  String shareDuration(int minutes) {
    return 'Durée : $minutes min';
  }

  @override
  String shareImportCode(String code) {
    return 'Code d’importation : $code';
  }

  @override
  String get importRoute => 'Importer un code d’itinéraire';

  @override
  String get routeCodeHint => 'Collez un code d’itinéraire TransitSync.';

  @override
  String get invalidRouteCode =>
      'Ce code d’itinéraire est invalide ou non pris en charge.';

  @override
  String get routeImported => 'Itinéraire importé et enregistré hors ligne.';

  @override
  String get routeAlreadySaved => 'Cet itinéraire est déjà enregistré.';

  @override
  String get pasteRouteCode => 'Coller depuis le presse-papiers';

  @override
  String get pitchTitle => 'TransitSync en bref';

  @override
  String get pitchProblemTitle => 'Le problème';

  @override
  String get pitchProblemBody =>
      'Les données de transport sont fragmentées et le jeu actuel ne contient pas d’horaires complets.';

  @override
  String get pitchSolutionTitle => 'La solution';

  @override
  String pitchBaseline(String model, String wape) {
    return 'Meilleure référence : $model · WAPE $wape %';
  }

  @override
  String pitchBestModel(String model, String wape) {
    return 'Meilleur modèle évalué : $model · WAPE $wape %';
  }

  @override
  String pitchRelativeImprovement(String percent) {
    return 'Réduction relative du WAPE par rapport à la meilleure référence : $percent %';
  }

  @override
  String get pitchNoComparison =>
      'Aucune ligne de test comparable n’est disponible dans les fichiers de résultats.';

  @override
  String get pitchViewAi => 'Voir les analyses IA';

  @override
  String get navPitch => 'Présentation';

  @override
  String get sourceUnknown => 'Source indisponible';

  @override
  String get navMore => 'Plus';

  @override
  String get carbonTitle => 'Mon impact écologique';

  @override
  String get carbonStraightLineEstimate => 'Approximatif (à vol d’oiseau)';

  @override
  String get carbonEstimateDisclaimer =>
      'Les économies affichées utilisent les valeurs réelles saisies après le trajet.';

  @override
  String get carbonUnavailable =>
      'Saisissez les données réelles du trajet pour calculer son impact.';

  @override
  String carbonSavings(String amount) {
    return 'Vous avez économisé $amount kg de CO2';
  }

  @override
  String carbonAdded(String amount) {
    return 'Émissions supplémentaires estimées par rapport à une voiture : $amount kg éq. CO2';
  }

  @override
  String carbonTreeEquivalent(String count) {
    return 'Environ $count années d’absorption de CO2 par un arbre urbain';
  }

  @override
  String get carbonRecordTitle => 'Enregistrer un trajet effectué';

  @override
  String get carbonRecordConfirmation =>
      'Saisissez la distance et la durée réelles, le prix du billet et le tarif voiture ou taxi pour la même distance.';

  @override
  String get carbonRecordTrip => 'J’ai effectué ce trajet';

  @override
  String get carbonActualValuesHint =>
      'Après le trajet, saisissez les valeurs réelles. Aucune valeur manquante n’est estimée.';

  @override
  String get carbonActualDistance => 'Distance réellement parcourue (km)';

  @override
  String get carbonActualDuration => 'Durée réelle du trajet (minutes)';

  @override
  String get carbonTicketFare => 'Prix du billet payé (EGP)';

  @override
  String get carbonAlternativeFareInput =>
      'Tarif voiture ou taxi pour la même distance (EGP)';

  @override
  String get carbonSaveCompletedTrip => 'Enregistrer l’impact du trajet';

  @override
  String carbonMoneySaved(String amount) {
    return 'Économie par rapport à la voiture ou au taxi : $amount EGP';
  }

  @override
  String carbonMoneyExtra(String amount) {
    return 'Vous avez payé $amount EGP de plus qu’en voiture ou en taxi';
  }

  @override
  String carbonCo2Saved(String amount) {
    return 'CO2 économisé : $amount kg';
  }

  @override
  String get carbonCo2Unavailable =>
      'L’économie de CO2 n’est pas disponible pour ce mode faute de facteur d’émission vérifié.';

  @override
  String carbonTripDuration(String minutes) {
    return 'Durée du trajet : $minutes minutes';
  }

  @override
  String carbonTicketPaid(String amount) {
    return 'Billet payé : $amount EGP';
  }

  @override
  String carbonAlternativeFare(String amount) {
    return 'Comparaison voiture ou taxi : $amount EGP';
  }

  @override
  String get carbonPositiveValueRequired =>
      'Saisissez un nombre supérieur à zéro.';

  @override
  String get carbonFareValueRequired =>
      'Saisissez un tarif valide, supérieur ou égal à zéro.';

  @override
  String get carbonDurationValueRequired =>
      'Saisissez un nombre entier de minutes.';

  @override
  String get carbonRecordSuccess =>
      'Trajet ajouté à votre impact écologique local.';

  @override
  String get carbonAlreadyRecorded => 'Ce trajet a déjà été enregistré.';

  @override
  String get carbonRecordFailure =>
      'Impossible d’enregistrer le trajet localement. Vérifiez le stockage de l’appareil et réessayez.';

  @override
  String get carbonLedgerError =>
      'Impossible de lire les données locales de votre impact écologique.';

  @override
  String get carbonHowCalculated => 'Méthode d’estimation';

  @override
  String get carbonFormula =>
      'Économie = tarif voiture/taxi − prix du billet. CO2 économisé = distance réelle × (facteur voiture − facteur transport).';

  @override
  String get carbonFactorsSource =>
      'L’estimation CO2 utilise les facteurs par passager-kilomètre UK DESNZ / DEFRA 2024.';

  @override
  String get carbonImpactTitle => 'Mon impact écologique';

  @override
  String get myImpactTitle => 'Mon impact';

  @override
  String get communityImpactTitle => 'Notre impact';

  @override
  String get myImpactCo2Saved => 'CO2 économisé';

  @override
  String myImpactCo2Amount(String amount) {
    return '$amount kg de CO2';
  }

  @override
  String carbonJourneyCount(String count) {
    return '$count trajets enregistrés';
  }

  @override
  String carbonDistanceTotal(String amount) {
    return 'Distance totale : $amount km';
  }

  @override
  String carbonShareText(String amount) {
    return 'J’ai économisé $amount kg de CO2 avec TransitSync';
  }

  @override
  String get carbonShareAction => 'Partager votre impact';

  @override
  String myImpactShareText(String savedEgp, String tripCount, String co2Saved) {
    return 'J’ai économisé $savedEgp EGP, effectué $tripCount trajets et économisé $co2Saved kg de CO2 avec TransitSync';
  }

  @override
  String carbonTotal(String amount) {
    return 'Impact net estimé enregistré : $amount kg éq. CO2';
  }

  @override
  String get carbonImpactEmpty => 'Aucun trajet n’a encore été enregistré.';

  @override
  String get cityCarbonTitle => 'Impact écologique de la ville';

  @override
  String get feedbackStationsUnavailable =>
      'Les informations des stations de ce trajet sont indisponibles. Le commentaire ne peut pas être envoyé.';

  @override
  String nearestStationOutOfRange(String distance) {
    return 'La station de transport la plus proche est à $distance km, au-delà de la zone de couverture de 10 km. Les données des stations peuvent être incomplètes.';
  }

  @override
  String get chooseStationManually => 'Choisir une station manuellement';

  @override
  String get helpAddYourStation => 'Aidez-nous à ajouter votre station';

  @override
  String get helpAddStationOpenFailed =>
      'Impossible d’ouvrir OpenStreetMap. Réessayez plus tard.';

  @override
  String get fakeCallMenuTitle => 'Faux appel';

  @override
  String get fakeCallMenuSubtitle => 'Touchez pour lancer un faux appel';

  @override
  String get fakeCallEmergencyButton => 'Faux appel d’urgence';

  @override
  String get safetyTitle => 'Sécurité';

  @override
  String get fakeCallButton => 'Programmer un appel';

  @override
  String get fakeCallSetupTitle => 'Configurer un appel programmé';

  @override
  String get fakeCallSetupHint =>
      'Choisissez le nom affiché et le délai. Les réglages restent sur cet appareil.';

  @override
  String get fakeCallCallerName => 'Nom de l’appelant';

  @override
  String get fakeCallDelay => 'Délai en secondes';

  @override
  String get fakeCallDelayRangeHint => 'Choisissez entre 1 et 3600 secondes.';

  @override
  String get fakeCallStart => 'Lancer le compte à rebours';

  @override
  String fakeCallCountdown(int seconds) {
    return 'Appel dans $seconds seconde(s).';
  }

  @override
  String get fakeCallIncoming => 'Appel entrant';

  @override
  String get fakeCallAnswer => 'Répondre';

  @override
  String get fakeCallDecline => 'Refuser';

  @override
  String get fakeCallEnd => 'Terminer l’appel';

  @override
  String fakeCallDuration(String time) {
    return 'Durée de l’appel : $time';
  }

  @override
  String get fakeCallBackgroundNotice =>
      'Le minuteur de l’appel programmé s’est terminé en arrière-plan. Aucune notification système n’a été envoyée.';

  @override
  String get fakeCallNameRequired => 'Saisissez un nom d’appelant.';

  @override
  String get fakeCallDefaultName => 'Appel entrant';

  @override
  String get fakeCallDelayInvalid => 'Saisissez un délai de 1 à 3600 secondes.';

  @override
  String get fakeCallSaveError =>
      'Impossible d’enregistrer les réglages de l’appel sur cet appareil.';

  @override
  String get meetingPointTitle => 'Point de rencontre';

  @override
  String get meetingPointIntro =>
      'Définissez les deux lieux de départ et l’heure de départ. Les estimations sont approximatives et reposent uniquement sur la marche en ligne droite.';

  @override
  String get meetingPointFirst => 'Premier lieu';

  @override
  String get meetingPointSecond => 'Deuxième lieu';

  @override
  String get meetingPointLocationNotSet => 'Aucun lieu sélectionné.';

  @override
  String get meetingPointMyLocation => 'Utiliser ma position actuelle';

  @override
  String get meetingPointSelectMap => 'Choisir sur la carte';

  @override
  String get meetingPointCodeLabel => 'Code de position à partager';

  @override
  String get meetingPointCodeHint =>
      'Saisissez le code partagé par l’autre personne';

  @override
  String get meetingPointCodeApply => 'Utiliser le code';

  @override
  String get meetingPointCodeShare => 'Partager le code du lieu sélectionné';

  @override
  String get meetingPointCodeCopied => 'Code de position copié.';

  @override
  String get meetingPointCodeInvalid =>
      'Ce code de position est invalide. Vérifiez-le et réessayez.';

  @override
  String get meetingPointMissingFirst =>
      'Choisissez le premier lieu pour continuer.';

  @override
  String get meetingPointMissingBoth =>
      'Choisissez les deux lieux avant de calculer les propositions.';

  @override
  String get meetingPointDeparture => 'Heure de départ';

  @override
  String get meetingPointChooseDeparture => 'Modifier l’heure de départ';

  @override
  String get meetingPointFind => 'Trouver les meilleurs points de rencontre';

  @override
  String get meetingPointNoStations =>
      'Aucune station avec des coordonnées vérifiées n’est disponible près de ces lieux ; aucune proposition ne peut être calculée.';

  @override
  String get meetingPointStationsUnavailable =>
      'Impossible de charger les stations de rendez-vous.';

  @override
  String get meetingPointApproximate =>
      'Estimation approximative de marche en ligne droite';

  @override
  String get meetingPointWalkOnly =>
      'Les horaires de transport ne sont pas disponibles ; seules des durées de marche approximatives sont affichées.';

  @override
  String get meetingPointMapFirst => 'Premier lieu';

  @override
  String get meetingPointMapSecond => 'Deuxième lieu';

  @override
  String get meetingPointMapStation => 'Station de rencontre';

  @override
  String meetingPointArrivalFirst(String time) {
    return 'Arrivée du premier lieu : $time';
  }

  @override
  String meetingPointArrivalSecond(String time) {
    return 'Arrivée du deuxième lieu : $time';
  }

  @override
  String meetingPointWaiting(int minutes) {
    return 'Écart d’attente estimé : $minutes min';
  }

  @override
  String meetingPointLatest(String time) {
    return 'Dernière arrivée prévue : $time';
  }

  @override
  String get meetingPointShareSuggestion =>
      'Partager la proposition sur WhatsApp';

  @override
  String get meetingPointCopySuggestion => 'Copier le message';

  @override
  String get meetingPointWhatsAppUnavailable =>
      'WhatsApp ne peut pas être ouvert. Vous pouvez copier et partager le message manuellement.';

  @override
  String get meetingPointCopySuccess => 'Message copié.';

  @override
  String get meetingPointCopyFailure => 'Impossible de copier le message.';

  @override
  String meetingPointShareText(String station, String arrival) {
    return 'Point de rencontre proposé : $station\nArrivée prévue : $arrival\nCette estimation est approximative et limitée à la marche.';
  }

  @override
  String get safeTripMode =>
      'Classer les trajets selon une estimation de sécurité';

  @override
  String get safeTripModeHint =>
      'Classement approximatif fondé sur la marche, l’heure de départ et la source des stations ; sans garantie de sécurité.';

  @override
  String safetyScoreLabel(int score) {
    return 'Sécurité estimée : $score/100';
  }

  @override
  String get safetyConfidenceHigh => 'Confiance élevée';

  @override
  String get safetyConfidenceMedium => 'Confiance moyenne';

  @override
  String get safetyConfidenceLow => 'Confiance faible';

  @override
  String get safetyDisclaimer =>
      'Cette estimation repose sur les données disponibles et ne garantit pas la sécurité.';

  @override
  String get safetyUnavailableDetails =>
      'Les évaluations des conducteurs et l’éclairage en direct ne sont pas disponibles sans données serveur vérifiées.';

  @override
  String get safetyFactorWalking => 'Marche jusqu’à la station la plus proche';

  @override
  String get safetyFactorTime => 'Heure de départ';

  @override
  String get safetyFactorStation => 'Source des stations sélectionnées';

  @override
  String get safetyFactorLighting => 'Éclairage des stations sélectionnées';

  @override
  String get safetyUnknown => 'Inconnu';

  @override
  String safetyWalkingDistance(int meters) {
    return '$meters m';
  }

  @override
  String get safetyDaytime => 'Jour';

  @override
  String get safetyNight => 'Nuit';

  @override
  String get safetyLit => 'Indiqué comme éclairé dans les données';

  @override
  String get safetyUnlit => 'Indiqué comme non éclairé dans les données';

  @override
  String get safetyStationSources => 'Sources des données des stations';

  @override
  String get feedbackTitle => 'Évaluer un trajet récent';

  @override
  String get feedbackMenuTitle => 'Commentaires';

  @override
  String get feedbackOpenForm => 'Évaluer un trajet';

  @override
  String get feedbackLatestTrip => 'Dernier trajet';

  @override
  String get feedbackAdminTitle => 'Avis des passagers';

  @override
  String get feedbackIntro => 'L’avis est envoyé à l’administration.';

  @override
  String get feedbackChooseTrip => 'Choisir un trajet de l’historique';

  @override
  String get feedbackNoRecentTrips => 'Aucun trajet récent à évaluer.';

  @override
  String get feedbackTripUnavailable =>
      'Les données des stations de ce trajet ne sont pas disponibles.';

  @override
  String get feedbackRating => 'Évaluer le trajet de une à cinq étoiles';

  @override
  String feedbackRatingLabel(int rating) {
    return 'Évaluation : $rating sur 5';
  }

  @override
  String get feedbackDriverQuestion => 'Le conducteur était-il satisfaisant ?';

  @override
  String get feedbackDriverGood => 'Oui';

  @override
  String get feedbackDriverNo => 'Non';

  @override
  String get feedbackDriverNotApplicable => 'Sans objet';

  @override
  String get feedbackIssueQuestion => 'Y avait-il un problème ?';

  @override
  String get feedbackIssueCrowded => 'Affluence';

  @override
  String get feedbackIssueReckless => 'Conduite imprudente';

  @override
  String get feedbackIssueAirConditioning => 'Climatisation';

  @override
  String get feedbackIssueDarkStation => 'Station sombre';

  @override
  String get feedbackIssueNewRoute => 'Suggérer un nouvel itinéraire';

  @override
  String get feedbackAffectedStation => 'Station concernée par l’avis';

  @override
  String get feedbackLineOptional => 'Ligne (facultatif)';

  @override
  String get feedbackLineUnknown => 'Non précisée';

  @override
  String get feedbackNote => 'Note courte (facultatif)';

  @override
  String get feedbackNoteHint =>
      'Ajoutez brièvement des détails sans information personnelle.';

  @override
  String get feedbackSubmit => 'Enregistrer l’avis';

  @override
  String get feedbackLocalNotice =>
      'Si l’envoi échoue, l’avis reste sur cet appareil et sera envoyé au retour de la connexion.';

  @override
  String get feedbackSavedWaiting =>
      'Votre avis a été enregistré et sera envoyé lorsque le service sera disponible.';

  @override
  String get feedbackSaveFailure =>
      'Impossible d’enregistrer l’avis sur cet appareil.';

  @override
  String get feedbackSubmitFailure =>
      'L’avis est enregistré sur cet appareil, mais n’a pas pu être envoyé à l’administration.';

  @override
  String get feedbackSubmitted => 'Votre avis a été envoyé.';

  @override
  String get adminRatingsTitle => 'Évaluations des trajets';

  @override
  String get adminPassengerRatingsTitle => 'Avis';

  @override
  String get adminRatingsEmpty =>
      'Aucune évaluation de trajet n’a encore été envoyée.';

  @override
  String get adminRatingTripLabel => 'Trajet';

  @override
  String get adminRatingDateLabel => 'Envoyé';

  @override
  String get adminRatingUserLabel => 'Passager';

  @override
  String get feedbackUserLabel => 'Identifiant utilisateur';

  @override
  String get feedbackFilters => 'Filtrer les avis';

  @override
  String get feedbackFilterAll => 'Tout';

  @override
  String get feedbackFilterIssue => 'Problème';

  @override
  String get feedbackFilterRegion => 'Région';

  @override
  String get feedbackFilterLine => 'Ligne';

  @override
  String get feedbackNoMatches => 'Aucun avis ne correspond à ces filtres.';

  @override
  String get feedbackNoMapCoordinates =>
      'Aucune coordonnée vérifiée de station n’est disponible pour afficher ces avis sur la carte.';

  @override
  String feedbackAlertTitle(String issue, int count) {
    return 'Problème « $issue » répété dans $count avis';
  }

  @override
  String feedbackAlertGroup(String region, String line) {
    return 'Région : $region · Ligne : $line';
  }

  @override
  String get trustedContactsTitle => 'Contacts de confiance';

  @override
  String get trustedContactsLocalNotice =>
      'Les noms et numéros sont enregistrés uniquement sur cet appareil et ne sont pas envoyés à un serveur.';

  @override
  String get trustedContactsConsentNeeded =>
      'Un consentement explicite est requis avant l’ajout d’un contact.';

  @override
  String get trustedContactsConsentGranted =>
      'Le consentement est actif ; les données restent sur cet appareil.';

  @override
  String get trustedContactsConsentTitle =>
      'Consentement à l’enregistrement des contacts';

  @override
  String get trustedContactsConsentDescription =>
      'Si vous acceptez, les noms et numéros seront enregistrés sur cet appareil pour ouvrir WhatsApp. Aucun message n’est envoyé automatiquement. Vous pouvez retirer votre consentement pour supprimer les données enregistrées.';

  @override
  String get trustedContactsConsentAgree => 'J’accepte';

  @override
  String get trustedContactsAdd => 'Ajouter un contact';

  @override
  String get trustedContactsEmpty => 'Aucun contact pour le moment.';

  @override
  String get trustedContactsRevoke =>
      'Retirer le consentement et supprimer les données';

  @override
  String get trustedContactsRevokeTitle => 'Retirer le consentement ?';

  @override
  String get trustedContactsRevokeConfirmation =>
      'Tous les contacts enregistrés sur cet appareil seront supprimés.';

  @override
  String get trustedContactsName => 'Nom';

  @override
  String get trustedContactsPhone => 'Numéro de téléphone';

  @override
  String get trustedContactsNameRequired => 'Saisissez un nom.';

  @override
  String get trustedContactsPhoneInvalid =>
      'Saisissez un numéro international de 8 à 15 chiffres.';

  @override
  String get trustedContactsDuplicate => 'Ce numéro est déjà enregistré.';

  @override
  String get trustedContactsEdit => 'Modifier';

  @override
  String get trustedContactsDelete => 'Supprimer';

  @override
  String get trustedContactsDeleteTitle => 'Supprimer le contact ?';

  @override
  String get trustedContactsDeleteConfirmation =>
      'Le nom et le numéro enregistrés seront supprimés de cet appareil.';

  @override
  String get trustedContactsSave => 'Enregistrer';

  @override
  String get trustedContactsSaveError =>
      'Impossible d’enregistrer les contacts sur cet appareil.';

  @override
  String get safeTripTitle => 'Suivi de l’arrivée en sécurité';

  @override
  String get safeTripLocalLocationNotice =>
      'La position est vérifiée sur cet appareil uniquement lorsque cet écran est ouvert.';

  @override
  String get safeTripManualSendNotice =>
      'WhatsApp ouvre un message préparé. Le passager doit appuyer sur Envoyer ; aucun message n’est envoyé automatiquement.';

  @override
  String get safeTripDestinationUnavailable =>
      'Les coordonnées fiables de la destination sont absentes des données des stations.';

  @override
  String get safeTripStartTracking => 'Commencer le suivi d’arrivée';

  @override
  String get safeTripStopTracking => 'Arrêter le suivi';

  @override
  String safeTripTracking(int minutes) {
    return 'Suivi démarré. Durée prévue : $minutes minutes ; une alerte apparaît après un délai supplémentaire de 15 minutes.';
  }

  @override
  String safeTripArrived(String destination) {
    return 'Arrivée à $destination. Vous pouvez ouvrir un message pour prévenir un proche.';
  }

  @override
  String get safeTripLatePrompt =>
      'La durée prévue, plus 15 minutes, est dépassée. Voulez-vous ouvrir un message ?';

  @override
  String get safeTripRecipient => 'Destinataire du message';

  @override
  String get safeTripNoNumber => 'Choisir un destinataire dans WhatsApp';

  @override
  String get safeTripOpenWhatsApp => 'Ouvrir WhatsApp';

  @override
  String get safeTripWhatsAppUnavailable =>
      'Impossible d’ouvrir WhatsApp. Vous pouvez copier le message et l’envoyer manuellement.';

  @override
  String get safeTripCopyMessage => 'Copier le message';

  @override
  String get safeTripMessageCopied => 'Message copié.';

  @override
  String get safeTripCopyFailure => 'Impossible de copier le message.';

  @override
  String get safeTripLocationUnavailable =>
      'Position indisponible. Vérifiez l’autorisation et le service de localisation, puis réessayez.';

  @override
  String get safeTripArrivalMessage => 'Je suis arrivé·e sans problème ✅';

  @override
  String get safeTripLateMessage => 'Encore en route ; tout va bien.';

  @override
  String get adminStationsLabel => 'Stations';

  @override
  String get adminUsersLabel => 'Utilisateurs';

  @override
  String get adminSettingsTitle => 'Paramètres d’administration';

  @override
  String get adminCairoMetroStations => 'Stations du métro du Caire';

  @override
  String get adminAddRealStation => 'Ajouter une station réelle';

  @override
  String get adminEditStation => 'Modifier la station';

  @override
  String get adminDeleteStationTitle => 'Supprimer la station ?';

  @override
  String get adminRealStationName => 'Nom réel de la station';

  @override
  String get adminEnterStationName => 'Saisissez un nom de station';

  @override
  String get adminMetroLine => 'Ligne de métro';

  @override
  String get adminNoStations => 'Aucune station pour le moment.';

  @override
  String get adminRealStationsLabel => 'Stations réelles';

  @override
  String get adminMetroLinesLabel => 'Lignes de métro';

  @override
  String get adminNoUsers =>
      'Aucun utilisateur pour le moment. Les comptes apparaîtront après la connexion du serveur.';

  @override
  String get adminServerAdminToken => 'Jeton d’accès administrateur du serveur';

  @override
  String get adminServerAdminTokenHelp =>
      'Saisissez le jeton défini par TRANSITSYNC_ADMIN_TOKEN sur le serveur.';

  @override
  String get adminInvalidCredentials =>
      'Identifiants administrateur incorrects';

  @override
  String get adminFirebaseInitializing => 'Initialisation de Firebase…';

  @override
  String get adminFirebaseInitializationFailed =>
      'Impossible d’initialiser Firebase. Vérifiez la configuration Firebase Web et rechargez la page.';

  @override
  String get adminServerUnavailable =>
      'Impossible de joindre le serveur administratif. Vérifiez la connexion et réessayez.';

  @override
  String get homeUrbanTransitButton =>
      'Lignes de métro et de transport électrique';

  @override
  String get stationDetailsTitle => 'Détails de la station';

  @override
  String get stationNoConfirmedDetails =>
      'Aucun détail confirmé n\'est disponible pour cette station.';

  @override
  String get stationCoordinatePending => 'Coordonnée en cours de vérification';

  @override
  String get stationOpenMap => 'Ouvrir sur la carte';

  @override
  String get stationOfficialSchedules => 'Horaires fixes du tableau officiel';

  @override
  String get stationUnverifiedSchedule =>
      'Horaire non vérifié par une source officielle';

  @override
  String get stationDetailsLoadError =>
      'Impossible de charger les données de la station.';

  @override
  String get stationAddress => 'Adresse';

  @override
  String get stationAreaCity => 'Quartier / ville';

  @override
  String get stationNearbyLandmark => 'Monument à proximité';

  @override
  String get stationUnavailableData =>
      'Non disponible dans les données actuelles';

  @override
  String get stationCoordinates => 'Coordonnées';

  @override
  String get stationSchedulesTitle => 'Horaires des trains';

  @override
  String stationTrainNumber(String number) {
    return 'Train $number';
  }

  @override
  String get stationNoSchedules =>
      'Aucun horaire vérifié n\'est actuellement disponible pour cette station.';

  @override
  String get stationSchedulesLoadError =>
      'Impossible de charger les horaires des trains.';

  @override
  String get stationCountryName => 'Égypte';

  @override
  String get currencyEgpShort => 'EGP';

  @override
  String get weekdaySunday => 'dimanche';

  @override
  String get weekdayMonday => 'lundi';

  @override
  String get weekdayTuesday => 'mardi';

  @override
  String get weekdayWednesday => 'mercredi';

  @override
  String get weekdayThursday => 'jeudi';

  @override
  String get weekdayFriday => 'vendredi';

  @override
  String get weekdaySaturday => 'samedi';

  @override
  String get listSeparator => ', ';

  @override
  String get urbanTransitTitle => 'Métro et transport électrique';

  @override
  String get urbanTransitLoadError =>
      'Impossible de charger les données des lignes.';

  @override
  String get urbanTransitLine => 'Ligne';

  @override
  String get fromStation => 'Station de départ';

  @override
  String get toStation => 'Station d\'arrivée';

  @override
  String get nearbyStationDetails => 'Détails de la station';

  @override
  String stationPickerFoundCount(String count) {
    return '$count stations trouvées';
  }

  @override
  String get navigationBack => 'Retour';

  @override
  String get urbanTransitChooseRoute =>
      'Choisissez un mode, une ligne et deux stations';

  @override
  String get urbanTransitNoLines => 'Aucune ligne disponible';

  @override
  String get urbanTransitStationCount => 'Nombre de stations';

  @override
  String get urbanTransitNoVerifiedData =>
      'Aucune donnée vérifiée n\'est disponible pour ce mode.';

  @override
  String get urbanTransitChooseDifferentStations =>
      'Choisissez deux stations différentes';

  @override
  String get urbanTransitCoordinates => 'Coordonnées';

  @override
  String get urbanTransitFare => 'Tarif';

  @override
  String get urbanTransitPounds => 'EGP';

  @override
  String get urbanTransitFirstTrip => 'Premier trajet';

  @override
  String get urbanTransitLastTrip => 'Dernier trajet';

  @override
  String get urbanTransitPeakFrequency => 'Fréquence aux heures de pointe';

  @override
  String get urbanTransitOffPeakFrequency => 'Fréquence hors pointe';

  @override
  String urbanTransitEveryMinutes(String count) {
    return 'Toutes les $count minutes';
  }

  @override
  String urbanTransitStationCountValue(String count) {
    return '$count stations';
  }

  @override
  String get adminOverviewLoading =>
      'Chargement des données du tableau de bord...';

  @override
  String adminStationSaved(String name) {
    return '$name a été enregistrée avec succès';
  }

  @override
  String get adminStationSaveError => 'Impossible d\'enregistrer la station.';

  @override
  String get adminAddStationTitle => 'Ajouter une station';

  @override
  String get adminLatitudeOptional => 'Latitude (facultatif)';

  @override
  String get adminLongitudeOptional => 'Longitude (facultatif)';

  @override
  String get adminSaving => 'Enregistrement...';

  @override
  String get adminFareSaved => 'Tarif enregistré avec succès';

  @override
  String get adminFareSaveError => 'Impossible d\'enregistrer le tarif.';

  @override
  String get adminAddTrainFareTitle => 'Ajouter un tarif de train';

  @override
  String get adminLoadingStations => 'Chargement des stations...';

  @override
  String get adminFarePriceLabel => 'Prix en EGP';

  @override
  String get adminFareDateLabel => 'Date';

  @override
  String get adminDateFormatHint => 'AAAA-MM-JJ';

  @override
  String get adminSaveFare => 'Enregistrer le tarif';

  @override
  String get adminMissingCoordsTitle => 'Coordonnées manquantes';

  @override
  String adminMissingCoordsProgress(String completed, String total) {
    return '$completed / $total terminées';
  }

  @override
  String get adminMissingCoordsEmpty =>
      'Aucune autre station n\'a de coordonnées manquantes.';

  @override
  String get adminAddCoordinate => 'Ajouter des coordonnées';

  @override
  String get adminStationNameRequired => 'Le nom de la station est obligatoire';

  @override
  String get adminTransportModeInvalid => 'Mode de transport invalide';

  @override
  String get adminCityInvalid => 'Ville invalide';

  @override
  String get adminSourceInvalid => 'Source invalide';

  @override
  String get adminLatitudeInvalid => 'La latitude doit être en Égypte (22–32)';

  @override
  String get adminLongitudeInvalid =>
      'La longitude doit être en Égypte (24–36)';

  @override
  String get adminCoordinatesBothRequired =>
      'Saisissez la latitude et la longitude';

  @override
  String get adminFareSelectStations =>
      'Sélectionnez les stations de départ et d\'arrivée';

  @override
  String get adminFareDifferentStations =>
      'Les stations de départ et d\'arrivée doivent être différentes';

  @override
  String get adminFarePriceRange =>
      'Le prix doit être supérieur à 0 et inférieur ou égal à 1 000';

  @override
  String get adminFareDateInvalid => 'Format de date invalide (AAAA-MM-JJ)';

  @override
  String get adminCityMinya => 'Minya';

  @override
  String get adminCityCairo => 'Le Caire';

  @override
  String get adminCityGiza => 'Gizeh';

  @override
  String get adminCityAlexandria => 'Alexandrie';

  @override
  String get adminCityAssiut => 'Assiout';

  @override
  String get adminCitySohag => 'Sohag';

  @override
  String get adminCityQena => 'Qena';

  @override
  String get adminCityLuxor => 'Louxor';

  @override
  String get adminCityAswan => 'Assouan';

  @override
  String get adminCityBeniSuef => 'Beni Suef';

  @override
  String get adminCityFaiyum => 'Fayoum';

  @override
  String get adminRegionGreaterCairo => 'Région du Grand Caire';

  @override
  String get adminRegionAlexandria => 'Région d\'Alexandrie';

  @override
  String get adminRegionDelta => 'Région du Delta';

  @override
  String get adminRegionCanalSinai => 'Région du canal et du Sinaï';

  @override
  String get adminRegionNorthUpperEgypt => 'Région du nord de la Haute-Égypte';

  @override
  String get adminRegionSouthUpperEgyptRedSea =>
      'Région du sud de la Haute-Égypte et de la mer Rouge';

  @override
  String get adminRegionMatrouh => 'Région de Matrouh';

  @override
  String get governorateCairo => 'Le Caire';

  @override
  String get governorateGiza => 'Gizeh';

  @override
  String get governorateQalyubia => 'Qalyubia';

  @override
  String get governorateAlexandria => 'Alexandrie';

  @override
  String get governorateAlexandriaDemo =>
      'Alexandrie (démo - données estimées)';

  @override
  String get governorateBeheira => 'Beheira';

  @override
  String get governorateMatrouh => 'Matrouh';

  @override
  String get governorateDakahlia => 'Dakahlia';

  @override
  String get governorateSharqia => 'Sharqia';

  @override
  String get governorateGharbia => 'Gharbia';

  @override
  String get governorateMonufia => 'Monufia';

  @override
  String get governorateKafrElSheikh => 'Kafr el-Cheikh';

  @override
  String get governorateDamietta => 'Damiette';

  @override
  String get governoratePortSaid => 'Port-Saïd';

  @override
  String get governorateIsmailia => 'Ismaïlia';

  @override
  String get governorateSuez => 'Suez';

  @override
  String get governorateNorthSinai => 'Sinaï du Nord';

  @override
  String get governorateSouthSinai => 'Sinaï du Sud';

  @override
  String get governorateRedSea => 'Mer Rouge';

  @override
  String get governorateFayoum => 'Fayoum';

  @override
  String get governorateBeniSuef => 'Beni Suef';

  @override
  String get governorateMinya => 'Minya';

  @override
  String get governorateAssiut => 'Assiout';

  @override
  String get governorateSohag => 'Sohag';

  @override
  String get governorateQena => 'Qena';

  @override
  String get governorateLuxor => 'Louxor';

  @override
  String get governorateAswan => 'Assouan';

  @override
  String get governorateNewValley => 'Nouvelle-Vallée';

  @override
  String get adminLinesAdd => 'Ajouter une ligne';

  @override
  String get adminLinesEdit => 'Modifier la ligne';

  @override
  String get adminLinesDelete => 'Supprimer la ligne';

  @override
  String get adminLinesEmpty => 'Aucune ligne';

  @override
  String get adminLineName => 'Nom de la ligne';

  @override
  String get adminLineColor => 'Couleur';

  @override
  String get adminLineActive => 'Active';

  @override
  String get adminOperationFailed =>
      'L\'opération a échoué. Vérifiez votre connexion et réessayez.';

  @override
  String get adminRegion => 'Région';

  @override
  String get adminGovernorate => 'Gouvernorat';

  @override
  String get adminLatitude => 'Latitude';

  @override
  String get adminLongitude => 'Longitude';

  @override
  String get adminOrder => 'Ordre';

  @override
  String get adminCoordinatesUnverifiedEstimate => 'Non vérifiées — estimées';

  @override
  String get adminNoMatchingStations => 'Aucune station correspondante';

  @override
  String get adminOpenDuplicates => 'Stations en double';

  @override
  String get adminExactCoordinatesRequired =>
      'Saisissez les coordonnées exactes de la station';

  @override
  String get adminTrainDeleteRouteTitle => 'Supprimer le trajet';

  @override
  String adminTrainDeleteRouteConfirm(String number) {
    return 'Supprimer le train numéro $number ?';
  }

  @override
  String get adminTrainAddRoute => 'Ajouter un trajet';

  @override
  String get adminTrainSearchNumber => 'Rechercher par numéro de train';

  @override
  String get adminTrainNoMatches => 'Aucun trajet ne correspond aux filtres.';

  @override
  String get adminTrainRouteColumn => 'De → vers';

  @override
  String get adminTrainNumberColumn => 'Numéro du train';

  @override
  String get adminTrainTypeColumn => 'Type';

  @override
  String get adminTrainClassColumn => 'Classe';

  @override
  String get adminTrainDepartureColumn => 'Départ';

  @override
  String get adminTrainArrivalColumn => 'Arrivée';

  @override
  String get adminTrainDurationColumn => 'Durée';

  @override
  String get adminTrainFareColumn => 'Tarif';

  @override
  String get adminTrainStopsColumn => 'Arrêts';

  @override
  String get adminTrainAcColumn => 'Climatisé';

  @override
  String get adminTrainStatusColumn => 'Statut';

  @override
  String get adminTrainActionsColumn => 'Actions';

  @override
  String get adminTrainDataLoadError =>
      'Impossible de charger les données des trains.';

  @override
  String get adminTrainFirebaseUnavailable =>
      'Firebase n\'est pas configuré ; aucune opération effectuée.';

  @override
  String get adminTrainSaveError =>
      'Impossible d\'enregistrer le trajet. Vérifiez la connexion.';

  @override
  String get adminTrainDeleteError =>
      'Impossible de supprimer le trajet. Vérifiez la connexion.';

  @override
  String get adminTrainSaved => 'Trajet enregistré.';

  @override
  String get adminTrainEstimated => 'Estimé';

  @override
  String get adminTrainVerifiedViaEnr => 'Vérifié par ENR';

  @override
  String get adminTrainActive => 'Actif';

  @override
  String get adminTrainInactive => 'À l\'arrêt';

  @override
  String get adminTrainEdit => 'Modifier';

  @override
  String get adminTrainDraftHidden => 'Brouillon - masqué';

  @override
  String get adminTrainAcYes => 'Oui';

  @override
  String get adminTrainAcNo => 'Non';

  @override
  String get adminTrainFormAddTitle => 'Ajouter un trajet ferroviaire';

  @override
  String get adminTrainFormEditTitle => 'Modifier le trajet ferroviaire';

  @override
  String get adminTrainFromStationId => 'Identifiant de la station de départ';

  @override
  String get adminTrainToStationId => 'Identifiant de la station d\'arrivée';

  @override
  String get adminTrainTypeLabel => 'Type de train';

  @override
  String get adminTrainClassLabel => 'Classe';

  @override
  String get adminTrainPriceOptional =>
      'Prix en EGP - facultatif jusqu\'à vérification';

  @override
  String get adminTrainFirstClassPrice => 'Tarif première classe';

  @override
  String get adminTrainSecondClassPrice => 'Tarif deuxième classe';

  @override
  String get adminTrainDepartureTime => 'Heure de départ (24 h)';

  @override
  String get adminTrainArrivalTime => 'Heure d\'arrivée (24 h)';

  @override
  String get adminTrainDurationLabel => 'Durée (exemple : 2h 30m)';

  @override
  String get adminTrainSourceUrl => 'URL de la source officielle (HTTPS)';

  @override
  String get adminTrainVerifiedTitle =>
      'Données vérifiées à partir de la source';

  @override
  String get adminTrainVerifiedHelp =>
      'Le trajet reste un brouillon masqué jusqu\'à la vérification de toutes les données auprès d\'une source officielle.';

  @override
  String get adminTrainStopsOrder => 'Arrêts dans l\'ordre';

  @override
  String get adminTrainAddStop => 'Ajouter un arrêt';

  @override
  String get adminTrainDeleteStop => 'Supprimer l\'arrêt';

  @override
  String adminTrainStopField(String number) {
    return 'Arrêt $number';
  }

  @override
  String get adminTrainStopsStatus => 'État de vérification des arrêts';

  @override
  String get adminTrainStopsVerified => 'Vérifiés officiellement';

  @override
  String get adminTrainStopsPending => 'En attente de vérification';

  @override
  String get adminTrainServiceStatus => 'État du service';

  @override
  String get adminTrainInvalidRouteData =>
      'Les données du trajet sont invalides.';

  @override
  String adminTrainLengthLimit(String count) {
    return 'Maximum : $count caractères';
  }

  @override
  String get adminTrainNumberValidation =>
      'Saisissez un numéro de train ou laissez en brouillon';

  @override
  String get adminTrainTimeValidation =>
      'Saisissez l\'heure au format 24 h HH:MM';

  @override
  String get adminTrainPriceValidation => 'Saisissez un tarif valide';

  @override
  String get adminTrainDurationValidation =>
      'Saisissez une durée telle que 2h 30m';

  @override
  String get adminTrainSourceValidation =>
      'Saisissez une URL officielle HTTPS de enr.gov.eg';

  @override
  String get adminScheduleSectionTitle => 'Horaires fixes des trains';

  @override
  String get adminScheduleAdd => 'Ajouter un horaire de train';

  @override
  String get adminScheduleVerificationNotice =>
      'Seuls les horaires vérifiés par une source officielle de l\'autorité ferroviaire sont présentés comme officiels.';

  @override
  String get adminScheduleEmpty =>
      'Aucun horaire de train vérifié n\'est actuellement disponible.';

  @override
  String get adminScheduleDays => 'Jours de circulation';

  @override
  String get adminScheduleNotVerified => 'Non vérifié';

  @override
  String get adminScheduleDayRequired =>
      'Sélectionnez au moins un jour de circulation.';

  @override
  String get adminScheduleWaitForStations =>
      'Attendez le chargement des stations avant de modifier les horaires.';

  @override
  String get adminScheduleSaveError => 'Impossible d\'enregistrer l\'horaire.';

  @override
  String get adminScheduleDeleteError => 'Impossible de supprimer l\'horaire.';

  @override
  String get adminScheduleLoadError =>
      'Impossible de charger les horaires des trains.';

  @override
  String get adminPendingCoordinatesInstructions =>
      'Saisissez un lien Google Maps complet pour localiser précisément chaque station.';

  @override
  String get adminPendingCoordinatesEmpty =>
      'Aucune station n\'est signalée sans coordonnées.';

  @override
  String adminPendingCoordinatesCount(String count) {
    return 'Stations : $count';
  }

  @override
  String get adminGoogleMapsLink => 'Lien Google Maps';

  @override
  String get adminSaveCoordinates => 'Enregistrer les coordonnées';

  @override
  String get adminCoordinatesUrlError =>
      'Impossible d\'extraire les coordonnées. Saisissez un lien Google Maps complet.';

  @override
  String adminCoordinatesSaved(String name) {
    return 'Coordonnées enregistrées pour $name';
  }

  @override
  String get adminCoordinatesSaveError =>
      'Impossible d\'enregistrer les coordonnées.';

  @override
  String get adminScheduleEdit => 'Modifier l\'horaire du train';

  @override
  String get adminSchedulePriceValidation =>
      'Saisissez un tarif entre 0 et 10 000 EGP';

  @override
  String get adminUrbanNetworksTitle =>
      'Lignes de métro et transports modernes';

  @override
  String get adminUrbanNetworksLoadError =>
      'Impossible de charger les données du réseau.';

  @override
  String get adminUrbanNoLines => 'Aucune ligne pour ce mode.';

  @override
  String get adminUrbanDraftHidden => 'Brouillon - masqué';

  @override
  String get adminUrbanModeLabel => 'Mode de transport';

  @override
  String get adminUrbanSchedulesAndFares => 'Horaires et tarifs';

  @override
  String get adminUrbanMetroPreview => 'Aperçu du métro';

  @override
  String get adminUrbanStationAlreadyExists =>
      'Cette station figure déjà sur cette ligne.';

  @override
  String get adminUrbanStationsSaved => 'Stations enregistrées.';

  @override
  String get adminUrbanStationsSaveError =>
      'Impossible d\'enregistrer les stations dans Firestore.';

  @override
  String get adminUrbanServiceSaved => 'Horaires et tarifs enregistrés.';

  @override
  String get adminUrbanServiceSaveError =>
      'Impossible d\'enregistrer les horaires et les tarifs dans Firestore.';

  @override
  String get adminUrbanMoveUp => 'Déplacer vers le haut';

  @override
  String get adminUrbanMoveDown => 'Déplacer vers le bas';

  @override
  String get adminUrbanMapHelp =>
      'Touchez la carte pour choisir l\'emplacement de la station et renseigner ses coordonnées.';

  @override
  String get adminUrbanStationNameTooLong =>
      'La longueur maximale est de 120 caractères';

  @override
  String get adminUrbanFirstTrip => 'Premier trajet';

  @override
  String get adminUrbanLastTrip => 'Dernier trajet';

  @override
  String get adminUrbanPeakFrequency =>
      'Fréquence en période de pointe, en minutes';

  @override
  String get adminUrbanOffPeakFrequency => 'Fréquence hors pointe, en minutes';

  @override
  String get adminUrbanFrequencyValidation => 'Saisissez un nombre de 1 à 180';

  @override
  String adminUrbanStationBandOneOrMore(Object count) {
    return '$count stations ou plus';
  }

  @override
  String adminUrbanStationBandRange(Object max, Object min) {
    return '$min-$max stations';
  }

  @override
  String adminUrbanDeleteStationConfirm(Object name) {
    return 'Retirer « $name » de cette ligne ?';
  }

  @override
  String get adminUrbanLatitudeOptional => 'Latitude (facultatif)';

  @override
  String get adminUrbanLongitudeOptional => 'Longitude (facultatif)';

  @override
  String get adminUrbanTimeFormat => 'HH:MM';

  @override
  String get adminDemoLoginLabel =>
      'Administrateur démo — sans connexion requise';

  @override
  String get adminMetroPreviewLoadError =>
      'Impossible de charger les données de la source unifiée.';

  @override
  String get adminMetroPreviewTitle => 'Aperçu des données du métro';

  @override
  String get adminPreviewOnly => 'Aperçu uniquement';

  @override
  String get adminMetroPreviewNotice =>
      'Les données du métro sont réservées à l\'aperçu administratif. Les stations ne sont pas vérifiées et ne sont pas visibles par les voyageurs. Les horaires et tarifs sont estimatifs et ne sont pas des données d\'exploitation en direct.';

  @override
  String adminMetroPositionCount(Object count) {
    return 'Nombre total d\'emplacements de station : $count';
  }

  @override
  String adminMetroUniqueStationCount(Object count) {
    return 'Stations uniques après déduplication des correspondances : $count';
  }

  @override
  String adminMetroLineStationCount(Object count, Object line) {
    return 'Ligne $line : $count stations';
  }

  @override
  String get adminMetroPlannerTitle => 'Calculer le trajet le plus court';

  @override
  String get adminMetroFromStation => 'Station de départ';

  @override
  String get adminMetroToStation => 'Station d\'arrivée';

  @override
  String get adminMetroFareCategory => 'Catégorie de billet';

  @override
  String get adminMetroFareStandard => 'Standard';

  @override
  String get adminMetroFareSeniorMilitaryPolice =>
      'Seniors 60+ / militaires / police';

  @override
  String get adminMetroFareAccessibility => 'Accessibilité';

  @override
  String adminMetroTransferAt(Object station) {
    return 'Correspondance à $station';
  }

  @override
  String get adminMetroExamples => 'Exemples de validation';

  @override
  String get adminMetroOperatingHours => 'Horaires estimés';

  @override
  String get adminMetroFirstTripEstimate => 'Premier trajet estimé : 05 h 15';

  @override
  String get adminMetroLastTripEstimate => 'Dernier trajet estimé : 00 h 30';

  @override
  String get adminMetroPeakFrequencyEstimate =>
      'Fréquence estimée aux heures de pointe : 4 à 6 minutes';

  @override
  String get adminMetroNightFrequencyEstimate =>
      'Fréquence estimée la nuit : 8 à 10 minutes';

  @override
  String adminMetroJourneyDurationEstimate(Object line, Object minutes) {
    return 'Durée estimée du trajet complet sur la ligne $line : environ $minutes minutes';
  }

  @override
  String get adminMetroEstimatedFares => 'Tarifs estimés pour l\'aperçu';

  @override
  String adminMetroFareBandEstimate(
    Object discounted,
    Object max,
    Object min,
    Object standard,
  ) {
    return '$min-$max stations : $standard EGP, tarif réduit $discounted EGP (estimation)';
  }

  @override
  String get adminMetroAccessibilityFareEstimate =>
      'Tarif accessibilité : 5 EGP quel que soit le nombre de stations (estimation)';

  @override
  String get adminMetroMonthlyPassEstimate =>
      'Abonnement mensuel - 60 trajets (estimation)';

  @override
  String adminMetroFareEstimate(Object price) {
    return '$price EGP (estimation)';
  }

  @override
  String adminMetroStationGovernorate(Object name) {
    return 'Gouvernorat : $name';
  }

  @override
  String adminMetroStationType(Object type) {
    return 'Type : $type';
  }

  @override
  String adminMetroStationLine(Object line) {
    return 'Ligne : $line';
  }

  @override
  String adminMetroStationTransfer(Object transfer) {
    return 'Correspondance : $transfer';
  }

  @override
  String get adminMetroStationVerified => 'Vérifiée';

  @override
  String get adminMetroStationUnverifiedEstimate => 'Non vérifiée - estimation';

  @override
  String get adminMetroLineOneRoute => 'Ligne 1 — Helwan — New El Marg';

  @override
  String get adminMetroLineTwoRoute => 'Ligne 2 — Shubra El Kheima — El Mounib';

  @override
  String get adminMetroLineThreeRoute =>
      'Ligne 3 — Adly Mansour — Université du Caire / Ket Kat';

  @override
  String adminMetroLineTitle(Object count, Object route) {
    return '$route ($count stations)';
  }

  @override
  String get adminMetroLineThreeBranches =>
      'Branche Rod El-Farag : Ket Kat, Soudan, Imbaba, El Bohy, El Qawmia, rocade, Rod El-Farag.\nBranche Université du Caire : Ket Kat, Tawfiqia, Wadi El-Nil, Ligue des États arabes, Bolak El-Dakrour, Université du Caire.';

  @override
  String adminMetroJourneySummary(
    Object count,
    Object fare,
    Object from,
    Object to,
  ) {
    return 'De $from à $to = $count stations = $fare';
  }

  @override
  String get adminMetroEstimatedLabel => 'Estimé';

  @override
  String adminMetroFareBandFare(Object price) {
    return '$price EGP';
  }

  @override
  String get adminMetroYes => 'Oui';

  @override
  String get adminMetroNo => 'Non';

  @override
  String get adminDuplicateReportTitle => 'Rapport des stations en double';

  @override
  String get adminDuplicateReportDescription =>
      'La fusion automatique est limitée aux stations de la source unifiée dont les noms correspondent exactement et qui sont distantes de moins de 100 mètres. Seul l\'enregistrement alias est masqué ; aucun enregistrement n\'est supprimé. Les autres cas restent à examiner manuellement.';

  @override
  String get adminDuplicateSeedLoadError =>
      'Impossible de charger la liste unifiée des stations.';

  @override
  String get adminDuplicateCloudLoadError =>
      'Impossible de charger les stations Firestore.';

  @override
  String get adminDuplicateAllRecords => 'Tous les enregistrements de stations';

  @override
  String get adminDuplicateAutoCandidates =>
      'Candidates à la fusion automatique';

  @override
  String get adminDuplicateManualPairs => 'Paires à examiner manuellement';

  @override
  String get adminDuplicateBackToStations => 'Retour aux stations';

  @override
  String get adminDuplicateMergeInProgress => 'Fusion sécurisée en cours...';

  @override
  String get adminDuplicateMergeAll => 'Exécuter la fusion groupée sécurisée';

  @override
  String get adminDuplicateSuggestedMerges => 'Fusions automatiques suggérées';

  @override
  String get adminDuplicateCanonicalExplanation =>
      'La station canonique est choisie selon la précision des coordonnées déclarées, puis la priorité de la source et le type de nœud OSM. Un identifiant stable départage les égalités afin de garantir un résultat déterministe.';

  @override
  String get adminDuplicateNeedsReview => 'À examiner manuellement';

  @override
  String get adminDuplicateNoReviewPairs =>
      'Aucune paire ne nécessite d\'examen manuel.';

  @override
  String adminDuplicateDistance(Object distance) {
    return '$distance m';
  }

  @override
  String adminDuplicateCanonicalId(Object id) {
    return 'Canonique : $id';
  }

  @override
  String adminDuplicateAliasId(Object id) {
    return 'Sera masqué comme alias : $id';
  }

  @override
  String adminDuplicateCanonicalCoordinates(Object lat, Object lng) {
    return 'Coordonnées canoniques : $lat, $lng';
  }

  @override
  String get adminDuplicateNameUnavailable => 'Nom indisponible';

  @override
  String adminDuplicateGovernorate(Object name) {
    return 'Gouvernorat : $name';
  }

  @override
  String get adminDuplicateGovernorateUnknown => 'Non précisé';

  @override
  String adminDuplicateCoordinates(Object lat, Object lng) {
    return 'Coordonnées : $lat, $lng';
  }

  @override
  String adminDuplicateId(Object id) {
    return 'Identifiant : $id';
  }

  @override
  String get adminDuplicateFromSource => 'Source unifiée';

  @override
  String get adminDuplicateOtherRecord => 'Autre enregistrement';

  @override
  String get adminDuplicateOutsideSource =>
      'Un enregistrement est hors de la source unifiée';

  @override
  String get adminDuplicateDistanceReview =>
      'Distance de 100 à moins de 500 mètres';

  @override
  String get adminDuplicateNamesDiffer =>
      'Les noms ne correspondent pas exactement';

  @override
  String get adminDuplicateSpatialOverlap =>
      'Le chevauchement spatial empêche la fusion automatique du groupe';

  @override
  String get adminDuplicateLastMergeResult =>
      'Résultat de la dernière fusion groupée';

  @override
  String adminDuplicateMergedCount(Object count) {
    return 'Paires fusionnées et alias masqués : $count';
  }

  @override
  String adminDuplicateRemainingCount(Object count) {
    return 'Paires restantes à examiner manuellement : $count';
  }

  @override
  String adminDuplicateFailedCount(Object count) {
    return 'Opérations non terminées : $count';
  }

  @override
  String get adminDuplicateConfirmTitle =>
      'Confirmer la fusion groupée sécurisée';

  @override
  String adminDuplicateConfirmMessage(Object mergeCount, Object reviewCount) {
    return 'Seuls $mergeCount enregistrements alias seront masqués et leurs liens aux stations canoniques conservés dans le journal d\'examen. Aucun document ne sera supprimé. $reviewCount paires resteront à examiner manuellement.';
  }

  @override
  String get adminDuplicateGoBack => 'Retour';

  @override
  String get adminDuplicateExecute => 'Exécuter la fusion';

  @override
  String get adminDuplicateAdminRequired =>
      'Connectez-vous comme administrateur pour lancer la fusion.';

  @override
  String adminDuplicateMergeSuccess(Object count) {
    return '$count alias masqués sans supprimer d\'enregistrements.';
  }

  @override
  String adminDuplicateMergePartial(Object count, Object failedCount) {
    return '$count alias masqués ; $failedCount opérations ont échoué. Consultez le rapport pour les détails.';
  }

  @override
  String get adminDuplicateMergeError => 'La fusion a échoué.';

  @override
  String adminReportedDelayRoute(Object from, Object to) {
    return 'Retard signalé : $from → $to';
  }

  @override
  String get mapApproximateLocationPending =>
      'Emplacement approximatif - vérification en attente';

  @override
  String get notificationsChannelName => 'Alertes de trajet';

  @override
  String get notificationsChannelDescription =>
      'Rappels d\'horaire et alertes locales pour les trajets favoris';

  @override
  String get notificationsFavoriteTripTitle => 'Rappel de votre trajet favori';

  @override
  String notificationsFavoriteTripBody(Object destination, Object time) {
    return 'Un trajet vers $destination est prévu à $time. L\'horaire du jour peut différer.';
  }

  @override
  String get notificationsCrowdTitle =>
      'Signalements d\'affluence sur une ligne favorite';

  @override
  String notificationsCrowdBody(Object count, Object line) {
    return '$count signalements locaux d\'affluence ont été reçus pour $line.';
  }

  @override
  String get adminTrainEstimatedData => 'Données estimées';

  @override
  String adminTrainExtraStops(String count) {
    return '+ $count arrêts';
  }

  @override
  String get adminTrainFirstClassFare => 'Première classe';

  @override
  String get adminTrainSecondClassFare => 'Deuxième classe';

  @override
  String get adminTrainCurrency => 'EGP';

  @override
  String get adminOverviewLoadError =>
      'Impossible de charger les données du tableau de bord.';

  @override
  String get adminOverviewTitle => 'Tableau de bord des transports en Égypte';

  @override
  String get adminOverviewStations => 'Nombre total de stations';

  @override
  String get adminOverviewTrainPairs => 'Paires de trains';

  @override
  String get adminOverviewVerifiedFares => 'Tarifs vérifiés';

  @override
  String get adminOverviewVerifiedCoordinates => 'Coordonnées vérifiées';

  @override
  String get adminOverviewManualReview => 'À vérifier manuellement';

  @override
  String get adminOverviewTransportModes => 'Modes de transport pris en charge';

  @override
  String adminOverviewModeCount(String count) {
    return '$count modes';
  }

  @override
  String get adminOverviewAddStation => 'Ajouter une station';

  @override
  String get adminOverviewAddFare => 'Ajouter un tarif';

  @override
  String get adminOverviewTotalTrips => 'Nombre total de trajets';

  @override
  String get adminOverviewLoadingTrips => 'Chargement du nombre de trajets...';

  @override
  String get adminOverviewTripsLoadError =>
      'Impossible de charger le nombre de trajets.';

  @override
  String get adminOverviewLoadingReports => 'Chargement des signalements...';

  @override
  String get adminOverviewLoadingRatings => 'Chargement des évaluations...';

  @override
  String get adminLiveEventsTitle => 'Mises à jour en direct';

  @override
  String get adminLiveFeedUnavailable =>
      'Mises à jour indisponibles. Vérifiez le jeton du serveur et la connexion.';

  @override
  String get adminLiveUpdatesDisabled =>
      'Les mises à jour en direct sont actuellement désactivées.';

  @override
  String get adminLiveFeedEmpty => 'Aucune mise à jour récente.';

  @override
  String get adminNewEventBadge => 'NOUVEAU';

  @override
  String get adminAiReportsTitle => 'Signalements de trajet et de retard';

  @override
  String get adminAiReportDelay => 'Retard signalé';

  @override
  String get adminAiReportArrival => 'Arrivée réelle';

  @override
  String get adminAiReportNoNote => 'Aucune note';

  @override
  String get adminMinuteSingular => 'min';

  @override
  String get adminMinuteDual => 'min';

  @override
  String get adminMinutePlural => 'min';

  @override
  String get adminEventNewRating => 'Nouvelle évaluation';

  @override
  String get adminEventNewTripReport => 'Nouveau signalement de trajet';

  @override
  String get adminEventNewCrowdReport => 'Nouveau signalement d’affluence';

  @override
  String get adminEventNewJourney => 'Nouveau trajet';

  @override
  String get adminEventNewUpdate => 'Nouvelle mise à jour';

  @override
  String get adminCouldNotLoadStations =>
      'Impossible de charger les stations. Réessayez.';

  @override
  String get adminCouldNotLoadStationData =>
      'Impossible de charger les données des stations. Réessayez.';

  @override
  String get adminCairoMetroThreeLines => 'Métro du Caire · 3 lignes';

  @override
  String adminStationCount(int count) {
    return '$count stations';
  }

  @override
  String adminRealStationCount(int count) {
    return '$count stations réelles';
  }

  @override
  String get adminLineOne => 'Ligne 1';

  @override
  String get adminLineTwo => 'Ligne 2';

  @override
  String get adminLineThree => 'Ligne 3';

  @override
  String get homeDelayCarbonEstimate =>
      'Estimation des retards et de l’impact carbone';

  @override
  String get homeConsultVerifiedTrip => 'Consulter un trajet vérifié';

  @override
  String get homeCanCatchTrainYes => 'Oui, vous devriez arriver à temps.';

  @override
  String get homeCanCatchTrainNo => 'Non, vous risquez de manquer le train.';

  @override
  String homeNextTrainAlternative(String time) {
    return 'Alternative : le prochain train part à $time.';
  }

  @override
  String get homeAddDistanceToEstimate =>
      'Ajoutez la distance pour obtenir une estimation';

  @override
  String get homeEstimateSource => 'Source : DEFRA 2024, IPCC';

  @override
  String get homeShowDetails => 'Afficher les détails';

  @override
  String get homeHideDetails => 'Masquer les détails';

  @override
  String get mapNeedInternet => 'La carte nécessite une connexion Internet.';

  @override
  String get mapMyLocation => 'Ma position';

  @override
  String mapLineLabel(String line) {
    return 'Ligne : $line';
  }

  @override
  String get mapNearestTripSearching =>
      'Recherche du trajet enregistré le plus proche...';

  @override
  String get mapScheduleUnavailable =>
      'Les horaires des trajets sont actuellement indisponibles.';

  @override
  String get mapNoNearbyTrip =>
      'Aucun trajet enregistré à proximité n’est disponible.';

  @override
  String get mapStartHere => 'Commencer ici';

  @override
  String get mapGoThere => 'S’y rendre';

  @override
  String get mapOpenSearchFailure =>
      'Impossible d’ouvrir la recherche pour cette station.';

  @override
  String get mapOpenExternalMapsFailure =>
      'Impossible d’ouvrir l’application de cartes.';

  @override
  String get mapPartialRouteUnavailable =>
      'Une partie de l’itinéraire est absente des données actuelles des stations.';

  @override
  String mapNearestTripInfo(String time, String destination) {
    return 'Trajet enregistré le plus proche : $time vers $destination';
  }

  @override
  String get mapTimeUnspecified => 'Heure non précisée';

  @override
  String get historicalScheduleNotice =>
      'Ces horaires sont historiques et peuvent différer de ceux du jour.';

  @override
  String get aiChatStartRequired =>
      'Veuillez sélectionner un départ et une arrivée.';

  @override
  String get aiChatTitle => 'Assistant de trajet';

  @override
  String get aiChatFromHint => 'Ville de départ';

  @override
  String get aiChatToHint => 'Ville de destination';

  @override
  String get aiChatRouteButton => 'Afficher l’itinéraire';

  @override
  String get aiChatQuestionHint => 'Posez une question sur votre trajet';

  @override
  String get aiChatSendQuestion => 'Envoyer la question';

  @override
  String aiChatStationsCount(int count) {
    return 'Stations : $count';
  }

  @override
  String aiChatDurationLabel(int minutes) {
    return 'Durée : $minutes min';
  }

  @override
  String aiChatTransfersLabel(int count) {
    return 'Correspondances : $count';
  }

  @override
  String aiChatLineLabel(String line) {
    return 'Ligne $line';
  }

  @override
  String aiChatRouteLeg(String from, String to) {
    return 'De $from à $to';
  }

  @override
  String aiChatStationsOnLeg(int count) {
    return '$count stations';
  }

  @override
  String get notificationsSettingsTitle => 'Notifications de trajet';

  @override
  String get notificationsEnabled => 'Activer les notifications';

  @override
  String get notificationsEnabledSubtitle =>
      'Rappels locaux quotidiens selon les heures de départ enregistrées. Ils peuvent fonctionner lorsque l’application est fermée.';

  @override
  String get notificationReminderBeforeTrip => 'Rappel avant le trajet';

  @override
  String notificationReminderMinutes(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get notificationSettingsUpdateFailed =>
      'Impossible de mettre à jour les paramètres de notification.';

  @override
  String get notificationReminderSaveFailed =>
      'Impossible d’enregistrer l’heure du rappel.';

  @override
  String get notificationScheduleDisclaimer =>
      'Les horaires enregistrés sont historiques et peuvent différer de ceux du jour. Les alertes d’affluence ne sont envoyées qu’après plusieurs signalements locaux sur une ligne favorite. Aucune source fiable n’est disponible actuellement pour les retards, les changements de ligne ou l’affluence en direct ; aucune alerte spéculative n’est donc envoyée. Sur les téléphones Xiaomi, le démarrage automatique et l’exclusion de l’application de l’optimisation de batterie peuvent être nécessaires.';

  @override
  String get meetingPointShareAction => 'Partager la position';

  @override
  String get meetingPointLinkCopied => 'Lien du point de rencontre copié.';

  @override
  String get searchNearestMetroFailure =>
      'Impossible de charger la station de métro la plus proche.';

  @override
  String get searchSharedTransportChooseTwo =>
      'Choisissez deux stations pour un trajet partagé.';

  @override
  String get searchMetroStationCodesFailure =>
      'Impossible de préparer les données des stations pour ce trajet.';

  @override
  String get settingsNotificationsTitle => 'Notifications de trajet';

  @override
  String get settingsNotificationsSubtitle =>
      'Gérer les rappels des trajets favoris';

  @override
  String get settingsAiAssistantTitle => 'Assistant de trajet';

  @override
  String get settingsMeetingPointTitle => 'Point de rencontre';

  @override
  String get settingsGreenImpactTitle => 'Mon impact écologique';

  @override
  String get tripFavoriteAdd => 'Ajouter aux favoris';

  @override
  String get tripFavoriteRemove => 'Retirer des favoris';

  @override
  String tripDepartureTime(String time) {
    return 'Départ : $time';
  }

  @override
  String get tripShowOnMap => 'Afficher sur la carte';

  @override
  String get resultsSchedulesAdmin =>
      'Les horaires seront ajoutés par l’administrateur.';

  @override
  String get resultsOsmStations => 'Stations OSM';

  @override
  String get approximateTrainRoute => 'Trajet en train approximatif';

  @override
  String get approximateDirectTrainRoute => 'Trajet direct approximatif';

  @override
  String get approximateOneTransferTrainRoute =>
      'Trajet approximatif avec une correspondance';

  @override
  String get noDirectTrainRoute => 'Aucun trajet direct n’est disponible.';

  @override
  String approximateFromStation(String station) {
    return 'De : $station';
  }

  @override
  String approximateToStation(String station) {
    return 'À : $station';
  }

  @override
  String get approximateScheduleWarning =>
      'Horaires approximatifs - vérifiez en station.';

  @override
  String get approximateDurationUnavailable =>
      'La durée estimée est indisponible faute de coordonnées des stations.';

  @override
  String approximateDurationLabel(String duration) {
    return 'Durée estimée : $duration';
  }

  @override
  String approximateTransferAt(String station) {
    return 'Correspondance à $station';
  }

  @override
  String approximateLegLabel(int index, String from, String to) {
    return 'Étape $index : de $from à $to';
  }

  @override
  String get homeOperationalPressureUnavailable =>
      'Les prévisions sont indisponibles jusqu’à ce que des horaires vérifiés et des signalements réels récents soient disponibles.';

  @override
  String get homeDelayScenarioTitle =>
      'Et si le train avait 15 minutes de retard ?';

  @override
  String homeDelayLeaveAt(int minutes, String time) {
    return 'Si le train a $minutes minutes de retard, partez de chez vous à $time.';
  }

  @override
  String get homeCarbonEstimateTitle => 'Estimation carbone';

  @override
  String get homeCarbonEstimateDescription =>
      'Estimation basée sur les facteurs DEFRA';

  @override
  String get homeOsmCoverageTitle =>
      '7,4 % des gouvernorats comptent moins de 5 stations sur OpenStreetMap';

  @override
  String get homeOsmCoverageDescription =>
      'C’est pourquoi nous utilisons les signalements des voyageurs et les données locales, pas uniquement les cartes.';

  @override
  String get resultsNoStations => 'Aucune station n’est disponible.';

  @override
  String get aiChatServerResponseUnreadable =>
      'Impossible de comprendre la réponse du serveur. Réessayez.';

  @override
  String get aiChatShowRouteOnMap => 'Afficher l’itinéraire sur la carte';

  @override
  String get exploreStations => 'Explorer les stations';

  @override
  String get notificationPermissionNotice =>
      'Autorisez les notifications de l’application et les alertes précises pour activer les rappels.';

  @override
  String get adminAiDashboardDisclosure =>
      'Cette fonction s’appuie sur la moyenne des retards réels signalés par les voyageurs au cours des 7 derniers jours. Aucune prévision n’est affichée sans horaire vérifié et signalements récents pour l’itinéraire.';

  @override
  String get adminPricesTitle => 'Tarifs des billets';

  @override
  String get adminTransportSettingsTitle =>
      'Mettre à jour les tarifs et les horaires';

  @override
  String get adminTransportSettingsDescription =>
      'Les paramètres de chaque mode sont enregistrés et appliqués à ses stations.';

  @override
  String adminTransportSettingsSaved(String count) {
    return 'Paramètres mis à jour pour $count stations';
  }

  @override
  String transportLastUpdated(String date) {
    return 'Dernière mise à jour : $date';
  }

  @override
  String transportPricesUpdated(String date) {
    return 'Tarifs mis à jour le $date';
  }

  @override
  String transportModePriceLabel(String mode, String price) {
    return '$mode : EGP $price';
  }

  @override
  String get transportPricesUnavailable =>
      'Impossible de charger les tarifs actuels.';

  @override
  String get adminAddPrice => 'Ajouter un tarif';

  @override
  String get adminEditPrice => 'Modifier le tarif';

  @override
  String get adminFrom => 'De';

  @override
  String get adminTo => 'À';

  @override
  String get adminTransportMode => 'Moyen de transport';

  @override
  String get adminGrade => 'Classe / type';

  @override
  String get adminPrice => 'Tarif';

  @override
  String get adminFareDate => 'Date d’entrée en vigueur';

  @override
  String get adminPriceSource => 'Source officielle du tarif (URL)';

  @override
  String get adminConfirmCurrentOfficialPrice =>
      'Je confirme que le tarif est actuel et provient d’une source officielle';

  @override
  String get adminNoPrices => 'Aucun tarif enregistré.';

  @override
  String get adminDeletePrice => 'Supprimer le tarif';

  @override
  String get adminDeletePriceConfirm => 'Supprimer ce tarif ?';

  @override
  String get adminArabicName => 'Nom en arabe';

  @override
  String get adminEnglishName => 'Nom en anglais';

  @override
  String get adminCity => 'Ville';

  @override
  String get adminSelectGovernorate => 'Sélectionner un gouvernorat';

  @override
  String get adminTransportTypes => 'Moyens de transport';

  @override
  String get adminSelectTransportType =>
      'Sélectionnez au moins un moyen de transport';

  @override
  String get adminHideStation => 'Masquer la station';

  @override
  String get adminHideStationConfirm =>
      'Cette station sera masquée aux voyageurs. Continuer ?';

  @override
  String get adminRequiredField => 'Ce champ est obligatoire';

  @override
  String get adminFareInvalid =>
      'Vérifiez le tarif, la date, l’URL officielle et sa validité actuelle.';

  @override
  String get adminFareSameGovernorate =>
      'Choisissez deux gouvernorats différents.';

  @override
  String get adminPriceUpdatedLive => 'Mis à jour en direct';

  @override
  String get adminFaresLabel => 'Tarifs';

  @override
  String get adminSchedulesLabel => 'Horaires';

  @override
  String get adminMinStations => 'Nombre minimum de stations';

  @override
  String get adminMaxStations => 'Nombre maximum de stations';

  @override
  String get adminSource => 'Source';

  @override
  String get adminFirstTrip => 'Premier trajet';

  @override
  String get adminLastTrip => 'Dernier trajet';

  @override
  String get adminPeakFrequency => 'Fréquence en heure de pointe (min)';

  @override
  String get adminOffpeakFrequency => 'Fréquence hors pointe (min)';

  @override
  String get adminNotes => 'Notes';

  @override
  String get adminLineLabel => 'Ligne';

  @override
  String get adminTransferStation => 'Station de correspondance';

  @override
  String get adminStationArabicName => 'Nom de station en arabe';

  @override
  String get adminStationEnglishName => 'Nom de station en anglais';

  @override
  String get adminNoSchedules => 'Aucun horaire n’a été ajouté.';

  @override
  String get adminAddSchedule => 'Ajouter un horaire';

  @override
  String get adminEditSchedule => 'Modifier l’horaire';

  @override
  String get adminDeleteSchedule => 'Supprimer l’horaire';

  @override
  String get adminDeleteScheduleConfirm => 'Supprimer cet horaire ?';

  @override
  String get adminBackendTokenRequired =>
      'Connectez-vous avec le jeton administrateur du backend pour modifier ces données.';

  @override
  String get modeMonorail => 'Monorail';

  @override
  String get modeElectricTrain => 'Train électrique';

  @override
  String get modeBrt => 'Bus à haut niveau de service';

  @override
  String get offlinePlanTrainJourney => 'Planifier un trajet en train';

  @override
  String get offlineBundledDataDescription =>
      'La recherche utilise hors ligne les données finales intégrées.';

  @override
  String get offlineTotalLabel => 'TOTAL';

  @override
  String offlineLegLabel(int index) {
    return 'Étape $index · Train';
  }

  @override
  String get offlineVerifiedStationLocations =>
      'Emplacements vérifiés des stations';

  @override
  String offlineCoordinatePlotSummary(int count) {
    return 'Carte de coordonnées hors ligne · $count emplacements vérifiés';
  }

  @override
  String offlineVerifiedCoordinatesCount(int count) {
    return 'Stations avec coordonnées vérifiées ($count)';
  }

  @override
  String offlineMissingCoordinatesCount(int count) {
    return 'Emplacements à ajouter manuellement ($count)';
  }

  @override
  String get offlineLocationPending => 'Emplacement à ajouter manuellement';

  @override
  String get offlineDemoTitle => 'Démo Minya–Alexandrie';

  @override
  String get offlineDemoButton => 'Démo : Minya → Alexandrie';

  @override
  String offlineDemoLoadError(String error) {
    return 'Impossible de charger la démo : $error';
  }

  @override
  String get offlineDemoTotalRoute => 'TOTAL = Minya–Caire + Caire–Alexandrie';

  @override
  String offlineLoadError(String message) {
    return 'Impossible de charger les données hors ligne : $message';
  }
}
