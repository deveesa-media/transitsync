// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get mapStationPromptTitle => 'La stazione più vicina a te';

  @override
  String get mapStationPromptSubtitle => 'Tocca per scegliere una stazione';

  @override
  String get crowdRatingLegend => 'Valutazioni delle stazioni';

  @override
  String get crowdGood => 'Buona valutazione';

  @override
  String get crowdModerate => 'Valutazione discreta';

  @override
  String get crowdBad => 'Valutazione scarsa';

  @override
  String crowdStationAlert(String station) {
    return 'Attenzione: questa stazione ha una valutazione bassa: $station';
  }

  @override
  String crowdBetterStation(String station, String distance) {
    return 'Stazione vicina con valutazione migliore: $station ($distance m)';
  }

  @override
  String get crowdNoBetterStation =>
      'Questa è la stazione migliore disponibile.';

  @override
  String get transportCompareTitle => 'Confronta i mezzi di trasporto';

  @override
  String get transportTrain => 'Treno';

  @override
  String get transportMetro => 'Metropolitana';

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
    return '[IA] Consiglio: $mode — $reason';
  }

  @override
  String get transportCompareReason =>
      'La tariffa verificata più bassa con orario verificato';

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
  String homeLineStationCount(String count) {
    return '$count stazioni';
  }

  @override
  String get meetingPointPrompt => 'Scegli un punto d’incontro';

  @override
  String get homeOperationalPressureTitle => 'Affollamento previsto';

  @override
  String get homePressureLoadFailed =>
      'Le informazioni sull’affollamento non sono al momento disponibili.';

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
      'Una stima basata sugli orari, non una misurazione diretta dell’affollamento dei passeggeri.';

  @override
  String get homeNoLinesAvailable =>
      'Nessuna linea di trasporto pubblico disponibile.';

  @override
  String get settingsMyPlaces => 'I miei luoghi';

  @override
  String settingsPlacesCount(int count) {
    return '$count luoghi';
  }

  @override
  String get mapRegionEgypt => 'Egitto';

  @override
  String get mapFilterMetro => 'Metropolitana';

  @override
  String get mapFilterTrain => 'Treno';

  @override
  String get mapFilterMonorail => 'Monorotaia';

  @override
  String get mapFilterElectricTrain => 'Treno elettrico';

  @override
  String get mapFilterBrt => 'Autobus rapido';

  @override
  String get greaterCairo => 'Grande Cairo';

  @override
  String mapPartialStationsNotice(int count) {
    return 'Stazioni attualmente elencate: $count.';
  }

  @override
  String mapNoStationsForType(String mode, String city) {
    return 'Nessuna stazione di $mode a $city.';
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
  String get loading => 'Caricamento…';

  @override
  String get errorTitle => 'Si è verificato un problema';

  @override
  String get errorBody => 'Impossibile caricare questi dati. Riprova.';

  @override
  String get tripsServerUnavailable =>
      'Il servizio dei percorsi non risponde. Riprova.';

  @override
  String get tripsApiError =>
      'Il servizio dei percorsi ha restituito un errore. Riprova.';

  @override
  String get retry => 'Riprova';

  @override
  String get retryStations => 'Riprova';

  @override
  String stationsLoadedCount(int count) {
    return '$count stazioni caricate';
  }

  @override
  String get homeGreeting => 'Dove vuoi andare oggi?';

  @override
  String get navigationHome => 'Casa';

  @override
  String get navigationMap => 'Mappa';

  @override
  String get navigationPlanTrip => 'Pianifica il viaggio';

  @override
  String get navigationProfile => 'Profilo';

  @override
  String get moreTitle => 'Altro';

  @override
  String get mapTilesOfflineCache =>
      'Modalità offline: la mappa salvata e le stazioni sono disponibili.';

  @override
  String get mapAutoCacheDescription =>
      'La mappa viene salvata automaticamente mentre la esplori e sarà disponibile offline nei luoghi già visitati.';

  @override
  String get mapAutoCacheEnabled =>
      'Il salvataggio automatico della mappa è attivo.';

  @override
  String get mapAutoCacheUnavailable =>
      'Il salvataggio automatico delle mappe offline non è disponibile su questa piattaforma.';

  @override
  String get mapClearSaved => 'chiaro salvato mappa';

  @override
  String get mapCacheCleared => 'Riquadri della mappa salvata eliminati.';

  @override
  String get mapCacheClearFailed =>
      'Impossibile eliminare i riquadri della mappa salvata.';

  @override
  String get mapDownloadArea => 'scaricamento mappa zona';

  @override
  String get mapDownloadMinya =>
      'Scarica la mappa di Minya per usarla offline.';

  @override
  String get mapOfflineMapStatusTitle => 'Stato della mappa offline';

  @override
  String mapOfflineMapStatus(int tiles, String megabytes) {
    return 'Mappa offline: $tiles riquadri salvati · $megabytes MB';
  }

  @override
  String mapDownloadEstimate(int tiles, String megabytes) {
    return 'Stima: $tiles riquadri, circa $megabytes MB (20 KB per riquadro).';
  }

  @override
  String mapDownloadProgress(int percent, int tiles) {
    return '$percent% · $tiles riquadri tentati';
  }

  @override
  String get mapDownloadCancel => 'Annulla';

  @override
  String get mapDownloadProviderUnavailable =>
      'I scaricamento non sono disponibili. Configura un fornitore di riquadri che ne consenta l’archiviazione e il scaricamento; i riquadri pubblici di OSM non possono essere scaricati in blocco.';

  @override
  String get mapDownloadFailed =>
      'scaricamento della mappa non riuscito. Controlla la connessione e riprova.';

  @override
  String get mapDownloadCompleted =>
      'L’area della mappa è pronta per l’uso offline.';

  @override
  String get whereTo => 'Plan a viaggio';

  @override
  String get settings => 'Impostazioni';

  @override
  String get fromLabel => 'Da';

  @override
  String get toLabel => 'A';

  @override
  String get leaveAt => 'A che ora parti?';

  @override
  String get leaveNow => 'Parti ora';

  @override
  String get chooseTime => 'Scegli un orario';

  @override
  String get chooseStation => 'Scegli un luogo';

  @override
  String get clearSelection => 'Cancella la selezione';

  @override
  String get searchNoTripsFromStation =>
      'Non sono disponibili percorsi da questa stazione.';

  @override
  String get searchNoOriginsToStation =>
      'Non sono disponibili percorsi verso questa stazione.';

  @override
  String get chooseBothPlaces =>
      'Scegli il punto di partenza e la destinazione.';

  @override
  String get searchTrips => 'Cerca percorsi';

  @override
  String get swapPlaces => 'Inverti i luoghi';

  @override
  String get resultsTitle => 'I tuoi percorsi';

  @override
  String get fastestTag => 'Più veloce';

  @override
  String get paretoCheapest => 'Più economico';

  @override
  String get paretoGreenest => 'Più ecologico';

  @override
  String get paretoFastAndCheap => 'Veloce ed economico';

  @override
  String aiChatPreferenceLabel(String preference) {
    return 'Preferenza: $preference';
  }

  @override
  String resultsRouteSemantics(String category, String duration) {
    return 'Risultato del percorso, $category, $duration';
  }

  @override
  String resultsRouteDuration(String minutes) {
    return '$minutes minuti';
  }

  @override
  String resultsPredictedEta(String minutes) {
    return 'Previsione: $minutes minuti, in base alla cronologia dei tuoi viaggi.';
  }

  @override
  String get paretoFewestTransfers => 'Meno cambi';

  @override
  String get paretoBalanced => 'Equilibrato';

  @override
  String get noTrips => 'Nessun percorso trovato. Prova un altro orario.';

  @override
  String get journeyNoRoute =>
      'Non è disponibile un percorso per questo viaggio.';

  @override
  String journeyTotalPrice(String price) {
    return 'Prezzo totale: $price EGP';
  }

  @override
  String get journeyPriceUpdated => 'Prezzo aggiornato';

  @override
  String get journeyOfflinePrice => 'Prezzo FINALE offline';

  @override
  String journeyTotalDuration(String duration) {
    return 'Durata totale: $duration';
  }

  @override
  String journeyCarbonEstimate(String amount) {
    return 'CO₂ risparmiata stimata rispetto all’auto (in linea retta): $amount kg';
  }

  @override
  String journeyTotalCarbonEstimate(String amount) {
    return 'CO₂ totale risparmiata stimata rispetto all’auto (in linea retta): $amount kg';
  }

  @override
  String get journeyCarbonUnavailable =>
      'Stima della CO₂ non disponibile per questo percorso.';

  @override
  String get journeyFareGuidanceOnly =>
      'Solo indicazioni sulle tariffe; orari e durata del viaggio non sono verificati.';

  @override
  String get journeyFareCheckBooking => 'Consulta il sito di prenotazione ENR';

  @override
  String journeyFareFirstClass(String price) {
    return 'Prima classe: $price';
  }

  @override
  String journeyFareSecondClass(String price) {
    return 'Seconda classe: $price';
  }

  @override
  String journeyFareFirstTotal(String price) {
    return 'Totale prima classe: $price EGP';
  }

  @override
  String journeyFareSecondTotal(String price) {
    return 'Totale seconda classe: $price EGP';
  }

  @override
  String get journeyFareFirstTotalUnknown =>
      'Totale prima classe non disponibile; consulta il sito di prenotazione ENR.';

  @override
  String get journeyFareSecondTotalUnknown =>
      'Totale seconda classe non disponibile; consulta il sito di prenotazione ENR.';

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
  String get statusLive => 'attivo';

  @override
  String get statusScheduled => 'Secondo l’orario';

  @override
  String get sourceLive => 'attivo';

  @override
  String get sourcePredicted => 'stimato';

  @override
  String get crowdLow => 'Posti disponibili';

  @override
  String get crowdMedium => 'Alcuni passeggeri in piedi';

  @override
  String get crowdHigh => 'Molto affollato';

  @override
  String get expectedCrowdingLabel =>
      'Affollamento previsto (in base tutti’orario)';

  @override
  String get expectedCrowdingLight => 'chiaro';

  @override
  String get expectedCrowdingModerate => 'Moderato';

  @override
  String get expectedCrowdingBusy => 'affollato';

  @override
  String get tripTitle => 'Il tuo viaggio';

  @override
  String stepNumber(int n) {
    return 'Fase $n';
  }

  @override
  String get modeMetro => 'Metropolitana';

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
  String get rateTitle => 'Com’è andato il viaggio?';

  @override
  String get rateThanks =>
      'Grazie! Il tuo contributo aiuta gli altri passeggeri.';

  @override
  String get appearance => 'Aspetto';

  @override
  String get themeSystem => 'Automatico';

  @override
  String get themeLight => 'Modalità chiara';

  @override
  String get themeDark => 'Modalità scura';

  @override
  String get language => 'Lingua';

  @override
  String get languageSystem => 'Lingua del telefono';

  @override
  String get languageOptionArabic => 'Arabo';

  @override
  String get languageOptionEnglish => 'Inglese';

  @override
  String get languageOptionFrench => 'Francese';

  @override
  String get languageOptionGerman => 'Tedesco';

  @override
  String get languageOptionItalian => 'Italiano';

  @override
  String get largeText => 'Testo grande';

  @override
  String get largeTextHint => 'Ingrandisce il testo in tutta l’app';

  @override
  String get adminTitle => 'TransitSync amministratore';

  @override
  String get adminNavTrips => 'viaggi';

  @override
  String get adminNavReports => 'segnalazioni';

  @override
  String get adminSidebarMissingCoordinates => 'Coordinate mancanti';

  @override
  String get adminSidebarTrains => 'Treni';

  @override
  String get adminTrainRoutesTitle => 'Trains - orari e tariffe';

  @override
  String get adminExpandSidebar => 'Espandi la barra laterale';

  @override
  String get adminCollapseSidebar => 'Comprimi la barra laterale';

  @override
  String get adminWorkspaceLabel => 'AREA DI LAVORO';

  @override
  String get adminDashboardSearchHint => 'Cerca nel pannello...';

  @override
  String get adminLastTrips => 'Ultimi viaggi';

  @override
  String get adminLastSevenDays => 'Viaggi negli ultimi 7 giorni';

  @override
  String get adminNoTripActivity =>
      'Nessun viaggio registrato negli ultimi 7 giorni.';

  @override
  String get adminDashboardTrendUnavailable => 'Non disponibile';

  @override
  String get adminDashboardFirestoreTotal => 'Totale da Firestore';

  @override
  String get adminDashboardTripCountSource =>
      'Numero totale di documenti in trips';

  @override
  String get adminDashboardReportCountSource =>
      'Segnalazioni restituite dall’API';

  @override
  String get adminDashboardUserCountUnavailable =>
      'La fonte per il conteggio degli utenti non è collegata';

  @override
  String get adminViewAll => 'Mostra tutto';

  @override
  String get adminRecordId => 'ID record';

  @override
  String get adminStationCoordinates => 'Coordinate';

  @override
  String get adminStatus => 'Stato';

  @override
  String get adminActions => 'Azioni';

  @override
  String get adminStatusActive => 'Attivo';

  @override
  String get adminStatusInactive => 'Inattivo';

  @override
  String get adminAllOption => 'Tutti';

  @override
  String get adminStationSearchHint => 'Cerca il nome della stazione';

  @override
  String adminPageOfPages(Object page, Object pages) {
    return 'Pagina $page di $pages';
  }

  @override
  String get adminPreviousPage => 'Pagina precedente';

  @override
  String get adminNextPage => 'Pagina successiva';

  @override
  String get signIn => 'Accedi';

  @override
  String get signOut => 'Esci';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'password';

  @override
  String get fieldRequired => 'Questo campo è obbligatorio';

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
  String get kpiPassengers => 'Passeggeri di oggi';

  @override
  String get kpiAvgWait => 'Attesa media';

  @override
  String get kpiBusyLines => 'Linee affollate';

  @override
  String get kpiFleetUse => 'Utilizzo dei mezzi';

  @override
  String get busiestLines => 'Linee più affollate al momento';

  @override
  String get demandTitle => 'previsto passeggeri da ora';

  @override
  String get legendPredicted => 'Previsione';

  @override
  String get legendActual => 'Finora oggi';

  @override
  String peakHourLabel(String time) {
    return 'Ora di maggiore affluenza: $time';
  }

  @override
  String loadPercent(int percent) {
    return '$percent% di capienza';
  }

  @override
  String vehiclesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mezzi',
      one: '1 mezzo',
    );
    return '$_temp0';
  }

  @override
  String get healthNormal => 'Regolare';

  @override
  String get healthDelayed => 'Ritardi';

  @override
  String get fleetTitle => 'Veicoli per linea';

  @override
  String get fleetNow => 'Ora';

  @override
  String get fleetSuggested => 'TransitSync consiglia';

  @override
  String fleetSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mezzi',
      one: '1 mezzo',
    );
    return 'TransitSync suggerisce di spostare $_temp0 tra le linee.';
  }

  @override
  String get perfTitle => 'TransitSync a confronto con il metodo tradizionale';

  @override
  String get perfTraditional => 'tradizionale';

  @override
  String get perfTransitSync => 'TransitSync';

  @override
  String get metricAvgWait => 'Attesa media (min)';

  @override
  String get metricUtilization => 'Utilizzo dei mezzi (%)';

  @override
  String get metricCrowded => 'affollato linea-ore';

  @override
  String improvedBy(int percent) {
    return '$percent% migliore';
  }

  @override
  String get modeTrain => 'Treno';

  @override
  String get chooseGovernorate => 'scegli a governatorato';

  @override
  String get searchHint => 'Cerca';

  @override
  String get stationSearchHint => 'Cerca una stazione';

  @override
  String get chooseCityHint => 'scegli a città';

  @override
  String placesIn(String governorate) {
    return 'luoghi in $governorate';
  }

  @override
  String get noDataForGovernorate =>
      'Non ci sono ancora dati sui trasporti per questo governatorato.';

  @override
  String get noData => 'Nessun dato';

  @override
  String get exploreMap => 'Esplora la mappa';

  @override
  String get mapTitle => 'Mappa dei trasporti';

  @override
  String get priceNotAvailable => 'Prezzo non disponibile';

  @override
  String trainNumberLabel(String number) {
    return 'Treno $number';
  }

  @override
  String get mapRegion => 'Città';

  @override
  String get mapModes => 'Tipi di trasporto';

  @override
  String mapStationCount(int count) {
    return '$count stazioni';
  }

  @override
  String get mapLimitedCoverage => 'Dati limitati';

  @override
  String mapLineCount(int count) {
    return '$count linee sulla mappa';
  }

  @override
  String get mapNoStations =>
      'In questa regione non sono disponibili stazioni di questi mezzi di trasporto.';

  @override
  String get stationEnglishOnly => 'Solo nome in inglese';

  @override
  String get stationWithoutName => 'Stazione senza nome';

  @override
  String get mapNoLineRoutes =>
      'Non sono disponibili percorsi delle linee per questa città.';

  @override
  String get mapTilesError =>
      'Impossibile caricare i riquadri della mappa; le stazioni e le linee sono comunque visibili.';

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
  String mapCompareDistance(String distance) {
    return 'Distanza: $distance';
  }

  @override
  String mapCompareWalkingTime(int minutes) {
    return 'Tempo di percorrenza a piedi stimato: $minutes min';
  }

  @override
  String mapComparePrice(String price) {
    return 'Prezzo: $price';
  }

  @override
  String get mapStartTrip => 'Avvia il viaggio';

  @override
  String get mapMeetingPointButton => 'Confronta due punti';

  @override
  String get mapOfflineNotice =>
      'Modalità offline: le stazioni sono disponibili.';

  @override
  String get mapOfflineRoadNotice =>
      'Modalità offline: le stazioni sono disponibili; le mappe stradali potrebbero non esserlo.';

  @override
  String get mapReload => 'Ricarica la mappa';

  @override
  String get mapUnavailable =>
      'Le mappe non sono disponibili su questo dispositivo.';

  @override
  String get mapLoadFailure =>
      'Impossibile caricare la mappa. Controlla la connessione e riprova.';

  @override
  String get mapCancelLoading => 'Annulla caricamento';

  @override
  String get mapLoadCancelled => 'mappa caricamento era cancelled.';

  @override
  String get mapPickerSearchHint => 'Cerca un luogo o una stazione...';

  @override
  String get mapPickerSearchFailure => 'Ricerca dell’indirizzo non riuscita.';

  @override
  String get mapPickerResolvingAddress => 'Finding il indirizzo...';

  @override
  String get mapPickerConfirm => 'Conferma luogo';

  @override
  String get editPlace => 'Modifica luogo';

  @override
  String get placeNameExample => 'e.g. Gym, Grandma\'s house, classe';

  @override
  String get placeOnMap => 'Posizione sulla mappa';

  @override
  String get placeChooseOnMap => 'tocca a scegli a posizione';

  @override
  String get placeNameRequired => 'inserisci a luogo nome.';

  @override
  String placeNameLength(int min, int max) {
    return 'I nomi dei luoghi devono contenere da $min a $max caratteri.';
  }

  @override
  String get placeSelectOnMap => 'Scegli prima il luogo sulla mappa.';

  @override
  String get placeOutsideEgypt => 'scegli a posizione in Egypt.';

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
    return 'Vuoi davvero eliminare $name?';
  }

  @override
  String get placesFixedTitle => 'Luoghi fissi';

  @override
  String get emptyCustomPlacesTitle => 'Nessun luogo personalizzato';

  @override
  String get emptyCustomPlacesHint =>
      'Aggiungi la palestra, il luogo di studio o un altro posto.';

  @override
  String savedPlacesLimit(int count) {
    return 'Puoi salvare fino a $count luoghi personalizzati.';
  }

  @override
  String get nearbyLocationRequired =>
      'attiva posizione a trova vicino stazioni.';

  @override
  String get nearbyDistanceUnavailable =>
      'La distanza non è disponibile finché non attivi la posizione.';

  @override
  String preferencesLoadError(String error) {
    return 'Impossibile caricare le impostazioni: $error';
  }

  @override
  String get mapOsmAttribution => '© Collaboratori di OpenStreetMap';

  @override
  String get mapSourceOfficial => 'ufficiale fonte';

  @override
  String get mapSourceOpenData => 'apri dati';

  @override
  String get mapSourceOsm => 'OpenStreetMap · comunità';

  @override
  String get mapSourceGoogleMaps => 'Google Maps';

  @override
  String get noSchedulesAvailable =>
      'Non sono ancora disponibili orari verificati, quindi non è possibile mostrare i risultati dei percorsi.';

  @override
  String get onboardingTitle => 'Set su TransitSync';

  @override
  String get onboardingIntro =>
      'Scegli le opzioni che renderanno più semplici i tuoi viaggi. Potrai modificarle in seguito nelle Impostazioni.';

  @override
  String get onboardingLanguageTitle => 'Scegli la lingua';

  @override
  String get onboardingTextSizeTitle => 'Scegli la dimensione del testo';

  @override
  String get textSizeHint =>
      'Visualizza l’anteprima mentre modifichi la scelta.';

  @override
  String get textPreview =>
      'Un viaggio più semplice inizia dalle impostazioni giuste.';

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
      'Visualizza l’anteprima dello stile dell’app e, se preferisci, usa quello del dispositivo.';

  @override
  String get onboardingWalkingTitle => 'Come preferisci camminare?';

  @override
  String get walkingTimeHint =>
      'Queste opzioni stimano il tempo per raggiungere una stazione a piedi; la distanza è approssimativa.';

  @override
  String get walkingSpeedTitle => 'Andatura a piedi';

  @override
  String get paceSlow => 'Rilassata';

  @override
  String get paceNormal => 'Media';

  @override
  String get paceFast => 'Sostenuta';

  @override
  String get maxWalkingDistanceTitle => 'massimo cammina a a stazione';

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
      'Facoltativo: scegli casa o lavoro dall’elenco delle stazioni esistenti.';

  @override
  String get homePlace => 'Casa';

  @override
  String get workPlace => 'lavoro';

  @override
  String get onboardingLocationTitle => 'Usa la tua posizione';

  @override
  String get locationRationale =>
      'La posizione aiuta a trovare le stazioni vicine e aggiornare l’avanzamento a piedi. I dati restano su questo dispositivo.';

  @override
  String get requestLocation => 'Consenti l’accesso alla posizione';

  @override
  String get locationGranted => 'Autorizzazione alla posizione concessa.';

  @override
  String get locationDenied =>
      'Posizione non disponibile o autorizzazione negata. Puoi scegliere manualmente una stazione.';

  @override
  String get chooseManually => 'Sceglierò manualmente';

  @override
  String get onboardingNext => 'Avanti';

  @override
  String get onboardingSkip => 'Salta';

  @override
  String get onboardingFinish => 'Fine';

  @override
  String get settingsFontSize => 'Dimensione del testo';

  @override
  String get adminTextScaleSmall => 'Piccolo';

  @override
  String get adminTextScaleNormal => 'normale';

  @override
  String get adminTextScaleLarge => 'Grande';

  @override
  String get adminTextScaleExtraLarge => 'Molto grande';

  @override
  String get settingsWalking => 'a piedi preferences';

  @override
  String get resetOnboarding => 'Ripeti la configurazione iniziale';

  @override
  String get offlineBannerText =>
      'Sei offline. Stai usando i dati dei trasporti salvati.';

  @override
  String offlineBannerUpdated(String time) {
    return 'Modalità offline - ultimo aggiornamento: $time';
  }

  @override
  String get offlineBannerNoUpdate =>
      'Modalità offline - nessun aggiornamento salvato disponibile';

  @override
  String get connectionStatusUnavailable => 'Stato della rete non disponibile.';

  @override
  String get savedItemsTitle => 'salvato';

  @override
  String get savedItemUnavailable =>
      'Non disponibile nell’insieme di dati attuale';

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
  String get emptyRecentTrips => 'Le tue ricerche recenti appariranno qui.';

  @override
  String get emptyFavorites => 'Non hai ancora stazioni o linee preferite.';

  @override
  String get saveRoute => 'Salva percorso';

  @override
  String get routeSaved => 'Percorso salvato per l’accesso offline.';

  @override
  String get clearRecentTrips => 'Cancella i viaggi recenti';

  @override
  String get deleteItem => 'Elimina';

  @override
  String get savePlace => 'salva luogo';

  @override
  String get nearestStationButton => 'Stazione più vicina';

  @override
  String get nearestStationsTitle => 'Stazioni vicino a me';

  @override
  String get modeAll => 'Tutti';

  @override
  String get locationServicesDisabled =>
      'Attiva i servizi di localizzazione oppure scegli un punto sulla mappa.';

  @override
  String get locationPositionUnavailable =>
      'Impossibile rilevare la tua posizione. Scegli un punto sulla mappa.';

  @override
  String get manualLocationTitle => 'Scegli una posizione sulla mappa';

  @override
  String get manualLocationHint =>
      'Tocca la mappa per impostare il punto di partenza.';

  @override
  String get noNearbyStations =>
      'Nessuna stazione corrisponde a questo filtro.';

  @override
  String distanceEstimate(int meters) {
    return 'Circa $meters m in linea retta';
  }

  @override
  String walkingDuration(int minutes) {
    return 'Circa $minutes min a piedi';
  }

  @override
  String get outsideWalkingRange => 'Oltre la distanza a piedi che hai scelto';

  @override
  String arrivalNotification(String station) {
    return 'Hai raggiunto $station.';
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
      'Informazioni sull’zona della stazione non disponibili; scegli manualmente una stazione di partenza.';

  @override
  String get mapTilesUnavailable =>
      'I riquadri della mappa non sono disponibili offline. Le stazioni e i percorsi restano visibili.';

  @override
  String get aiModelComparisonTitle => 'Confronto WAPE dei modelli';

  @override
  String get aiDashboardTitle => 'Analisi AI';

  @override
  String get aiArrivalReportButton => 'Il treno è arrivato';

  @override
  String get aiChatWelcome =>
      'Scrivi una richiesta breve, ad esempio: «Da Maghagha a Matay» oppure «Stazione più vicina a me».';

  @override
  String get aiChatQuickNearest => 'Stazione più vicina a me';

  @override
  String get startJourney => 'Inizia il viaggio';

  @override
  String get aiChatQuickCheapest => 'Viaggio più economico';

  @override
  String get aiChatQuickFastest => 'Viaggio più veloce';

  @override
  String aiChatStationSuggestions(String query, String stations) {
    return 'Non ho trovato «$query». Intendevi: $stations?';
  }

  @override
  String get aiChatNoFinalRoute =>
      'Nei dati non è stato trovato alcun percorso verificato tra queste stazioni.';

  @override
  String get carbonImpactEmptyExplainer =>
      'Registra i tuoi viaggi per visualizzare il numero di percorsi, la distanza, il denaro risparmiato e l’impatto sulla CO₂.';

  @override
  String get aiChatNeedRoute =>
      'Da dove parti e dove vuoi andare? Inserisci entrambi i luoghi.';

  @override
  String aiChatSinglePlaceDestination(String place) {
    return 'Considererò $place la tua destinazione. Da dove parti?';
  }

  @override
  String aiChatCurrentPlaceNeedsDestination(String place) {
    return 'Va bene. Parti da $place. Dove vuoi andare?';
  }

  @override
  String aiChatNeedDestination(String place) {
    return 'Va bene. Parti da $place. Inserisci la destinazione.';
  }

  @override
  String aiChatRouteEndpoints(String origin, String destination) {
    return 'Partenza: $origin · Destinazione: $destination';
  }

  @override
  String get aiChatRouteDetailsUnavailable =>
      'I dettagli verificati su linee e cambi non sono disponibili per questo percorso.';

  @override
  String get aiChatClarifyFareOrTime =>
      'Intendi la tariffa o l’orario di arrivo?';

  @override
  String get aiChatNearestLocationRequired =>
      'per trovare la stazione più vicina, attiva l’autorizzazione alla posizione: l’app potrà usare la tua posizione attuale.';

  @override
  String aiChatNearestStation(String station, String distance) {
    return 'La stazione più vicina nei dati dell’app è $station, a circa $distance m in linea retta.';
  }

  @override
  String get aiChatNearestUnavailable =>
      'Al momento i dati sulle stazioni non bastano per individuare quella più vicina.';

  @override
  String get aiChatLineStatusUnavailable =>
      'Non ci sono dati verificati sullo stato delle linee in tempo reale; non posso confermare il servizio né suggerire alternative senza informazioni affidabili.';

  @override
  String get aiArrivalReportSuccess =>
      'Grazie, la segnalazione dell’arrivo effettivo è stata inviata.';

  @override
  String get aiArrivalReportFailure =>
      'Impossibile inviare la segnalazione. Controlla la connessione e riprova.';

  @override
  String get aiDelayReportButton => 'segnalazione a ritardo';

  @override
  String get aiDelayReportTitle => 'Segnala un ritardo del treno';

  @override
  String get aiDelayMinutesLabel => 'ritardo in minuti';

  @override
  String get aiDelayReportSuccess =>
      'Grazie, la segnalazione del ritardo è stata inviata.';

  @override
  String get aiReportSubmit => 'invia segnalazione';

  @override
  String aiBestModel(String model) {
    return 'WAPE più basso in questo periodo: $model';
  }

  @override
  String get aiTestPeriod => 'Test';

  @override
  String get aiValidationPeriod => 'Convalida';

  @override
  String get aiForecastCapacityTitle => 'Domanda prevista e capienza';

  @override
  String get aiForecastUnavailable =>
      'Non sono stati forniti previsioni orarie o file sulla capienza.';

  @override
  String aiForecastRunId(String runId) {
    return 'Esecuzione della previsione: $runId';
  }

  @override
  String aiForecastModelVersion(String model, String version) {
    return 'Modello: $model · $version';
  }

  @override
  String aiForecastGeneratedAt(String date) {
    return 'Generato: $date';
  }

  @override
  String aiForecastWape(String value) {
    return 'WAPE: $value';
  }

  @override
  String get aiForecastPredictionsTitle => 'Previsioni';

  @override
  String aiForecastLine(String lineId) {
    return 'linea: $lineId';
  }

  @override
  String aiForecastTargetStart(String date) {
    return 'Orario obiettivo: $date';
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
      'I livelli di affollamento sono stime relativo, non misurazioni dell’occupazione effettiva.';

  @override
  String get aiForecastCongestionLow => 'basso';

  @override
  String get aiForecastCongestionMedium => 'medio';

  @override
  String get aiForecastCongestionHigh => 'alto';

  @override
  String get aiHeatmapTitle => 'Mappa di calore della domanda oraria';

  @override
  String get aiHourlyUnavailable =>
      'Non sono ancora disponibili previsioni orarie per singola linea.';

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
  String get comparisonTitle => 'Tradizionale e TransitSync a confronto';

  @override
  String get transparencyTitle => 'Trasparenza dei dati';

  @override
  String get sourceBreakdownTitle => 'Record dei trasporti per fonte';

  @override
  String sourceCountPercent(String count, String percent) {
    return '$count record · $percent%';
  }

  @override
  String get sourceBreakdownNote =>
      'Le percentuali si riferiscono al campo «fonte» nei record di stazioni, linee e percorsi; non rappresentano dati sui passeggeri.';

  @override
  String get sourceLicenseTitle => 'Fonti e licenze';

  @override
  String get sourceAttribution => 'Attribuzione';

  @override
  String get shareTrip => 'Condividi il viaggio';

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
    return 'modalità: $modes';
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
  String get importRoute => 'Importa codice del percorso';

  @override
  String get routeCodeHint => 'Incolla un codice di percorso TransitSync.';

  @override
  String get invalidRouteCode =>
      'Questo codice del percorso non è valido o non è supportato.';

  @override
  String get routeImported =>
      'Percorso importato e salvato per l’accesso offline.';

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
      'I dati sui trasporti sono frammentati e l’insieme di dati attuale non contiene orari completi.';

  @override
  String get pitchSolutionTitle => 'La soluzione';

  @override
  String pitchBaseline(String model, String wape) {
    return 'Riferimento migliore: $model · WAPE $wape%';
  }

  @override
  String pitchBestModel(String model, String wape) {
    return 'Miglior modello valutato: $model · WAPE $wape%';
  }

  @override
  String pitchRelativeImprovement(String percent) {
    return 'Riduzione relativa del WAPE rispetto al miglior riferimento: $percent%';
  }

  @override
  String get pitchNoComparison =>
      'Nei file dei risultati non sono disponibili dati di test confrontabili.';

  @override
  String get pitchViewAi => 'Visualizza le analisi AI';

  @override
  String get navPitch => 'Presentazione';

  @override
  String get sourceUnknown => 'Fonte non disponibile';

  @override
  String get navMore => 'Altro';

  @override
  String get carbonTitle => 'Impatto ecologico';

  @override
  String get carbonStraightLineEstimate => 'approssimativo (straight-linea)';

  @override
  String get carbonEstimateDisclaimer =>
      'Il risparmio mostrato usa i valori effettivi inseriti dopo il viaggio.';

  @override
  String get carbonUnavailable =>
      'Inserisci i dati effettivi del viaggio per calcolarne l’impatto.';

  @override
  String carbonSavings(String amount) {
    return 'Stima: scegliendo il treno invece dell’auto si risparmiano circa $amount kg di CO₂.';
  }

  @override
  String carbonAdded(String amount) {
    return 'Emissioni aggiuntive stimate rispetto a un’auto privata: $amount kg CO₂e';
  }

  @override
  String carbonTreeEquivalent(String count) {
    return 'Assorbimento di CO₂ pari a circa $count anni di crescita di un albero urbano';
  }

  @override
  String get carbonRecordTitle => 'Registra un viaggio completato';

  @override
  String get carbonRecordConfirmation =>
      'Inserisci la distanza effettiva, la durata, il costo del biglietto e la tariffa dell’auto o del taxi per la stessa distanza.';

  @override
  String get carbonRecordTrip => 'Ho completato questo viaggio';

  @override
  String get carbonActualValuesHint =>
      'Al termine del viaggio, inserisci i valori effettivi. I valori mancanti non vengono mai stimati.';

  @override
  String get carbonActualDistance => 'Distanza effettivamente percorsa (km)';

  @override
  String get carbonActualDuration => 'Durata effettiva del viaggio (minuti)';

  @override
  String get carbonTicketFare => 'Tariffa pagata per il biglietto (EGP)';

  @override
  String get carbonAlternativeFareInput =>
      'Tariffa dell’auto o del taxi per la stessa distanza (EGP)';

  @override
  String get carbonSaveCompletedTrip => 'Salva l’impatto del viaggio';

  @override
  String carbonMoneySaved(String amount) {
    return 'Risparmio rispetto all’auto o al taxi: $amount EGP';
  }

  @override
  String carbonMoneyExtra(String amount) {
    return 'Hai speso $amount EGP in più rispetto alla tariffa dell’auto o del taxi';
  }

  @override
  String carbonCo2Saved(String amount) {
    return 'CO₂ risparmiata: $amount kg';
  }

  @override
  String get carbonCo2Unavailable =>
      'Risparmio di CO₂ non disponibile: per questo mezzo non esiste un fattore di emissione verificato.';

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
    return 'Confronto con auto o taxi: $amount EGP';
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
      'Viaggio aggiunto al tuo impatto ecologico sul dispositivo.';

  @override
  String get carbonAlreadyRecorded => 'Questo viaggio è già stato registrato.';

  @override
  String get carbonRecordFailure =>
      'Impossibile salvare il viaggio sul dispositivo. Controlla lo spazio disponibile e riprova.';

  @override
  String get carbonLedgerError =>
      'Impossibile leggere i dati locali dell’impatto ecologico.';

  @override
  String get carbonHowCalculated => 'Come calcoliamo la stima';

  @override
  String get carbonFormula =>
      'Risparmio = tariffa auto/taxi − tariffa del biglietto. CO₂ risparmiata = distanza effettiva × (fattore di emissione dell’auto − fattore di emissione del trasporto pubblico).';

  @override
  String get carbonFactorsSource =>
      'CO2 stima usa UK DESNZ / DEFRA 2024 per-passeggero-kilometre fattori.';

  @override
  String get carbonImpactTitle => 'Il mio impatto ecologico';

  @override
  String get myImpactTitle => 'Il mio impatto';

  @override
  String get communityImpactTitle => 'Il nostro impatto';

  @override
  String get myImpactCo2Saved => 'CO₂ risparmiata';

  @override
  String myImpactCo2Amount(String amount) {
    return '$amount kg CO₂';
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
    return 'Stima delle emissioni di TransitSync: circa $amount kg di CO₂ in meno';
  }

  @override
  String get carbonShareAction => 'Condividi il tuo impatto';

  @override
  String myImpactShareText(String savedEgp, String tripCount, String co2Saved) {
    return 'TransitSync stima: $tripCount viaggi, $co2Saved kg CO2 differenza';
  }

  @override
  String carbonTotal(String amount) {
    return 'Impatto netto stimato registrato: $amount kg CO₂e';
  }

  @override
  String get carbonImpactEmpty =>
      'Non è ancora stato registrato alcun viaggio.';

  @override
  String get cityCarbonTitle => 'città-wide green impatto';

  @override
  String get feedbackStationsUnavailable =>
      'I dettagli delle stazioni per questo viaggio non sono disponibili. Non è possibile inviare il feedback.';

  @override
  String nearestStationOutOfRange(String distance) {
    return 'La stazione dei trasporti più vicina dista $distance km, oltre il raggio di copertura di 10 km. I dati delle stazioni potrebbero essere incompleti.';
  }

  @override
  String get chooseStationManually => 'scegli a stazione manually';

  @override
  String get helpAddYourStation => 'aiuto us aggiungi tuo stazione';

  @override
  String get helpAddStationOpenFailed =>
      'Impossibile aprire OpenStreetMap. Riprova più tardi.';

  @override
  String get fakeCallMenuTitle => 'Chiamata simulata';

  @override
  String get fakeCallMenuSubtitle => 'Tocca per simulare una chiamata';

  @override
  String get fakeCallEmergencyButton => 'Chiamata simulata di emergenza';

  @override
  String get safetyTitle => 'sicurezza';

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
  String get fakeCallStart => 'Avvia il conto alla rovescia';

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
    return 'Durata della chiamata: $time';
  }

  @override
  String get fakeCallBackgroundNotice =>
      'Il conto alla rovescia della chiamata è terminato mentre l’app era in background. Non è stata inviata alcuna notifica di sistema.';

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
  String get meetingPointTitle => 'Punto d’incontro';

  @override
  String get meetingPointIntro =>
      'Imposta entrambe le posizioni di partenza e l’orario di partenza. Le stime sono approssimative e considerano solo gli spostamenti a piedi in linea retta.';

  @override
  String get meetingPointFirst => 'primo posizione';

  @override
  String get meetingPointSecond => 'secondo posizione';

  @override
  String get meetingPointLocationNotSet => 'Nessuna posizione selezionata.';

  @override
  String get meetingPointMyLocation => 'Usa la mia posizione attuale';

  @override
  String get meetingPointSelectMap => 'Scegli sulla mappa';

  @override
  String get meetingPointCodeLabel => 'Codice posizione da condividere';

  @override
  String get meetingPointCodeHint =>
      'Inserisci il codice condiviso dall’altra persona';

  @override
  String get meetingPointCodeApply => 'Usa codice';

  @override
  String get meetingPointCodeShare =>
      'Condividi il codice della posizione selezionata';

  @override
  String get meetingPointCodeCopied => 'Codice della posizione copiato.';

  @override
  String get meetingPointCodeInvalid =>
      'Questo codice della posizione non è valido. Controllalo e riprova.';

  @override
  String get meetingPointMissingFirst =>
      'Scegli la prima posizione per continuare.';

  @override
  String get meetingPointMissingBoth =>
      'Scegli entrambe le posizioni prima di calcolare i suggerimenti.';

  @override
  String get meetingPointDeparture => 'partenza ora';

  @override
  String get meetingPointChooseDeparture => 'cambio partenza ora';

  @override
  String get meetingPointFind => 'Trova i punti d’incontro migliori';

  @override
  String get meetingPointNoStations =>
      'Vicino a queste posizioni non ci sono stazioni con coordinate verificate, quindi non è possibile calcolare suggerimenti.';

  @override
  String get meetingPointStationsUnavailable =>
      'Impossibile caricare le stazioni per il punto d’incontro.';

  @override
  String get meetingPointApproximate =>
      'approssimativo straight-linea a piedi stima';

  @override
  String get meetingPointWalkOnly =>
      'I dati dei percorsi non includono gli orari di arrivo dei mezzi; vengono mostrati solo tempi approssimativi a piedi.';

  @override
  String get meetingPointMapFirst => 'primo posizione';

  @override
  String get meetingPointMapSecond => 'secondo posizione';

  @override
  String get meetingPointMapStation => 'incontro stazione';

  @override
  String meetingPointArrivalFirst(String time) {
    return 'Arrivo della prima persona: $time';
  }

  @override
  String meetingPointArrivalSecond(String time) {
    return 'Arrivo della seconda persona: $time';
  }

  @override
  String meetingPointWaiting(int minutes) {
    return 'Differenza stimata nell’attesa: $minutes min';
  }

  @override
  String meetingPointLatest(String time) {
    return 'Ultimo arrivo previsto: $time';
  }

  @override
  String get meetingPointShareSuggestion =>
      'Condividi il suggerimento su WhatsApp';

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
    return 'Punto d’incontro suggerito: $station\nArrivo previsto: $arrival\nÈ una stima approssimativa basata solo sugli spostamenti a piedi.';
  }

  @override
  String get safeTripMode => 'Ordina i percorsi in base alla sicurezza stimata';

  @override
  String get safeTripModeHint =>
      'Classifica approssimativa basata sugli spostamenti a piedi, sull’orario di partenza e sulla fonte dei dati della stazione; non garantisce la sicurezza.';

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
      'È una stima basata sui dati disponibili, non una garanzia di sicurezza.';

  @override
  String get safetyUnavailableDetails =>
      'Senza dati verificati dal server non sono disponibili le valutazioni dei conducenti e le informazioni in tempo reale sull’illuminazione.';

  @override
  String get safetyFactorWalking => 'cammina a più vicino stazione';

  @override
  String get safetyFactorTime => 'partenza ora';

  @override
  String get safetyFactorStation => 'selezionato stazione dati fonte';

  @override
  String get safetyFactorLighting => 'Illuminazione della stazione selezionata';

  @override
  String get safetyUnknown => 'Sconosciuto';

  @override
  String safetyWalkingDistance(int meters) {
    return '$meters m';
  }

  @override
  String get safetyDaytime => 'Di giorno';

  @override
  String get safetyNight => 'Di notte';

  @override
  String get safetyLit => 'Nei dati risulta illuminata';

  @override
  String get safetyUnlit => 'Nei dati risulta non illuminata';

  @override
  String get safetyStationSources => 'Fonti dei dati delle stazioni';

  @override
  String get feedbackTitle => 'Valuta un viaggio recente';

  @override
  String get feedbackMenuTitle => 'Commenti';

  @override
  String get feedbackOpenForm => 'Valuta un viaggio';

  @override
  String get feedbackLatestTrip => 'Ultimo viaggio';

  @override
  String get feedbackAdminTitle => 'Feedback dei passeggeri';

  @override
  String get feedbackIntro => 'Il feedback viene inviato tutti’amministratore.';

  @override
  String get feedbackChooseTrip => 'Scegli un viaggio dalla cronologia';

  @override
  String get feedbackNoRecentTrips => 'Non ci sono viaggi recenti da valutare.';

  @override
  String get feedbackTripUnavailable =>
      'I dati delle stazioni per questo viaggio non sono disponibili.';

  @override
  String get feedbackRating => 'Valuta il viaggio da una a cinque stelle';

  @override
  String feedbackRatingLabel(int rating) {
    return 'Valutazione: $rating su 5';
  }

  @override
  String get feedbackDriverQuestion => 'Il conducente si è comportato bene?';

  @override
  String get feedbackDriverGood => 'Sì';

  @override
  String get feedbackDriverNo => 'No';

  @override
  String get feedbackDriverNotApplicable => 'Non applicabile';

  @override
  String get feedbackIssueQuestion => 'Hai riscontrato un problema?';

  @override
  String get feedbackIssueCrowded => 'affollamento';

  @override
  String get feedbackIssueReckless => 'Guida pericolosa';

  @override
  String get feedbackIssueAirConditioning => 'Aria condizionata';

  @override
  String get feedbackIssueDarkStation => 'Stazione buia';

  @override
  String get feedbackIssueNewRoute => 'Suggerisci un nuovo percorso';

  @override
  String get feedbackAffectedStation =>
      'Stazione a cui si riferisce il feedback';

  @override
  String get feedbackLineOptional => 'Linea (facoltativa)';

  @override
  String get feedbackLineUnknown => 'Non specificato';

  @override
  String get feedbackNote => 'Nota breve (facoltativa)';

  @override
  String get feedbackNoteHint =>
      'Aggiungi una breve descrizione senza informazioni personali.';

  @override
  String get feedbackSubmit => 'Salva il feedback';

  @override
  String get feedbackLocalNotice =>
      'Se l’invio non riesce, il feedback resta su questo dispositivo e verrà inviato al ripristino della connessione.';

  @override
  String get feedbackSavedWaiting =>
      'Il feedback è stato salvato e verrà inviato quando il servizio sarà disponibile.';

  @override
  String get feedbackSaveFailure =>
      'Impossibile salvare il feedback su questo dispositivo.';

  @override
  String get feedbackSubmitFailure =>
      'Il feedback è salvato su questo dispositivo, ma non è stato possibile inviarlo tutti’amministratore.';

  @override
  String get feedbackSubmitted => 'Il feedback è stato inviato correttamente.';

  @override
  String get adminRatingsTitle => 'viaggio valutazioni';

  @override
  String get adminPassengerRatingsTitle => 'valutazioni';

  @override
  String get adminRatingsEmpty =>
      'Non è stata ancora inviata alcuna valutazione.';

  @override
  String get adminRatingTripLabel => 'viaggio';

  @override
  String get adminRatingDateLabel => 'Data di invio';

  @override
  String get adminRatingUserLabel => 'passeggero';

  @override
  String get feedbackUserLabel => 'utente ID';

  @override
  String get feedbackFilters => 'Filtra i feedback';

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
      'Non sono disponibili coordinate verificate delle stazioni per visualizzare questo feedback sulla mappa.';

  @override
  String feedbackAlertTitle(String issue, int count) {
    return '$issue segnalato $count volte';
  }

  @override
  String feedbackAlertGroup(String region, String line) {
    return 'Regione: $region · Linea: $line';
  }

  @override
  String get trustedContactsTitle => 'Contatti fidati';

  @override
  String get trustedContactsLocalNotice =>
      'Nomi e numeri sono salvati solo su questo dispositivo e non vengono inviati a un server.';

  @override
  String get trustedContactsConsentNeeded =>
      'Prima di aggiungere un contatto è necessario fornire il consenso esplicito.';

  @override
  String get trustedContactsConsentGranted =>
      'Il consenso è attivo; i dati dei contatti restano su questo dispositivo.';

  @override
  String get trustedContactsConsentTitle =>
      'Consenso al salvataggio dei contatti';

  @override
  String get trustedContactsConsentDescription =>
      'Se acconsenti, nomi e numeri verranno salvati su questo dispositivo per aprire WhatsApp. Non verrà inviato automaticamente alcun messaggio. Puoi revocare il consenso ed eliminare i dati salvati.';

  @override
  String get trustedContactsConsentAgree => 'Acconsento';

  @override
  String get trustedContactsAdd => 'Aggiungi contatto';

  @override
  String get trustedContactsEmpty => 'Nessun contatto.';

  @override
  String get trustedContactsRevoke => 'Revoca il consenso ed elimina i dati';

  @override
  String get trustedContactsRevokeTitle => 'Revocare il consenso?';

  @override
  String get trustedContactsRevokeConfirmation =>
      'Tutti i contatti fidati salvati su questo dispositivo verranno eliminati.';

  @override
  String get trustedContactsName => 'Nome';

  @override
  String get trustedContactsPhone => 'Numero di telefono';

  @override
  String get trustedContactsNameRequired => 'inserisci a nome.';

  @override
  String get trustedContactsPhoneInvalid =>
      'inserisci an internazionale telefono numero con 8 a 15 cifre.';

  @override
  String get trustedContactsDuplicate => 'questo numero è già salvato.';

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
  String get safeTripTitle => 'Conferma di arrivo sicuro';

  @override
  String get safeTripLocalLocationNotice =>
      'La posizione viene verificata su questo dispositivo solo mentre questa schermata è aperta.';

  @override
  String get safeTripManualSendNotice =>
      'WhatsApp apre un messaggio già pronto. Il passeggero deve premere «Invia»; non viene inviato nulla automaticamente.';

  @override
  String get safeTripDestinationUnavailable =>
      'Nei dati delle stazioni non sono disponibili coordinate affidabili della destinazione.';

  @override
  String get safeTripStartTracking => 'Avvia la conferma di arrivo';

  @override
  String get safeTripStopTracking => 'Interrompi la conferma';

  @override
  String safeTripTracking(int minutes) {
    return 'Verifica di arrivo avviata. Durata prevista: $minutes minuti; l’avviso comparirà dopo altri 15 minuti di tolleranza.';
  }

  @override
  String safeTripArrived(String destination) {
    return 'Hai raggiunto $destination. Puoi aprire un messaggio per avvisare qualcuno.';
  }

  @override
  String get safeTripLatePrompt =>
      'È trascorso il tempo previsto più 15 minuti. Vuoi aprire un messaggio?';

  @override
  String get safeTripRecipient => 'messaggio destinatario';

  @override
  String get safeTripNoNumber => 'Scegli un destinatario su WhatsApp';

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
      'Posizione non disponibile. Controlla l’autorizzazione e il servizio di localizzazione, quindi riprova.';

  @override
  String get safeTripArrivalMessage => 'Sono arrivato/a sano/a e salvo/a ✅';

  @override
  String get safeTripLateMessage => 'Sono ancora in viaggio, ma va tutto bene.';

  @override
  String get adminStationsLabel => 'Stazioni';

  @override
  String get adminUsersLabel => 'Utenti';

  @override
  String get adminSettingsTitle => 'Impostazioni amministratore';

  @override
  String get adminCairoMetroStations => 'Cairo metropolitana stazioni';

  @override
  String get adminAddRealStation => 'Aggiungi stazione reale';

  @override
  String get adminEditStation => 'Modifica stazione';

  @override
  String get adminDeleteStationTitle => 'Eliminare la stazione?';

  @override
  String get adminRealStationName => 'Nome reale della stazione';

  @override
  String get adminEnterStationName => 'Inserisci il nome di una stazione';

  @override
  String get adminMetroLine => 'Linea della metropolitana';

  @override
  String get adminNoStations => 'Nessuna stazione.';

  @override
  String get adminRealStationsLabel => 'Stazioni reali';

  @override
  String get adminMetroLinesLabel => 'Linee della metropolitana';

  @override
  String get adminNoUsers =>
      'Non ci sono ancora utenti. Gli account compariranno dopo aver collegato il backend.';

  @override
  String get adminServerAdminToken =>
      'Token di accesso amministratore al server';

  @override
  String get adminServerAdminTokenHelp =>
      'Inserisci il token configurato sul server come TRANSITSYNC_ADMIN_TOKEN.';

  @override
  String get adminInvalidCredentials => 'Credenziali amministratore non valide';

  @override
  String get adminFirebaseInitializing => 'Inizializzazione di Firebase...';

  @override
  String get adminFirebaseInitializationFailed =>
      'Impossibile inizializzare Firebase. Controlla le impostazioni Firebase per il Web e ricarica la pagina.';

  @override
  String get adminServerUnavailable =>
      'Impossibile raggiungere il server di amministrazione. Controlla la connessione e riprova.';

  @override
  String get homeUrbanTransitButton =>
      'metropolitana e elettrico trasporto linee';

  @override
  String get stationDetailsTitle => 'Dettagli della stazione';

  @override
  String get stationNoConfirmedDetails =>
      'Non sono disponibili dettagli confermati per questa stazione.';

  @override
  String get stationCoordinatePending => 'Coordinate in fase di verifica';

  @override
  String get stationOpenMap => 'Apri sulla mappa';

  @override
  String get stationOfficialSchedules => 'fisso orari da il ufficiale orario';

  @override
  String get stationUnverifiedSchedule =>
      'orario non verificato da an ufficiale fonte';

  @override
  String get stationDetailsLoadError =>
      'Impossibile caricare i dati della stazione al momento.';

  @override
  String get stationAddress => 'Indirizzo';

  @override
  String get stationAreaCity => 'Zona / città';

  @override
  String get stationNearbyLandmark => 'Punto di riferimento nelle vicinanze';

  @override
  String get stationUnavailableData => 'Non disponibile nei dati attuali';

  @override
  String get stationCoordinates => 'Coordinate';

  @override
  String get stationSchedulesTitle => 'Orari dei treni';

  @override
  String stationTrainNumber(String number) {
    return 'Treno $number';
  }

  @override
  String get stationNoSchedules =>
      'Al momento non sono disponibili orari verificati per questa stazione.';

  @override
  String get stationSchedulesLoadError =>
      'Impossibile caricare gli orari dei treni.';

  @override
  String get stationCountryName => 'Egitto';

  @override
  String get currencyEgpShort => 'EGP';

  @override
  String get weekdaySunday => 'Domenica';

  @override
  String get weekdayMonday => 'Lunedì';

  @override
  String get weekdayTuesday => 'Martedì';

  @override
  String get weekdayWednesday => 'Mercoledì';

  @override
  String get weekdayThursday => 'Giovedì';

  @override
  String get weekdayFriday => 'Venerdì';

  @override
  String get weekdaySaturday => 'Sabato';

  @override
  String get listSeparator => ', ';

  @override
  String get urbanTransitTitle => 'metropolitana e elettrico trasporto';

  @override
  String get urbanTransitLoadError =>
      'Impossibile caricare i dati delle linee.';

  @override
  String get urbanTransitLine => 'Linea';

  @override
  String get fromStation => 'Stazione di partenza';

  @override
  String get toStation => 'Stazione di arrivo';

  @override
  String get nearbyStationDetails => 'Dettagli della stazione';

  @override
  String stationPickerFoundCount(String count) {
    return 'Trovate $count stazioni';
  }

  @override
  String get navigationBack => 'Indietro';

  @override
  String get urbanTransitChooseRoute =>
      'Scegli una modalità, una linea e due stazioni';

  @override
  String get urbanTransitNoLines => 'Nessuna linea disponibile';

  @override
  String get urbanTransitStationCount => 'Numero di stazioni';

  @override
  String get urbanTransitNoVerifiedData =>
      'Non sono disponibili dati verificati per questa modalità.';

  @override
  String get urbanTransitChooseDifferentStations =>
      'Scegli due stazioni diverse';

  @override
  String get urbanTransitCoordinates => 'Coordinate';

  @override
  String get urbanTransitFare => 'Tariffa';

  @override
  String get urbanTransitPounds => 'EGP';

  @override
  String get urbanTransitFirstTrip => 'Prima corsa';

  @override
  String get urbanTransitLastTrip => 'Ultima corsa';

  @override
  String get urbanTransitPeakFrequency => 'punta frequenza';

  @override
  String get urbanTransitOffPeakFrequency => 'Frequenza fuori punta';

  @override
  String urbanTransitEveryMinutes(String count) {
    return 'ogni $count minuti';
  }

  @override
  String urbanTransitStationCountValue(String count) {
    return '$count stazioni';
  }

  @override
  String get adminOverviewLoading => 'caricamento pannello dati...';

  @override
  String adminStationSaved(String name) {
    return '$name è stato salvato correttamente.';
  }

  @override
  String get adminStationSaveError => 'Impossibile salvare la stazione.';

  @override
  String get adminAddStationTitle => 'Aggiungi stazione';

  @override
  String get adminLatitudeOptional => 'Latitudine (facoltativa)';

  @override
  String get adminLongitudeOptional => 'Longitudine (facoltativa)';

  @override
  String get adminSaving => 'Salvataggio...';

  @override
  String get adminFareSaved => 'tariffa salvato correttamente';

  @override
  String get adminFareSaveError => 'Impossibile salvare la tariffa.';

  @override
  String get adminAddTrainFareTitle => 'Aggiungi tariffa del treno';

  @override
  String get adminLoadingStations => 'caricamento stazioni...';

  @override
  String get adminFarePriceLabel => 'Prezzo in EGP';

  @override
  String get adminFareDateLabel => 'dati';

  @override
  String get adminDateFormatHint => 'YYYY-MM-DD';

  @override
  String get adminSaveFare => 'Salva tariffa';

  @override
  String get adminMissingCoordsTitle => 'Coordinate mancanti';

  @override
  String adminMissingCoordsProgress(String completed, String total) {
    return '$completed / $total completati';
  }

  @override
  String get adminMissingCoordsEmpty =>
      'Non ci sono altre stazioni senza coordinate.';

  @override
  String get adminAddCoordinate => 'Aggiungi coordinate';

  @override
  String get adminStationNameRequired => 'stazione nome è obbligatorio';

  @override
  String get adminTransportModeInvalid => 'Modalità di trasporto non valida';

  @override
  String get adminCityInvalid => 'Città non valida';

  @override
  String get adminSourceInvalid => 'Fonte non valida';

  @override
  String get adminLatitudeInvalid =>
      'latitudine deve essere entro Egypt (22–32)';

  @override
  String get adminLongitudeInvalid =>
      'longitudine deve essere entro Egypt (24–36)';

  @override
  String get adminCoordinatesBothRequired =>
      'inserisci entrambi latitudine e longitudine';

  @override
  String get adminFareSelectStations =>
      'seleziona entrambi partenza e arrivo stazioni';

  @override
  String get adminFareDifferentStations =>
      'Le stazioni di partenza e arrivo devono essere diverse.';

  @override
  String get adminFarePriceRange =>
      'Il prezzo deve essere maggiore di 0 e non superiore a 1000.';

  @override
  String get adminFareDateInvalid => 'Formato data non valido (AAAA-MM-GG)';

  @override
  String get adminCityMinya => 'Minya';

  @override
  String get adminCityCairo => 'Cairo';

  @override
  String get adminCityGiza => 'Giza';

  @override
  String get adminCityAlexandria => 'Alexandria';

  @override
  String get adminCityAssiut => 'Assiut';

  @override
  String get adminCitySohag => 'Sohag';

  @override
  String get adminCityQena => 'Qena';

  @override
  String get adminCityLuxor => 'Luxor';

  @override
  String get adminCityAswan => 'Aswan';

  @override
  String get adminCityBeniSuef => 'Beni Suef';

  @override
  String get adminCityFaiyum => 'Faiyum';

  @override
  String get adminRegionGreaterCairo => 'Regione del Grande Cairo';

  @override
  String get adminRegionAlexandria => 'Alexandria regione';

  @override
  String get adminRegionDelta => 'Delta regione';

  @override
  String get adminRegionCanalSinai => 'Canal e Sinai regione';

  @override
  String get adminRegionNorthUpperEgypt => 'Northern Upper Egypt regione';

  @override
  String get adminRegionSouthUpperEgyptRedSea =>
      'Southern Upper Egypt e Red Sea regione';

  @override
  String get adminRegionMatrouh => 'Matrouh regione';

  @override
  String get governorateCairo => 'Cairo';

  @override
  String get governorateGiza => 'Giza';

  @override
  String get governorateQalyubia => 'Qalyubia';

  @override
  String get governorateAlexandria => 'Alexandria';

  @override
  String get governorateAlexandriaDemo =>
      'Alessandria (dimostrazione - dati stimati)';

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
  String get governorateKafrElSheikh => 'Kafr El-Sheikh';

  @override
  String get governorateDamietta => 'Damietta';

  @override
  String get governoratePortSaid => 'Port Said';

  @override
  String get governorateIsmailia => 'Ismailia';

  @override
  String get governorateSuez => 'Suez';

  @override
  String get governorateNorthSinai => 'North Sinai';

  @override
  String get governorateSouthSinai => 'South Sinai';

  @override
  String get governorateRedSea => 'Red Sea';

  @override
  String get governorateFayoum => 'Faiyum';

  @override
  String get governorateBeniSuef => 'Beni Suef';

  @override
  String get governorateMinya => 'Minya';

  @override
  String get governorateAssiut => 'Assiut';

  @override
  String get governorateSohag => 'Sohag';

  @override
  String get governorateQena => 'Qena';

  @override
  String get governorateLuxor => 'Luxor';

  @override
  String get governorateAswan => 'Aswan';

  @override
  String get governorateNewValley => 'Nuova Valle';

  @override
  String get adminLinesAdd => 'Aggiungi linea';

  @override
  String get adminLinesEdit => 'Modifica linea';

  @override
  String get adminLinesDelete => 'Elimina linea';

  @override
  String get adminLinesEmpty => 'Nessuna linea';

  @override
  String get adminLineName => 'Nome della linea';

  @override
  String get adminLineColor => 'Colore';

  @override
  String get adminLineActive => 'Attiva';

  @override
  String get adminOperationFailed =>
      'Impossibile completare l’operazione. Controlla la connessione e riprova.';

  @override
  String get adminRegion => 'Regione';

  @override
  String get adminGovernorate => 'governatorato';

  @override
  String get adminLatitude => 'Latitudine';

  @override
  String get adminLongitude => 'Longitudine';

  @override
  String get adminOrder => 'Ordine';

  @override
  String get adminCoordinatesUnverifiedEstimate => 'non verificato — stimato';

  @override
  String get adminNoMatchingStations => 'nessun corrispondente stazioni';

  @override
  String get adminOpenDuplicates => 'Stazioni duplicato';

  @override
  String get adminExactCoordinatesRequired =>
      'Inserisci le coordinate precise della stazione';

  @override
  String get adminTrainDeleteRouteTitle => 'Elimina percorso del treno';

  @override
  String adminTrainDeleteRouteConfirm(String number) {
    return 'Eliminare il treno numero $number?';
  }

  @override
  String get adminTrainAddRoute => 'Aggiungi percorso';

  @override
  String get adminTrainSearchNumber => 'Cerca per numero del treno';

  @override
  String get adminTrainNoMatches =>
      'nessun percorsi corrisponde il attuale filtri.';

  @override
  String get adminTrainRouteColumn => 'da → a';

  @override
  String get adminTrainNumberColumn => 'Numero del treno';

  @override
  String get adminTrainTypeColumn => 'Tipo';

  @override
  String get adminTrainClassColumn => 'Classe';

  @override
  String get adminTrainDepartureColumn => 'Partenza';

  @override
  String get adminTrainArrivalColumn => 'Arrivo';

  @override
  String get adminTrainDurationColumn => 'Durata';

  @override
  String get adminTrainFareColumn => 'Tariffa';

  @override
  String get adminTrainStopsColumn => 'Fermate';

  @override
  String get adminTrainAcColumn => 'Con aria condizionata';

  @override
  String get adminTrainStatusColumn => 'Stato';

  @override
  String get adminTrainActionsColumn => 'Azioni';

  @override
  String get adminTrainDataLoadError =>
      'Impossibile caricare i dati dei treni.';

  @override
  String get adminTrainFirebaseUnavailable =>
      'Firebase non è configurato; non è stata eseguita alcuna operazione.';

  @override
  String get adminTrainSaveError =>
      'Impossibile salvare il percorso. Controlla la connessione.';

  @override
  String get adminTrainDeleteError =>
      'Impossibile eliminare il percorso. Controlla la connessione.';

  @override
  String get adminTrainSaved => 'Percorso del treno salvato.';

  @override
  String get adminTrainEstimated => 'Stimato';

  @override
  String get adminTrainVerifiedViaEnr => 'Verificato tramite ENR';

  @override
  String get adminTrainActive => 'Attiva';

  @override
  String get adminTrainInactive => 'Sospeso';

  @override
  String get adminTrainEdit => 'Modifica';

  @override
  String get adminTrainDraftHidden => 'Bozza - nascosta';

  @override
  String get adminTrainAcYes => 'Sì';

  @override
  String get adminTrainAcNo => 'No';

  @override
  String get adminTrainFormAddTitle => 'Aggiungi percorso del treno';

  @override
  String get adminTrainFormEditTitle => 'Modifica percorso del treno';

  @override
  String get adminTrainFromStationId => 'ID della stazione di partenza';

  @override
  String get adminTrainToStationId => 'ID della stazione di arrivo';

  @override
  String get adminTrainTypeLabel => 'Tipo di treno';

  @override
  String get adminTrainClassLabel => 'Classe';

  @override
  String get adminTrainPriceOptional =>
      'prezzo in EGP - facoltativo fino verificato';

  @override
  String get adminTrainFirstClassPrice => 'Tariffa di prima classe';

  @override
  String get adminTrainSecondClassPrice => 'Tariffa di seconda classe';

  @override
  String get adminTrainDepartureTime => 'Ora di partenza (formato 24 ore)';

  @override
  String get adminTrainArrivalTime => 'Ora di arrivo (formato 24 ore)';

  @override
  String get adminTrainDurationLabel => 'durata (esempio: 2h 30m)';

  @override
  String get adminTrainSourceUrl => 'URL della fonte ufficiale (HTTPS)';

  @override
  String get adminTrainVerifiedTitle => 'dati verificato da fonte';

  @override
  String get adminTrainVerifiedHelp =>
      'Il percorso resterà una bozza nascosta finché tutti i dati non saranno verificati da una fonte ufficiale.';

  @override
  String get adminTrainStopsOrder => 'fermate in order';

  @override
  String get adminTrainAddStop => 'aggiungi fermata';

  @override
  String get adminTrainDeleteStop => 'elimina fermata';

  @override
  String adminTrainStopField(String number) {
    return 'Fermata $number';
  }

  @override
  String get adminTrainStopsStatus => 'fermata verification stato';

  @override
  String get adminTrainStopsVerified => 'Verificato ufficialmente';

  @override
  String get adminTrainStopsPending => 'In attesa di verifica';

  @override
  String get adminTrainServiceStatus => 'servizio stato';

  @override
  String get adminTrainInvalidRouteData =>
      'I dati del percorso del treno non sono validi.';

  @override
  String adminTrainLengthLimit(String count) {
    return 'Massimo $count caratteri';
  }

  @override
  String get adminTrainNumberValidation =>
      'Inserisci un numero di treno oppure lascialo come bozza';

  @override
  String get adminTrainTimeValidation =>
      'Inserisci l’orario nel formato 24 ore HH:MM';

  @override
  String get adminTrainPriceValidation => 'Inserisci una tariffa valida';

  @override
  String get adminTrainDurationValidation =>
      'Inserisci la durata, ad esempio 2h 30m';

  @override
  String get adminTrainSourceValidation =>
      'Inserisci un URL HTTPS ufficiale di enr.gov.eg';

  @override
  String get adminScheduleSectionTitle => 'Orari fissi dei treni';

  @override
  String get adminScheduleAdd => 'Aggiungi orario del treno';

  @override
  String get adminScheduleVerificationNotice =>
      'solo orari verificato con an ufficiale railway authority fonte sono described come fisso ufficiale orari.';

  @override
  String get adminScheduleEmpty =>
      'Al momento non sono disponibili orari dei treni verificati.';

  @override
  String get adminScheduleDays => 'Giorni di servizio';

  @override
  String get adminScheduleNotVerified => 'Non verificato';

  @override
  String get adminScheduleDayRequired =>
      'Seleziona almeno un giorno di servizio.';

  @override
  String get adminScheduleWaitForStations =>
      'Attendi il caricamento delle stazioni prima di modificare gli orari.';

  @override
  String get adminScheduleSaveError => 'Impossibile salvare l’orario.';

  @override
  String get adminScheduleDeleteError => 'Impossibile eliminare l’orario.';

  @override
  String get adminScheduleLoadError =>
      'Impossibile caricare gli orari dei treni.';

  @override
  String get adminPendingCoordinatesInstructions =>
      'Inserisci un link completo di Google Maps per la posizione precisa di ciascuna stazione.';

  @override
  String get adminPendingCoordinatesEmpty =>
      'Nessuna stazione è contrassegnata come priva di coordinate.';

  @override
  String adminPendingCoordinatesCount(String count) {
    return 'Stazioni: $count';
  }

  @override
  String get adminGoogleMapsLink => 'Link di Google Maps';

  @override
  String get adminSaveCoordinates => 'Salva coordinate';

  @override
  String get adminCoordinatesUrlError =>
      'Impossibile ricavare le coordinate. Inserisci un link completo di Google Maps.';

  @override
  String adminCoordinatesSaved(String name) {
    return 'Coordinate salvate per $name';
  }

  @override
  String get adminCoordinatesSaveError => 'Impossibile salvare le coordinate.';

  @override
  String get adminScheduleEdit => 'Modifica orario del treno';

  @override
  String get adminSchedulePriceValidation =>
      'inserisci a tariffa da 0 a 10,000 EGP';

  @override
  String get adminUrbanNetworksTitle =>
      'Linee della metropolitana e dei trasporti moderni';

  @override
  String get adminUrbanNetworksLoadError =>
      'Impossibile caricare i dati della rete.';

  @override
  String get adminUrbanNoLines => 'Non ci sono linee per questa modalità.';

  @override
  String get adminUrbanDraftHidden => 'Bozza - nascosta';

  @override
  String get adminUrbanModeLabel => 'trasporto modalità';

  @override
  String get adminUrbanSchedulesAndFares => 'Orari e tariffe';

  @override
  String get adminUrbanMetroPreview => 'Anteprima della metropolitana';

  @override
  String get adminUrbanStationAlreadyExists =>
      'Questa stazione è già presente su questa linea.';

  @override
  String get adminUrbanStationsSaved => 'stazioni salvato.';

  @override
  String get adminUrbanStationsSaveError =>
      'Impossibile salvare le stazioni su Firestore.';

  @override
  String get adminUrbanServiceSaved => 'orari e tariffe salvato.';

  @override
  String get adminUrbanServiceSaveError =>
      'Impossibile salvare orari e tariffe su Firestore.';

  @override
  String get adminUrbanMoveUp => 'Sposta in alto';

  @override
  String get adminUrbanMoveDown => 'Sposta in basso';

  @override
  String get adminUrbanMapHelp =>
      'Tocca la mappa per scegliere la posizione della stazione e inserire le coordinate.';

  @override
  String get adminUrbanStationNameTooLong =>
      'il massimo length è 120 characters';

  @override
  String get adminUrbanFirstTrip => 'Prima corsa';

  @override
  String get adminUrbanLastTrip => 'Ultima corsa';

  @override
  String get adminUrbanPeakFrequency => 'punta frequenza in minuti';

  @override
  String get adminUrbanOffPeakFrequency => 'Frequenza fuori punta in minuti';

  @override
  String get adminUrbanFrequencyValidation => 'inserisci a numero da 1 a 180';

  @override
  String adminUrbanStationBandOneOrMore(Object count) {
    return '$count o più stazioni';
  }

  @override
  String adminUrbanStationBandRange(Object max, Object min) {
    return 'Da $min a $max stazioni';
  }

  @override
  String adminUrbanDeleteStationConfirm(Object name) {
    return 'Rimuovere «$name» da questa linea?';
  }

  @override
  String get adminUrbanLatitudeOptional => 'Latitudine (facoltativa)';

  @override
  String get adminUrbanLongitudeOptional => 'Longitudine (facoltativa)';

  @override
  String get adminUrbanTimeFormat => '14:30';

  @override
  String get adminDemoLoginLabel =>
      'Amministratore dimostrativo - nessun accesso richiesto';

  @override
  String get adminMetroPreviewLoadError =>
      'Impossibile caricare i dati della fonte unificata.';

  @override
  String get adminMetroPreviewTitle => 'Anteprima dei dati della metropolitana';

  @override
  String get adminPreviewOnly => 'Solo anteprima';

  @override
  String get adminMetroPreviewNotice =>
      'I dati della metropolitana sono solo un’anteprima amministrativa. Le stazioni non sono verificate e non vengono mostrate ai passeggeri. Orari e tariffe sono stime, non dati operativi in tempo reale.';

  @override
  String adminMetroPositionCount(Object count) {
    return 'Posizioni totali delle stazioni: $count';
  }

  @override
  String adminMetroUniqueStationCount(Object count) {
    return 'Stazioni uniche contando una sola volta quelle di interscambio: $count';
  }

  @override
  String adminMetroLineStationCount(Object count, Object line) {
    return 'Linea $line: $count stazioni';
  }

  @override
  String get adminMetroPlannerTitle => 'Plan il shortest percorso';

  @override
  String get adminMetroFromStation => 'Stazione di partenza';

  @override
  String get adminMetroToStation => 'Stazione di arrivo';

  @override
  String get adminMetroFareCategory => 'biglietto category';

  @override
  String get adminMetroFareStandard => 'Standard';

  @override
  String get adminMetroFareSeniorMilitaryPolice =>
      'Anziani 60+ / militari / polizia';

  @override
  String get adminMetroFareAccessibility => 'Accessibilità';

  @override
  String adminMetroTransferAt(Object station) {
    return 'Cambio a $station';
  }

  @override
  String get adminMetroExamples => 'Esempi di convalida';

  @override
  String get adminMetroOperatingHours => 'Orari di servizio stimati';

  @override
  String get adminMetroFirstTripEstimate => 'stimato primo viaggio: 05:15 AM';

  @override
  String get adminMetroLastTripEstimate => 'stimato ultimo viaggio: 12:30 AM';

  @override
  String get adminMetroPeakFrequencyEstimate =>
      'stimato punta frequenza: 4-6 minuti';

  @override
  String get adminMetroNightFrequencyEstimate =>
      'stimato nighttime frequenza: 8-10 minuti';

  @override
  String adminMetroJourneyDurationEstimate(Object line, Object minutes) {
    return 'Durata stimata del percorso completo sulla linea $line: circa $minutes minuti';
  }

  @override
  String get adminMetroEstimatedFares => 'Tariffe stimate per l’anteprima';

  @override
  String adminMetroFareBandEstimate(
    Object discounted,
    Object max,
    Object min,
    Object standard,
  ) {
    return 'Da $min a $max stazioni: $standard EGP, tariffa ridotta $discounted EGP (stima)';
  }

  @override
  String get adminMetroAccessibilityFareEstimate =>
      'Tariffa accessibile: 5 EGP per qualsiasi numero di stazioni (stima)';

  @override
  String get adminMetroMonthlyPassEstimate =>
      'Abbonamento mensile - 60 viaggi (stima)';

  @override
  String adminMetroFareEstimate(Object price) {
    return '$price EGP (stima)';
  }

  @override
  String adminMetroStationGovernorate(Object name) {
    return 'Governatorato: $name';
  }

  @override
  String adminMetroStationType(Object type) {
    return 'Tipo: $type';
  }

  @override
  String adminMetroStationLine(Object line) {
    return 'Linea: $line';
  }

  @override
  String adminMetroStationTransfer(Object transfer) {
    return 'Interscambio: $transfer';
  }

  @override
  String get adminMetroStationVerified => 'Verificato';

  @override
  String get adminMetroStationUnverifiedEstimate => 'non verificato - stimato';

  @override
  String get adminMetroLineOneRoute => 'Linea 1 - Helwan - New Marg';

  @override
  String get adminMetroLineTwoRoute => 'Linea 2 - Shubra El-Kheima - El-Mounib';

  @override
  String get adminMetroLineThreeRoute =>
      'Linea 3 - Adly Mansour - Università del Cairo / Kit Kat';

  @override
  String adminMetroLineTitle(Object count, Object route) {
    return '$route ($count stazioni)';
  }

  @override
  String get adminMetroLineThreeBranches =>
      'Rod El-Farag branch: Kit Kat, Sudan, Imbaba, El Bohy, Arab El Qawmia, Ring strada, Rod El-Farag.\nCairo University branch: Kit Kat, Tewfikeya, Wadi El Nile, League di Arab States, Bolak El Dakrour, Cairo University.';

  @override
  String adminMetroJourneySummary(
    Object count,
    Object fare,
    Object from,
    Object to,
  ) {
    return 'Da $from a $to = $count stazioni = $fare';
  }

  @override
  String get adminMetroEstimatedLabel => 'Stimato';

  @override
  String adminMetroFareBandFare(Object price) {
    return '$price EGP';
  }

  @override
  String get adminMetroYes => 'Sì';

  @override
  String get adminMetroNo => 'No';

  @override
  String get adminDuplicateReportTitle => 'Rapporto sulle stazioni duplicato';

  @override
  String get adminDuplicateReportDescription =>
      'L’unione automatica è limitata alle stazioni della fonte unificata con nomi identici e distanti meno di 100 metri. Viene nascosto solo il record alias; nessun record viene eliminato. Tutti gli altri casi richiedono una verifica manuale.';

  @override
  String get adminDuplicateSeedLoadError =>
      'Impossibile caricare l’elenco unificato delle stazioni.';

  @override
  String get adminDuplicateCloudLoadError =>
      'Impossibile caricare le stazioni da Firestore.';

  @override
  String get adminDuplicateAllRecords => 'Tutti i record delle stazioni';

  @override
  String get adminDuplicateAutoCandidates =>
      'Candidati tutti’unione automatica';

  @override
  String get adminDuplicateManualPairs => 'Coppie da verificare manualmente';

  @override
  String get adminDuplicateBackToStations => 'Torna alle stazioni';

  @override
  String get adminDuplicateMergeInProgress => 'Unione sicura in corso...';

  @override
  String get adminDuplicateMergeAll => 'Esegui l’unione multipla in sicurezza';

  @override
  String get adminDuplicateSuggestedMerges => 'Unioni automatiche suggerite';

  @override
  String get adminDuplicateCanonicalExplanation =>
      'La stazione canonica viene scelta in base alla precisione delle coordinate dichiarata, se disponibile, quindi alla priorità della fonte e al tipo di nodo OSM. In caso di parità, un ID stabile garantisce un risultato deterministico.';

  @override
  String get adminDuplicateNeedsReview => 'Richiede una revisione manuale';

  @override
  String get adminDuplicateNoReviewPairs =>
      'Non ci sono coppie da verificare manualmente.';

  @override
  String adminDuplicateDistance(Object distance) {
    return '$distance m';
  }

  @override
  String adminDuplicateCanonicalId(Object id) {
    return 'Stazione canonica: $id';
  }

  @override
  String adminDuplicateAliasId(Object id) {
    return 'Verrà nascosta come alias: $id';
  }

  @override
  String adminDuplicateCanonicalCoordinates(Object lat, Object lng) {
    return 'Coordinate canoniche: $lat, $lng';
  }

  @override
  String get adminDuplicateNameUnavailable => 'Nome non disponibile';

  @override
  String adminDuplicateGovernorate(Object name) {
    return 'Governatorato: $name';
  }

  @override
  String get adminDuplicateGovernorateUnknown => 'Non specificato';

  @override
  String adminDuplicateCoordinates(Object lat, Object lng) {
    return 'Coordinate: $lat, $lng';
  }

  @override
  String adminDuplicateId(Object id) {
    return 'ID: $id';
  }

  @override
  String get adminDuplicateFromSource => 'da unified fonte';

  @override
  String get adminDuplicateOtherRecord => 'Altro record';

  @override
  String get adminDuplicateOutsideSource =>
      'Un record non appartiene alla fonte unificata';

  @override
  String get adminDuplicateDistanceReview =>
      'La distanza è compresa tra 100 e 500 metri.';

  @override
  String get adminDuplicateNamesDiffer =>
      'I nomi non corrispondono esattamente';

  @override
  String get adminDuplicateSpatialOverlap =>
      'La sovrapposizione spaziale impedisce di raggruppare automaticamente i record';

  @override
  String get adminDuplicateLastMergeResult =>
      'Risultato dell’ultima unione multipla';

  @override
  String adminDuplicateMergedCount(Object count) {
    return 'Coppie unite e alias nascosti: $count';
  }

  @override
  String adminDuplicateRemainingCount(Object count) {
    return 'Coppie da verificare manualmente: $count';
  }

  @override
  String adminDuplicateFailedCount(Object count) {
    return 'Operazioni non riuscite: $count';
  }

  @override
  String get adminDuplicateConfirmTitle => 'Conferma l’unione multipla sicura';

  @override
  String adminDuplicateConfirmMessage(Object mergeCount, Object reviewCount) {
    return 'Verranno nascosti solo $mergeCount record alias e i relativi collegamenti alle stazioni canoniche saranno salvati nel registro delle verifiche. Nessun documento verrà eliminato. $reviewCount coppie resteranno da verificare manualmente.';
  }

  @override
  String get adminDuplicateGoBack => 'Indietro';

  @override
  String get adminDuplicateExecute => 'Esegui l’unione';

  @override
  String get adminDuplicateAdminRequired =>
      'Accedi come amministratore per eseguire l’unione.';

  @override
  String adminDuplicateMergeSuccess(Object count) {
    return 'Nascosti $count alias senza eliminare record.';
  }

  @override
  String adminDuplicateMergePartial(Object count, Object failedCount) {
    return 'Nascosti $count alias; $failedCount operazioni non riuscite. Consulta la segnalazione per i dettagli.';
  }

  @override
  String get adminDuplicateMergeError => 'Unione non riuscita.';

  @override
  String adminReportedDelayRoute(Object from, Object to) {
    return 'Ritardo segnalato: $from → $to';
  }

  @override
  String get mapApproximateLocationPending =>
      'approssimativo posizione - verification in sospeso';

  @override
  String get notificationsChannelName => 'viaggio alerts';

  @override
  String get notificationsChannelDescription =>
      'Promemoria programmati e avvisi locali per i viaggi preferiti';

  @override
  String get notificationsFavoriteTripTitle =>
      'Promemoria per il tuo viaggio preferito';

  @override
  String notificationsFavoriteTripBody(Object destination, Object time) {
    return 'È programmato un viaggio verso $destination alle $time. L’orario di oggi potrebbe essere diverso.';
  }

  @override
  String get notificationsCrowdTitle =>
      'Segnalazioni di affollamento su una linea preferita';

  @override
  String notificationsCrowdBody(Object count, Object line) {
    return 'Sono state ricevute $count segnalazioni locali di affollamento per la linea $line.';
  }

  @override
  String get adminTrainEstimatedData => 'stimato dati';

  @override
  String adminTrainExtraStops(String count) {
    return '+ $count fermate';
  }

  @override
  String get adminTrainFirstClassFare => 'primo classe';

  @override
  String get adminTrainSecondClassFare => 'secondo classe';

  @override
  String get adminTrainCurrency => 'EGP';

  @override
  String get adminOverviewLoadError =>
      'Impossibile caricare i dati del pannello.';

  @override
  String get adminOverviewTitle =>
      'Pannello di controllo dei trasporti in Egitto';

  @override
  String get adminOverviewStations => 'Stazioni totali';

  @override
  String get adminOverviewTrainPairs => 'Coppie di treni';

  @override
  String get adminOverviewVerifiedFares => 'Tariffe verificate';

  @override
  String get adminOverviewVerifiedCoordinates => 'Coordinate verificate';

  @override
  String get adminOverviewManualReview => 'Da verificare manualmente';

  @override
  String get adminOverviewTransportModes => 'Supported trasporto modalità';

  @override
  String adminOverviewModeCount(String count) {
    return '$count modalità';
  }

  @override
  String get adminOverviewAddStation => 'Aggiungi stazione';

  @override
  String get adminOverviewAddFare => 'aggiungi tariffa';

  @override
  String get adminOverviewTotalTrips => 'totale viaggi';

  @override
  String get adminOverviewLoadingTrips => 'caricamento viaggio totale...';

  @override
  String get adminOverviewTripsLoadError =>
      'Impossibile caricare il numero totale di viaggi.';

  @override
  String get adminOverviewLoadingReports => 'caricamento segnalazioni...';

  @override
  String get adminOverviewLoadingRatings => 'caricamento valutazioni...';

  @override
  String get adminLiveEventsTitle => 'Aggiornamenti in tempo reale';

  @override
  String get adminLiveFeedUnavailable =>
      'Aggiornamenti in tempo reale non disponibili. Controlla il token del server e la connessione.';

  @override
  String get adminLiveUpdatesDisabled =>
      'Gli aggiornamenti in tempo reale sono al momento disattivati.';

  @override
  String get adminLiveFeedEmpty => 'Nessun aggiornamento recente.';

  @override
  String get adminNewEventBadge => 'NUOVO';

  @override
  String get adminAiReportsTitle => 'Segnalazioni di viaggi e ritardi';

  @override
  String get adminAiReportDelay => 'Ritardo segnalato';

  @override
  String get adminAiReportArrival => 'Arrivo effettivo';

  @override
  String get adminAiReportNoNote => 'Nessuna nota';

  @override
  String get adminMinuteSingular => 'minuto';

  @override
  String get adminMinuteDual => 'minuti';

  @override
  String get adminMinutePlural => 'minuti';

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
      'Impossibile caricare le stazioni; riprova.';

  @override
  String get adminCouldNotLoadStationData =>
      'Impossibile caricare i dati delle stazioni; riprova.';

  @override
  String get adminCairoMetroThreeLines => 'Cairo metropolitana · 3 linee';

  @override
  String adminStationCount(int count) {
    return '$count stazioni';
  }

  @override
  String adminRealStationCount(int count) {
    return '$count stazioni reali';
  }

  @override
  String get adminLineOne => 'linea 1';

  @override
  String get adminLineTwo => 'linea 2';

  @override
  String get adminLineThree => 'linea 3';

  @override
  String get homeDelayCarbonEstimate => 'ritardo & carbonio stima';

  @override
  String get homeConsultVerifiedTrip => 'controlla a verificato viaggio';

  @override
  String get homeCanCatchTrainYes =>
      'Sì, dovresti riuscire ad arrivare in tempo.';

  @override
  String get homeCanCatchTrainNo => 'No, potresti perderlo.';

  @override
  String homeNextTrainAlternative(String time) {
    return 'Alternativa: il prossimo treno parte alle $time.';
  }

  @override
  String get homeAddDistanceToEstimate => 'aggiungi distanza a stima';

  @override
  String get homeEstimateSource => 'fonte: DEFRA 2024, IPCC';

  @override
  String get homeShowDetails => 'Mostra dettagli';

  @override
  String get homeHideDetails => 'Nascondi dettagli';

  @override
  String get mapNeedInternet => 'La mappa richiede una connessione a Internet.';

  @override
  String get mapMyLocation => 'mio posizione';

  @override
  String mapLineLabel(String line) {
    return 'Linea: $line';
  }

  @override
  String get mapNearestTripSearching =>
      'Ricerca del viaggio registrato più vicino...';

  @override
  String get mapScheduleUnavailable =>
      'Gli orari dei percorsi non sono al momento disponibili.';

  @override
  String get mapNoNearbyTrip =>
      'Al momento non è disponibile alcun viaggio registrato nelle vicinanze.';

  @override
  String get mapStartHere => 'avvia qui';

  @override
  String get mapGoThere => 'Vai lì';

  @override
  String get mapOpenSearchFailure =>
      'Impossibile aprire la ricerca di questa stazione al momento.';

  @override
  String get mapOpenExternalMapsFailure =>
      'Impossibile aprire l’app delle mappe al momento.';

  @override
  String get mapPartialRouteUnavailable =>
      'Part di questo percorso è mancante da il attuale stazione dati.';

  @override
  String mapNearestTripInfo(String time, String destination) {
    return 'Viaggio registrato più vicino: $time verso $destination';
  }

  @override
  String get mapTimeUnspecified => 'ora non specified';

  @override
  String get historicalScheduleNotice =>
      'Questi orari provengono da programmazioni storiche e potrebbero differire da quelli di oggi.';

  @override
  String get aiChatStartRequired => 'Seleziona partenza e destinazione.';

  @override
  String get aiChatTitle => 'Assistente di viaggio';

  @override
  String get aiChatFromHint => 'partenza città';

  @override
  String get aiChatToHint => 'destinazione città';

  @override
  String get aiChatRouteButton => 'mostra viaggio percorso';

  @override
  String get aiChatQuestionHint => 'Ask a question circa tuo viaggio';

  @override
  String get aiChatSendQuestion => 'invia question';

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
  String get notificationsEnabled => 'Attiva le notifiche';

  @override
  String get notificationsEnabledSubtitle =>
      'Promemoria giornalieri sul dispositivo, basati sugli orari di partenza salvati. Possono essere attivi anche con l’app chiusa.';

  @override
  String get notificationReminderBeforeTrip => 'Promemoria prima del viaggio';

  @override
  String notificationReminderMinutes(int minutes) {
    return '$minutes minuti';
  }

  @override
  String get notificationSettingsUpdateFailed =>
      'Impossibile aggiornare le impostazioni delle notifiche al momento.';

  @override
  String get notificationReminderSaveFailed =>
      'Impossibile salvare l’orario del promemoria al momento.';

  @override
  String get notificationScheduleDisclaimer =>
      'Gli orari salvati sono storici e potrebbero differire da quelli di oggi. Gli avvisi di affollamento vengono inviati solo dopo ripetute segnalazioni locali su una linea preferita. Al momento non esiste una fonte affidabile per ritardi, variazioni di linea o affollamento in tempo reale, quindi non vengono inviati avvisi speculativi. Sui telefoni Xiaomi potrebbe essere necessario attivare l’avvio automatico ed escludere l’app dall’ottimizzazione della batteria.';

  @override
  String get meetingPointShareAction => 'condividi posizione';

  @override
  String get meetingPointLinkCopied => 'Link del punto d’incontro copiato.';

  @override
  String get searchNearestMetroFailure =>
      'Impossibile caricare la stazione della metropolitana più vicina al momento.';

  @override
  String get searchSharedTransportChooseTwo =>
      'Non c’è un servizio diretto tra queste stazioni. Prova a scegliere due stazioni servite dallo stesso mezzo.';

  @override
  String get searchMetroStationCodesFailure =>
      'Impossibile preparare i dettagli delle stazioni per questo viaggio al momento.';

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
  String get settingsGreenImpactTitle => 'Il mio impatto ecologico';

  @override
  String get tripFavoriteAdd => 'Aggiungi ai preferiti';

  @override
  String get tripFavoriteRemove => 'Rimuovi dai preferiti';

  @override
  String tripDepartureTime(String time) {
    return 'Orario di partenza: $time';
  }

  @override
  String get tripShowOnMap => 'Mostra sulla mappa';

  @override
  String get resultsSchedulesAdmin =>
      'Gli orari saranno aggiunti dall’amministratore.';

  @override
  String get resultsOsmStations => 'OSM stazioni';

  @override
  String get approximateTrainRoute => 'Viaggio in treno approssimativo';

  @override
  String get approximateDirectTrainRoute => 'Viaggio diretto approssimativo';

  @override
  String get approximateOneTransferTrainRoute =>
      'Viaggio approssimativo con un cambio';

  @override
  String get noDirectTrainRoute => 'Non è disponibile un percorso diretto.';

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
      'Durata stimata non disponibile: mancano le coordinate delle stazioni.';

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
  String get homeOperationalPressureUnavailable =>
      'Le previsioni non saranno disponibili finché non ci saranno orari verificati e segnalazioni recenti.';

  @override
  String get homeDelayScenarioTitle =>
      'E se il treno avesse 15 minuti di ritardo?';

  @override
  String homeDelayLeaveAt(int minutes, String time) {
    return 'Se il treno ha $minutes minuti di ritardo, parti da casa alle $time.';
  }

  @override
  String get homeCarbonEstimateTitle => 'Stima delle emissioni di CO₂';

  @override
  String get homeCarbonEstimateDescription => 'Stima basata sui fattori DEFRA';

  @override
  String get homeOsmCoverageTitle =>
      'Il 7,4% dei governatorati ha meno di 5 stazioni su OpenStreetMap';

  @override
  String get homeOsmCoverageDescription =>
      'per questo usiamo le segnalazioni dei passeggeri e i dati locali, non solo le mappe.';

  @override
  String get resultsNoStations => 'Nessuna stazione disponibile.';

  @override
  String get aiChatServerResponseUnreadable =>
      'Impossibile interpretare la risposta del server. Riprova.';

  @override
  String get aiChatShowRouteOnMap => 'Mostra il percorso sulla mappa';

  @override
  String get exploreStations => 'Esplora le stazioni';

  @override
  String get notificationPermissionNotice =>
      'consenti app notifiche e preciso alerts a attiva reminders.';

  @override
  String get adminAiDashboardDisclosure =>
      'Usa la media dei ritardi effettivi segnalati dagli utenti negli ultimi 7 giorni. Non mostra previsioni finché non sono disponibili orari verificati e segnalazioni recenti per il percorso.';

  @override
  String get adminPricesTitle => 'Prezzi dei biglietti';

  @override
  String get adminTransportSettingsTitle => 'Aggiorna prezzi e orari';

  @override
  String get adminTransportSettingsDescription =>
      'Le impostazioni di ciascun mezzo vengono salvate e applicate alle relative stazioni.';

  @override
  String adminTransportSettingsSaved(String count) {
    return 'Impostazioni aggiornate per $count stazioni';
  }

  @override
  String transportLastUpdated(String date) {
    return 'ultimo aggiornato: $date';
  }

  @override
  String transportPricesUpdated(String date) {
    return 'Prezzi aggiornati il $date';
  }

  @override
  String transportModePriceLabel(String mode, String price) {
    return '$mode: $price EGP';
  }

  @override
  String get transportPricesUnavailable =>
      'Impossibile caricare i prezzi attuali.';

  @override
  String get adminAddPrice => 'Aggiungi prezzo';

  @override
  String get adminEditPrice => 'Modifica prezzo';

  @override
  String get adminFrom => 'Da';

  @override
  String get adminTo => 'A';

  @override
  String get adminTransportMode => 'trasporto modalità';

  @override
  String get adminGrade => 'classe / tipo';

  @override
  String get adminPrice => 'Prezzo';

  @override
  String get adminFareDate => 'tariffa effective dati';

  @override
  String get adminPriceSource => 'ufficiale prezzo fonte (URL)';

  @override
  String get adminConfirmCurrentOfficialPrice =>
      'I confirm questo è a attuale tariffa da an ufficiale fonte';

  @override
  String get adminNoPrices => 'Non è stato aggiunto alcun prezzo.';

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
      'Questa stazione verrà nascosta ai passeggeri. Vuoi continuare?';

  @override
  String get adminRequiredField => 'Questo campo è obbligatorio';

  @override
  String get adminFareInvalid =>
      'controlla il prezzo, dati, ufficiale fonte URL, e attuale-tariffa confirmation.';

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
  String get adminPeakFrequency => 'punta frequenza (min)';

  @override
  String get adminOffpeakFrequency => 'Frequenza fuori punta (min)';

  @override
  String get adminNotes => 'nota';

  @override
  String get adminLineLabel => 'Linea';

  @override
  String get adminTransferStation => 'Stazione di cambio';

  @override
  String get adminStationArabicName => 'Arabic stazione nome';

  @override
  String get adminStationEnglishName => 'English stazione nome';

  @override
  String get adminNoSchedules => 'Non è stato aggiunto alcun orario.';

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
      'Accedi con il token di amministrazione del backend per modificare questi dati.';

  @override
  String get modeMonorail => 'Monorotaia';

  @override
  String get modeElectricTrain => 'Treno elettrico';

  @override
  String get modeBrt => 'Autobus rapido';

  @override
  String get offlinePlanTrainJourney => 'Pianifica un viaggio in treno';

  @override
  String get offlineBundledDataDescription =>
      'La ricerca usa offline i dati definitivi inclusi nell’app.';

  @override
  String get offlineTotalLabel => 'TOTALE';

  @override
  String offlineLegLabel(int index) {
    return 'Tratta $index · Treno';
  }

  @override
  String get offlineVerifiedStationLocations =>
      'Posizioni verificate delle stazioni';

  @override
  String offlineCoordinatePlotSummary(int count) {
    return 'Mappa offline delle coordinate · $count posizioni verificate';
  }

  @override
  String offlineVerifiedCoordinatesCount(int count) {
    return 'Stazioni con coordinate verificate ($count)';
  }

  @override
  String offlineMissingCoordinatesCount(int count) {
    return 'Posizioni da aggiungere manualmente ($count)';
  }

  @override
  String get offlineLocationPending => 'Posizione da aggiungere manualmente';

  @override
  String get offlineDemoTitle => 'Dimostrazione Minya–Alessandria';

  @override
  String get offlineDemoButton => 'Dimostrazione: Minya → Alessandria';

  @override
  String offlineDemoLoadError(String error) {
    return 'Impossibile caricare la demo: $error';
  }

  @override
  String get offlineDemoTotalRoute =>
      'TOTALE = Minya–Il Cairo + Il Cairo–Alessandria';

  @override
  String offlineLoadError(String message) {
    return 'Impossibile caricare l’archivio principale dei trasporti offline: $message';
  }
}
