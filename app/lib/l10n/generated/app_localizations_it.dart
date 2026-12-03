// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get mapStationPromptTitle => 'La tua stazione vicina';

  @override
  String get mapStationPromptSubtitle => 'Tocca per scegliere una stazione';

  @override
  String get crowdRatingLegend => 'Valutazioni delle stazioni';

  @override
  String get crowdGood => 'Buona valutazione';

  @override
  String get crowdModerate => 'Valutazione discreta';

  @override
  String get crowdBad => 'Valutazione negativa';

  @override
  String crowdStationAlert(String station) {
    return 'Avviso: questa stazione ha una valutazione negativa: $station';
  }

  @override
  String crowdBetterStation(String station, String distance) {
    return 'Stazione vicina con valutazione migliore: $station ($distance m)';
  }

  @override
  String get crowdNoBetterStation =>
      'Questa è la migliore stazione disponibile.';

  @override
  String get transportCompareTitle => 'Confronta i trasporti';

  @override
  String get transportTrain => 'Treno';

  @override
  String get transportMicrobus => 'Minibus';

  @override
  String get transportBus => 'Autobus';

  @override
  String transportCompareFare(String amount, String currency) {
    return 'Tariffa verificata: $amount $currency';
  }

  @override
  String get transportCompareNoFare => 'Prezzo non disponibile';

  @override
  String transportCompareDeparture(String time) {
    return 'Partenza: $time';
  }

  @override
  String get transportCompareNoSchedule => 'Nessun orario verificato';

  @override
  String transportCompareRecommendation(String mode, String reason) {
    return '[AI] Consiglio: $mode — $reason';
  }

  @override
  String get transportCompareReason =>
      'Tariffa verificata più bassa con orario verificato';

  @override
  String get stationBusName => 'Fermata dell\'autobus';

  @override
  String get stationTramName => 'Fermata del tram';

  @override
  String get stationMetroName => 'Stazione della metropolitana';

  @override
  String get optionTileMissingTitle => 'Titolo mancante';

  @override
  String get homeFromPrompt => 'Da dove?';

  @override
  String get homeToPrompt => 'Verso dove?';

  @override
  String get homeLinesTitle => 'Le tue linee';

  @override
  String get homeNearestTitle => 'Stazione più vicina';

  @override
  String get homeLineSharaElKheimaToElAteeb => 'Shara El Kheima - El Ateeb';

  @override
  String get homeLineDahlauToNewMarket => 'Dahlau - Nuovo mercato';

  @override
  String homeLineStationCount(String count) {
    return '$count stazioni';
  }

  @override
  String get homeStationMaghagheh => 'Maghagheh';

  @override
  String get homeStationIshninHalt => 'Ishnin Halt';

  @override
  String get homeStationAbaAlWaqf => 'Aba al Waqf';

  @override
  String get homeStationAlFant => 'Al Fant';

  @override
  String get homeStationBeniMazar => 'Beni Mazar';

  @override
  String get meetingPointPrompt => 'Scegli un punto d\'incontro';

  @override
  String get homeStationMinya => 'Minya';

  @override
  String get homeOperationalPressureTitle =>
      'Livello di affollamento operativo';

  @override
  String get homePressureLoadFailed =>
      'Le informazioni sull’affollamento non sono disponibili.';

  @override
  String get homePressureLoading =>
      'Caricamento delle informazioni sull’affollamento…';

  @override
  String get homePressureLow => 'Affollamento basso';

  @override
  String get homePressureMedium => 'Affollamento medio';

  @override
  String get homePressureHigh => 'Affollamento alto';

  @override
  String get homePressureUnknown => 'Sconosciuto';

  @override
  String homeScheduledTripsPerHour(String count) {
    return 'Corse programmate all’ora: $count';
  }

  @override
  String get homePressureDisclaimer =>
      'Stima basata sugli orari, non una misurazione diretta dell’affollamento dei passeggeri.';

  @override
  String get homeNoLinesAvailable => 'Nessuna linea di trasporto disponibile.';

  @override
  String get settingsMyPlaces => 'I miei luoghi';

  @override
  String settingsPlacesCount(int count) {
    return '$count luoghi';
  }

  @override
  String get mapRegionEgypt => 'Egitto';

  @override
  String get mapFilterMetro => 'Metro';

  @override
  String get mapFilterTrain => 'Treno';

  @override
  String get mapFilterMonorail => 'Monorotaia';

  @override
  String get mapFilterElectricTrain => 'Treno elettrico leggero';

  @override
  String get mapFilterBrt => 'BRT';

  @override
  String get greaterCairo => 'Grande Cairo';

  @override
  String get comingSoon => 'Prossimamente';

  @override
  String mapPartialStationsNotice(int count) {
    return '$count stazioni disponibili — altre in arrivo.';
  }

  @override
  String get mapFilterTram => 'Tram';

  @override
  String mapNoStationsForType(String mode, String city) {
    return 'Nessuna stazione $mode a $city.';
  }

  @override
  String get mapLegend => 'Legenda della mappa';

  @override
  String get mapZoomIn => 'Ingrandisci';

  @override
  String get mapZoomOut => 'Riduci';

  @override
  String get mapFullscreen => 'Schermo intero';

  @override
  String get mapExitFullscreen => 'Esci dallo schermo intero';

  @override
  String get appName => 'TransitSync';

  @override
  String get loading => 'Caricamento...';

  @override
  String get errorTitle => 'Si è verificato un problema';

  @override
  String get errorBody => 'Controlla la connessione Internet e riprova.';

  @override
  String get tripsServerUnavailable =>
      'Il servizio dei viaggi non risponde. Riprova.';

  @override
  String get tripsApiError =>
      'Il servizio dei viaggi ha restituito un errore. Riprova.';

  @override
  String get retry => 'Riprova';

  @override
  String get homeGreeting => 'Dove vuoi andare oggi?';

  @override
  String get navigationHome => 'Home';

  @override
  String get navigationMap => 'Mappa';

  @override
  String get navigationPlanTrip => 'Pianifica viaggio';

  @override
  String get navigationProfile => 'Profilo';

  @override
  String get moreTitle => 'Altro';

  @override
  String get mapTilesOfflineCache =>
      'Offline: le tessere della mappa salvate verranno visualizzate quando disponibili.';

  @override
  String get mapAutoCacheDescription =>
      'La mappa viene salvata automaticamente durante la navigazione e sarà disponibile offline nelle aree già visitate.';

  @override
  String get mapAutoCacheEnabled =>
      'Il salvataggio automatico della mappa è attivo.';

  @override
  String get mapAutoCacheUnavailable =>
      'Il salvataggio automatico offline della mappa non è disponibile su questa piattaforma.';

  @override
  String get mapClearSaved => 'Cancella mappa salvata';

  @override
  String get mapCacheCleared =>
      'Le tessere della mappa salvate sono state cancellate.';

  @override
  String get mapCacheClearFailed =>
      'Impossibile cancellare le tessere della mappa salvate.';

  @override
  String get mapDownloadArea => 'Scarica area della mappa';

  @override
  String get mapDownloadMinya => 'Scarica la mappa di Minya per l\'uso offline';

  @override
  String get mapOfflineMapStatusTitle => 'Stato della mappa offline';

  @override
  String mapOfflineMapStatus(int tiles, String megabytes) {
    return 'Mappa offline: $tiles tessere salvate · $megabytes MB';
  }

  @override
  String mapDownloadEstimate(int tiles, String megabytes) {
    return 'Stima: $tiles tessere, circa $megabytes MB (20 KB per tessera).';
  }

  @override
  String mapDownloadProgress(int percent, int tiles) {
    return '$percent% · $tiles tessere tentate';
  }

  @override
  String get mapDownloadCancel => 'Annulla';

  @override
  String get mapDownloadProviderUnavailable =>
      'I download non sono disponibili. Configura un provider di tessere che consenta archiviazione e download; le tessere pubbliche OSM non possono essere scaricate in blocco.';

  @override
  String get mapDownloadFailed =>
      'Il download della mappa non è riuscito. Controlla la connessione e riprova.';

  @override
  String get mapDownloadCompleted =>
      'L’area della mappa è pronta per l’uso offline.';

  @override
  String get whereTo => 'Pianifica un viaggio';

  @override
  String get settings => 'Impostazioni';

  @override
  String get fromLabel => 'Da';

  @override
  String get toLabel => 'A';

  @override
  String get leaveAt => 'Quando parti?';

  @override
  String get leaveNow => 'Parti ora';

  @override
  String get chooseTime => 'Scegli un orario';

  @override
  String get chooseStation => 'Scegli un luogo';

  @override
  String get chooseBothPlaces =>
      'Scegli il luogo di partenza e la destinazione.';

  @override
  String get searchTrips => 'Cerca viaggi';

  @override
  String get swapPlaces => 'Inverti i luoghi';

  @override
  String get resultsTitle => 'I tuoi viaggi';

  @override
  String get fastestTag => 'Più veloce';

  @override
  String get noTrips => 'Nessun viaggio trovato. Prova un altro orario.';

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
      other: 'Attendi $minutes minuti',
      one: 'Attendi 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String transfersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambi',
      one: '1 cambio',
      zero: 'Nessun cambio',
    );
    return '$_temp0';
  }

  @override
  String departsAt(String time) {
    return 'Partenza alle $time';
  }

  @override
  String arriveAt(String time) {
    return 'Arrivo alle $time';
  }

  @override
  String get statusLive => 'In tempo reale';

  @override
  String get statusScheduled => 'Secondo orario';

  @override
  String get sourceLive => 'in tempo reale';

  @override
  String get sourcePredicted => 'stimato';

  @override
  String get crowdLow => 'Posto disponibile';

  @override
  String get crowdMedium => 'Qualcuno in piedi';

  @override
  String get crowdHigh => 'Molto affollato';

  @override
  String get tripTitle => 'Il tuo viaggio';

  @override
  String stepNumber(int n) {
    return 'Passaggio $n';
  }

  @override
  String get modeMetro => 'Metropolitana';

  @override
  String get modeBus => 'Autobus';

  @override
  String get modeMicrobus => 'Microbus';

  @override
  String get modeWalk => 'A piedi';

  @override
  String legInstruction(
    String mode,
    String line,
    String origin,
    String destination,
  ) {
    return 'Prendi $mode $line da $origin a $destination';
  }

  @override
  String walkInstruction(String destination) {
    return 'Raggiungi $destination a piedi';
  }

  @override
  String get rateTitle => 'Com’è stato il viaggio?';

  @override
  String get rateThanks => 'Grazie! Questo aiuterà gli altri passeggeri.';

  @override
  String get appearance => 'Aspetto';

  @override
  String get themeSystem => 'Automatico';

  @override
  String get themeLight => 'Giorno';

  @override
  String get themeDark => 'Notte';

  @override
  String get language => 'Lingua';

  @override
  String get languageSystem => 'Lingua del dispositivo';

  @override
  String get largeText => 'Testo grande';

  @override
  String get largeTextHint => 'Ingrandisce il testo ovunque';

  @override
  String get adminTitle => 'Amministrazione TransitSync';

  @override
  String get signIn => 'Accedi';

  @override
  String get signOut => 'Esci';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Password';

  @override
  String get fieldRequired => 'Questo campo è obbligatorio';

  @override
  String get demoLoginNote =>
      'L’accesso amministratore non è disponibile perché l’autenticazione non è configurata.';

  @override
  String get navOverview => 'Panoramica';

  @override
  String get navDemand => 'Domanda';

  @override
  String get navLines => 'Linee';

  @override
  String get navFleet => 'Flotta';

  @override
  String get navPerformance => 'Risultati';

  @override
  String get kpiPassengers => 'Passeggeri oggi';

  @override
  String get kpiAvgWait => 'Attesa media';

  @override
  String get kpiBusyLines => 'Linee affollate';

  @override
  String get kpiFleetUse => 'Utilizzo della flotta';

  @override
  String get busiestLines => 'Linee più affollate in questo momento';

  @override
  String get demandTitle => 'Passeggeri previsti per ora';

  @override
  String get legendPredicted => 'Previsione';

  @override
  String get legendActual => 'Finora oggi';

  @override
  String peakHourLabel(String time) {
    return 'Ora di punta: $time';
  }

  @override
  String loadPercent(int percent) {
    return 'Pieno al $percent%';
  }

  @override
  String vehiclesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veicoli',
      one: '1 veicolo',
    );
    return '$_temp0';
  }

  @override
  String get healthNormal => 'Funziona normalmente';

  @override
  String get healthDelayed => 'Ritardi';

  @override
  String get fleetTitle => 'Veicoli per linea';

  @override
  String get fleetNow => 'Ora';

  @override
  String get fleetSuggested => 'TransitSync suggerisce';

  @override
  String fleetSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veicoli',
      one: '1 veicolo',
    );
    return 'TransitSync suggerisce di spostare $_temp0 tra le linee.';
  }

  @override
  String get perfTitle => 'TransitSync rispetto al metodo tradizionale';

  @override
  String get perfTraditional => 'Tradizionale';

  @override
  String get perfTransitSync => 'TransitSync';

  @override
  String get metricAvgWait => 'Attesa media (min)';

  @override
  String get metricUtilization => 'Utilizzo dei veicoli (%)';

  @override
  String get metricCrowded => 'Ore di affollamento delle linee';

  @override
  String improvedBy(int percent) {
    return '$percent% migliore';
  }

  @override
  String get modeTrain => 'Treno';

  @override
  String get chooseGovernorate => 'Scegli un governatorato';

  @override
  String get searchHint => 'Cerca';

  @override
  String get stationSearchHint => 'Cerca una fermata';

  @override
  String get chooseCityHint => 'Scegli una città';

  @override
  String placesIn(String governorate) {
    return 'Luoghi in $governorate';
  }

  @override
  String get noDataForGovernorate =>
      'Non ci sono ancora dati sul trasporto per questo governatorato.';

  @override
  String get noData => 'Nessun dato';

  @override
  String get exploreMap => 'Esplora la mappa';

  @override
  String get mapTitle => 'Mappa dei trasporti';

  @override
  String get mapRegion => 'Città';

  @override
  String get mapModes => 'Tipi di trasporto';

  @override
  String mapStationCount(int count) {
    return '$count stazioni';
  }

  @override
  String get mapLimitedCoverage => 'Copertura limitata';

  @override
  String mapLineCount(int count) {
    return '$count linee sulla mappa';
  }

  @override
  String get mapNoStations =>
      'In questa regione non sono disponibili stazioni dei tipi di trasporto selezionati.';

  @override
  String get stationEnglishOnly => 'Solo nome inglese';

  @override
  String get stationWithoutName => 'Stazione senza nome';

  @override
  String get mapNoLineRoutes =>
      'Non sono disponibili percorsi delle linee per questa città.';

  @override
  String get mapTilesError =>
      'Impossibile caricare le tessere della mappa; stazioni e linee sono comunque visibili.';

  @override
  String get mapMeetingPointFirstPrompt => 'Scegli il primo punto sulla mappa.';

  @override
  String get mapMeetingPointSecondPrompt =>
      'Scegli il secondo punto sulla mappa.';

  @override
  String get mapMeetingPointError =>
      'Impossibile trovare una stazione d’incontro.';

  @override
  String mapMeetingPointDistanceFirst(String distance) {
    return 'Distanza dal primo punto: $distance';
  }

  @override
  String mapMeetingPointDistanceSecond(String distance) {
    return 'Distanza dal secondo punto: $distance';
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
  String get mapStartTrip => 'Avvia il viaggio';

  @override
  String get mapMeetingPointButton => 'Incontrarsi a una stazione';

  @override
  String get mapOfflineNotice =>
      'Modalità offline: le stazioni sono disponibili.';

  @override
  String get mapOfflineRoadNotice =>
      'Modalità offline: le stazioni sono disponibili; la mappa stradale potrebbe non esserlo.';

  @override
  String get mapReload => 'Ricarica mappa';

  @override
  String get mapUnavailable =>
      'Le mappe non sono disponibili su questo dispositivo.';

  @override
  String get mapLoadFailure =>
      'Impossibile caricare la mappa. Controlla la connessione e riprova.';

  @override
  String get mapPickerSearchHint => 'Cerca un luogo o una stazione...';

  @override
  String get mapPickerSearchFailure => 'Ricerca dell’indirizzo non riuscita.';

  @override
  String get mapPickerResolvingAddress => 'Ricerca dell’indirizzo...';

  @override
  String get mapPickerConfirm => 'Conferma luogo';

  @override
  String get editPlace => 'Modifica luogo';

  @override
  String get placeNameExample => 'Ad es. palestra, casa della nonna, lezione';

  @override
  String get placeOnMap => 'Posizione sulla mappa';

  @override
  String get placeChooseOnMap => 'Tocca per scegliere una posizione';

  @override
  String get placeNameRequired => 'Inserisci il nome del luogo.';

  @override
  String placeNameLength(int min, int max) {
    return 'Il nome deve contenere da $min a $max caratteri.';
  }

  @override
  String get placeSelectOnMap => 'Scegli prima il luogo sulla mappa.';

  @override
  String get placeOutsideEgypt => 'Scegli una posizione in Egitto.';

  @override
  String get placeNotFound => 'Luogo non trovato.';

  @override
  String placeSaved(String name) {
    return '$name salvato.';
  }

  @override
  String get placeDeleteTitle => 'Eliminare il luogo?';

  @override
  String placeDeleteConfirmation(String name) {
    return 'Vuoi eliminare $name?';
  }

  @override
  String get placesFixedTitle => 'Luoghi fissi';

  @override
  String get emptyCustomPlacesTitle => 'Nessun luogo personalizzato';

  @override
  String get emptyCustomPlacesHint =>
      'Aggiungi la palestra, una lezione o un altro luogo.';

  @override
  String savedPlacesLimit(int count) {
    return 'Puoi salvare fino a $count luoghi personalizzati.';
  }

  @override
  String get nearbyLocationRequired =>
      'Attiva la posizione per trovare le stazioni vicine.';

  @override
  String get nearbyDistanceUnavailable =>
      'La distanza non è disponibile finché la posizione è disattivata.';

  @override
  String preferencesLoadError(String error) {
    return 'Impossibile caricare le impostazioni: $error';
  }

  @override
  String get mapOsmAttribution =>
      'Dati OpenStreetMap forniti dalla comunità · © contributori OpenStreetMap; non ufficiali';

  @override
  String get mapSourceOfficial => 'Fonte ufficiale';

  @override
  String get mapSourceOpenData => 'Dati aperti';

  @override
  String get mapSourceOsm => 'OpenStreetMap · comunità';

  @override
  String get mapSourceGoogleMaps => 'Google Maps';

  @override
  String get noSchedulesAvailable =>
      'Non sono ancora disponibili dati verificati sugli orari, quindi non è possibile mostrare i risultati dei viaggi.';

  @override
  String get modeTram => 'Tram';

  @override
  String get modeFerry => 'Traghetto';

  @override
  String get onboardingTitle => 'Configura TransitSync';

  @override
  String get onboardingIntro =>
      'Scegli le opzioni che rendono i tuoi viaggi più semplici. Potrai modificarle in seguito nelle Impostazioni.';

  @override
  String get onboardingLanguageTitle => 'Scegli la lingua';

  @override
  String get onboardingTextSizeTitle => 'Scegli la dimensione del testo';

  @override
  String get textSizeHint =>
      'Visualizza l’anteprima mentre modifichi la scelta.';

  @override
  String get textPreview =>
      'Un viaggio più chiaro parte dalle impostazioni giuste.';

  @override
  String get textSizeSmall => 'Piccolo';

  @override
  String get textSizeNormal => 'Normale';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizeVeryLarge => 'Molto grande';

  @override
  String get onboardingThemeTitle => 'Scegli l’aspetto';

  @override
  String get themePreviewHint =>
      'Visualizza l’aspetto dell’app e, se preferisci, segui quello del dispositivo.';

  @override
  String get onboardingWalkingTitle => 'Come preferisci camminare?';

  @override
  String get walkingTimeHint =>
      'Queste opzioni stimano il tempo a piedi fino alla stazione; la distanza è approssimativa.';

  @override
  String get walkingSpeedTitle => 'Passo';

  @override
  String get paceSlow => 'Rilassato';

  @override
  String get paceNormal => 'Medio';

  @override
  String get paceFast => 'Veloce';

  @override
  String get maxWalkingDistanceTitle =>
      'Distanza massima a piedi fino alla stazione';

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
  String get onboardingPlacesTitle => 'Salva luoghi utili';

  @override
  String get onboardingPlacesHint =>
      'Facoltativo: scegli casa o lavoro dall’elenco esistente delle stazioni.';

  @override
  String get homePlace => 'Casa';

  @override
  String get workPlace => 'Ufficio';

  @override
  String get onboardingLocationTitle => 'Usa la tua posizione';

  @override
  String get locationRationale =>
      'La posizione serve a trovare stazioni nelle vicinanze e seguire i progressi a piedi. Rimane su questo dispositivo.';

  @override
  String get requestLocation => 'Consenti la posizione';

  @override
  String get locationGranted => 'Il permesso di localizzazione è pronto.';

  @override
  String get locationDenied =>
      'La posizione non è disponibile oppure il permesso è stato negato. Puoi scegliere una stazione manualmente.';

  @override
  String get chooseManually => 'Scelgo manualmente';

  @override
  String get onboardingNext => 'Avanti';

  @override
  String get onboardingSkip => 'Ignora';

  @override
  String get onboardingFinish => 'Fine';

  @override
  String get settingsFontSize => 'Dimensione del testo';

  @override
  String get settingsWalking => 'Preferenze di camminata';

  @override
  String get resetOnboarding => 'Ripeti la configurazione';

  @override
  String get debugResetOnboardingShowLogs =>
      'Reimposta configurazione + mostra log';

  @override
  String get offlineBannerText =>
      'Sei offline. Uso dei dati di trasporto salvati.';

  @override
  String offlineBannerUpdated(String time) {
    return 'Offline - ultimo aggiornamento: $time';
  }

  @override
  String get offlineBannerNoUpdate => 'Offline - nessun aggiornamento salvato';

  @override
  String get connectionStatusUnavailable =>
      'Lo stato della rete non è disponibile.';

  @override
  String get savedItemsTitle => 'Salvati';

  @override
  String get savedItemUnavailable => 'Non disponibile nel dataset corrente';

  @override
  String get cancel => 'Annulla';

  @override
  String get savedPlacesTitle => 'Luoghi salvati';

  @override
  String get savedRoutesTitle => 'Percorsi salvati';

  @override
  String get recentTripsTitle => 'Viaggi recenti';

  @override
  String get favoritesTitle => 'Stazioni e linee preferite';

  @override
  String get addPlace => 'Aggiungi un luogo';

  @override
  String get placeName => 'Nome del luogo';

  @override
  String get emptySavedPlaces => 'Nessun luogo salvato.';

  @override
  String get emptySavedRoutes => 'Nessun percorso salvato.';

  @override
  String get emptyRecentTrips =>
      'Le tue ricerche recenti verranno mostrate qui.';

  @override
  String get emptyFavorites => 'Nessuna stazione o linea preferita.';

  @override
  String get saveRoute => 'Salva percorso';

  @override
  String get routeSaved => 'Percorso salvato per l’uso offline.';

  @override
  String get clearRecentTrips => 'Cancella viaggi recenti';

  @override
  String get deleteItem => 'Elimina';

  @override
  String get savePlace => 'Salva luogo';

  @override
  String get nearestStationButton => 'Stazione più vicina';

  @override
  String get nearestStationsTitle => 'Stazioni vicino a me';

  @override
  String get modeAll => 'Tutte';

  @override
  String get locationServicesDisabled =>
      'Attiva i servizi di localizzazione oppure scegli un punto sulla mappa.';

  @override
  String get locationPositionUnavailable =>
      'Impossibile rilevare la posizione. Scegli un punto sulla mappa.';

  @override
  String get manualLocationTitle => 'Scegli una posizione sulla mappa';

  @override
  String get manualLocationHint =>
      'Tocca la mappa per impostare il punto di partenza.';

  @override
  String get noNearbyStations =>
      'Nessuna stazione corrisponde a questo filtro di trasporto.';

  @override
  String distanceEstimate(int meters) {
    return 'Circa $meters m in linea d’aria';
  }

  @override
  String walkingDuration(int minutes) {
    return 'Circa $minutes min a piedi';
  }

  @override
  String get outsideWalkingRange => 'Oltre la distanza a piedi preferita';

  @override
  String arrivalNotification(String station) {
    return 'Sei arrivato alla stazione $station.';
  }

  @override
  String get startWalking => 'Raggiungi la stazione a piedi';

  @override
  String get stopWalking => 'Interrompi la modalità a piedi';

  @override
  String get startTripFromStation => 'Inizia un viaggio da qui';

  @override
  String get showStationOnMap => 'Mostra sulla mappa';

  @override
  String get stationRegionUnavailable =>
      'Informazioni sull’area della stazione non disponibili; scegli manualmente una stazione di partenza.';

  @override
  String get mapTilesUnavailable =>
      'Le tessere della mappa non sono disponibili offline. Stazioni e percorsi restano visibili.';

  @override
  String get aiModelComparisonTitle => 'Confronto WAPE dei modelli';

  @override
  String get aiDashboardTitle => 'Approfondimenti IA';

  @override
  String get aiArrivalReportButton => 'Il treno è arrivato';

  @override
  String get aiChatWelcome =>
      'Fai una domanda breve, ad esempio: «Maghagha–Matay» oppure «stazione più vicina a me».';

  @override
  String get aiChatNeedRoute =>
      'Da dove parti e dove vuoi andare? Inserisci entrambi i luoghi.';

  @override
  String aiChatSinglePlaceDestination(String place) {
    return 'Considererò $place come destinazione. Da dove parti?';
  }

  @override
  String aiChatCurrentPlaceNeedsDestination(String place) {
    return 'Va bene, il punto di partenza è $place. Dove vuoi andare?';
  }

  @override
  String aiChatNeedDestination(String place) {
    return 'Va bene, il punto di partenza è $place. Inserisci la destinazione.';
  }

  @override
  String aiChatRouteEndpoints(String origin, String destination) {
    return 'Partenza: $origin · Destinazione: $destination';
  }

  @override
  String get aiChatRouteDetailsUnavailable =>
      'Non sono disponibili dati verificati su linee e cambi per questo itinerario.';

  @override
  String get aiChatClarifyFareOrTime =>
      'Intendi la tariffa o l’orario di arrivo?';

  @override
  String get aiChatNearestLocationRequired =>
      'Per trovare la stazione davvero più vicina, attiva il permesso di posizione e consenti all’app di usare la posizione attuale.';

  @override
  String aiChatNearestStation(String station, String distance) {
    return 'Stazione più vicina secondo i dati dell’app: $station, a circa $distance m in linea d’aria.';
  }

  @override
  String get aiChatNearestUnavailable =>
      'I dati delle stazioni non sono sufficienti per individuare quella più vicina.';

  @override
  String get aiChatLineStatusUnavailable =>
      'Non sono disponibili dati verificati in tempo reale sulla linea; non posso confermare il servizio né consigliare un’alternativa senza dati affidabili.';

  @override
  String get aiArrivalReportSuccess =>
      'Grazie, la segnalazione dell’arrivo è stata inviata.';

  @override
  String get aiArrivalReportFailure =>
      'Invio non riuscito. Controlla la connessione e riprova.';

  @override
  String get aiDelayReportButton => 'Segnala un ritardo';

  @override
  String get aiDelayReportTitle => 'Segnala un ritardo del treno';

  @override
  String get aiDelayMinutesLabel => 'Ritardo in minuti';

  @override
  String get aiDelayReportSuccess =>
      'Grazie, la segnalazione del ritardo è stata inviata.';

  @override
  String get aiReportSubmit => 'Invia segnalazione';

  @override
  String aiBestModel(String model) {
    return 'WAPE più basso per questo periodo: $model';
  }

  @override
  String get aiTestPeriod => 'Test';

  @override
  String get aiValidationPeriod => 'Validazione';

  @override
  String get aiForecastCapacityTitle =>
      'Domanda prevista rispetto alla capacità';

  @override
  String get aiForecastUnavailable =>
      'Non è stato fornito alcun file con previsioni orarie o capacità.';

  @override
  String aiForecastRunId(String runId) {
    return 'Esecuzione: $runId';
  }

  @override
  String aiForecastModelVersion(String model, String version) {
    return 'Modello: $model · $version';
  }

  @override
  String aiForecastGeneratedAt(String date) {
    return 'Generato il: $date';
  }

  @override
  String aiForecastWape(String value) {
    return 'WAPE: $value';
  }

  @override
  String get aiForecastPredictionsTitle => 'Previsioni';

  @override
  String aiForecastLine(String lineId) {
    return 'Linea: $lineId';
  }

  @override
  String aiForecastTargetStart(String date) {
    return 'Ora prevista: $date';
  }

  @override
  String aiForecastHorizonHours(String hours) {
    return 'Orizzonte: $hours ore';
  }

  @override
  String aiForecastPredictedPassengers(String count) {
    return 'Passeggeri previsti: $count';
  }

  @override
  String aiForecastCongestion(String level) {
    return 'Affollamento relativo: $level';
  }

  @override
  String aiForecastConfidence(String value) {
    return 'Affidabilità: $value';
  }

  @override
  String get aiForecastRealBadge => 'Dati reali';

  @override
  String get aiForecastDisclaimer =>
      'I livelli di affollamento sono stime relative, non misurazioni dell’occupazione reale.';

  @override
  String get aiForecastCongestionLow => 'Basso';

  @override
  String get aiForecastCongestionMedium => 'Medio';

  @override
  String get aiForecastCongestionHigh => 'Alto';

  @override
  String get aiHeatmapTitle => 'Mappa termica della domanda oraria';

  @override
  String get aiHourlyUnavailable =>
      'Non sono ancora disponibili righe di previsione orarie per linea.';

  @override
  String get aiRouteFilter => 'Linea';

  @override
  String get aiPeriodFilter => 'Periodo di valutazione';

  @override
  String aiTrainPeriod(String start, String end) {
    return 'Periodo di addestramento: $start – $end';
  }

  @override
  String aiPeakHour(String hour, String passengers) {
    return '$hour · $passengers passeggeri';
  }

  @override
  String aiAveragePerHour(String value) {
    return 'Media oraria: $value';
  }

  @override
  String aiMaxHour(String value) {
    return 'Massimo in un’ora: $value';
  }

  @override
  String get comparisonTitle => 'Metodo tradizionale rispetto a TransitSync';

  @override
  String get transparencyTitle => 'Trasparenza dei dati';

  @override
  String get sourceBreakdownTitle => 'Dati di trasporto per fonte';

  @override
  String sourceCountPercent(String count, String percent) {
    return '$count record · $percent%';
  }

  @override
  String get sourceBreakdownNote =>
      'Le percentuali considerano il campo fonte nei record di stazioni, linee e percorsi; non rappresentano dati sui passeggeri.';

  @override
  String get sourceLicenseTitle => 'Fonti e licenze';

  @override
  String get sourceAttribution => 'Attribuzione';

  @override
  String get shareTrip => 'Condividi viaggio';

  @override
  String shareOrigin(String place) {
    return 'Da: $place';
  }

  @override
  String shareDestination(String place) {
    return 'A: $place';
  }

  @override
  String shareModes(String modes) {
    return 'Mezzi: $modes';
  }

  @override
  String shareDuration(int minutes) {
    return 'Durata: $minutes min';
  }

  @override
  String shareImportCode(String code) {
    return 'Codice di importazione: $code';
  }

  @override
  String get importRoute => 'Importa codice percorso';

  @override
  String get routeCodeHint => 'Incolla un codice percorso TransitSync.';

  @override
  String get invalidRouteCode =>
      'Questo codice percorso non è valido o non è supportato.';

  @override
  String get routeImported => 'Percorso importato e salvato per l’uso offline.';

  @override
  String get routeAlreadySaved => 'Questo percorso è già salvato.';

  @override
  String get pasteRouteCode => 'Incolla dagli appunti';

  @override
  String get pitchTitle => 'TransitSync in breve';

  @override
  String get pitchProblemTitle => 'Il problema';

  @override
  String get pitchProblemBody =>
      'I dati sul trasporto sono frammentati e il dataset attuale non contiene orari completi.';

  @override
  String get pitchSolutionTitle => 'La soluzione';

  @override
  String pitchBaseline(String model, String wape) {
    return 'Baseline più forte: $model · WAPE $wape%';
  }

  @override
  String pitchBestModel(String model, String wape) {
    return 'Miglior modello valutato: $model · WAPE $wape%';
  }

  @override
  String pitchRelativeImprovement(String percent) {
    return 'Riduzione relativa del WAPE rispetto alla baseline più forte: $percent%';
  }

  @override
  String get pitchNoComparison =>
      'Nei file dei risultati non sono disponibili righe di test comparabili.';

  @override
  String get pitchViewAi => 'Vedi approfondimenti IA';

  @override
  String get navPitch => 'Presentazione';

  @override
  String get sourceUnknown => 'Fonte non disponibile';

  @override
  String get navMore => 'Altro';

  @override
  String get carbonTitle => 'Impatto verde';

  @override
  String get carbonStraightLineEstimate => 'Approssimativo (in linea d’aria)';

  @override
  String get carbonEstimateDisclaimer =>
      'Il risparmio mostrato usa i valori reali inseriti dopo il viaggio.';

  @override
  String get carbonUnavailable =>
      'Inserisci i dati reali del viaggio per calcolarne l’impatto.';

  @override
  String carbonSavings(String amount) {
    return 'Hai risparmiato $amount kg di CO2';
  }

  @override
  String carbonAdded(String amount) {
    return 'Emissioni aggiuntive stimate rispetto a un’auto privata: $amount kg CO2e';
  }

  @override
  String carbonTreeEquivalent(String count) {
    return 'Circa $count anni-albero urbani di assorbimento di CO2';
  }

  @override
  String get carbonRecordTitle => 'Registra un viaggio completato';

  @override
  String get carbonRecordConfirmation =>
      'Inserisci distanza e durata reali, il prezzo del biglietto e il costo di auto o taxi per la stessa distanza.';

  @override
  String get carbonRecordTrip => 'Ho completato questo viaggio';

  @override
  String get carbonActualValuesHint =>
      'Dopo il viaggio, inserisci i valori reali. I dati mancanti non vengono stimati.';

  @override
  String get carbonActualDistance => 'Distanza effettivamente percorsa (km)';

  @override
  String get carbonActualDuration => 'Durata effettiva del viaggio (minuti)';

  @override
  String get carbonTicketFare => 'Prezzo del biglietto pagato (EGP)';

  @override
  String get carbonAlternativeFareInput =>
      'Costo di auto o taxi per la stessa distanza (EGP)';

  @override
  String get carbonSaveCompletedTrip => 'Salva l’impatto del viaggio';

  @override
  String carbonMoneySaved(String amount) {
    return 'Risparmio rispetto ad auto o taxi: $amount EGP';
  }

  @override
  String carbonMoneyExtra(String amount) {
    return 'Hai pagato $amount EGP in più rispetto ad auto o taxi';
  }

  @override
  String carbonCo2Saved(String amount) {
    return 'CO2 risparmiata: $amount kg';
  }

  @override
  String get carbonCo2Unavailable =>
      'Risparmio CO2 non disponibile per questo mezzo: manca un fattore di emissione verificato.';

  @override
  String carbonTripDuration(String minutes) {
    return 'Durata del viaggio: $minutes minuti';
  }

  @override
  String carbonTicketPaid(String amount) {
    return 'Biglietto pagato: $amount EGP';
  }

  @override
  String carbonAlternativeFare(String amount) {
    return 'Confronto auto o taxi: $amount EGP';
  }

  @override
  String get carbonPositiveValueRequired =>
      'Inserisci un numero maggiore di zero.';

  @override
  String get carbonFareValueRequired =>
      'Inserisci una tariffa valida pari o superiore a zero.';

  @override
  String get carbonDurationValueRequired =>
      'Inserisci un numero intero di minuti.';

  @override
  String get carbonRecordSuccess =>
      'Viaggio aggiunto al tuo Impatto verde sul dispositivo.';

  @override
  String get carbonAlreadyRecorded => 'Questo viaggio è già stato registrato.';

  @override
  String get carbonRecordFailure =>
      'Impossibile salvare il viaggio localmente. Controlla lo spazio sul dispositivo e riprova.';

  @override
  String get carbonLedgerError =>
      'Impossibile leggere i dati locali di Impatto verde.';

  @override
  String get carbonHowCalculated => 'Come calcoliamo la stima';

  @override
  String get carbonFormula =>
      'Risparmio = costo auto/taxi − prezzo del biglietto. CO2 risparmiata = distanza reale × (fattore auto − fattore trasporto).';

  @override
  String get carbonFactorsSource =>
      'Stima CO2 basata sui fattori per passeggero-kilometro UK DESNZ / DEFRA 2024.';

  @override
  String get carbonImpactTitle => 'Il mio Impatto verde';

  @override
  String get myImpactTitle => 'Il mio impatto';

  @override
  String get communityImpactTitle => 'Il nostro impatto';

  @override
  String get myImpactCo2Saved => 'CO2 risparmiata';

  @override
  String myImpactCo2Amount(String amount) {
    return '$amount kg di CO2';
  }

  @override
  String carbonJourneyCount(String count) {
    return '$count viaggi registrati';
  }

  @override
  String carbonDistanceTotal(String amount) {
    return 'Distanza totale: $amount km';
  }

  @override
  String carbonShareText(String amount) {
    return 'Ho risparmiato $amount kg di CO2 con TransitSync';
  }

  @override
  String get carbonShareAction => 'Condividi il tuo impatto';

  @override
  String myImpactShareText(String savedEgp, String tripCount, String co2Saved) {
    return 'Ho risparmiato $savedEgp EGP, completato $tripCount viaggi e risparmiato $co2Saved kg di CO2 con TransitSync';
  }

  @override
  String carbonTotal(String amount) {
    return 'Impatto netto stimato registrato: $amount kg CO2e';
  }

  @override
  String get carbonImpactEmpty =>
      'Non è ancora stato registrato alcun viaggio.';

  @override
  String get cityCarbonTitle => 'Impatto verde cittadino';

  @override
  String get backendPendingNotice =>
      'Questa funzione non è ancora stata implementata nel backend; il team backend dovrebbe aggiungerla presto.';

  @override
  String nearestStationOutOfRange(String distance) {
    return 'La stazione di trasporto più vicina si trova a $distance km, oltre il raggio di copertura di 10 km. I dati delle stazioni potrebbero essere incompleti.';
  }

  @override
  String get chooseStationManually => 'Scegli una stazione manualmente';

  @override
  String get helpAddYourStation => 'Aiutaci ad aggiungere la tua stazione';

  @override
  String get helpAddStationOpenFailed =>
      'Impossibile aprire OpenStreetMap. Riprova più tardi.';

  @override
  String get fakeCallMenuTitle => 'Chiamata finta';

  @override
  String get fakeCallMenuSubtitle => 'Tocca per avviare una chiamata finta';

  @override
  String get fakeCallEmergencyButton => 'Chiamata finta di emergenza';

  @override
  String get safetyTitle => 'Sicurezza';

  @override
  String get fakeCallButton => 'Programma una chiamata';

  @override
  String get fakeCallSetupTitle => 'Configura una chiamata programmata';

  @override
  String get fakeCallSetupHint =>
      'Scegli il nome del chiamante e il ritardo. Le impostazioni restano su questo dispositivo.';

  @override
  String get fakeCallCallerName => 'Nome del chiamante';

  @override
  String get fakeCallDelay => 'Ritardo in secondi';

  @override
  String get fakeCallDelayRangeHint => 'Scegli un valore da 1 a 3600 secondi.';

  @override
  String get fakeCallStart => 'Avvia conto alla rovescia';

  @override
  String fakeCallCountdown(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds secondi',
      one: '1 secondo',
    );
    return 'La chiamata inizierà tra $_temp0.';
  }

  @override
  String get fakeCallIncoming => 'Chiamata in arrivo';

  @override
  String get fakeCallAnswer => 'Rispondi';

  @override
  String get fakeCallDecline => 'Rifiuta';

  @override
  String get fakeCallEnd => 'Termina chiamata';

  @override
  String fakeCallDuration(String time) {
    return 'Durata chiamata: $time';
  }

  @override
  String get fakeCallBackgroundNotice =>
      'Il timer della chiamata programmata è terminato mentre l’app era in secondo piano. Non è stata inviata alcuna notifica di sistema.';

  @override
  String get fakeCallNameRequired => 'Inserisci il nome del chiamante.';

  @override
  String get fakeCallDefaultName => 'Chiamata in arrivo';

  @override
  String get fakeCallDelayInvalid =>
      'Inserisci un ritardo da 1 a 3600 secondi.';

  @override
  String get fakeCallSaveError =>
      'Impossibile salvare le impostazioni della chiamata su questo dispositivo.';

  @override
  String get meetingPointTitle => 'Punto di incontro';

  @override
  String get meetingPointIntro =>
      'Imposta entrambe le posizioni di partenza e l’orario di partenza. Le stime sono approssimative e basate esclusivamente sul tragitto a piedi in linea d’aria.';

  @override
  String get meetingPointFirst => 'Prima posizione';

  @override
  String get meetingPointSecond => 'Seconda posizione';

  @override
  String get meetingPointLocationNotSet => 'Nessuna posizione selezionata.';

  @override
  String get meetingPointMyLocation => 'Usa la mia posizione attuale';

  @override
  String get meetingPointSelectMap => 'Scegli sulla mappa';

  @override
  String get meetingPointCodeLabel => 'Codice posizione condivisibile';

  @override
  String get meetingPointCodeHint =>
      'Inserisci il codice condiviso dall’altra persona';

  @override
  String get meetingPointCodeApply => 'Usa codice';

  @override
  String get meetingPointCodeShare =>
      'Condividi il codice della posizione selezionata';

  @override
  String get meetingPointCodeCopied => 'Codice posizione copiato.';

  @override
  String get meetingPointCodeInvalid =>
      'Questo codice posizione non è valido. Controllalo e riprova.';

  @override
  String get meetingPointMissingFirst =>
      'Scegli la prima posizione per continuare.';

  @override
  String get meetingPointMissingBoth =>
      'Scegli entrambe le posizioni prima di calcolare i suggerimenti.';

  @override
  String get meetingPointDeparture => 'Orario di partenza';

  @override
  String get meetingPointChooseDeparture => 'Modifica l’orario di partenza';

  @override
  String get meetingPointFind => 'Trova i migliori punti di incontro';

  @override
  String get meetingPointNoStations =>
      'Nelle vicinanze di queste posizioni non sono disponibili stazioni con coordinate verificate, quindi non è possibile calcolare alcun suggerimento.';

  @override
  String get meetingPointStationsUnavailable =>
      'Impossibile caricare le stazioni del punto d\'incontro.';

  @override
  String get meetingPointApproximate =>
      'Stima approssimativa a piedi in linea d’aria';

  @override
  String get meetingPointWalkOnly =>
      'Gli orari di arrivo del trasporto pubblico non sono disponibili nei dati di viaggio; vengono mostrati solo tempi approssimativi a piedi.';

  @override
  String get meetingPointMapFirst => 'Prima posizione';

  @override
  String get meetingPointMapSecond => 'Seconda posizione';

  @override
  String get meetingPointMapStation => 'Stazione d’incontro';

  @override
  String meetingPointArrivalFirst(String time) {
    return 'Arrivo dalla prima posizione: $time';
  }

  @override
  String meetingPointArrivalSecond(String time) {
    return 'Arrivo dalla seconda posizione: $time';
  }

  @override
  String meetingPointWaiting(int minutes) {
    return 'Differenza di attesa stimata: $minutes min';
  }

  @override
  String meetingPointLatest(String time) {
    return 'Ultimo arrivo previsto: $time';
  }

  @override
  String get meetingPointShareSuggestion =>
      'Condividi suggerimento su WhatsApp';

  @override
  String get meetingPointCopySuggestion => 'Copia messaggio';

  @override
  String get meetingPointWhatsAppUnavailable =>
      'Impossibile aprire WhatsApp. Puoi copiare e condividere il messaggio manualmente.';

  @override
  String get meetingPointCopySuccess => 'Messaggio copiato.';

  @override
  String get meetingPointCopyFailure => 'Impossibile copiare il messaggio.';

  @override
  String meetingPointShareText(String station, String arrival) {
    return 'Punto di incontro suggerito: $station\nArrivo previsto: $arrival\nQuesta è una stima approssimativa basata esclusivamente sul tragitto a piedi.';
  }

  @override
  String get safeTripMode => 'Ordina i viaggi per sicurezza stimata';

  @override
  String get safeTripModeHint =>
      'Classificazione approssimativa basata sul tragitto a piedi, sull’orario di partenza e sulla fonte della stazione; non è una garanzia di sicurezza.';

  @override
  String safetyScoreLabel(int score) {
    return 'Sicurezza stimata: $score/100';
  }

  @override
  String get safetyConfidenceHigh => 'Affidabilità alta';

  @override
  String get safetyConfidenceMedium => 'Affidabilità media';

  @override
  String get safetyConfidenceLow => 'Affidabilità bassa';

  @override
  String get safetyDisclaimer =>
      'Questa è una stima basata sui dati disponibili, non una garanzia di sicurezza.';

  @override
  String get safetyUnavailableDetails =>
      'Valutazioni dei conducenti e illuminazione in tempo reale non disponibili senza dati server verificati.';

  @override
  String get safetyFactorWalking => 'A piedi fino alla stazione più vicina';

  @override
  String get safetyFactorTime => 'Orario di partenza';

  @override
  String get safetyFactorStation => 'Fonte dati della stazione selezionata';

  @override
  String get safetyFactorLighting => 'Illuminazione della stazione selezionata';

  @override
  String get safetyUnknown => 'Sconosciuto';

  @override
  String safetyWalkingDistance(int meters) {
    return '$meters m';
  }

  @override
  String get safetyDaytime => 'Diurno';

  @override
  String get safetyNight => 'Notturno';

  @override
  String get safetyLit => 'Segnalata illuminata nei dati';

  @override
  String get safetyUnlit => 'Segnalata non illuminata nei dati';

  @override
  String get safetyStationSources => 'Fonti dei dati delle stazioni';

  @override
  String get feedbackTitle => 'Valuta un viaggio recente';

  @override
  String get feedbackMenuTitle => 'Feedback';

  @override
  String get feedbackOpenForm => 'Valuta un viaggio';

  @override
  String get feedbackLatestTrip => 'Ultimo viaggio';

  @override
  String get feedbackAdminTitle => 'Feedback dei passeggeri';

  @override
  String get feedbackIntro =>
      'Il feedback viene prima salvato su questo dispositivo e al momento non viene inviato a alcun server.';

  @override
  String get feedbackChooseTrip => 'Scegli un viaggio dalla cronologia';

  @override
  String get feedbackNoRecentTrips => 'Non ci sono viaggi recenti da valutare.';

  @override
  String get feedbackTripUnavailable =>
      'I dati della stazione per questo viaggio non sono disponibili.';

  @override
  String get feedbackRating => 'Valuta il viaggio da una a cinque stelle';

  @override
  String feedbackRatingLabel(int rating) {
    return 'Valutazione: $rating su 5';
  }

  @override
  String get feedbackDriverQuestion => 'Il conducente era bravo?';

  @override
  String get feedbackDriverGood => 'Sì';

  @override
  String get feedbackDriverNo => 'No';

  @override
  String get feedbackDriverNotApplicable => 'Non applicabile';

  @override
  String get feedbackIssueQuestion => 'C’è stato un problema?';

  @override
  String get feedbackIssueCrowded => 'Affollamento';

  @override
  String get feedbackIssueReckless => 'Guida spericolata';

  @override
  String get feedbackIssueAirConditioning => 'Aria condizionata';

  @override
  String get feedbackIssueDarkStation => 'Stazione buia';

  @override
  String get feedbackIssueNewRoute => 'Suggerisci una nuova linea';

  @override
  String get feedbackAffectedStation => 'Stazione correlata al feedback';

  @override
  String get feedbackLineOptional => 'Linea (facoltativa)';

  @override
  String get feedbackLineUnknown => 'Non specificata';

  @override
  String get feedbackNote => 'Nota breve (facoltativa)';

  @override
  String get feedbackNoteHint =>
      'Aggiungi dettagli sintetici senza informazioni personali.';

  @override
  String get feedbackSubmit => 'Salva feedback';

  @override
  String get feedbackLocalNotice =>
      'Se l\'invio non riesce, il feedback resta sul dispositivo e verrà inviato al ripristino della connessione.';

  @override
  String get feedbackSavedWaiting =>
      'Il tuo feedback è stato salvato e verrà inviato quando il servizio sarà disponibile.';

  @override
  String get feedbackSaveFailure =>
      'Impossibile salvare il feedback su questo dispositivo.';

  @override
  String get feedbackSubmitted => 'Feedback inviato correttamente.';

  @override
  String get adminRatingsTitle => 'Valutazioni dei viaggi';

  @override
  String get adminRatingsEmpty =>
      'Non è stata ancora inviata alcuna valutazione.';

  @override
  String get feedbackUserLabel => 'ID utente';

  @override
  String get feedbackFilters => 'Filtra feedback';

  @override
  String get feedbackFilterAll => 'Tutti';

  @override
  String get feedbackFilterIssue => 'Problema';

  @override
  String get feedbackFilterRegion => 'Regione';

  @override
  String get feedbackFilterLine => 'Linea';

  @override
  String get feedbackNoMatches =>
      'Nessun feedback corrisponde a questi filtri.';

  @override
  String get feedbackNoMapCoordinates =>
      'Per questo feedback non sono disponibili coordinate verificate della stazione da mostrare sulla mappa.';

  @override
  String feedbackAlertTitle(String issue, int count) {
    return '$issue segnalato più volte in $count segnalazioni';
  }

  @override
  String feedbackAlertGroup(String region, String line) {
    return 'Regione: $region · Linea: $line';
  }

  @override
  String get trustedContactsTitle => 'Contatti attendibili';

  @override
  String get trustedContactsLocalNotice =>
      'Nomi e numeri vengono memorizzati solo su questo dispositivo e non vengono inviati a un server.';

  @override
  String get trustedContactsConsentNeeded =>
      'È necessario il consenso esplicito prima di aggiungere un contatto.';

  @override
  String get trustedContactsConsentGranted =>
      'Il consenso è attivo; i dati dei contatti restano su questo dispositivo.';

  @override
  String get trustedContactsConsentTitle =>
      'Consenso alla memorizzazione dei contatti';

  @override
  String get trustedContactsConsentDescription =>
      'Se accetti, nomi e numeri vengono memorizzati su questo dispositivo per aprire WhatsApp. Nessun messaggio viene inviato automaticamente. Puoi revocare il consenso per eliminare i dati salvati.';

  @override
  String get trustedContactsConsentAgree => 'Accetto';

  @override
  String get trustedContactsAdd => 'Aggiungi contatto';

  @override
  String get trustedContactsEmpty => 'Nessun contatto ancora.';

  @override
  String get trustedContactsRevoke => 'Revoca il consenso ed elimina i dati';

  @override
  String get trustedContactsRevokeTitle => 'Revocare il consenso?';

  @override
  String get trustedContactsRevokeConfirmation =>
      'Tutti i contatti attendibili salvati su questo dispositivo verranno eliminati.';

  @override
  String get trustedContactsName => 'Nome';

  @override
  String get trustedContactsPhone => 'Numero di telefono';

  @override
  String get trustedContactsNameRequired => 'Inserisci un nome.';

  @override
  String get trustedContactsPhoneInvalid =>
      'Inserisci un numero di telefono internazionale composto da 8–15 cifre.';

  @override
  String get trustedContactsDuplicate => 'Questo numero è già salvato.';

  @override
  String get trustedContactsEdit => 'Modifica';

  @override
  String get trustedContactsDelete => 'Elimina';

  @override
  String get trustedContactsDeleteTitle => 'Eliminare il contatto?';

  @override
  String get trustedContactsDeleteConfirmation =>
      'Il nome e il numero salvati verranno rimossi da questo dispositivo.';

  @override
  String get trustedContactsSave => 'Salva';

  @override
  String get trustedContactsSaveError =>
      'Impossibile salvare i contatti su questo dispositivo.';

  @override
  String get safeTripTitle => 'Check-in per l’arrivo sicuro';

  @override
  String get safeTripLocalLocationNotice =>
      'La posizione viene controllata solo su questo dispositivo mentre questa schermata è aperta.';

  @override
  String get safeTripManualSendNotice =>
      'WhatsApp apre un messaggio già pronto. Il passeggero deve premere Invia; nulla viene inviato automaticamente.';

  @override
  String get safeTripDestinationUnavailable =>
      'Nel dataset delle stazioni non sono disponibili coordinate affidabili della destinazione.';

  @override
  String get safeTripStartTracking => 'Avvia check-in dell’arrivo';

  @override
  String get safeTripStopTracking => 'Interrompi check-in';

  @override
  String safeTripTracking(int minutes) {
    return 'Check-in avviato. Durata prevista: $minutes minuti; un avviso appare dopo altri 15 minuti di tolleranza.';
  }

  @override
  String safeTripArrived(String destination) {
    return 'Sei arrivato a $destination. Puoi aprire un messaggio per avvisare qualcuno.';
  }

  @override
  String get safeTripLatePrompt =>
      'Sono trascorsi la durata prevista più 15 minuti. Vuoi aprire un messaggio?';

  @override
  String get safeTripRecipient => 'Destinatario del messaggio';

  @override
  String get safeTripNoNumber => 'Scegli un destinatario in WhatsApp';

  @override
  String get safeTripOpenWhatsApp => 'Apri WhatsApp';

  @override
  String get safeTripWhatsAppUnavailable =>
      'Impossibile aprire WhatsApp. Puoi copiare il messaggio e inviarlo manualmente.';

  @override
  String get safeTripCopyMessage => 'Copia messaggio';

  @override
  String get safeTripMessageCopied => 'Messaggio copiato.';

  @override
  String get safeTripCopyFailure => 'Impossibile copiare il messaggio.';

  @override
  String get safeTripLocationUnavailable =>
      'La posizione non è disponibile. Controlla il permesso di localizzazione e il servizio, quindi riprova.';

  @override
  String get safeTripArrivalMessage =>
      'Sono arrivato a destinazione senza problemi.';

  @override
  String get safeTripLateMessage => 'Sono ancora in viaggio; va tutto bene.';

  @override
  String get adminStationsLabel => 'Stazioni';

  @override
  String get adminUsersLabel => 'Utenti';

  @override
  String get adminSettingsTitle => 'Impostazioni amministratore';

  @override
  String get adminCairoMetroStations =>
      'Stazioni della metropolitana del Cairo';

  @override
  String get adminAddRealStation => 'Aggiungi stazione reale';

  @override
  String get adminEditStation => 'Modifica stazione';

  @override
  String get adminDeleteStationTitle => 'Eliminare la stazione?';

  @override
  String get adminRealStationName => 'Nome reale della stazione';

  @override
  String get adminEnterStationName => 'Inserisci il nome della stazione';

  @override
  String get adminMetroLine => 'Linea della metropolitana';

  @override
  String get adminNoStations => 'Nessuna stazione per ora.';

  @override
  String get adminRealStationsLabel => 'Stazioni reali';

  @override
  String get adminMetroLinesLabel => 'Linee della metropolitana';

  @override
  String get adminNoUsers =>
      'Nessun utente per ora. Gli account appariranno dopo il collegamento al server.';

  @override
  String get adminServerAdminToken =>
      'Token di accesso amministratore del server';

  @override
  String get adminServerAdminTokenHelp =>
      'Inserisci il token configurato come TRANSITSYNC_ADMIN_TOKEN sul server.';

  @override
  String get adminInvalidCredentials => 'Credenziali amministratore non valide';

  @override
  String get adminServerUnavailable =>
      'Server amministrativo non raggiungibile. Controlla la connessione e riprova.';

  @override
  String get adminLiveEventsTitle => 'Aggiornamenti in tempo reale';

  @override
  String get adminLiveFeedUnavailable =>
      'Aggiornamenti non disponibili. Verifica il token del server e la connessione.';

  @override
  String get adminLiveFeedEmpty => 'Nessun aggiornamento recente.';

  @override
  String get adminNewEventBadge => 'NUOVO';

  @override
  String get adminAiReportsTitle => 'Segnalazioni di viaggio e ritardo';

  @override
  String get adminAiReportDelay => 'Ritardo segnalato';

  @override
  String get adminAiReportArrival => 'Arrivo effettivo';

  @override
  String get adminAiReportNoNote => 'Nessuna nota';

  @override
  String get adminMinuteSingular => 'min';

  @override
  String get adminMinuteDual => 'min';

  @override
  String get adminMinutePlural => 'min';

  @override
  String get adminEventNewRating => 'Nuova valutazione';

  @override
  String get adminEventNewTripReport => 'Nuova segnalazione di viaggio';

  @override
  String get adminEventNewCrowdReport => 'Nuova segnalazione di affollamento';

  @override
  String get adminEventNewJourney => 'Nuovo viaggio';

  @override
  String get adminEventNewUpdate => 'Nuovo aggiornamento';

  @override
  String get adminCouldNotLoadStations =>
      'Impossibile caricare le stazioni. Riprova.';

  @override
  String get adminCouldNotLoadStationData =>
      'Impossibile caricare i dati delle stazioni. Riprova.';

  @override
  String get adminCairoMetroThreeLines => 'Metro del Cairo · 3 linee';

  @override
  String adminStationCount(int count) {
    return '$count stazioni';
  }

  @override
  String adminRealStationCount(int count) {
    return '$count stazioni reali';
  }

  @override
  String get adminLineOne => 'Linea 1';

  @override
  String get adminLineTwo => 'Linea 2';

  @override
  String get adminLineThree => 'Linea 3';

  @override
  String get homeDelayCarbonEstimate =>
      'Stima di ritardo e impatto di carbonio';

  @override
  String get homeConsultVerifiedTrip => 'Consulta un viaggio verificato';

  @override
  String get homeCanCatchTrainYes =>
      'Sì, dovresti riuscire a prendere il treno.';

  @override
  String get homeCanCatchTrainNo => 'No, potresti perdere il treno.';

  @override
  String homeNextTrainAlternative(String time) {
    return 'Alternativa: il prossimo treno parte alle $time.';
  }

  @override
  String get homeAddDistanceToEstimate => 'Aggiungi la distanza per stimare';

  @override
  String get homeEstimateSource => 'Fonte: DEFRA 2024, IPCC';

  @override
  String get homeShowDetails => 'Mostra dettagli';

  @override
  String get homeHideDetails => 'Nascondi dettagli';

  @override
  String get mapNeedInternet => 'La mappa richiede una connessione a Internet.';

  @override
  String get mapMyLocation => 'La mia posizione';

  @override
  String mapLineLabel(String line) {
    return 'Linea: $line';
  }

  @override
  String get mapNearestTripSearching =>
      'Ricerca del viaggio registrato più vicino...';

  @override
  String get mapScheduleUnavailable =>
      'Gli orari dei viaggi non sono disponibili al momento.';

  @override
  String get mapNoNearbyTrip =>
      'Non ci sono viaggi registrati disponibili nelle vicinanze.';

  @override
  String get mapStartHere => 'Parti da qui';

  @override
  String get mapGoThere => 'Vai lì';

  @override
  String get mapOpenSearchFailure =>
      'Impossibile aprire la ricerca per questa stazione.';

  @override
  String get mapOpenExternalMapsFailure => 'Impossibile aprire l’app di mappe.';

  @override
  String get mapPartialRouteUnavailable =>
      'Una parte del percorso non è disponibile nei dati attuali delle stazioni.';

  @override
  String mapNearestTripInfo(String time, String destination) {
    return 'Viaggio registrato più vicino: $time verso $destination';
  }

  @override
  String get mapTimeUnspecified => 'Orario non specificato';

  @override
  String get historicalScheduleNotice =>
      'Questi orari sono storici e possono differire da quelli di oggi.';

  @override
  String get aiChatStartRequired =>
      'Inserisci la città di partenza e la destinazione.';

  @override
  String get aiChatTitle => 'Assistente di viaggio';

  @override
  String get aiChatFromHint => 'Città di partenza';

  @override
  String get aiChatToHint => 'Città di destinazione';

  @override
  String get aiChatRouteButton => 'Mostra il percorso';

  @override
  String get aiChatQuestionHint => 'Scrivi una domanda sul viaggio';

  @override
  String get aiChatSendQuestion => 'Invia domanda';

  @override
  String aiChatStationsCount(int count) {
    return 'Stazioni: $count';
  }

  @override
  String aiChatDurationLabel(int minutes) {
    return 'Durata: $minutes min';
  }

  @override
  String aiChatTransfersLabel(int count) {
    return 'Cambi: $count';
  }

  @override
  String aiChatLineLabel(String line) {
    return 'Linea $line';
  }

  @override
  String aiChatRouteLeg(String from, String to) {
    return 'Da $from a $to';
  }

  @override
  String aiChatStationsOnLeg(int count) {
    return '$count stazioni';
  }

  @override
  String get notificationsSettingsTitle => 'Notifiche di viaggio';

  @override
  String get notificationsEnabled => 'Attiva notifiche';

  @override
  String get notificationsEnabledSubtitle =>
      'Promemoria locali giornalieri basati sugli orari di partenza salvati. Possono funzionare con l’app chiusa.';

  @override
  String get notificationReminderBeforeTrip => 'Promemoria prima del viaggio';

  @override
  String notificationReminderMinutes(int minutes) {
    return '$minutes minuti';
  }

  @override
  String get notificationSettingsUpdateFailed =>
      'Impossibile aggiornare le impostazioni delle notifiche.';

  @override
  String get notificationReminderSaveFailed =>
      'Impossibile salvare l’orario del promemoria.';

  @override
  String get notificationScheduleDisclaimer =>
      'Gli orari salvati sono storici e possono differire da quelli di oggi. Gli avvisi sull’affollamento vengono inviati solo dopo ripetute segnalazioni locali su una linea preferita. Al momento non esiste una fonte affidabile per ritardi, cambi di linea o affollamento in tempo reale, quindi non vengono inviati avvisi speculativi. Sui telefoni Xiaomi potrebbe essere necessario attivare l’avvio automatico ed escludere l’app dall’ottimizzazione della batteria.';

  @override
  String get meetingPointShareAction => 'Condividi posizione';

  @override
  String get meetingPointLinkCopied => 'Link del punto d’incontro copiato.';

  @override
  String get searchNearestMetroFailure =>
      'Impossibile caricare la stazione metro più vicina.';

  @override
  String get searchSharedTransportChooseTwo =>
      'Scegli due stazioni per condividere il trasporto.';

  @override
  String get searchMetroStationCodesFailure =>
      'Impossibile preparare i dati delle stazioni per questo viaggio.';

  @override
  String get settingsNotificationsTitle => 'Notifiche di viaggio';

  @override
  String get settingsNotificationsSubtitle =>
      'Gestisci i promemoria dei viaggi preferiti';

  @override
  String get settingsAiAssistantTitle => 'Assistente di viaggio';

  @override
  String get settingsMeetingPointTitle => 'Punto d’incontro';

  @override
  String get settingsGreenImpactTitle => 'Il mio impatto ambientale';

  @override
  String get tripFavoriteAdd => 'Aggiungi ai preferiti';

  @override
  String get tripFavoriteRemove => 'Rimuovi dai preferiti';

  @override
  String tripDepartureTime(String time) {
    return 'Partenza: $time';
  }

  @override
  String get tripShowOnMap => 'Mostra sulla mappa';

  @override
  String get resultsSchedulesAdmin =>
      'Gli orari saranno aggiunti dall’amministratore.';

  @override
  String get resultsOsmStations => 'Stazioni OSM';

  @override
  String get approximateTrainRoute => 'Viaggio in treno approssimativo';

  @override
  String get approximateDirectTrainRoute => 'Viaggio diretto approssimativo';

  @override
  String get approximateOneTransferTrainRoute =>
      'Viaggio approssimativo con un cambio';

  @override
  String approximateFromStation(String station) {
    return 'Da: $station';
  }

  @override
  String approximateToStation(String station) {
    return 'A: $station';
  }

  @override
  String get approximateScheduleWarning =>
      'Orari approssimativi - verifica in stazione.';

  @override
  String get approximateDurationUnavailable =>
      'La durata stimata non è disponibile perché mancano le coordinate delle stazioni.';

  @override
  String approximateDurationLabel(String duration) {
    return 'Durata stimata: $duration';
  }

  @override
  String approximateTransferAt(String station) {
    return 'Cambio a $station';
  }

  @override
  String approximateLegLabel(int index, String from, String to) {
    return 'Tratta $index: da $from a $to';
  }

  @override
  String get savedExampleStationMaghagheh => 'Stazione di Maghagheh';

  @override
  String get savedExampleStationIshnin => 'Fermata di Ishnin';

  @override
  String get savedExampleLineOne => 'Linea 1';

  @override
  String get savedExampleLineRoute => 'Dahlaou - New Market';

  @override
  String get savedExampleSavedRoute => 'Maghagheh → Ishnin Halt';

  @override
  String get savedExampleSavedRouteSubtitle => 'Percorso salvato';

  @override
  String get homeOperationalPressureUnavailable =>
      'Le previsioni non sono disponibili finché non ci sono orari verificati e segnalazioni reali recenti.';

  @override
  String get homeDelayScenarioTitle =>
      'E se il treno accumulasse 15 minuti di ritardo?';

  @override
  String homeDelayLeaveAt(int minutes, String time) {
    return 'Se il treno è in ritardo di $minutes minuti, esci di casa alle $time.';
  }

  @override
  String get homeCarbonEstimateTitle => 'Stima delle emissioni di carbonio';

  @override
  String get homeCarbonEstimateDescription => 'Stima basata sui fattori DEFRA';

  @override
  String get homeOsmCoverageTitle =>
      'Il 7,4% dei governatorati ha meno di 5 stazioni su OpenStreetMap';

  @override
  String get homeOsmCoverageDescription =>
      'Per questo usiamo segnalazioni dei passeggeri e dati locali, non solo mappe.';

  @override
  String get resultsNoStations => 'Nessuna stazione disponibile.';

  @override
  String get aiChatServerResponseUnreadable =>
      'Impossibile comprendere la risposta del server. Riprova.';

  @override
  String get aiChatShowRouteOnMap => 'Mostra il percorso sulla mappa';

  @override
  String get exploreStations => 'Esplora le stazioni';

  @override
  String get notificationPermissionNotice =>
      'Consenti le notifiche dell’app e gli avvisi precisi per attivare i promemoria.';

  @override
  String get adminAiDashboardDisclosure =>
      'Si basa sulla media dei ritardi reali segnalati dagli utenti negli ultimi 7 giorni. Non mostra previsioni finché non sono disponibili un orario verificato e segnalazioni recenti per il percorso.';

  @override
  String get adminPricesTitle => 'Prezzi dei biglietti';

  @override
  String get adminAddPrice => 'Aggiungi prezzo';

  @override
  String get adminEditPrice => 'Modifica prezzo';

  @override
  String get adminFrom => 'Da';

  @override
  String get adminTo => 'A';

  @override
  String get adminTransportMode => 'Mezzo di trasporto';

  @override
  String get adminGrade => 'Classe / tipo';

  @override
  String get adminPrice => 'Prezzo';

  @override
  String get adminFareDate => 'Data di validità';

  @override
  String get adminPriceSource => 'Fonte ufficiale del prezzo (URL)';

  @override
  String get adminConfirmCurrentOfficialPrice =>
      'Confermo che il prezzo è attuale e proviene da una fonte ufficiale';

  @override
  String get adminNoPrices => 'Nessun prezzo registrato.';

  @override
  String get adminDeletePrice => 'Elimina prezzo';

  @override
  String get adminDeletePriceConfirm => 'Eliminare questo prezzo?';

  @override
  String get adminArabicName => 'Nome in arabo';

  @override
  String get adminEnglishName => 'Nome in inglese';

  @override
  String get adminCity => 'Città';

  @override
  String get adminGovernorate => 'Governatorato';

  @override
  String get adminSelectGovernorate => 'Seleziona un governatorato';

  @override
  String get adminTransportTypes => 'Mezzi di trasporto';

  @override
  String get adminSelectTransportType =>
      'Seleziona almeno un mezzo di trasporto';

  @override
  String get adminHideStation => 'Nascondi stazione';

  @override
  String get adminHideStationConfirm =>
      'La stazione verrà nascosta ai passeggeri. Continuare?';

  @override
  String get adminRequiredField => 'Campo obbligatorio';

  @override
  String get adminFareInvalid =>
      'Verifica prezzo, data, URL ufficiale e conferma della validità attuale.';

  @override
  String get adminFareSameGovernorate => 'Scegli due governatorati diversi.';

  @override
  String get adminPriceUpdatedLive => 'Aggiornato in tempo reale';

  @override
  String get adminFaresLabel => 'Tariffe';

  @override
  String get adminSchedulesLabel => 'Orari';

  @override
  String get adminMinStations => 'Numero minimo di stazioni';

  @override
  String get adminMaxStations => 'Numero massimo di stazioni';

  @override
  String get adminSource => 'Fonte';

  @override
  String get adminFirstTrip => 'Prima corsa';

  @override
  String get adminLastTrip => 'Ultima corsa';

  @override
  String get adminPeakFrequency => 'Frequenza in ora di punta (min)';

  @override
  String get adminOffpeakFrequency => 'Frequenza fuori punta (min)';

  @override
  String get adminNotes => 'Note';

  @override
  String get adminLineLabel => 'Linea';

  @override
  String get adminTransferStation => 'Stazione di interscambio';

  @override
  String get adminStationArabicName => 'Nome della stazione in arabo';

  @override
  String get adminStationEnglishName => 'Nome della stazione in inglese';

  @override
  String get adminNoSchedules => 'Nessun orario aggiunto.';

  @override
  String get adminAddSchedule => 'Aggiungi orario';

  @override
  String get adminEditSchedule => 'Modifica orario';

  @override
  String get adminDeleteSchedule => 'Elimina orario';

  @override
  String get adminDeleteScheduleConfirm => 'Eliminare questo orario?';

  @override
  String get adminBackendTokenRequired =>
      'Accedi con il token amministratore del backend per modificare questi dati.';

  @override
  String get modeMonorail => 'Monorotaia';

  @override
  String get modeElectricTrain => 'Treno elettrico';

  @override
  String get modeBrt => 'Autobus a transito rapido';
}
