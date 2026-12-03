// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get mapStationPromptTitle => 'Deine nahegelegene Haltestelle';

  @override
  String get mapStationPromptSubtitle =>
      'Tippe, um eine Haltestelle auszuwählen';

  @override
  String get crowdRatingLegend => 'Stationsbewertungen';

  @override
  String get crowdGood => 'Gute Bewertung';

  @override
  String get crowdModerate => 'Mittlere Bewertung';

  @override
  String get crowdBad => 'Schlechte Bewertung';

  @override
  String crowdStationAlert(String station) {
    return 'Warnung: Diese Station hat eine schlechte Bewertung: $station';
  }

  @override
  String crowdBetterStation(String station, String distance) {
    return 'Besser bewertete Station in der Nähe: $station ($distance m)';
  }

  @override
  String get crowdNoBetterStation => 'Dies ist die beste verfügbare Station.';

  @override
  String get transportCompareTitle => 'Verkehrsmittel vergleichen';

  @override
  String get transportTrain => 'Zug';

  @override
  String get transportMicrobus => 'Minibus';

  @override
  String get transportBus => 'Bus';

  @override
  String transportCompareFare(String amount, String currency) {
    return 'Verifizierter Fahrpreis: $amount $currency';
  }

  @override
  String get transportCompareNoFare => 'Preis nicht verfügbar';

  @override
  String transportCompareDeparture(String time) {
    return 'Abfahrt: $time';
  }

  @override
  String get transportCompareNoSchedule => 'Kein verifizierter Fahrplan';

  @override
  String transportCompareRecommendation(String mode, String reason) {
    return '[AI] Empfehlung: $mode — $reason';
  }

  @override
  String get transportCompareReason =>
      'Niedrigster bestätigter Preis mit bestätigtem Fahrplan';

  @override
  String get stationBusName => 'Bushaltestelle';

  @override
  String get stationTramName => 'Straßenbahnhaltestelle';

  @override
  String get stationMetroName => 'U-Bahn-Station';

  @override
  String get optionTileMissingTitle => 'Titel fehlt';

  @override
  String get homeFromPrompt => 'Von wo?';

  @override
  String get homeToPrompt => 'Wohin?';

  @override
  String get homeLinesTitle => 'Deine Linien';

  @override
  String get homeNearestTitle => 'Nächste Haltestelle';

  @override
  String get homeLineSharaElKheimaToElAteeb => 'Shara El Kheima - El Ateeb';

  @override
  String get homeLineDahlauToNewMarket => 'Dahlau - Neuer Markt';

  @override
  String homeLineStationCount(String count) {
    return '$count Stationen';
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
  String get meetingPointPrompt => 'Wählen Sie einen Treffpunkt';

  @override
  String get homeStationMinya => 'Minya';

  @override
  String get homeOperationalPressureTitle => 'Betriebliche Auslastung';

  @override
  String get homePressureLoadFailed =>
      'Auslastungsdaten sind derzeit nicht verfügbar.';

  @override
  String get homePressureLoading => 'Auslastungsdaten werden geladen…';

  @override
  String get homePressureLow => 'Geringe Auslastung';

  @override
  String get homePressureMedium => 'Mittlere Auslastung';

  @override
  String get homePressureHigh => 'Hohe Auslastung';

  @override
  String get homePressureUnknown => 'Unbekannt';

  @override
  String homeScheduledTripsPerHour(String count) {
    return 'Geplante Fahrten pro Stunde: $count';
  }

  @override
  String get homePressureDisclaimer =>
      'Eine Schätzung anhand des Fahrplans, keine direkte Messung der Fahrgastdichte.';

  @override
  String get homeNoLinesAvailable => 'Derzeit sind keine Linien verfügbar.';

  @override
  String get settingsMyPlaces => 'Meine Orte';

  @override
  String settingsPlacesCount(int count) {
    return '$count Orte';
  }

  @override
  String get mapRegionEgypt => 'Ägypten';

  @override
  String get mapFilterMetro => 'Metro';

  @override
  String get mapFilterTrain => 'Zug';

  @override
  String get mapFilterMonorail => 'Einschienenbahn';

  @override
  String get mapFilterElectricTrain => 'Leichte Elektro-Bahn';

  @override
  String get mapFilterBrt => 'BRT';

  @override
  String get greaterCairo => 'Großraum Kairo';

  @override
  String get comingSoon => 'Demnächst';

  @override
  String mapPartialStationsNotice(int count) {
    return '$count Stationen verfügbar — weitere folgen bald.';
  }

  @override
  String get mapFilterTram => 'Tram';

  @override
  String mapNoStationsForType(String mode, String city) {
    return 'Keine $mode-Haltestellen in $city.';
  }

  @override
  String get mapLegend => 'Kartenlegende';

  @override
  String get mapZoomIn => 'Vergrößern';

  @override
  String get mapZoomOut => 'Verkleinern';

  @override
  String get mapFullscreen => 'Vollbild';

  @override
  String get mapExitFullscreen => 'Vollbild beenden';

  @override
  String get appName => 'TransitSync';

  @override
  String get loading => 'Wird geladen…';

  @override
  String get errorTitle => 'Etwas ist schiefgelaufen';

  @override
  String get errorBody =>
      'Bitte überprüfe deine Internetverbindung und versuche es erneut.';

  @override
  String get tripsServerUnavailable =>
      'Der Fahrdienst antwortet nicht. Bitte versuche es erneut.';

  @override
  String get tripsApiError =>
      'Der Fahrdienst hat einen Fehler zurückgegeben. Bitte versuche es erneut.';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get homeGreeting => 'Wohin möchtest du heute fahren?';

  @override
  String get navigationHome => 'Start';

  @override
  String get navigationMap => 'Karte';

  @override
  String get navigationPlanTrip => 'Fahrt planen';

  @override
  String get navigationProfile => 'Profil';

  @override
  String get moreTitle => 'Mehr';

  @override
  String get mapTilesOfflineCache =>
      'Offline: Gespeicherte Kartenkacheln werden angezeigt, wenn sie verfügbar sind.';

  @override
  String get mapAutoCacheDescription =>
      'Die Karte wird beim Durchsuchen automatisch gespeichert und funktioniert offline in Bereichen, die du bereits angesehen hast.';

  @override
  String get mapAutoCacheEnabled =>
      'Automatisches Kartenspeichern ist aktiviert.';

  @override
  String get mapAutoCacheUnavailable =>
      'Automatisches offline Kartenspeichern ist auf dieser Plattform nicht verfügbar.';

  @override
  String get mapClearSaved => 'Gespeicherte Karte löschen';

  @override
  String get mapCacheCleared => 'Gespeicherte Kartenkacheln gelöscht.';

  @override
  String get mapCacheClearFailed =>
      'Die gespeicherten Kartenkacheln konnten nicht gelöscht werden.';

  @override
  String get mapDownloadArea => 'Kartenbereich herunterladen';

  @override
  String get mapDownloadMinya =>
      'Minya-Karte für die Offline-Nutzung herunterladen';

  @override
  String get mapOfflineMapStatusTitle => 'Offline-Kartenstatus';

  @override
  String mapOfflineMapStatus(int tiles, String megabytes) {
    return 'Offline-Karte: $tiles gespeicherte Kacheln · $megabytes MB';
  }

  @override
  String mapDownloadEstimate(int tiles, String megabytes) {
    return 'Geschätzt: $tiles Kacheln, etwa $megabytes MB (20 KB pro Kachel).';
  }

  @override
  String mapDownloadProgress(int percent, int tiles) {
    return '$percent% · $tiles Kacheln versucht';
  }

  @override
  String get mapDownloadCancel => 'Abbrechen';

  @override
  String get mapDownloadProviderUnavailable =>
      'Downloads sind nicht verfügbar. Konfiguriere einen Kartenanbieter, der Speicherung und Downloads erlaubt; öffentliche OSM-Kacheln können nicht massenhaft heruntergeladen werden.';

  @override
  String get mapDownloadFailed =>
      'Der Kartendownload ist fehlgeschlagen. Überprüfe deine Verbindung und versuche es erneut.';

  @override
  String get mapDownloadCompleted =>
      'Der Kartenbereich ist für die Offline-Nutzung bereit.';

  @override
  String get whereTo => 'Fahrt planen';

  @override
  String get settings => 'Einstellungen';

  @override
  String get fromLabel => 'Von';

  @override
  String get toLabel => 'Nach';

  @override
  String get leaveAt => 'Wann möchtest du losfahren?';

  @override
  String get leaveNow => 'Jetzt losfahren';

  @override
  String get chooseTime => 'Zeit auswählen';

  @override
  String get chooseStation => 'Ort auswählen';

  @override
  String get chooseBothPlaces => 'Bitte wähle deinen Start- und Zielort aus.';

  @override
  String get searchTrips => 'Verbindungen suchen';

  @override
  String get swapPlaces => 'Orte tauschen';

  @override
  String get resultsTitle => 'Deine Verbindungen';

  @override
  String get fastestTag => 'Schnellste';

  @override
  String get noTrips =>
      'Keine Verbindungen gefunden. Versuche eine andere Uhrzeit.';

  @override
  String get minUnit => 'Min.';

  @override
  String durationShort(int minutes) {
    return '$minutes Min.';
  }

  @override
  String waitMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Du wartest $minutes Minuten',
      one: 'Du wartest 1 Minute',
    );
    return '$_temp0';
  }

  @override
  String transfersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Umstiege',
      one: '1 Umstieg',
      zero: 'Keine Umstiege',
    );
    return '$_temp0';
  }

  @override
  String departsAt(String time) {
    return 'Abfahrt um $time';
  }

  @override
  String arriveAt(String time) {
    return 'Ankunft um $time';
  }

  @override
  String get statusLive => 'Live';

  @override
  String get statusScheduled => 'Nach Fahrplan';

  @override
  String get sourceLive => 'Live';

  @override
  String get sourcePredicted => 'geschätzt';

  @override
  String get crowdLow => 'Viele Plätze';

  @override
  String get crowdMedium => 'Einige Stehplätze';

  @override
  String get crowdHigh => 'Sehr voll';

  @override
  String get tripTitle => 'Deine Fahrt';

  @override
  String stepNumber(int n) {
    return 'Schritt $n';
  }

  @override
  String get modeMetro => 'Metro';

  @override
  String get modeBus => 'Bus';

  @override
  String get modeMicrobus => 'Sammeltaxi';

  @override
  String get modeWalk => 'Zu Fuß';

  @override
  String legInstruction(
    String mode,
    String line,
    String origin,
    String destination,
  ) {
    return 'Nimm die $mode $line von $origin nach $destination';
  }

  @override
  String walkInstruction(String destination) {
    return 'Zu $destination laufen';
  }

  @override
  String get rateTitle => 'Wie war die Fahrt?';

  @override
  String get rateThanks => 'Danke! Das hilft anderen Fahrgästen.';

  @override
  String get appearance => 'Darstellung';

  @override
  String get themeSystem => 'Automatisch';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get language => 'Sprache';

  @override
  String get languageSystem => 'Sprache des Geräts';

  @override
  String get largeText => 'Großer Text';

  @override
  String get largeTextHint => 'Vergrößert den Text überall';

  @override
  String get adminTitle => 'TransitSync-Verwaltung';

  @override
  String get signIn => 'Anmelden';

  @override
  String get signOut => 'Abmelden';

  @override
  String get email => 'E-Mail';

  @override
  String get password => 'Passwort';

  @override
  String get fieldRequired => 'Dieses Feld ist erforderlich';

  @override
  String get demoLoginNote =>
      'Die Administratoranmeldung ist nicht verfügbar, weil die Authentifizierung nicht verbunden ist.';

  @override
  String get navOverview => 'Übersicht';

  @override
  String get navDemand => 'Nachfrage';

  @override
  String get navLines => 'Linien';

  @override
  String get navFleet => 'Fuhrpark';

  @override
  String get navPerformance => 'Ergebnisse';

  @override
  String get kpiPassengers => 'Fahrgäste heute';

  @override
  String get kpiAvgWait => 'Durchschnittliche Wartezeit';

  @override
  String get kpiBusyLines => 'Ausgelastete Linien';

  @override
  String get kpiFleetUse => 'Fuhrparknutzung';

  @override
  String get busiestLines => 'Aktuell meistbefahrene Linien';

  @override
  String get demandTitle => 'Erwartete Fahrgastzahl nach Stunde';

  @override
  String get legendPredicted => 'Prognose';

  @override
  String get legendActual => 'Heute bisher';

  @override
  String peakHourLabel(String time) {
    return 'Ausgelastetste Stunde: $time';
  }

  @override
  String loadPercent(int percent) {
    return '$percent% ausgelastet';
  }

  @override
  String vehiclesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fahrzeuge',
      one: '1 Fahrzeug',
    );
    return '$_temp0';
  }

  @override
  String get healthNormal => 'Normaler Betrieb';

  @override
  String get healthDelayed => 'Verspätungen';

  @override
  String get fleetTitle => 'Fahrzeuge pro Linie';

  @override
  String get fleetNow => 'Jetzt';

  @override
  String get fleetSuggested => 'TransitSync empfiehlt';

  @override
  String fleetSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fahrzeuge',
      one: '1 Fahrzeug',
    );
    return 'TransitSync empfiehlt, $_temp0 zwischen Linien zu verlegen.';
  }

  @override
  String get perfTitle => 'TransitSync im Vergleich zum bisherigen Verfahren';

  @override
  String get perfTraditional => 'Traditionell';

  @override
  String get perfTransitSync => 'TransitSync';

  @override
  String get metricAvgWait => 'Durchschnittliche Wartezeit (Min.)';

  @override
  String get metricUtilization => 'Fahrzeugauslastung (%)';

  @override
  String get metricCrowded => 'Überfüllte Linienstunden';

  @override
  String improvedBy(int percent) {
    return '$percent% besser';
  }

  @override
  String get modeTrain => 'Zug';

  @override
  String get chooseGovernorate => 'Gouvernement auswählen';

  @override
  String get searchHint => 'Suchen';

  @override
  String get stationSearchHint => 'Haltestelle suchen';

  @override
  String get chooseCityHint => 'Stadt auswählen';

  @override
  String placesIn(String governorate) {
    return 'Orte in $governorate';
  }

  @override
  String get noDataForGovernorate =>
      'Für dieses Gouvernement liegen noch keine ÖPNV-Daten vor.';

  @override
  String get noData => 'Keine Daten';

  @override
  String get exploreMap => 'Karte erkunden';

  @override
  String get mapTitle => 'ÖPNV-Karte';

  @override
  String get mapRegion => 'Stadt';

  @override
  String get mapModes => 'Verkehrsmittel';

  @override
  String mapStationCount(int count) {
    return '$count Haltestellen';
  }

  @override
  String get mapLimitedCoverage => 'Eingeschränkte Daten';

  @override
  String mapLineCount(int count) {
    return '$count erfasste Linien';
  }

  @override
  String get mapNoStations =>
      'In dieser Region sind keine Haltestellen dieser Verkehrsmittel verfügbar.';

  @override
  String get stationEnglishOnly => 'Nur englischer Name';

  @override
  String get stationWithoutName => 'Unbenannte Haltestelle';

  @override
  String get mapNoLineRoutes =>
      'Für diese Stadt sind keine Linienrouten verfügbar.';

  @override
  String get mapTilesError =>
      'Kartenkacheln konnten nicht geladen werden; Haltestellen und Linien sind weiterhin sichtbar.';

  @override
  String get mapMeetingPointFirstPrompt =>
      'Wähle den ersten Punkt auf der Karte.';

  @override
  String get mapMeetingPointSecondPrompt =>
      'Wähle den zweiten Punkt auf der Karte.';

  @override
  String get mapMeetingPointError =>
      'Es wurde keine Treffpunkt-Haltestelle gefunden.';

  @override
  String mapMeetingPointDistanceFirst(String distance) {
    return 'Entfernung vom ersten Punkt: $distance';
  }

  @override
  String mapMeetingPointDistanceSecond(String distance) {
    return 'Entfernung vom zweiten Punkt: $distance';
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
  String get mapStartTrip => 'Fahrt starten';

  @override
  String get mapMeetingPointButton => 'Treffen an einer Haltestelle';

  @override
  String get mapOfflineNotice => 'Offline-Modus - Haltestellen sind verfügbar.';

  @override
  String get mapOfflineRoadNotice =>
      'Offline-Modus - Haltestellen sind verfügbar; Straßenkarten möglicherweise nicht.';

  @override
  String get mapReload => 'Karte neu laden';

  @override
  String get mapUnavailable => 'Karten sind auf diesem Gerät nicht verfügbar.';

  @override
  String get mapLoadFailure =>
      'Die Karte konnte nicht geladen werden. Prüfe die Verbindung und versuche es erneut.';

  @override
  String get mapPickerSearchHint => 'Ort oder Haltestelle suchen...';

  @override
  String get mapPickerSearchFailure => 'Die Adresssuche ist fehlgeschlagen.';

  @override
  String get mapPickerResolvingAddress => 'Adresse wird ermittelt...';

  @override
  String get mapPickerConfirm => 'Ort bestätigen';

  @override
  String get editPlace => 'Ort bearbeiten';

  @override
  String get placeNameExample => 'z. B. Fitnessstudio, Oma, Unterricht';

  @override
  String get placeOnMap => 'Ort auf der Karte';

  @override
  String get placeChooseOnMap => 'Tippe, um einen Ort auszuwählen';

  @override
  String get placeNameRequired => 'Gib einen Ortsnamen ein.';

  @override
  String placeNameLength(int min, int max) {
    return 'Ortsnamen müssen zwischen $min und $max Zeichen lang sein.';
  }

  @override
  String get placeSelectOnMap => 'Wähle zuerst den Ort auf der Karte.';

  @override
  String get placeOutsideEgypt => 'Wähle einen Ort in Ägypten.';

  @override
  String get placeNotFound => 'Ort nicht gefunden.';

  @override
  String placeSaved(String name) {
    return '$name wurde gespeichert.';
  }

  @override
  String get placeDeleteTitle => 'Ort löschen?';

  @override
  String placeDeleteConfirmation(String name) {
    return 'Möchtest du $name wirklich löschen?';
  }

  @override
  String get placesFixedTitle => 'Feste Orte';

  @override
  String get emptyCustomPlacesTitle => 'Noch keine eigenen Orte';

  @override
  String get emptyCustomPlacesHint =>
      'Füge dein Fitnessstudio, den Unterricht oder einen anderen Ort hinzu.';

  @override
  String savedPlacesLimit(int count) {
    return 'Du kannst höchstens $count eigene Orte speichern.';
  }

  @override
  String get nearbyLocationRequired =>
      'Aktiviere den Standort, um nahe Haltestellen zu finden.';

  @override
  String get nearbyDistanceUnavailable =>
      'Die Entfernung ist erst mit aktiviertem Standort verfügbar.';

  @override
  String preferencesLoadError(String error) {
    return 'Einstellungen konnten nicht geladen werden: $error';
  }

  @override
  String get mapOsmAttribution =>
      'Von der Community beigesteuerte OpenStreetMap-Daten · © OpenStreetMap-Mitwirkende; nicht offiziell';

  @override
  String get mapSourceOfficial => 'Offizielle Quelle';

  @override
  String get mapSourceOpenData => 'Offene Daten';

  @override
  String get mapSourceOsm => 'OpenStreetMap · Community';

  @override
  String get mapSourceGoogleMaps => 'Google Maps';

  @override
  String get noSchedulesAvailable =>
      'Es sind noch keine überprüften Fahrplandaten verfügbar, daher können keine Fahrt-Ergebnisse angezeigt werden.';

  @override
  String get modeTram => 'Straßenbahn';

  @override
  String get modeFerry => 'Fähre';

  @override
  String get onboardingTitle => 'TransitSync einrichten';

  @override
  String get onboardingIntro =>
      'Wähle die Optionen, die deine Fahrten erleichtern. Du kannst sie später in den Einstellungen ändern.';

  @override
  String get onboardingLanguageTitle => 'Sprache auswählen';

  @override
  String get onboardingTextSizeTitle => 'Textgröße auswählen';

  @override
  String get textSizeHint => 'Sieh dir die Auswahl live an.';

  @override
  String get textPreview =>
      'Eine übersichtlichere Fahrt beginnt mit den richtigen Einstellungen.';

  @override
  String get textSizeSmall => 'Klein';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Groß';

  @override
  String get textSizeVeryLarge => 'Sehr groß';

  @override
  String get onboardingThemeTitle => 'Darstellung auswählen';

  @override
  String get themePreviewHint =>
      'Sieh dir den App-Stil an und folge deinem Gerät, wenn gewünscht.';

  @override
  String get onboardingWalkingTitle => 'Wie gehst du gern?';

  @override
  String get walkingTimeHint =>
      'Diese Auswahl schätzt die Gehzeit zur Haltestelle; die Entfernung ist ungefähr.';

  @override
  String get walkingSpeedTitle => 'Gehgeschwindigkeit';

  @override
  String get paceSlow => 'Entspannt';

  @override
  String get paceNormal => 'Durchschnittlich';

  @override
  String get paceFast => 'Zügig';

  @override
  String get maxWalkingDistanceTitle => 'Maximale Gehstrecke zur Haltestelle';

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
  String get onboardingPlacesTitle => 'Wichtige Orte speichern';

  @override
  String get onboardingPlacesHint =>
      'Optional: Wähle Zuhause oder Arbeit aus der vorhandenen Haltestellenliste.';

  @override
  String get homePlace => 'Zuhause';

  @override
  String get workPlace => 'Arbeit';

  @override
  String get onboardingLocationTitle => 'Standort verwenden';

  @override
  String get locationRationale =>
      'Der Standort hilft, nahegelegene Haltestellen zu finden und den Gehfortschritt zu aktualisieren. Er bleibt auf diesem Gerät.';

  @override
  String get requestLocation => 'Standort erlauben';

  @override
  String get locationGranted => 'Standortberechtigung ist eingerichtet.';

  @override
  String get locationDenied =>
      'Der Standort ist nicht verfügbar oder die Berechtigung wurde verweigert. Du kannst eine Haltestelle manuell auswählen.';

  @override
  String get chooseManually => 'Ich wähle manuell';

  @override
  String get onboardingNext => 'Weiter';

  @override
  String get onboardingSkip => 'Überspringen';

  @override
  String get onboardingFinish => 'Fertig';

  @override
  String get settingsFontSize => 'Textgröße';

  @override
  String get settingsWalking => 'Gehpräferenzen';

  @override
  String get resetOnboarding => 'Einrichtung erneut starten';

  @override
  String get debugResetOnboardingShowLogs =>
      'Einrichtung zurücksetzen + Protokolle anzeigen';

  @override
  String get offlineBannerText =>
      'Du bist offline. Gespeicherte ÖPNV-Daten werden verwendet.';

  @override
  String offlineBannerUpdated(String time) {
    return 'Offline - zuletzt aktualisiert: $time';
  }

  @override
  String get offlineBannerNoUpdate =>
      'Offline - kein gespeichertes Update verfügbar';

  @override
  String get connectionStatusUnavailable =>
      'Netzwerkstatus ist nicht verfügbar.';

  @override
  String get savedItemsTitle => 'Gespeichert';

  @override
  String get savedItemUnavailable => 'Im aktuellen Datensatz nicht verfügbar';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get savedPlacesTitle => 'Gespeicherte Orte';

  @override
  String get savedRoutesTitle => 'Gespeicherte Routen';

  @override
  String get recentTripsTitle => 'Letzte Fahrten';

  @override
  String get favoritesTitle => 'Lieblingshaltestellen und -linien';

  @override
  String get addPlace => 'Ort hinzufügen';

  @override
  String get placeName => 'Ortsname';

  @override
  String get emptySavedPlaces => 'Noch keine Orte gespeichert.';

  @override
  String get emptySavedRoutes => 'Noch keine Routen gespeichert.';

  @override
  String get emptyRecentTrips =>
      'Deine letzten Suchanfragen werden hier angezeigt.';

  @override
  String get emptyFavorites => 'Noch keine Lieblingshaltestellen oder -linien.';

  @override
  String get saveRoute => 'Route speichern';

  @override
  String get routeSaved => 'Route für die Offline-Nutzung gespeichert.';

  @override
  String get clearRecentTrips => 'Letzte Fahrten löschen';

  @override
  String get deleteItem => 'Löschen';

  @override
  String get savePlace => 'Ort speichern';

  @override
  String get nearestStationButton => 'Nächste Haltestelle';

  @override
  String get nearestStationsTitle => 'Haltestellen in meiner Nähe';

  @override
  String get modeAll => 'Alle';

  @override
  String get locationServicesDisabled =>
      'Aktiviere die Standortdienste oder wähle einen Punkt auf der Karte.';

  @override
  String get locationPositionUnavailable =>
      'Dein Standort konnte nicht ermittelt werden. Wähle einen Punkt auf der Karte.';

  @override
  String get manualLocationTitle => 'Ort auf der Karte auswählen';

  @override
  String get manualLocationHint =>
      'Tippe auf die Karte, um deinen Startpunkt festzulegen.';

  @override
  String get noNearbyStations =>
      'Keine Haltestellen entsprechen diesem Verkehrsmittelfilter.';

  @override
  String distanceEstimate(int meters) {
    return 'Etwa $meters m Luftlinie';
  }

  @override
  String walkingDuration(int minutes) {
    return 'Etwa $minutes Min. zu Fuß';
  }

  @override
  String get outsideWalkingRange => 'Außerhalb deiner bevorzugten Gehstrecke';

  @override
  String arrivalNotification(String station) {
    return 'Du hast $station erreicht.';
  }

  @override
  String get startWalking => 'Zur Haltestelle laufen';

  @override
  String get stopWalking => 'Gehmodus beenden';

  @override
  String get startTripFromStation => 'Von hier eine Fahrt beginnen';

  @override
  String get showStationOnMap => 'Auf der Karte anzeigen';

  @override
  String get stationRegionUnavailable =>
      'Die Gebietsinformation der Haltestelle ist nicht verfügbar; wähle den Start manuell.';

  @override
  String get mapTilesUnavailable =>
      'Kartenkacheln sind offline nicht verfügbar. Haltestellen und Routen bleiben sichtbar.';

  @override
  String get aiModelComparisonTitle => 'Modellvergleich nach WAPE';

  @override
  String get aiDashboardTitle => 'KI-Auswertungen';

  @override
  String get aiArrivalReportButton => 'Der Zug ist angekommen';

  @override
  String get aiChatWelcome =>
      'Frag kurz, zum Beispiel: „Maghagha nach Matay“ oder „nächste Haltestelle in meiner Nähe“.';

  @override
  String get aiChatNeedRoute =>
      'Wo startest du und wohin möchtest du? Gib Start und Ziel ein.';

  @override
  String aiChatSinglePlaceDestination(String place) {
    return 'Ich nehme $place als Ziel. Wo startest du?';
  }

  @override
  String aiChatCurrentPlaceNeedsDestination(String place) {
    return 'Alles klar, dein Startpunkt ist $place. Wohin möchtest du?';
  }

  @override
  String aiChatNeedDestination(String place) {
    return 'Alles klar, dein Startpunkt ist $place. Gib dein Ziel ein.';
  }

  @override
  String aiChatRouteEndpoints(String origin, String destination) {
    return 'Start: $origin · Ziel: $destination';
  }

  @override
  String get aiChatRouteDetailsUnavailable =>
      'Verifizierte Angaben zu Linien und Umstiegen sind für diese Strecke nicht verfügbar.';

  @override
  String get aiChatClarifyFareOrTime =>
      'Meinst du den Fahrpreis oder die Ankunftszeit?';

  @override
  String get aiChatNearestLocationRequired =>
      'Aktiviere den Standortzugriff, damit die App die tatsächlich nächste Haltestelle anhand deines Standorts finden kann.';

  @override
  String aiChatNearestStation(String station, String distance) {
    return 'Nächste Haltestelle laut App-Daten: $station, etwa $distance m Luftlinie entfernt.';
  }

  @override
  String get aiChatNearestUnavailable =>
      'Es gibt derzeit nicht genügend Haltestellendaten, um die nächste Haltestelle zu bestimmen.';

  @override
  String get aiChatLineStatusUnavailable =>
      'Es gibt keine verifizierten Live-Daten zum Linienstatus. Daher kann ich den Betrieb nicht bestätigen oder ohne zuverlässige Daten eine Alternative empfehlen.';

  @override
  String get aiArrivalReportSuccess =>
      'Danke, deine tatsächliche Ankunft wurde gemeldet.';

  @override
  String get aiArrivalReportFailure =>
      'Meldung nicht gesendet. Verbindung prüfen und erneut versuchen.';

  @override
  String get aiDelayReportButton => 'Verspätung melden';

  @override
  String get aiDelayReportTitle => 'Zugverspätung melden';

  @override
  String get aiDelayMinutesLabel => 'Verspätung in Minuten';

  @override
  String get aiDelayReportSuccess =>
      'Danke, deine Verspätungsmeldung wurde gesendet.';

  @override
  String get aiReportSubmit => 'Meldung senden';

  @override
  String aiBestModel(String model) {
    return 'Niedrigster WAPE für diesen Zeitraum: $model';
  }

  @override
  String get aiTestPeriod => 'Test';

  @override
  String get aiValidationPeriod => 'Validierung';

  @override
  String get aiForecastCapacityTitle =>
      'Prognostizierte Nachfrage und Kapazität';

  @override
  String get aiForecastUnavailable =>
      'Es wurde keine stündliche Prognose- oder Kapazitätsdatei bereitgestellt.';

  @override
  String aiForecastRunId(String runId) {
    return 'Prognoselauf: $runId';
  }

  @override
  String aiForecastModelVersion(String model, String version) {
    return 'Modell: $model · $version';
  }

  @override
  String aiForecastGeneratedAt(String date) {
    return 'Erstellt: $date';
  }

  @override
  String aiForecastWape(String value) {
    return 'WAPE: $value';
  }

  @override
  String get aiForecastPredictionsTitle => 'Prognosen';

  @override
  String aiForecastLine(String lineId) {
    return 'Linie: $lineId';
  }

  @override
  String aiForecastTargetStart(String date) {
    return 'Zielzeit: $date';
  }

  @override
  String aiForecastHorizonHours(String hours) {
    return 'Horizont: $hours Stunden';
  }

  @override
  String aiForecastPredictedPassengers(String count) {
    return 'Prognostizierte Fahrgäste: $count';
  }

  @override
  String aiForecastCongestion(String level) {
    return 'Relative Auslastung: $level';
  }

  @override
  String aiForecastConfidence(String value) {
    return 'Konfidenz: $value';
  }

  @override
  String get aiForecastRealBadge => 'Echte Daten';

  @override
  String get aiForecastDisclaimer =>
      'Auslastungsstufen sind relative Schätzungen, keine Messungen der tatsächlichen Belegung.';

  @override
  String get aiForecastCongestionLow => 'Niedrig';

  @override
  String get aiForecastCongestionMedium => 'Mittel';

  @override
  String get aiForecastCongestionHigh => 'Hoch';

  @override
  String get aiHeatmapTitle => 'Stündliche Nachfrage-Heatmap';

  @override
  String get aiHourlyUnavailable =>
      'Stündliche Prognosedaten auf Linienebene sind noch nicht verfügbar.';

  @override
  String get aiRouteFilter => 'Linie';

  @override
  String get aiPeriodFilter => 'Auswertungszeitraum';

  @override
  String aiTrainPeriod(String start, String end) {
    return 'Trainingszeitraum: $start – $end';
  }

  @override
  String aiPeakHour(String hour, String passengers) {
    return '$hour · $passengers Fahrgäste';
  }

  @override
  String aiAveragePerHour(String value) {
    return 'Durchschnitt pro Stunde: $value';
  }

  @override
  String aiMaxHour(String value) {
    return 'Maximum in einer Stunde: $value';
  }

  @override
  String get comparisonTitle => 'Traditionell versus TransitSync';

  @override
  String get transparencyTitle => 'Datentransparenz';

  @override
  String get sourceBreakdownTitle => 'Verkehrsdaten nach Quelle';

  @override
  String sourceCountPercent(String count, String percent) {
    return '$count Datensätze · $percent%';
  }

  @override
  String get sourceBreakdownNote =>
      'Die Prozentsätze beziehen sich auf das Quellenfeld bei Haltestellen-, Linien- und Routendatensätzen; sie stellen keine Fahrgastdaten dar.';

  @override
  String get sourceLicenseTitle => 'Quellen und Lizenzen';

  @override
  String get sourceAttribution => 'Quellenangabe';

  @override
  String get shareTrip => 'Fahrt teilen';

  @override
  String shareOrigin(String place) {
    return 'Von: $place';
  }

  @override
  String shareDestination(String place) {
    return 'Nach: $place';
  }

  @override
  String shareModes(String modes) {
    return 'Verkehrsmittel: $modes';
  }

  @override
  String shareDuration(int minutes) {
    return 'Dauer: $minutes Min.';
  }

  @override
  String shareImportCode(String code) {
    return 'Importcode: $code';
  }

  @override
  String get importRoute => 'Routen-Code importieren';

  @override
  String get routeCodeHint => 'Einen TransitSync-Routencode einfügen.';

  @override
  String get invalidRouteCode =>
      'Dieser Routencode ist ungültig oder wird nicht unterstützt.';

  @override
  String get routeImported =>
      'Route importiert und für die Offline-Nutzung gespeichert.';

  @override
  String get routeAlreadySaved => 'Diese Route ist bereits gespeichert.';

  @override
  String get pasteRouteCode => 'Aus Zwischenablage einfügen';

  @override
  String get pitchTitle => 'TransitSync auf einen Blick';

  @override
  String get pitchProblemTitle => 'Das Problem';

  @override
  String get pitchProblemBody =>
      'Verkehrsdaten sind verteilt, und der aktuelle Datensatz enthält keine vollständigen Fahrpläne.';

  @override
  String get pitchSolutionTitle => 'Die Lösung';

  @override
  String pitchBaseline(String model, String wape) {
    return 'Stärkste Vergleichsbasis: $model · WAPE $wape%';
  }

  @override
  String pitchBestModel(String model, String wape) {
    return 'Bestbewertetes Modell: $model · WAPE $wape%';
  }

  @override
  String pitchRelativeImprovement(String percent) {
    return 'Relative WAPE-Senkung gegenüber der stärksten Vergleichsbasis: $percent%';
  }

  @override
  String get pitchNoComparison =>
      'In den Ergebnisdateien sind keine vergleichbaren Testzeilen verfügbar.';

  @override
  String get pitchViewAi => 'KI-Auswertungen anzeigen';

  @override
  String get navPitch => 'Vorstellung';

  @override
  String get sourceUnknown => 'Quelle nicht verfügbar';

  @override
  String get navMore => 'Mehr';

  @override
  String get carbonTitle => 'Umweltwirkung';

  @override
  String get carbonStraightLineEstimate => 'Ungefähre Luftlinienrechnung';

  @override
  String get carbonEstimateDisclaimer =>
      'Die angezeigte Einsparung basiert auf den nach der Fahrt eingegebenen Ist-Werten.';

  @override
  String get carbonUnavailable =>
      'Gib die tatsächlichen Fahrtdaten ein, um die Wirkung zu berechnen.';

  @override
  String carbonSavings(String amount) {
    return 'Schätzung: Mit dem Zug statt dem Auto sind es ungefähr $amount kg weniger CO2';
  }

  @override
  String carbonAdded(String amount) {
    return 'Geschätzte zusätzliche Emissionen gegenüber einem privaten Pkw: $amount kg CO₂e';
  }

  @override
  String carbonTreeEquivalent(String count) {
    return 'Etwa $count Stadtbaum-Jahre CO₂-Aufnahme';
  }

  @override
  String get carbonRecordTitle => 'Abgeschlossene Fahrt erfassen';

  @override
  String get carbonRecordConfirmation =>
      'Gib die tatsächliche Strecke und Dauer, den Ticketpreis und den Auto- oder Taxipreis für dieselbe Strecke ein.';

  @override
  String get carbonRecordTrip => 'Ich habe diese Fahrt gemacht';

  @override
  String get carbonActualValuesHint =>
      'Gib nach der Fahrt die tatsächlichen Werte ein. Fehlende Werte werden nicht geschätzt.';

  @override
  String get carbonActualDistance => 'Tatsächlich gefahrene Strecke (km)';

  @override
  String get carbonActualDuration => 'Tatsächliche Fahrtdauer (Minuten)';

  @override
  String get carbonTicketFare => 'Bezahlter Fahrpreis (EGP)';

  @override
  String get carbonAlternativeFareInput =>
      'Auto-/Taxipreis für dieselbe Strecke (EGP)';

  @override
  String get carbonSaveCompletedTrip => 'Fahrtwirkung speichern';

  @override
  String carbonMoneySaved(String amount) {
    return 'Ersparnis gegenüber Auto/Taxi: $amount EGP';
  }

  @override
  String carbonMoneyExtra(String amount) {
    return '$amount EGP mehr als mit Auto oder Taxi bezahlt';
  }

  @override
  String carbonCo2Saved(String amount) {
    return 'CO2 eingespart: $amount kg';
  }

  @override
  String get carbonCo2Unavailable =>
      'Für dieses Verkehrsmittel ist kein verifizierter Emissionsfaktor verfügbar.';

  @override
  String carbonTripDuration(String minutes) {
    return 'Fahrtdauer: $minutes Minuten';
  }

  @override
  String carbonTicketPaid(String amount) {
    return 'Bezahltes Ticket: $amount EGP';
  }

  @override
  String carbonAlternativeFare(String amount) {
    return 'Vergleich Auto oder Taxi: $amount EGP';
  }

  @override
  String get carbonPositiveValueRequired =>
      'Gib eine Zahl größer als null ein.';

  @override
  String get carbonFareValueRequired =>
      'Gib einen gültigen Fahrpreis ab null ein.';

  @override
  String get carbonDurationValueRequired => 'Gib eine ganze Minutenzahl ein.';

  @override
  String get carbonRecordSuccess =>
      'Fahrt zur lokalen Umweltwirkung hinzugefügt.';

  @override
  String get carbonAlreadyRecorded => 'Diese Fahrt wurde bereits erfasst.';

  @override
  String get carbonRecordFailure =>
      'Die Fahrt konnte nicht lokal gespeichert werden. Prüfe den Gerätespeicher und versuche es erneut.';

  @override
  String get carbonLedgerError =>
      'Deine lokalen Umweltdaten konnten nicht gelesen werden.';

  @override
  String get carbonHowCalculated => 'Berechnungsmethode';

  @override
  String get carbonFormula =>
      'Ersparnis = Auto-/Taxipreis − Ticketpreis. CO2-Einsparung = tatsächliche Strecke × (Auto-Emissionsfaktor − ÖPNV-Faktor).';

  @override
  String get carbonFactorsSource =>
      'CO2-Schätzung nach UK DESNZ / DEFRA 2024 pro Personenkilometer.';

  @override
  String get carbonImpactTitle => 'Meine Umweltwirkung';

  @override
  String get myImpactTitle => 'Meine Wirkung';

  @override
  String get communityImpactTitle => 'Unsere Wirkung';

  @override
  String get myImpactCo2Saved => 'CO2 eingespart';

  @override
  String myImpactCo2Amount(String amount) {
    return '$amount kg CO2';
  }

  @override
  String carbonJourneyCount(String count) {
    return '$count gespeicherte Fahrten';
  }

  @override
  String carbonDistanceTotal(String amount) {
    return 'Gesamtstrecke: $amount km';
  }

  @override
  String carbonShareText(String amount) {
    return 'Ich habe mit TransitSync $amount kg CO2 eingespart';
  }

  @override
  String get carbonShareAction => 'Auswirkung teilen';

  @override
  String myImpactShareText(String savedEgp, String tripCount, String co2Saved) {
    return 'Ich habe $savedEgp EGP gespart, $tripCount Fahrten gemacht und mit TransitSync $co2Saved kg CO2 eingespart';
  }

  @override
  String carbonTotal(String amount) {
    return 'Erfasste geschätzte Nettowirkung: $amount kg CO₂e';
  }

  @override
  String get carbonImpactEmpty => 'Es wurden noch keine Fahrten erfasst.';

  @override
  String get cityCarbonTitle => 'Kommunale Umweltwirkung';

  @override
  String get backendPendingNotice =>
      'Diese Funktion ist im Backend noch nicht implementiert; das Backend-Team wird sie voraussichtlich bald hinzufügen.';

  @override
  String nearestStationOutOfRange(String distance) {
    return 'Die nächste ÖPNV-Haltestelle ist $distance km entfernt und liegt außerhalb des Abdeckungsbereichs von 10 km. Die Haltestellendaten sind möglicherweise unvollständig.';
  }

  @override
  String get chooseStationManually => 'Haltestelle manuell auswählen';

  @override
  String get helpAddYourStation => 'Hilf uns, deine Haltestelle hinzuzufügen';

  @override
  String get helpAddStationOpenFailed =>
      'OpenStreetMap konnte nicht geöffnet werden. Bitte versuche es später erneut.';

  @override
  String get fakeCallMenuTitle => 'Fake-Anruf';

  @override
  String get fakeCallMenuSubtitle => 'Tippen, um einen Fake-Anruf zu starten';

  @override
  String get fakeCallEmergencyButton => 'Fake-Notruf';

  @override
  String get safetyTitle => 'Sicherheit';

  @override
  String get fakeCallButton => 'Anruf planen';

  @override
  String get fakeCallSetupTitle => 'Geplanten Anruf einrichten';

  @override
  String get fakeCallSetupHint =>
      'Wähle eine Anruferbezeichnung und Verzögerung. Die Einstellungen bleiben auf diesem Gerät.';

  @override
  String get fakeCallCallerName => 'Name des Anrufers';

  @override
  String get fakeCallDelay => 'Verzögerung in Sekunden';

  @override
  String get fakeCallDelayRangeHint =>
      'Wähle einen Wert von 1 bis 3600 Sekunden.';

  @override
  String get fakeCallStart => 'Countdown starten';

  @override
  String fakeCallCountdown(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds Sekunden',
      one: '1 Sekunde',
    );
    return 'Anruf beginnt in $_temp0.';
  }

  @override
  String get fakeCallIncoming => 'Eingehender Anruf';

  @override
  String get fakeCallAnswer => 'Annehmen';

  @override
  String get fakeCallDecline => 'Ablehnen';

  @override
  String get fakeCallEnd => 'Anruf beenden';

  @override
  String fakeCallDuration(String time) {
    return 'Anrufdauer: $time';
  }

  @override
  String get fakeCallBackgroundNotice =>
      'Der Timer für den geplanten Anruf endete, während die App im Hintergrund lief. Es wurde keine Systembenachrichtigung gesendet.';

  @override
  String get fakeCallNameRequired => 'Gib einen Anrufernamen ein.';

  @override
  String get fakeCallDefaultName => 'Eingehender Anruf';

  @override
  String get fakeCallDelayInvalid =>
      'Gib eine Verzögerung von 1 bis 3600 Sekunden ein.';

  @override
  String get fakeCallSaveError =>
      'Deine Anrufeinstellungen konnten nicht auf diesem Gerät gespeichert werden.';

  @override
  String get meetingPointTitle => 'Treffpunkt';

  @override
  String get meetingPointIntro =>
      'Lege beide Startorte und die Abfahrtszeit fest. Die Schätzungen sind ungefähr und basieren nur auf der Luftlinie zu Fuß.';

  @override
  String get meetingPointFirst => 'Erster Standort';

  @override
  String get meetingPointSecond => 'Zweiter Standort';

  @override
  String get meetingPointLocationNotSet => 'Kein Standort ausgewählt.';

  @override
  String get meetingPointMyLocation => 'Meinen aktuellen Standort verwenden';

  @override
  String get meetingPointSelectMap => 'Auf der Karte auswählen';

  @override
  String get meetingPointCodeLabel => 'Teilbarer Standortcode';

  @override
  String get meetingPointCodeHint =>
      'Gib den von der anderen Person geteilten Code ein';

  @override
  String get meetingPointCodeApply => 'Code verwenden';

  @override
  String get meetingPointCodeShare => 'Ausgewählten Standortcode teilen';

  @override
  String get meetingPointCodeCopied => 'Standortcode kopiert.';

  @override
  String get meetingPointCodeInvalid =>
      'Dieser Standortcode ist ungültig. Prüfe ihn und versuche es erneut.';

  @override
  String get meetingPointMissingFirst =>
      'Wähle den ersten Standort aus, um fortzufahren.';

  @override
  String get meetingPointMissingBoth =>
      'Wähle beide Standorte aus, bevor Vorschläge berechnet werden.';

  @override
  String get meetingPointDeparture => 'Abfahrtszeit';

  @override
  String get meetingPointChooseDeparture => 'Abfahrtszeit ändern';

  @override
  String get meetingPointFind => 'Beste Treffpunkte finden';

  @override
  String get meetingPointNoStations =>
      'In der Nähe dieser Standorte sind keine Haltestellen mit überprüften Koordinaten verfügbar, daher kann kein Vorschlag berechnet werden.';

  @override
  String get meetingPointStationsUnavailable =>
      'Die Treffpunkt-Stationen konnten nicht geladen werden.';

  @override
  String get meetingPointApproximate => 'Ungefähre Gehzeit über die Luftlinie';

  @override
  String get meetingPointWalkOnly =>
      'Ankunftszeiten des ÖPNV sind in den Fahrtdaten nicht verfügbar; nur ungefähre Gehzeiten werden angezeigt.';

  @override
  String get meetingPointMapFirst => 'Erster Standort';

  @override
  String get meetingPointMapSecond => 'Zweiter Standort';

  @override
  String get meetingPointMapStation => 'Treffpunkthaltestelle';

  @override
  String meetingPointArrivalFirst(String time) {
    return 'Ankunft am ersten Standort: $time';
  }

  @override
  String meetingPointArrivalSecond(String time) {
    return 'Ankunft am zweiten Standort: $time';
  }

  @override
  String meetingPointWaiting(int minutes) {
    return 'Geschätzter Wartezeitunterschied: $minutes Min.';
  }

  @override
  String meetingPointLatest(String time) {
    return 'Späteste erwartete Ankunft: $time';
  }

  @override
  String get meetingPointShareSuggestion => 'Vorschlag über WhatsApp teilen';

  @override
  String get meetingPointCopySuggestion => 'Nachricht kopieren';

  @override
  String get meetingPointWhatsAppUnavailable =>
      'WhatsApp konnte nicht geöffnet werden. Du kannst die Nachricht manuell kopieren und teilen.';

  @override
  String get meetingPointCopySuccess => 'Nachricht kopiert.';

  @override
  String get meetingPointCopyFailure =>
      'Die Nachricht konnte nicht kopiert werden.';

  @override
  String meetingPointShareText(String station, String arrival) {
    return 'Vorgeschlagener Treffpunkt: $station\nErwartete Ankunft: $arrival\nDies ist eine ungefähre Schätzung nur für den Fußweg.';
  }

  @override
  String get safeTripMode => 'Fahrten nach geschätzter Sicherheit sortieren';

  @override
  String get safeTripModeHint =>
      'Ungefähre Bewertung anhand von Fußweg, Abfahrtszeit und Quellenangabe der Haltestelle; keine Sicherheitsgarantie.';

  @override
  String safetyScoreLabel(int score) {
    return 'Geschätzte Sicherheit: $score/100';
  }

  @override
  String get safetyConfidenceHigh => 'Hohe Zuverlässigkeit';

  @override
  String get safetyConfidenceMedium => 'Mittlere Zuverlässigkeit';

  @override
  String get safetyConfidenceLow => 'Niedrige Zuverlässigkeit';

  @override
  String get safetyDisclaimer =>
      'Dies ist eine Schätzung auf Basis verfügbarer Daten, keine Sicherheitgarantie.';

  @override
  String get safetyUnavailableDetails =>
      'Fahrzeugführerbewertungen und live Beleuchtungsdaten sind ohne überprüfte Serverdaten nicht verfügbar.';

  @override
  String get safetyFactorWalking => 'Fußweg zur nächsten Haltestelle';

  @override
  String get safetyFactorTime => 'Abfahrtszeit';

  @override
  String get safetyFactorStation => 'Datenquelle der ausgewählten Haltestelle';

  @override
  String get safetyFactorLighting => 'Beleuchtung der ausgewählten Haltestelle';

  @override
  String get safetyUnknown => 'Unbekannt';

  @override
  String safetyWalkingDistance(int meters) {
    return '$meters m';
  }

  @override
  String get safetyDaytime => 'Tagsüber';

  @override
  String get safetyNight => 'Nachts';

  @override
  String get safetyLit => 'In den Daten als beleuchtet angegeben';

  @override
  String get safetyUnlit => 'In den Daten als unbeleuchtet angegeben';

  @override
  String get safetyStationSources => 'Haltestellen-Datenquellen';

  @override
  String get feedbackTitle => 'Kürzliche Fahrt bewerten';

  @override
  String get feedbackMenuTitle => 'Feedback';

  @override
  String get feedbackOpenForm => 'Eine Fahrt bewerten';

  @override
  String get feedbackLatestTrip => 'Letzte Fahrt';

  @override
  String get feedbackAdminTitle => 'Fahrgastfeedback';

  @override
  String get feedbackIntro =>
      'Feedback wird zuerst auf diesem Gerät gespeichert und derzeit nicht an einen Server gesendet.';

  @override
  String get feedbackChooseTrip => 'Wähle eine Fahrt aus deinem Verlauf';

  @override
  String get feedbackNoRecentTrips =>
      'Es gibt keine kürzlichen Fahrten zum Bewerten.';

  @override
  String get feedbackTripUnavailable =>
      'Haltestellendaten für diese Fahrt sind nicht verfügbar.';

  @override
  String get feedbackRating => 'Bewerte die Fahrt mit ein bis fünf Sternen';

  @override
  String feedbackRatingLabel(int rating) {
    return 'Bewertung: $rating von 5';
  }

  @override
  String get feedbackDriverQuestion => 'War die Fahrerin oder der Fahrer gut?';

  @override
  String get feedbackDriverGood => 'Ja';

  @override
  String get feedbackDriverNo => 'Nein';

  @override
  String get feedbackDriverNotApplicable => 'Nicht zutreffend';

  @override
  String get feedbackIssueQuestion => 'Gab es ein Problem?';

  @override
  String get feedbackIssueCrowded => 'Überfüllung';

  @override
  String get feedbackIssueReckless => 'Rücksichtlose Fahrweise';

  @override
  String get feedbackIssueAirConditioning => 'Klimaanlage';

  @override
  String get feedbackIssueDarkStation => 'Dunkle Haltestelle';

  @override
  String get feedbackIssueNewRoute => 'Neue Route vorschlagen';

  @override
  String get feedbackAffectedStation => 'Betroffene Haltestelle';

  @override
  String get feedbackLineOptional => 'Linie (optional)';

  @override
  String get feedbackLineUnknown => 'Nicht angegeben';

  @override
  String get feedbackNote => 'Kurze Notiz (optional)';

  @override
  String get feedbackNoteHint =>
      'Füge kurze Details ohne persönliche Informationen hinzu.';

  @override
  String get feedbackSubmit => 'Feedback speichern';

  @override
  String get feedbackLocalNotice =>
      'Wenn das Senden fehlschlägt, bleibt das Feedback auf diesem Gerät und wird bei Verbindung gesendet.';

  @override
  String get feedbackSavedWaiting =>
      'Dein Feedback wurde gespeichert und wird gesendet, sobald der Dienst verfügbar ist.';

  @override
  String get feedbackSaveFailure =>
      'Feedback konnte nicht auf diesem Gerät gespeichert werden.';

  @override
  String get feedbackSubmitted => 'Dein Feedback wurde erfolgreich gesendet.';

  @override
  String get adminRatingsTitle => 'Fahrtbewertungen';

  @override
  String get adminRatingsEmpty =>
      'Es wurden noch keine Fahrtbewertungen gesendet.';

  @override
  String get feedbackUserLabel => 'Benutzer-ID';

  @override
  String get feedbackFilters => 'Feedback filtern';

  @override
  String get feedbackFilterAll => 'Alle';

  @override
  String get feedbackFilterIssue => 'Problem';

  @override
  String get feedbackFilterRegion => 'Region';

  @override
  String get feedbackFilterLine => 'Linie';

  @override
  String get feedbackNoMatches => 'Kein Feedback entspricht diesen Filtern.';

  @override
  String get feedbackNoMapCoordinates =>
      'Für diese Rückmeldung sind keine überprüften Haltestellenkoordinaten verfügbar.';

  @override
  String feedbackAlertTitle(String issue, int count) {
    return '$issue wurde in $count Meldungen wiederholt';
  }

  @override
  String feedbackAlertGroup(String region, String line) {
    return 'Region: $region · Linie: $line';
  }

  @override
  String get trustedContactsTitle => 'Vertraute Kontakte';

  @override
  String get trustedContactsLocalNotice =>
      'Namen und Nummern werden ausschließlich auf diesem Gerät gespeichert und nicht an einen Server gesendet.';

  @override
  String get trustedContactsConsentNeeded =>
      'Zum Hinzufügen eines Kontakts ist eine ausdrückliche Einwilligung erforderlich.';

  @override
  String get trustedContactsConsentGranted =>
      'Einwilligung ist aktiv; Kontaktdaten bleiben auf diesem Gerät.';

  @override
  String get trustedContactsConsentTitle =>
      'Einwilligung zur Speicherung von Kontakten';

  @override
  String get trustedContactsConsentDescription =>
      'Wenn du zustimmst, werden Namen und Nummern auf diesem Gerät für das Öffnen von WhatsApp gespeichert. Es wird keine Nachricht automatisch gesendet. Du kannst die Einwilligung widerrufen, um die gespeicherten Daten zu löschen.';

  @override
  String get trustedContactsConsentAgree => 'Ich stimme zu';

  @override
  String get trustedContactsAdd => 'Kontakt hinzufügen';

  @override
  String get trustedContactsEmpty => 'Noch keine Kontakte.';

  @override
  String get trustedContactsRevoke =>
      'Einwilligung widerrufen und Daten löschen';

  @override
  String get trustedContactsRevokeTitle => 'Einwilligung widerrufen?';

  @override
  String get trustedContactsRevokeConfirmation =>
      'Alle auf diesem Gerät gespeicherten vertrauten Kontakte werden gelöscht.';

  @override
  String get trustedContactsName => 'Name';

  @override
  String get trustedContactsPhone => 'Telefonnummer';

  @override
  String get trustedContactsNameRequired => 'Gib einen Namen ein.';

  @override
  String get trustedContactsPhoneInvalid =>
      'Gib eine internationale Telefonnummer mit 8 bis 15 Ziffern ein.';

  @override
  String get trustedContactsDuplicate =>
      'Diese Nummer ist bereits gespeichert.';

  @override
  String get trustedContactsEdit => 'Bearbeiten';

  @override
  String get trustedContactsDelete => 'Löschen';

  @override
  String get trustedContactsDeleteTitle => 'Kontakt löschen?';

  @override
  String get trustedContactsDeleteConfirmation =>
      'Der gespeicherte Name und die Nummer werden von diesem Gerät entfernt.';

  @override
  String get trustedContactsSave => 'Speichern';

  @override
  String get trustedContactsSaveError =>
      'Kontakte konnten nicht auf diesem Gerät gespeichert werden.';

  @override
  String get safeTripTitle => 'Sichere-Ankunft-Check-in';

  @override
  String get safeTripLocalLocationNotice =>
      'Der Standort wird ausschließlich auf diesem Gerät geprüft, solange dieser Bildschirm geöffnet ist.';

  @override
  String get safeTripManualSendNotice =>
      'WhatsApp öffnet eine vorbereitete Nachricht. Die Fahrerin oder der Fahrgast muss Senden drücken; es wird nichts automatisch gesendet.';

  @override
  String get safeTripDestinationUnavailable =>
      'Zuverlässige Zielkoordinaten sind in den Haltestellendaten nicht verfügbar.';

  @override
  String get safeTripStartTracking => 'Ankunfts-Check-in starten';

  @override
  String get safeTripStopTracking => 'Check-in beenden';

  @override
  String safeTripTracking(int minutes) {
    return 'Check-in gestartet. Geschätzte Dauer: $minutes Minuten; nach einer zusätzlichen Kulanzzeit von 15 Minuten erscheint eine Warnung.';
  }

  @override
  String safeTripArrived(String destination) {
    return '$destination erreicht. Du kannst eine Nachricht öffnen, um jemandem Bescheid zu geben.';
  }

  @override
  String get safeTripLatePrompt =>
      'Die geschätzte Dauer plus 15 Minuten sind vergangen. Möchtest du eine Nachricht öffnen?';

  @override
  String get safeTripRecipient => 'Nachrichtenempfänger';

  @override
  String get safeTripNoNumber => 'Wähle einen Empfänger in WhatsApp';

  @override
  String get safeTripOpenWhatsApp => 'WhatsApp öffnen';

  @override
  String get safeTripWhatsAppUnavailable =>
      'WhatsApp konnte nicht geöffnet werden. Du kannst die Nachricht kopieren und manuell senden.';

  @override
  String get safeTripCopyMessage => 'Nachricht kopieren';

  @override
  String get safeTripMessageCopied => 'Nachricht kopiert.';

  @override
  String get safeTripCopyFailure =>
      'Die Nachricht konnte nicht kopiert werden.';

  @override
  String get safeTripLocationUnavailable =>
      'Der Standort ist nicht verfügbar. Prüfe Standortberechtigung und -dienst und versuche es erneut.';

  @override
  String get safeTripArrivalMessage => 'Ich bin sicher angekommen ✅';

  @override
  String get safeTripLateMessage =>
      'Ich bin noch unterwegs; alles ist in Ordnung.';

  @override
  String get adminStationsLabel => 'Stationen';

  @override
  String get adminUsersLabel => 'Benutzer';

  @override
  String get adminSettingsTitle => 'Admin-Einstellungen';

  @override
  String get adminCairoMetroStations => 'Kairoer Metrostationen';

  @override
  String get adminAddRealStation => 'Echte Station hinzufügen';

  @override
  String get adminEditStation => 'Station bearbeiten';

  @override
  String get adminDeleteStationTitle => 'Station löschen?';

  @override
  String get adminRealStationName => 'Name der echten Station';

  @override
  String get adminEnterStationName => 'Stationsnamen eingeben';

  @override
  String get adminMetroLine => 'Metrolinie';

  @override
  String get adminNoStations => 'Noch keine Stationen.';

  @override
  String get adminRealStationsLabel => 'Echte Stationen';

  @override
  String get adminMetroLinesLabel => 'Metrolinien';

  @override
  String get adminNoUsers =>
      'Noch keine Benutzer. Konten werden nach der Serveranbindung angezeigt.';

  @override
  String get adminServerAdminToken => 'Server-Admin-Zugriffstoken';

  @override
  String get adminServerAdminTokenHelp =>
      'Gib das auf dem Server konfigurierte TRANSITSYNC_ADMIN_TOKEN ein.';

  @override
  String get adminInvalidCredentials => 'Ungültige Admin-Anmeldedaten';

  @override
  String get adminServerUnavailable =>
      'Admin-Server nicht erreichbar. Prüfe die Verbindung und versuche es erneut.';

  @override
  String get adminLiveEventsTitle => 'Live-Aktualisierungen';

  @override
  String get adminLiveFeedUnavailable =>
      'Live-Updates nicht verfügbar. Prüfe Server-Token und Verbindung.';

  @override
  String get adminLiveFeedEmpty => 'Keine aktuellen Updates.';

  @override
  String get adminNewEventBadge => 'NEU';

  @override
  String get adminAiReportsTitle => 'Fahrt- und Verspätungsmeldungen';

  @override
  String get adminAiReportDelay => 'Gemeldete Verspätung';

  @override
  String get adminAiReportArrival => 'Tatsächliche Ankunft';

  @override
  String get adminAiReportNoNote => 'Keine Notiz';

  @override
  String get adminMinuteSingular => 'Min.';

  @override
  String get adminMinuteDual => 'Min.';

  @override
  String get adminMinutePlural => 'Min.';

  @override
  String get adminEventNewRating => 'Neue Bewertung';

  @override
  String get adminEventNewTripReport => 'Neue Fahrtmeldung';

  @override
  String get adminEventNewCrowdReport => 'Neue Auslastungsmeldung';

  @override
  String get adminEventNewJourney => 'Neue Fahrt';

  @override
  String get adminEventNewUpdate => 'Neues Update';

  @override
  String get adminCouldNotLoadStations =>
      'Stationen konnten nicht geladen werden. Bitte erneut versuchen.';

  @override
  String get adminCouldNotLoadStationData =>
      'Stationsdaten konnten nicht geladen werden. Bitte erneut versuchen.';

  @override
  String get adminCairoMetroThreeLines => 'Kairoer Metro · 3 Linien';

  @override
  String adminStationCount(int count) {
    return '$count Stationen';
  }

  @override
  String adminRealStationCount(int count) {
    return '$count echte Stationen';
  }

  @override
  String get adminLineOne => 'Linie 1';

  @override
  String get adminLineTwo => 'Linie 2';

  @override
  String get adminLineThree => 'Linie 3';

  @override
  String get homeDelayCarbonEstimate =>
      'Schätzung von Verspätung und CO₂-Auswirkung';

  @override
  String get homeConsultVerifiedTrip => 'Verifizierte Fahrt ansehen';

  @override
  String get homeCanCatchTrainYes => 'Ja, du solltest den Zug erreichen.';

  @override
  String get homeCanCatchTrainNo => 'Nein, du könntest den Zug verpassen.';

  @override
  String homeNextTrainAlternative(String time) {
    return 'Alternative: Der nächste Zug fährt um $time.';
  }

  @override
  String get homeAddDistanceToEstimate =>
      'Entfernung für die Schätzung hinzufügen';

  @override
  String get homeEstimateSource => 'Quelle: DEFRA 2024, IPCC';

  @override
  String get homeShowDetails => 'Details anzeigen';

  @override
  String get homeHideDetails => 'Details ausblenden';

  @override
  String get mapNeedInternet => 'Die Karte benötigt eine Internetverbindung.';

  @override
  String get mapMyLocation => 'Mein Standort';

  @override
  String mapLineLabel(String line) {
    return 'Linie: $line';
  }

  @override
  String get mapNearestTripSearching =>
      'Suche nach der nächsten gespeicherten Fahrt...';

  @override
  String get mapScheduleUnavailable =>
      'Fahrpläne sind derzeit nicht verfügbar.';

  @override
  String get mapNoNearbyTrip =>
      'Derzeit ist keine gespeicherte Fahrt in der Nähe verfügbar.';

  @override
  String get mapStartHere => 'Hier starten';

  @override
  String get mapGoThere => 'Dorthin gehen';

  @override
  String get mapOpenSearchFailure =>
      'Die Suche für diese Station konnte nicht geöffnet werden.';

  @override
  String get mapOpenExternalMapsFailure =>
      'Die Karten-App konnte nicht geöffnet werden.';

  @override
  String get mapPartialRouteUnavailable =>
      'Ein Teil der Route fehlt in den aktuellen Stationsdaten.';

  @override
  String mapNearestTripInfo(String time, String destination) {
    return 'Nächste gespeicherte Fahrt: $time nach $destination';
  }

  @override
  String get mapTimeUnspecified => 'Zeit nicht angegeben';

  @override
  String get historicalScheduleNotice =>
      'Diese Zeiten stammen aus historischen Fahrplänen und können vom heutigen Fahrplan abweichen.';

  @override
  String get aiChatStartRequired => 'Gib Startstadt und Ziel ein.';

  @override
  String get aiChatTitle => 'Fahrtenassistent';

  @override
  String get aiChatFromHint => 'Startstadt';

  @override
  String get aiChatToHint => 'Zielstadt';

  @override
  String get aiChatRouteButton => 'Route anzeigen';

  @override
  String get aiChatQuestionHint => 'Stelle eine Frage zu deiner Fahrt';

  @override
  String get aiChatSendQuestion => 'Frage senden';

  @override
  String aiChatStationsCount(int count) {
    return 'Stationen: $count';
  }

  @override
  String aiChatDurationLabel(int minutes) {
    return 'Dauer: $minutes Min.';
  }

  @override
  String aiChatTransfersLabel(int count) {
    return 'Umstiege: $count';
  }

  @override
  String aiChatLineLabel(String line) {
    return 'Linie $line';
  }

  @override
  String aiChatRouteLeg(String from, String to) {
    return 'Von $from nach $to';
  }

  @override
  String aiChatStationsOnLeg(int count) {
    return '$count Stationen';
  }

  @override
  String get notificationsSettingsTitle => 'Fahrtbenachrichtigungen';

  @override
  String get notificationsEnabled => 'Benachrichtigungen aktivieren';

  @override
  String get notificationsEnabledSubtitle =>
      'Tägliche lokale Erinnerungen anhand gespeicherter Abfahrtszeiten. Sie können auch bei geschlossener App laufen.';

  @override
  String get notificationReminderBeforeTrip => 'Erinnerung vor der Fahrt';

  @override
  String notificationReminderMinutes(int minutes) {
    return '$minutes Minuten';
  }

  @override
  String get notificationSettingsUpdateFailed =>
      'Benachrichtigungseinstellungen konnten nicht aktualisiert werden.';

  @override
  String get notificationReminderSaveFailed =>
      'Erinnerungszeit konnte nicht gespeichert werden.';

  @override
  String get notificationScheduleDisclaimer =>
      'Gespeicherte Zeiten sind historisch und können vom heutigen Fahrplan abweichen. Auslastungswarnungen werden nur nach wiederholten lokalen Meldungen für eine bevorzugte Linie gesendet. Für Verspätungen, Linienänderungen oder aktuelle Auslastung gibt es derzeit keine verlässliche Quelle; daher werden keine spekulativen Warnungen gesendet. Auf Xiaomi-Telefonen müssen möglicherweise Autostart aktiviert und die App von der Akkuoptimierung ausgenommen werden.';

  @override
  String get meetingPointShareAction => 'Standort teilen';

  @override
  String get meetingPointLinkCopied => 'Link zum Treffpunkt kopiert.';

  @override
  String get searchNearestMetroFailure =>
      'Die nächste Metrostation konnte nicht geladen werden.';

  @override
  String get searchSharedTransportChooseTwo =>
      'Wähle zwei Stationen für eine gemeinsame Fahrt.';

  @override
  String get searchMetroStationCodesFailure =>
      'Stationsdaten für diese Fahrt konnten nicht vorbereitet werden.';

  @override
  String get settingsNotificationsTitle => 'Fahrtbenachrichtigungen';

  @override
  String get settingsNotificationsSubtitle =>
      'Erinnerungen für bevorzugte Fahrten verwalten';

  @override
  String get settingsAiAssistantTitle => 'Fahrtenassistent';

  @override
  String get settingsMeetingPointTitle => 'Treffpunkt';

  @override
  String get settingsGreenImpactTitle => 'Meine Umweltbilanz';

  @override
  String get tripFavoriteAdd => 'Zu Favoriten hinzufügen';

  @override
  String get tripFavoriteRemove => 'Aus Favoriten entfernen';

  @override
  String tripDepartureTime(String time) {
    return 'Abfahrt: $time';
  }

  @override
  String get tripShowOnMap => 'Auf der Karte anzeigen';

  @override
  String get resultsSchedulesAdmin =>
      'Die Fahrpläne werden von der Administration ergänzt.';

  @override
  String get resultsOsmStations => 'OSM-Stationen';

  @override
  String get approximateTrainRoute => 'Ungefähre Zugfahrt';

  @override
  String get approximateDirectTrainRoute => 'Ungefähre direkte Fahrt';

  @override
  String get approximateOneTransferTrainRoute =>
      'Ungefähre Fahrt mit einem Umstieg';

  @override
  String approximateFromStation(String station) {
    return 'Von: $station';
  }

  @override
  String approximateToStation(String station) {
    return 'Nach: $station';
  }

  @override
  String get approximateScheduleWarning =>
      'Ungefähre Zeiten - bitte an der Station prüfen.';

  @override
  String get approximateDurationUnavailable =>
      'Die geschätzte Dauer ist nicht verfügbar, weil Stationskoordinaten fehlen.';

  @override
  String approximateDurationLabel(String duration) {
    return 'Geschätzte Dauer: $duration';
  }

  @override
  String approximateTransferAt(String station) {
    return 'Umstieg bei $station';
  }

  @override
  String approximateLegLabel(int index, String from, String to) {
    return 'Abschnitt $index: von $from nach $to';
  }

  @override
  String get savedExampleStationMaghagheh => 'Station Maghagheh';

  @override
  String get savedExampleStationIshnin => 'Haltepunkt Ishnin';

  @override
  String get savedExampleLineOne => 'Linie 1';

  @override
  String get savedExampleLineRoute => 'Dahlaou - New Market';

  @override
  String get savedExampleSavedRoute => 'Maghagheh → Ishnin Halt';

  @override
  String get savedExampleSavedRouteSubtitle => 'Gespeicherte Route';

  @override
  String get homeOperationalPressureUnavailable =>
      'Prognosen sind erst verfügbar, wenn verifizierte Fahrpläne und aktuelle echte Meldungen vorliegen.';

  @override
  String get homeDelayScenarioTitle =>
      'Was, wenn der Zug 15 Minuten Verspätung hat?';

  @override
  String homeDelayLeaveAt(int minutes, String time) {
    return 'Wenn der Zug $minutes Minuten Verspätung hat, geh um $time zu Hause los.';
  }

  @override
  String get homeCarbonEstimateTitle => 'CO₂-Schätzung';

  @override
  String get homeCarbonEstimateDescription =>
      'Schätzung anhand der DEFRA-Faktoren';

  @override
  String get homeOsmCoverageTitle =>
      'In 7,4 % der Gouvernements gibt es weniger als 5 Stationen auf OpenStreetMap';

  @override
  String get homeOsmCoverageDescription =>
      'Deshalb nutzen wir Fahrgastmeldungen und lokale Daten statt nur Karten.';

  @override
  String get resultsNoStations => 'Keine Stationen verfügbar.';

  @override
  String get aiChatServerResponseUnreadable =>
      'Die Serverantwort konnte nicht verstanden werden. Bitte erneut versuchen.';

  @override
  String get aiChatShowRouteOnMap => 'Route auf der Karte anzeigen';

  @override
  String get exploreStations => 'Stationen erkunden';

  @override
  String get notificationPermissionNotice =>
      'Erlaube App-Benachrichtigungen und präzise Hinweise, um Erinnerungen zu aktivieren.';

  @override
  String get adminAiDashboardDisclosure =>
      'Die Funktion basiert auf dem Durchschnitt echter, von Nutzern gemeldeter Verspätungen der letzten 7 Tage. Eine Prognose wird erst mit verifiziertem Fahrplan und aktuellen Meldungen für die Route angezeigt.';

  @override
  String get adminPricesTitle => 'Ticketpreise';

  @override
  String get adminAddPrice => 'Preis hinzufügen';

  @override
  String get adminEditPrice => 'Preis bearbeiten';

  @override
  String get adminFrom => 'Von';

  @override
  String get adminTo => 'Nach';

  @override
  String get adminTransportMode => 'Verkehrsmittel';

  @override
  String get adminGrade => 'Klasse / Typ';

  @override
  String get adminPrice => 'Preis';

  @override
  String get adminFareDate => 'Gültigkeitsdatum';

  @override
  String get adminPriceSource => 'Offizielle Preisquelle (URL)';

  @override
  String get adminConfirmCurrentOfficialPrice =>
      'Ich bestätige, dass der Preis aktuell und offiziell ist';

  @override
  String get adminNoPrices => 'Noch keine Preise eingetragen.';

  @override
  String get adminDeletePrice => 'Preis löschen';

  @override
  String get adminDeletePriceConfirm => 'Diesen Preis löschen?';

  @override
  String get adminArabicName => 'Arabischer Name';

  @override
  String get adminEnglishName => 'Englischer Name';

  @override
  String get adminCity => 'Stadt';

  @override
  String get adminGovernorate => 'Gouvernement';

  @override
  String get adminSelectGovernorate => 'Gouvernement auswählen';

  @override
  String get adminTransportTypes => 'Verkehrsmittel';

  @override
  String get adminSelectTransportType =>
      'Mindestens ein Verkehrsmittel auswählen';

  @override
  String get adminHideStation => 'Station ausblenden';

  @override
  String get adminHideStationConfirm =>
      'Diese Station wird für Fahrgäste ausgeblendet. Fortfahren?';

  @override
  String get adminRequiredField => 'Dieses Feld ist erforderlich';

  @override
  String get adminFareInvalid =>
      'Preis, Datum, offizielle Quell-URL und Bestätigung prüfen.';

  @override
  String get adminFareSameGovernorate =>
      'Zwei verschiedene Gouvernements auswählen.';

  @override
  String get adminPriceUpdatedLive => 'Live aktualisiert';

  @override
  String get adminFaresLabel => 'Fahrpreise';

  @override
  String get adminSchedulesLabel => 'Fahrpläne';

  @override
  String get adminMinStations => 'Mindestanzahl Stationen';

  @override
  String get adminMaxStations => 'Höchstanzahl Stationen';

  @override
  String get adminSource => 'Quelle';

  @override
  String get adminFirstTrip => 'Erste Fahrt';

  @override
  String get adminLastTrip => 'Letzte Fahrt';

  @override
  String get adminPeakFrequency => 'Takt zur Hauptverkehrszeit (Min.)';

  @override
  String get adminOffpeakFrequency =>
      'Takt außerhalb der Hauptverkehrszeit (Min.)';

  @override
  String get adminNotes => 'Hinweise';

  @override
  String get adminLineLabel => 'Linie';

  @override
  String get adminTransferStation => 'Umsteigestation';

  @override
  String get adminStationArabicName => 'Stationsname auf Arabisch';

  @override
  String get adminStationEnglishName => 'Stationsname auf Englisch';

  @override
  String get adminNoSchedules => 'Es wurden noch keine Fahrpläne hinzugefügt.';

  @override
  String get adminAddSchedule => 'Fahrplan hinzufügen';

  @override
  String get adminEditSchedule => 'Fahrplan bearbeiten';

  @override
  String get adminDeleteSchedule => 'Fahrplan löschen';

  @override
  String get adminDeleteScheduleConfirm => 'Diesen Fahrplan löschen?';

  @override
  String get adminBackendTokenRequired =>
      'Melde dich mit dem Backend-Admin-Token an, um diese Daten zu bearbeiten.';

  @override
  String get modeMonorail => 'Einschienenbahn';

  @override
  String get modeElectricTrain => 'Elektrozug';

  @override
  String get modeBrt => 'Bus-Rapid-Transit';
}
