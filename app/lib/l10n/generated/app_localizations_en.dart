// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get mapStationPromptTitle => 'Your nearby station';

  @override
  String get mapStationPromptSubtitle => 'Tap to choose a station';

  @override
  String get crowdRatingLegend => 'Station ratings';

  @override
  String get crowdGood => 'Good rating';

  @override
  String get crowdModerate => 'Fair rating';

  @override
  String get crowdBad => 'Poor rating';

  @override
  String crowdStationAlert(String station) {
    return 'Warning: this station has a poor rating: $station';
  }

  @override
  String crowdBetterStation(String station, String distance) {
    return 'Nearby better-rated station: $station ($distance m)';
  }

  @override
  String get crowdNoBetterStation => 'This is the best available station.';

  @override
  String get transportCompareTitle => 'Compare transport';

  @override
  String get transportTrain => 'Train';

  @override
  String get transportMicrobus => 'Microbus';

  @override
  String get transportBus => 'Bus';

  @override
  String transportCompareFare(String amount, String currency) {
    return 'Verified fare: $amount $currency';
  }

  @override
  String get transportCompareNoFare => 'Price unavailable';

  @override
  String transportCompareDeparture(String time) {
    return 'Departure: $time';
  }

  @override
  String get transportCompareNoSchedule => 'No verified schedule';

  @override
  String transportCompareRecommendation(String mode, String reason) {
    return '[AI] Recommendation: $mode — $reason';
  }

  @override
  String get transportCompareReason =>
      'Lowest verified fare with a verified schedule';

  @override
  String get stationBusName => 'Bus station';

  @override
  String get stationTramName => 'Tram station';

  @override
  String get stationMetroName => 'Metro station';

  @override
  String get optionTileMissingTitle => 'Missing title';

  @override
  String get homeFromPrompt => 'From where?';

  @override
  String get homeToPrompt => 'To where?';

  @override
  String get homeLinesTitle => 'Your lines';

  @override
  String get homeNearestTitle => 'Nearest station';

  @override
  String get homeLineSharaElKheimaToElAteeb => 'Shara El Kheima - El Ateeb';

  @override
  String get homeLineDahlauToNewMarket => 'Dahlau - New Market';

  @override
  String homeLineStationCount(String count) {
    return 'stations $count';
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
  String get meetingPointPrompt => 'Choose a meeting point';

  @override
  String get homeStationMinya => 'Minya';

  @override
  String get homeOperationalPressureTitle => 'Operational pressure';

  @override
  String get homePressureLoadFailed =>
      'Pressure information is unavailable right now.';

  @override
  String get homePressureLoading => 'Loading pressure information…';

  @override
  String get homePressureLow => 'Low pressure';

  @override
  String get homePressureMedium => 'Medium pressure';

  @override
  String get homePressureHigh => 'High pressure';

  @override
  String get homePressureUnknown => 'Unknown';

  @override
  String homeScheduledTripsPerHour(String count) {
    return 'Scheduled trips per hour: $count';
  }

  @override
  String get homePressureDisclaimer =>
      'An estimate based on schedules, not a direct measure of passenger crowding.';

  @override
  String get homeNoLinesAvailable => 'No transit lines are available.';

  @override
  String get settingsMyPlaces => 'My places';

  @override
  String settingsPlacesCount(int count) {
    return '$count places';
  }

  @override
  String get mapRegionEgypt => 'Egypt';

  @override
  String get mapFilterMetro => 'Metro';

  @override
  String get mapFilterTrain => 'Train';

  @override
  String get mapFilterMonorail => 'Monorail';

  @override
  String get mapFilterElectricTrain => 'Electric train';

  @override
  String get mapFilterBrt => 'BRT';

  @override
  String get greaterCairo => 'Greater Cairo';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get demoDataBadge => 'Demo data';

  @override
  String mapPartialStationsNotice(int count) {
    return '$count stations available — more stations coming soon.';
  }

  @override
  String get mapFilterTram => 'Tram';

  @override
  String mapNoStationsForType(String mode, String city) {
    return 'No $mode stations in $city.';
  }

  @override
  String get mapLegend => 'Map legend';

  @override
  String get mapZoomIn => 'Zoom in';

  @override
  String get mapZoomOut => 'Zoom out';

  @override
  String get mapFullscreen => 'Full screen';

  @override
  String get mapExitFullscreen => 'Exit full screen';

  @override
  String get appName => 'TransitSync';

  @override
  String get loading => 'Loading…';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorBody =>
      'Please check your internet connection and try again.';

  @override
  String get tripsServerUnavailable =>
      'The trip service is not responding. Please try again.';

  @override
  String get tripsApiError =>
      'The trip service returned an error. Please try again.';

  @override
  String get retry => 'Try again';

  @override
  String get homeGreeting => 'Where are you going today?';

  @override
  String get navigationHome => 'Home';

  @override
  String get navigationMap => 'Map';

  @override
  String get navigationPlanTrip => 'Plan trip';

  @override
  String get navigationProfile => 'Profile';

  @override
  String get moreTitle => 'More';

  @override
  String get mapTilesOfflineCache =>
      'Offline mode: the saved map and stations are available.';

  @override
  String get mapAutoCacheDescription =>
      'The map is saved automatically as you browse and will work offline in places you have already viewed.';

  @override
  String get mapAutoCacheEnabled => 'Automatic map saving is enabled.';

  @override
  String get mapAutoCacheUnavailable =>
      'Automatic offline map saving is unavailable on this platform.';

  @override
  String get mapClearSaved => 'Clear saved map';

  @override
  String get mapCacheCleared => 'Saved map tiles cleared.';

  @override
  String get mapCacheClearFailed => 'Could not clear the saved map tiles.';

  @override
  String get mapDownloadArea => 'Download map area';

  @override
  String get mapDownloadMinya => 'Download Minya map for offline use';

  @override
  String get mapOfflineMapStatusTitle => 'Offline map status';

  @override
  String mapOfflineMapStatus(int tiles, String megabytes) {
    return 'Offline map: $tiles saved tiles · $megabytes MB';
  }

  @override
  String mapDownloadEstimate(int tiles, String megabytes) {
    return 'Estimated: $tiles tiles, about $megabytes MB (20 KB per tile).';
  }

  @override
  String mapDownloadProgress(int percent, int tiles) {
    return '$percent% · $tiles tiles attempted';
  }

  @override
  String get mapDownloadCancel => 'Cancel';

  @override
  String get mapDownloadProviderUnavailable =>
      'Downloads are unavailable. Configure a tile provider that permits storage and downloads; public OSM tiles cannot be bulk-downloaded.';

  @override
  String get mapDownloadFailed =>
      'The map download failed. Check your connection and try again.';

  @override
  String get mapDownloadCompleted => 'The map area is ready for offline use.';

  @override
  String get whereTo => 'Plan a trip';

  @override
  String get settings => 'Settings';

  @override
  String get fromLabel => 'From';

  @override
  String get toLabel => 'To';

  @override
  String get leaveAt => 'When do you leave?';

  @override
  String get leaveNow => 'Leave now';

  @override
  String get chooseTime => 'Choose a time';

  @override
  String get chooseStation => 'Choose a place';

  @override
  String get chooseBothPlaces =>
      'Please choose where you start and where you are going.';

  @override
  String get searchTrips => 'Find trips';

  @override
  String get swapPlaces => 'Swap places';

  @override
  String get resultsTitle => 'Your trips';

  @override
  String get fastestTag => 'Fastest';

  @override
  String get noTrips => 'No trips found. Try another time.';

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
      other: 'You wait $minutes minutes',
      one: 'You wait 1 minute',
    );
    return '$_temp0';
  }

  @override
  String transfersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes',
      one: '1 change',
      zero: 'No changes',
    );
    return '$_temp0';
  }

  @override
  String departsAt(String time) {
    return 'Leaves at $time';
  }

  @override
  String arriveAt(String time) {
    return 'Arrive at $time';
  }

  @override
  String get statusLive => 'Live';

  @override
  String get statusScheduled => 'By timetable';

  @override
  String get sourceLive => 'live';

  @override
  String get sourcePredicted => 'estimated';

  @override
  String get crowdLow => 'Plenty of room';

  @override
  String get crowdMedium => 'Some standing';

  @override
  String get crowdHigh => 'Very crowded';

  @override
  String get tripTitle => 'Your trip';

  @override
  String stepNumber(int n) {
    return 'Step $n';
  }

  @override
  String get modeMetro => 'Metro';

  @override
  String get modeBus => 'Bus';

  @override
  String get modeMicrobus => 'Microbus';

  @override
  String get modeWalk => 'Walk';

  @override
  String legInstruction(
    String mode,
    String line,
    String origin,
    String destination,
  ) {
    return 'Take the $mode $line from $origin to $destination';
  }

  @override
  String walkInstruction(String destination) {
    return 'Walk to $destination';
  }

  @override
  String get rateTitle => 'How was the ride?';

  @override
  String get rateThanks => 'Thank you! This helps other riders.';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'Automatic';

  @override
  String get themeLight => 'Day';

  @override
  String get themeDark => 'Night';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Phone language';

  @override
  String get largeText => 'Large text';

  @override
  String get largeTextHint => 'Makes text bigger everywhere';

  @override
  String get adminTitle => 'TransitSync Admin';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get demoLoginNote =>
      'Administrator sign-in is unavailable because authentication is not connected.';

  @override
  String get navOverview => 'Overview';

  @override
  String get navDemand => 'Demand';

  @override
  String get navLines => 'Lines';

  @override
  String get navFleet => 'Fleet';

  @override
  String get navPerformance => 'Results';

  @override
  String get kpiPassengers => 'Passengers today';

  @override
  String get kpiAvgWait => 'Average wait';

  @override
  String get kpiBusyLines => 'Busy lines';

  @override
  String get kpiFleetUse => 'Fleet use';

  @override
  String get busiestLines => 'Busiest lines right now';

  @override
  String get demandTitle => 'Expected passengers by hour';

  @override
  String get legendPredicted => 'Forecast';

  @override
  String get legendActual => 'So far today';

  @override
  String peakHourLabel(String time) {
    return 'Busiest hour: $time';
  }

  @override
  String loadPercent(int percent) {
    return '$percent% full';
  }

  @override
  String vehiclesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vehicles',
      one: '1 vehicle',
    );
    return '$_temp0';
  }

  @override
  String get healthNormal => 'Running normally';

  @override
  String get healthDelayed => 'Delays';

  @override
  String get fleetTitle => 'Vehicles per line';

  @override
  String get fleetNow => 'Now';

  @override
  String get fleetSuggested => 'TransitSync suggests';

  @override
  String fleetSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vehicles',
      one: '1 vehicle',
    );
    return 'TransitSync suggests moving $_temp0 between lines.';
  }

  @override
  String get perfTitle => 'TransitSync vs. the traditional way';

  @override
  String get perfTraditional => 'Traditional';

  @override
  String get perfTransitSync => 'TransitSync';

  @override
  String get metricAvgWait => 'Average wait (min)';

  @override
  String get metricUtilization => 'Vehicle use (%)';

  @override
  String get metricCrowded => 'Crowded line-hours';

  @override
  String improvedBy(int percent) {
    return '$percent% better';
  }

  @override
  String get simulatedNote =>
      'Results come from a simulated network, not live data.';

  @override
  String get modeTrain => 'Train';

  @override
  String get demoDataNote =>
      'This journey has no verified live timetable or crowding information.';

  @override
  String get chooseGovernorate => 'Choose a governorate';

  @override
  String get searchHint => 'Search';

  @override
  String get stationSearchHint => 'Search for a station';

  @override
  String get chooseCityHint => 'Choose a city';

  @override
  String placesIn(String governorate) {
    return 'Places in $governorate';
  }

  @override
  String get noDataForGovernorate =>
      'No transit data for this governorate yet.';

  @override
  String get noData => 'No data';

  @override
  String get exploreMap => 'Explore map';

  @override
  String get mapTitle => 'Transit map';

  @override
  String get mapRegion => 'City';

  @override
  String get mapModes => 'Transport types';

  @override
  String mapStationCount(int count) {
    return '$count stations';
  }

  @override
  String get mapLimitedCoverage => 'Limited data';

  @override
  String mapLineCount(int count) {
    return '$count mapped lines';
  }

  @override
  String get mapNoStations =>
      'No stations of these transport types are available in this region.';

  @override
  String get stationEnglishOnly => 'English name only';

  @override
  String get stationWithoutName => 'Unnamed station';

  @override
  String get mapNoLineRoutes => 'No line routes are available for this city.';

  @override
  String get mapTilesError =>
      'Map tiles could not load; stations and lines are still visible.';

  @override
  String get mapMeetingPointFirstPrompt => 'Choose the first point on the map.';

  @override
  String get mapMeetingPointSecondPrompt =>
      'Choose the second point on the map.';

  @override
  String get mapMeetingPointError => 'Could not find a meeting station.';

  @override
  String mapMeetingPointDistanceFirst(String distance) {
    return 'Distance from the first point: $distance';
  }

  @override
  String mapMeetingPointDistanceSecond(String distance) {
    return 'Distance from the second point: $distance';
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
  String get mapStartTrip => 'Start trip';

  @override
  String get mapMeetingPointButton => 'Meet at a station';

  @override
  String get mapOfflineNotice => 'Offline mode - stations are available.';

  @override
  String get mapOfflineRoadNotice =>
      'Offline mode - stations are available; street maps may be unavailable.';

  @override
  String get mapReload => 'Reload map';

  @override
  String get mapUnavailable => 'Maps are unavailable on this device.';

  @override
  String get mapLoadFailure =>
      'The map could not load. Check your connection and retry.';

  @override
  String get mapPickerSearchHint => 'Search for a place or station...';

  @override
  String get mapPickerSearchFailure => 'Address search failed.';

  @override
  String get mapPickerResolvingAddress => 'Finding the address...';

  @override
  String get mapPickerConfirm => 'Confirm place';

  @override
  String get editPlace => 'Edit place';

  @override
  String get placeNameExample => 'e.g. Gym, Grandma\'s house, class';

  @override
  String get placeOnMap => 'Location on map';

  @override
  String get placeChooseOnMap => 'Tap to choose a location';

  @override
  String get placeNameRequired => 'Enter a place name.';

  @override
  String placeNameLength(int min, int max) {
    return 'Place names must be between $min and $max characters.';
  }

  @override
  String get placeSelectOnMap => 'Choose the place on the map first.';

  @override
  String get placeOutsideEgypt => 'Choose a location in Egypt.';

  @override
  String get placeNotFound => 'Place not found.';

  @override
  String placeSaved(String name) {
    return 'Saved $name.';
  }

  @override
  String get placeDeleteTitle => 'Delete place?';

  @override
  String placeDeleteConfirmation(String name) {
    return 'Are you sure you want to delete $name?';
  }

  @override
  String get placesFixedTitle => 'Fixed places';

  @override
  String get emptyCustomPlacesTitle => 'No custom places yet';

  @override
  String get emptyCustomPlacesHint => 'Add your gym, class, or another place.';

  @override
  String savedPlacesLimit(int count) {
    return 'You can save up to $count custom places.';
  }

  @override
  String get nearbyLocationRequired =>
      'Enable location to find nearby stations.';

  @override
  String get nearbyDistanceUnavailable =>
      'Distance is unavailable until location is enabled.';

  @override
  String preferencesLoadError(String error) {
    return 'Could not load settings: $error';
  }

  @override
  String get mapOsmAttribution =>
      'Community-contributed OpenStreetMap data · © OpenStreetMap contributors; not official';

  @override
  String get mapSourceOfficial => 'Official source';

  @override
  String get mapSourceOpenData => 'Open data';

  @override
  String get mapSourceOsm => 'OpenStreetMap · community';

  @override
  String get mapSourceGoogleMaps => 'Google Maps';

  @override
  String get noSchedulesAvailable =>
      'No verified timetable data is available yet, so trip results cannot be displayed.';

  @override
  String get modeTram => 'Tram';

  @override
  String get modeFerry => 'Ferry';

  @override
  String get onboardingTitle => 'Set up TransitSync';

  @override
  String get onboardingIntro =>
      'Choose the options that make your trips easier. You can change them later in Settings.';

  @override
  String get onboardingLanguageTitle => 'Choose your language';

  @override
  String get onboardingTextSizeTitle => 'Choose text size';

  @override
  String get textSizeHint => 'Preview your choice as you change it.';

  @override
  String get textPreview => 'A clearer trip starts with the right settings.';

  @override
  String get textSizeSmall => 'Small';

  @override
  String get textSizeNormal => 'Regular';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeVeryLarge => 'Extra large';

  @override
  String get onboardingThemeTitle => 'Choose your appearance';

  @override
  String get themePreviewHint =>
      'Preview the app style and follow your device if you prefer.';

  @override
  String get onboardingWalkingTitle => 'How do you like to walk?';

  @override
  String get walkingTimeHint =>
      'These choices estimate walking time to a station; distance is approximate.';

  @override
  String get walkingSpeedTitle => 'Walking pace';

  @override
  String get paceSlow => 'Relaxed';

  @override
  String get paceNormal => 'Average';

  @override
  String get paceFast => 'Brisk';

  @override
  String get maxWalkingDistanceTitle => 'Maximum walk to a station';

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
  String get onboardingPlacesTitle => 'Save useful places';

  @override
  String get onboardingPlacesHint =>
      'Optional: choose home or work from the existing station list.';

  @override
  String get homePlace => 'Home';

  @override
  String get workPlace => 'Work';

  @override
  String get onboardingLocationTitle => 'Use your location';

  @override
  String get locationRationale =>
      'Location helps find nearby stations and update walking progress. It stays on this device.';

  @override
  String get requestLocation => 'Allow location';

  @override
  String get locationGranted => 'Location permission is ready.';

  @override
  String get locationDenied =>
      'Location is unavailable or permission was denied. You can choose a station manually.';

  @override
  String get chooseManually => 'I’ll choose manually';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingFinish => 'Finish';

  @override
  String get settingsFontSize => 'Text size';

  @override
  String get settingsWalking => 'Walking preferences';

  @override
  String get resetOnboarding => 'Run setup again';

  @override
  String get debugResetOnboardingShowLogs => 'Reset Onboarding + Show Logs';

  @override
  String get offlineBannerText => 'You’re offline. Using saved transit data.';

  @override
  String offlineBannerUpdated(String time) {
    return 'Offline mode - last updated: $time';
  }

  @override
  String get offlineBannerNoUpdate =>
      'Offline mode - no saved update available';

  @override
  String get connectionStatusUnavailable => 'Network status is unavailable.';

  @override
  String get simulationBadge => 'Simulation · synthetic data';

  @override
  String get savedItemsTitle => 'Saved';

  @override
  String get savedItemUnavailable => 'Unavailable in the current dataset';

  @override
  String get cancel => 'Cancel';

  @override
  String get savedPlacesTitle => 'Saved places';

  @override
  String get savedRoutesTitle => 'Saved routes';

  @override
  String get recentTripsTitle => 'Recent trips';

  @override
  String get favoritesTitle => 'Favorite stations and lines';

  @override
  String get addPlace => 'Add a place';

  @override
  String get placeName => 'Place name';

  @override
  String get emptySavedPlaces => 'No saved places yet.';

  @override
  String get emptySavedRoutes => 'No saved routes yet.';

  @override
  String get emptyRecentTrips => 'Your recent searches will appear here.';

  @override
  String get emptyFavorites => 'No favorite stations or lines yet.';

  @override
  String get saveRoute => 'Save route';

  @override
  String get routeSaved => 'Route saved for offline access.';

  @override
  String get clearRecentTrips => 'Clear recent trips';

  @override
  String get deleteItem => 'Delete';

  @override
  String get savePlace => 'Save place';

  @override
  String get nearestStationButton => 'Nearest station';

  @override
  String get nearestStationsTitle => 'Stations near me';

  @override
  String get modeAll => 'All';

  @override
  String get locationServicesDisabled =>
      'Turn on location services or choose a point on the map.';

  @override
  String get locationPositionUnavailable =>
      'Could not read your location. Choose a point on the map.';

  @override
  String get manualLocationTitle => 'Choose a location on the map';

  @override
  String get manualLocationHint => 'Tap the map to set your starting point.';

  @override
  String get noNearbyStations => 'No stations match this transport filter.';

  @override
  String distanceEstimate(int meters) {
    return 'About $meters m in a straight line';
  }

  @override
  String walkingDuration(int minutes) {
    return 'About $minutes min on foot';
  }

  @override
  String get outsideWalkingRange => 'Beyond your preferred walking distance';

  @override
  String arrivalNotification(String station) {
    return 'You’ve reached $station.';
  }

  @override
  String get startWalking => 'Walk to station';

  @override
  String get stopWalking => 'Stop walking mode';

  @override
  String get startTripFromStation => 'Start a trip from here';

  @override
  String get showStationOnMap => 'Show on map';

  @override
  String get stationRegionUnavailable =>
      'Station area information is unavailable; choose a start station manually.';

  @override
  String get mapTilesUnavailable =>
      'Map tiles are unavailable offline. Stations and routes remain visible.';

  @override
  String get aiModelComparisonTitle => 'Model WAPE comparison';

  @override
  String get aiDashboardTitle => 'AI insights';

  @override
  String get aiArrivalReportButton => 'The train arrived';

  @override
  String get aiArrivalReportSuccess =>
      'Thanks, your actual arrival report was sent.';

  @override
  String get aiArrivalReportFailure =>
      'Could not send the report. Check your connection and try again.';

  @override
  String get aiDelayReportButton => 'Report a delay';

  @override
  String get aiDelayReportTitle => 'Report a train delay';

  @override
  String get aiDelayMinutesLabel => 'Delay in minutes';

  @override
  String get aiDelayReportSuccess => 'Thanks, your delay report was sent.';

  @override
  String get aiReportSubmit => 'Send report';

  @override
  String get aiSyntheticNotice =>
      'AI results are from synthetic data, not real passenger counts.';

  @override
  String aiBestModel(String model) {
    return 'Lowest WAPE for this period: $model';
  }

  @override
  String get aiTestPeriod => 'Test';

  @override
  String get aiValidationPeriod => 'Validation';

  @override
  String get aiForecastCapacityTitle => 'Predicted demand vs. capacity';

  @override
  String get aiForecastUnavailable =>
      'No hourly forecast or capacity file was provided.';

  @override
  String aiForecastRunId(String runId) {
    return 'Forecast run: $runId';
  }

  @override
  String aiForecastModelVersion(String model, String version) {
    return 'Model: $model · $version';
  }

  @override
  String aiForecastGeneratedAt(String date) {
    return 'Generated: $date';
  }

  @override
  String aiForecastWape(String value) {
    return 'WAPE: $value';
  }

  @override
  String get aiForecastPredictionsTitle => 'Predictions';

  @override
  String aiForecastLine(String lineId) {
    return 'Line: $lineId';
  }

  @override
  String aiForecastTargetStart(String date) {
    return 'Target time: $date';
  }

  @override
  String aiForecastHorizonHours(String hours) {
    return 'Horizon: $hours hours';
  }

  @override
  String aiForecastPredictedPassengers(String count) {
    return 'Predicted passengers: $count';
  }

  @override
  String aiForecastCongestion(String level) {
    return 'Relative congestion: $level';
  }

  @override
  String aiForecastConfidence(String value) {
    return 'Confidence: $value';
  }

  @override
  String get aiForecastSyntheticBadge => 'Synthetic data';

  @override
  String get aiForecastRealBadge => 'Real data';

  @override
  String get aiForecastDisclaimer =>
      'Congestion levels are relative estimates, not real occupancy measurements.';

  @override
  String get aiForecastCongestionLow => 'Low';

  @override
  String get aiForecastCongestionMedium => 'Medium';

  @override
  String get aiForecastCongestionHigh => 'High';

  @override
  String get aiHeatmapTitle => 'Hourly demand heatmap';

  @override
  String get aiHourlyUnavailable =>
      'Hourly, line-level forecast rows are not available yet.';

  @override
  String get aiPeakHoursTitle => 'Synthetic peak hours by line';

  @override
  String get aiRouteRankingTitle => 'Synthetic passenger totals by line';

  @override
  String get aiRouteFilter => 'Line';

  @override
  String get aiPeriodFilter => 'Evaluation period';

  @override
  String aiTrainPeriod(String start, String end) {
    return 'Training period: $start – $end';
  }

  @override
  String aiPeakHour(String hour, String passengers) {
    return '$hour · $passengers passengers';
  }

  @override
  String aiAveragePerHour(String value) {
    return 'Average per hour: $value';
  }

  @override
  String aiMaxHour(String value) {
    return 'Maximum in one hour: $value';
  }

  @override
  String get comparisonTitle => 'Traditional vs. TransitSync';

  @override
  String get comparisonUnavailable =>
      'No simulation comparison results were provided. No improvement figures can be shown.';

  @override
  String get transparencyTitle => 'Data transparency';

  @override
  String get sourceBreakdownTitle => 'Transit records by source';

  @override
  String sourceCountPercent(String count, String percent) {
    return '$count records · $percent%';
  }

  @override
  String get sourceBreakdownNote =>
      'Percentages count the source field on station, line, and route records; they do not represent passenger data.';

  @override
  String get sourceLicenseTitle => 'Sources and licenses';

  @override
  String get sourceAttribution => 'Attribution';

  @override
  String get aiSourceNote =>
      'The AI result files identify their data source as synthetic. They do not contain real passenger observations.';

  @override
  String get shareTrip => 'Share trip';

  @override
  String shareOrigin(String place) {
    return 'From: $place';
  }

  @override
  String shareDestination(String place) {
    return 'To: $place';
  }

  @override
  String shareModes(String modes) {
    return 'Modes: $modes';
  }

  @override
  String shareDuration(int minutes) {
    return 'Duration: $minutes min';
  }

  @override
  String shareImportCode(String code) {
    return 'Import code: $code';
  }

  @override
  String get importRoute => 'Import route code';

  @override
  String get routeCodeHint => 'Paste a TransitSync route code.';

  @override
  String get invalidRouteCode => 'This route code is invalid or unsupported.';

  @override
  String get routeImported => 'Route imported and saved for offline access.';

  @override
  String get routeAlreadySaved => 'This route is already saved.';

  @override
  String get pasteRouteCode => 'Paste from clipboard';

  @override
  String get pitchTitle => 'TransitSync at a glance';

  @override
  String get pitchProblemTitle => 'The problem';

  @override
  String get pitchProblemBody =>
      'Transit data is fragmented, and the current dataset has no complete timetables.';

  @override
  String get pitchSolutionTitle => 'The solution';

  @override
  String get pitchSolutionBody =>
      'Source-labeled data, nearby-station discovery, offline access, and a clear separation between transit records and simulated AI results.';

  @override
  String get pitchImpactTitle => 'What the experiment shows';

  @override
  String get pitchImpactBody =>
      'This is a model comparison on synthetic data only, not a measured outcome for real passengers.';

  @override
  String pitchBaseline(String model, String wape) {
    return 'Strongest baseline: $model · WAPE $wape%';
  }

  @override
  String pitchBestModel(String model, String wape) {
    return 'Best evaluated model: $model · WAPE $wape%';
  }

  @override
  String pitchRelativeImprovement(String percent) {
    return 'Relative WAPE reduction vs. strongest baseline: $percent%';
  }

  @override
  String get pitchNoComparison =>
      'No comparable test rows are available in the result files.';

  @override
  String get pitchSyntheticFootnote =>
      'All AI figures here come from synthetic simulation data.';

  @override
  String get pitchViewAi => 'View AI insights';

  @override
  String get navPitch => 'Pitch';

  @override
  String get sourceUnknown => 'Source unavailable';

  @override
  String get navMore => 'More';

  @override
  String get carbonTitle => 'Green impact';

  @override
  String get carbonStraightLineEstimate => 'Approximate (straight-line)';

  @override
  String get carbonEstimateDisclaimer =>
      'Estimated savings: station distance × 0.12 kg CO2 per km.';

  @override
  String get carbonUnavailable =>
      'Could not calculate distance from the available station data.';

  @override
  String carbonSavings(String amount) {
    return 'Estimate: taking train instead of car is approximately $amount kg CO2 less';
  }

  @override
  String carbonAdded(String amount) {
    return 'Estimated extra emissions versus a private car: $amount kg CO2e';
  }

  @override
  String carbonTreeEquivalent(String count) {
    return 'About $count urban tree-years of CO2 uptake';
  }

  @override
  String get carbonRecordTitle => 'Record completed trip?';

  @override
  String get carbonRecordConfirmation =>
      'Record this estimate in Green Impact on this device only? Continue only if you completed this trip.';

  @override
  String get carbonRecordTrip => 'I completed this trip';

  @override
  String get carbonRecordSuccess =>
      'Trip added to your on-device Green Impact.';

  @override
  String get carbonAlreadyRecorded => 'This trip has already been recorded.';

  @override
  String get carbonRecordFailure =>
      'The trip could not be saved locally. Check device storage and try again.';

  @override
  String get carbonLedgerError =>
      'Your local Green Impact data could not be read.';

  @override
  String get carbonHowCalculated => 'How we estimate';

  @override
  String get carbonFormula =>
      'The calculation method will be shown after verified emission factors and a sourced journey distance are configured.';

  @override
  String get carbonFactorsSource =>
      'No locally verified emission factors have been configured.';

  @override
  String get carbonImpactTitle => 'My Green Impact';

  @override
  String get myImpactTitle => 'My Impact';

  @override
  String get communityImpactTitle => 'Our Impact';

  @override
  String get myImpactCo2Saved => 'CO2 saved';

  @override
  String myImpactCo2Amount(String amount) {
    return '$amount kg CO2';
  }

  @override
  String carbonJourneyCount(String count) {
    return '$count recorded trips';
  }

  @override
  String carbonDistanceTotal(String amount) {
    return 'Total distance: $amount km';
  }

  @override
  String carbonShareText(String amount) {
    return 'TransitSync carbon estimate: approximately $amount kg CO2 less';
  }

  @override
  String get carbonShareAction => 'Share your impact';

  @override
  String myImpactShareText(String savedEgp, String tripCount, String co2Saved) {
    return 'TransitSync estimate: $tripCount trips, $co2Saved kg CO2 difference';
  }

  @override
  String carbonTotal(String amount) {
    return 'Recorded estimated net impact: $amount kg CO2e';
  }

  @override
  String get carbonImpactEmpty => 'No journeys have been recorded yet.';

  @override
  String get cityCarbonTitle => 'City-wide green impact';

  @override
  String get backendPendingNotice =>
      'This feature has not been implemented on the backend yet; the backend team is expected to add it soon.';

  @override
  String nearestStationOutOfRange(String distance) {
    return 'The nearest transit station is $distance km away, beyond the 10 km coverage range. Station data may be incomplete.';
  }

  @override
  String get chooseStationManually => 'Choose a station manually';

  @override
  String get helpAddYourStation => 'Help us add your station';

  @override
  String get helpAddStationOpenFailed =>
      'Couldn\'t open OpenStreetMap. Please try again later.';

  @override
  String get fakeCallMenuTitle => 'Fake Call';

  @override
  String get fakeCallMenuSubtitle => 'Tap to place a fake call';

  @override
  String get fakeCallEmergencyButton => 'Emergency fake call';

  @override
  String get safetyTitle => 'Safety';

  @override
  String get fakeCallButton => 'Schedule a call';

  @override
  String get fakeCallSetupTitle => 'Set up a scheduled call';

  @override
  String get fakeCallSetupHint =>
      'Choose a caller label and delay. Settings stay on this device.';

  @override
  String get fakeCallCallerName => 'Caller name';

  @override
  String get fakeCallDelay => 'Delay in seconds';

  @override
  String get fakeCallDelayRangeHint => 'Choose from 1 to 3600 seconds.';

  @override
  String get fakeCallStart => 'Start countdown';

  @override
  String fakeCallCountdown(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return 'Call starts in $_temp0.';
  }

  @override
  String get fakeCallIncoming => 'Incoming call';

  @override
  String get fakeCallAnswer => 'Answer';

  @override
  String get fakeCallDecline => 'Decline';

  @override
  String get fakeCallEnd => 'End call';

  @override
  String fakeCallDuration(String time) {
    return 'Call duration: $time';
  }

  @override
  String get fakeCallBackgroundNotice =>
      'The scheduled call timer ended while the app was in the background. No system notification was sent.';

  @override
  String get fakeCallNameRequired => 'Enter a caller name.';

  @override
  String get fakeCallDefaultName => 'Incoming call';

  @override
  String get fakeCallDelayInvalid => 'Enter a delay from 1 to 3600 seconds.';

  @override
  String get fakeCallSaveError =>
      'Your call settings could not be saved on this device.';

  @override
  String get meetingPointTitle => 'Meeting point';

  @override
  String get meetingPointIntro =>
      'Set both starting locations and the departure time. Estimates are approximate and based on straight-line walking only.';

  @override
  String get meetingPointFirst => 'First location';

  @override
  String get meetingPointSecond => 'Second location';

  @override
  String get meetingPointLocationNotSet => 'No location selected.';

  @override
  String get meetingPointMyLocation => 'Use my current location';

  @override
  String get meetingPointSelectMap => 'Choose on map';

  @override
  String get meetingPointCodeLabel => 'Shareable location code';

  @override
  String get meetingPointCodeHint =>
      'Enter the code shared by the other person';

  @override
  String get meetingPointCodeApply => 'Use code';

  @override
  String get meetingPointCodeShare => 'Share selected location code';

  @override
  String get meetingPointCodeCopied => 'Location code copied.';

  @override
  String get meetingPointCodeInvalid =>
      'This location code is invalid. Check it and try again.';

  @override
  String get meetingPointMissingFirst =>
      'Choose the first location to continue.';

  @override
  String get meetingPointMissingBoth =>
      'Choose both locations before calculating suggestions.';

  @override
  String get meetingPointDeparture => 'Departure time';

  @override
  String get meetingPointChooseDeparture => 'Change departure time';

  @override
  String get meetingPointFind => 'Find best meeting points';

  @override
  String get meetingPointNoStations =>
      'No stations with verified coordinates are available near these locations, so no suggestion can be calculated.';

  @override
  String get meetingPointStationsUnavailable =>
      'The meeting-point stations could not be loaded.';

  @override
  String get meetingPointApproximate =>
      'Approximate straight-line walking estimate';

  @override
  String get meetingPointWalkOnly =>
      'Transit arrival times are unavailable from the trip data; only approximate walking times are shown.';

  @override
  String get meetingPointMapFirst => 'First location';

  @override
  String get meetingPointMapSecond => 'Second location';

  @override
  String get meetingPointMapStation => 'Meeting station';

  @override
  String meetingPointArrivalFirst(String time) {
    return 'First location arrival: $time';
  }

  @override
  String meetingPointArrivalSecond(String time) {
    return 'Second location arrival: $time';
  }

  @override
  String meetingPointWaiting(int minutes) {
    return 'Estimated waiting difference: $minutes min';
  }

  @override
  String meetingPointLatest(String time) {
    return 'Latest expected arrival: $time';
  }

  @override
  String get meetingPointShareSuggestion => 'Share suggestion on WhatsApp';

  @override
  String get meetingPointCopySuggestion => 'Copy message';

  @override
  String get meetingPointWhatsAppUnavailable =>
      'WhatsApp could not be opened. You can copy and share the message manually.';

  @override
  String get meetingPointCopySuccess => 'Message copied.';

  @override
  String get meetingPointCopyFailure => 'The message could not be copied.';

  @override
  String meetingPointShareText(String station, String arrival) {
    return 'Suggested meeting point: $station\nExpected arrival: $arrival\nThis is an approximate walking-only estimate.';
  }

  @override
  String get safeTripMode => 'Rank trips by estimated safety';

  @override
  String get safeTripModeHint =>
      'Approximate ranking based on walking, departure time, and station source; it is not a safety guarantee.';

  @override
  String safetyScoreLabel(int score) {
    return 'Estimated safety: $score/100';
  }

  @override
  String get safetyConfidenceHigh => 'High confidence';

  @override
  String get safetyConfidenceMedium => 'Medium confidence';

  @override
  String get safetyConfidenceLow => 'Low confidence';

  @override
  String get safetyDisclaimer =>
      'This is an estimate based on available data, not a guarantee of safety.';

  @override
  String get safetyUnavailableDetails =>
      'Driver ratings and live lighting are unavailable without verified server data.';

  @override
  String get safetyFactorWalking => 'Walk to nearest station';

  @override
  String get safetyFactorTime => 'Departure time';

  @override
  String get safetyFactorStation => 'Selected station data source';

  @override
  String get safetyFactorLighting => 'Selected station lighting';

  @override
  String get safetyUnknown => 'Unknown';

  @override
  String safetyWalkingDistance(int meters) {
    return '$meters m';
  }

  @override
  String get safetyDaytime => 'Daytime';

  @override
  String get safetyNight => 'Night';

  @override
  String get safetyLit => 'Reported as lit in the data';

  @override
  String get safetyUnlit => 'Reported as unlit in the data';

  @override
  String get safetyStationSources => 'Station data sources';

  @override
  String get feedbackTitle => 'Rate a recent trip';

  @override
  String get feedbackMenuTitle => 'Feedback';

  @override
  String get feedbackOpenForm => 'Rate a trip';

  @override
  String get feedbackLatestTrip => 'Latest trip';

  @override
  String get feedbackAdminTitle => 'Passenger feedback';

  @override
  String get feedbackIntro =>
      'Feedback is saved on this device first and is not currently sent to a server.';

  @override
  String get feedbackChooseTrip => 'Choose a trip from your history';

  @override
  String get feedbackNoRecentTrips => 'There are no recent trips to rate.';

  @override
  String get feedbackTripUnavailable =>
      'Station data for this trip is unavailable.';

  @override
  String get feedbackRating => 'Rate the trip from one to five stars';

  @override
  String feedbackRatingLabel(int rating) {
    return 'Rating: $rating out of 5';
  }

  @override
  String get feedbackDriverQuestion => 'Was the driver good?';

  @override
  String get feedbackDriverGood => 'Yes';

  @override
  String get feedbackDriverNo => 'No';

  @override
  String get feedbackDriverNotApplicable => 'Not applicable';

  @override
  String get feedbackIssueQuestion => 'Was there an issue?';

  @override
  String get feedbackIssueCrowded => 'Crowding';

  @override
  String get feedbackIssueReckless => 'Reckless driving';

  @override
  String get feedbackIssueAirConditioning => 'Air conditioning';

  @override
  String get feedbackIssueDarkStation => 'Dark station';

  @override
  String get feedbackIssueNewRoute => 'Suggest a new route';

  @override
  String get feedbackAffectedStation => 'Station related to the feedback';

  @override
  String get feedbackLineOptional => 'Line (optional)';

  @override
  String get feedbackLineUnknown => 'Not specified';

  @override
  String get feedbackNote => 'Short note (optional)';

  @override
  String get feedbackNoteHint =>
      'Add brief details without personal information.';

  @override
  String get feedbackSubmit => 'Save feedback';

  @override
  String get feedbackLocalNotice =>
      'If sending fails, feedback stays on this device and is sent when the connection returns.';

  @override
  String get feedbackSavedWaiting =>
      'Your feedback was saved and will be sent when service is available.';

  @override
  String get feedbackSaveFailure =>
      'Feedback could not be saved on this device.';

  @override
  String get feedbackSubmitted => 'Your feedback was submitted successfully.';

  @override
  String get adminRatingsTitle => 'Trip ratings';

  @override
  String get adminRatingsEmpty => 'No trip ratings have been submitted yet.';

  @override
  String get feedbackUserLabel => 'User ID';

  @override
  String get feedbackFilters => 'Filter feedback';

  @override
  String get feedbackFilterAll => 'All';

  @override
  String get feedbackFilterIssue => 'Issue';

  @override
  String get feedbackFilterRegion => 'Region';

  @override
  String get feedbackFilterLine => 'Line';

  @override
  String get feedbackNoMatches => 'No feedback matches these filters.';

  @override
  String get feedbackNoMapCoordinates =>
      'Verified station coordinates are not available to map this feedback.';

  @override
  String feedbackAlertTitle(String issue, int count) {
    return '$issue repeated in $count reports';
  }

  @override
  String feedbackAlertGroup(String region, String line) {
    return 'Region: $region · Line: $line';
  }

  @override
  String get trustedContactsTitle => 'Trusted contacts';

  @override
  String get trustedContactsLocalNotice =>
      'Names and numbers are stored on this device only and are not sent to a server.';

  @override
  String get trustedContactsConsentNeeded =>
      'Explicit consent is required before adding a contact.';

  @override
  String get trustedContactsConsentGranted =>
      'Consent is active; contact data stays on this device.';

  @override
  String get trustedContactsConsentTitle => 'Consent to store contacts';

  @override
  String get trustedContactsConsentDescription =>
      'If you agree, names and numbers are stored on this device for opening WhatsApp. No message is sent automatically. You can revoke consent to delete the saved data.';

  @override
  String get trustedContactsConsentAgree => 'I agree';

  @override
  String get trustedContactsAdd => 'Add contact';

  @override
  String get trustedContactsEmpty => 'No contacts yet.';

  @override
  String get trustedContactsRevoke => 'Revoke consent and delete data';

  @override
  String get trustedContactsRevokeTitle => 'Revoke consent?';

  @override
  String get trustedContactsRevokeConfirmation =>
      'All trusted contacts saved on this device will be deleted.';

  @override
  String get trustedContactsName => 'Name';

  @override
  String get trustedContactsPhone => 'Phone number';

  @override
  String get trustedContactsNameRequired => 'Enter a name.';

  @override
  String get trustedContactsPhoneInvalid =>
      'Enter an international phone number with 8 to 15 digits.';

  @override
  String get trustedContactsDuplicate => 'This number is already saved.';

  @override
  String get trustedContactsEdit => 'Edit';

  @override
  String get trustedContactsDelete => 'Delete';

  @override
  String get trustedContactsDeleteTitle => 'Delete contact?';

  @override
  String get trustedContactsDeleteConfirmation =>
      'The saved name and number will be removed from this device.';

  @override
  String get trustedContactsSave => 'Save';

  @override
  String get trustedContactsSaveError =>
      'Contacts could not be saved on this device.';

  @override
  String get safeTripTitle => 'Safe-arrival check-in';

  @override
  String get safeTripLocalLocationNotice =>
      'Location is checked on this device only while this screen is open.';

  @override
  String get safeTripManualSendNotice =>
      'WhatsApp opens a prepared message. The rider must press Send; nothing is sent automatically.';

  @override
  String get safeTripDestinationUnavailable =>
      'Reliable destination coordinates are unavailable in the station data.';

  @override
  String get safeTripStartTracking => 'Start arrival check-in';

  @override
  String get safeTripStopTracking => 'Stop check-in';

  @override
  String safeTripTracking(int minutes) {
    return 'Check-in started. Expected duration: $minutes minutes; an alert appears after an additional 15-minute grace period.';
  }

  @override
  String safeTripArrived(String destination) {
    return 'Reached $destination. You can open a message to let someone know.';
  }

  @override
  String get safeTripLatePrompt =>
      'The expected duration plus 15 minutes has passed. Would you like to open a message?';

  @override
  String get safeTripRecipient => 'Message recipient';

  @override
  String get safeTripNoNumber => 'Choose a recipient in WhatsApp';

  @override
  String get safeTripOpenWhatsApp => 'Open WhatsApp';

  @override
  String get safeTripWhatsAppUnavailable =>
      'WhatsApp could not be opened. You can copy the message and send it manually.';

  @override
  String get safeTripCopyMessage => 'Copy message';

  @override
  String get safeTripMessageCopied => 'Message copied.';

  @override
  String get safeTripCopyFailure => 'The message could not be copied.';

  @override
  String get safeTripLocationUnavailable =>
      'Location is unavailable. Check location permission and service, then try again.';

  @override
  String get safeTripArrivalMessage => 'I arrived safely ✅';

  @override
  String get safeTripLateMessage => 'Still on the way; everything is okay.';
}
