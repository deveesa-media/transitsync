import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('fr'),
    Locale('it'),
  ];

  /// No description provided for @mapStationPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Your nearby station'**
  String get mapStationPromptTitle;

  /// No description provided for @mapStationPromptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose a station'**
  String get mapStationPromptSubtitle;

  /// No description provided for @crowdRatingLegend.
  ///
  /// In en, this message translates to:
  /// **'Station ratings'**
  String get crowdRatingLegend;

  /// No description provided for @crowdGood.
  ///
  /// In en, this message translates to:
  /// **'Good rating'**
  String get crowdGood;

  /// No description provided for @crowdModerate.
  ///
  /// In en, this message translates to:
  /// **'Fair rating'**
  String get crowdModerate;

  /// No description provided for @crowdBad.
  ///
  /// In en, this message translates to:
  /// **'Poor rating'**
  String get crowdBad;

  /// No description provided for @crowdStationAlert.
  ///
  /// In en, this message translates to:
  /// **'Warning: this station has a poor rating: {station}'**
  String crowdStationAlert(String station);

  /// No description provided for @crowdBetterStation.
  ///
  /// In en, this message translates to:
  /// **'Nearby better-rated station: {station} ({distance} m)'**
  String crowdBetterStation(String station, String distance);

  /// No description provided for @crowdNoBetterStation.
  ///
  /// In en, this message translates to:
  /// **'This is the best available station.'**
  String get crowdNoBetterStation;

  /// No description provided for @transportCompareTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare transport'**
  String get transportCompareTitle;

  /// No description provided for @transportTrain.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get transportTrain;

  /// No description provided for @transportMetro.
  ///
  /// In en, this message translates to:
  /// **'Metro'**
  String get transportMetro;

  /// No description provided for @transportCompareFare.
  ///
  /// In en, this message translates to:
  /// **'Verified fare: {amount} {currency}'**
  String transportCompareFare(String amount, String currency);

  /// No description provided for @transportCompareNoFare.
  ///
  /// In en, this message translates to:
  /// **'Price unavailable'**
  String get transportCompareNoFare;

  /// No description provided for @transportCompareDeparture.
  ///
  /// In en, this message translates to:
  /// **'Departure: {time}'**
  String transportCompareDeparture(String time);

  /// No description provided for @transportCompareNoSchedule.
  ///
  /// In en, this message translates to:
  /// **'No verified schedule'**
  String get transportCompareNoSchedule;

  /// No description provided for @transportCompareRecommendation.
  ///
  /// In en, this message translates to:
  /// **'[AI] Recommendation: {mode} — {reason}'**
  String transportCompareRecommendation(String mode, String reason);

  /// No description provided for @transportCompareReason.
  ///
  /// In en, this message translates to:
  /// **'Lowest verified fare with a verified schedule'**
  String get transportCompareReason;

  /// No description provided for @stationMetroName.
  ///
  /// In en, this message translates to:
  /// **'Metro station'**
  String get stationMetroName;

  /// No description provided for @optionTileMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Missing title'**
  String get optionTileMissingTitle;

  /// No description provided for @homeFromPrompt.
  ///
  /// In en, this message translates to:
  /// **'From where?'**
  String get homeFromPrompt;

  /// No description provided for @homeToPrompt.
  ///
  /// In en, this message translates to:
  /// **'To where?'**
  String get homeToPrompt;

  /// No description provided for @homeLinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your lines'**
  String get homeLinesTitle;

  /// No description provided for @homeNearestTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearest station'**
  String get homeNearestTitle;

  /// No description provided for @homeLineStationCount.
  ///
  /// In en, this message translates to:
  /// **'stations {count}'**
  String homeLineStationCount(String count);

  /// No description provided for @meetingPointPrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose a meeting point'**
  String get meetingPointPrompt;

  /// No description provided for @homeOperationalPressureTitle.
  ///
  /// In en, this message translates to:
  /// **'Operational pressure'**
  String get homeOperationalPressureTitle;

  /// No description provided for @homePressureLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Pressure information is unavailable right now.'**
  String get homePressureLoadFailed;

  /// No description provided for @homePressureLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading pressure information…'**
  String get homePressureLoading;

  /// No description provided for @homePressureLow.
  ///
  /// In en, this message translates to:
  /// **'Low pressure'**
  String get homePressureLow;

  /// No description provided for @homePressureMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium pressure'**
  String get homePressureMedium;

  /// No description provided for @homePressureHigh.
  ///
  /// In en, this message translates to:
  /// **'High pressure'**
  String get homePressureHigh;

  /// No description provided for @homePressureUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get homePressureUnknown;

  /// No description provided for @homeScheduledTripsPerHour.
  ///
  /// In en, this message translates to:
  /// **'Scheduled trips per hour: {count}'**
  String homeScheduledTripsPerHour(String count);

  /// No description provided for @homePressureDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'An estimate based on schedules, not a direct measure of passenger crowding.'**
  String get homePressureDisclaimer;

  /// No description provided for @homeNoLinesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No transit lines are available.'**
  String get homeNoLinesAvailable;

  /// No description provided for @settingsMyPlaces.
  ///
  /// In en, this message translates to:
  /// **'My places'**
  String get settingsMyPlaces;

  /// No description provided for @settingsPlacesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} places'**
  String settingsPlacesCount(int count);

  /// No description provided for @mapRegionEgypt.
  ///
  /// In en, this message translates to:
  /// **'Egypt'**
  String get mapRegionEgypt;

  /// No description provided for @mapFilterMetro.
  ///
  /// In en, this message translates to:
  /// **'Metro'**
  String get mapFilterMetro;

  /// No description provided for @mapFilterTrain.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get mapFilterTrain;

  /// No description provided for @mapFilterMonorail.
  ///
  /// In en, this message translates to:
  /// **'Monorail'**
  String get mapFilterMonorail;

  /// No description provided for @mapFilterElectricTrain.
  ///
  /// In en, this message translates to:
  /// **'Electric train'**
  String get mapFilterElectricTrain;

  /// No description provided for @mapFilterBrt.
  ///
  /// In en, this message translates to:
  /// **'BRT'**
  String get mapFilterBrt;

  /// No description provided for @greaterCairo.
  ///
  /// In en, this message translates to:
  /// **'Greater Cairo'**
  String get greaterCairo;

  /// No description provided for @mapPartialStationsNotice.
  ///
  /// In en, this message translates to:
  /// **'Stations currently listed: {count}.'**
  String mapPartialStationsNotice(int count);

  /// No description provided for @mapNoStationsForType.
  ///
  /// In en, this message translates to:
  /// **'No {mode} stations in {city}.'**
  String mapNoStationsForType(String mode, String city);

  /// No description provided for @mapLegend.
  ///
  /// In en, this message translates to:
  /// **'Map legend'**
  String get mapLegend;

  /// No description provided for @mapZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get mapZoomIn;

  /// No description provided for @mapZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get mapZoomOut;

  /// No description provided for @mapFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get mapFullscreen;

  /// No description provided for @mapExitFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get mapExitFullscreen;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'TransitSync'**
  String get appName;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @errorBody.
  ///
  /// In en, this message translates to:
  /// **'Could not load this data. Please try again.'**
  String get errorBody;

  /// No description provided for @tripsServerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The trip service is not responding. Please try again.'**
  String get tripsServerUnavailable;

  /// No description provided for @tripsApiError.
  ///
  /// In en, this message translates to:
  /// **'The trip service returned an error. Please try again.'**
  String get tripsApiError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @retryStations.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retryStations;

  /// No description provided for @stationsLoadedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} stations loaded'**
  String stationsLoadedCount(int count);

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Where are you going today?'**
  String get homeGreeting;

  /// No description provided for @navigationHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navigationHome;

  /// No description provided for @navigationMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get navigationMap;

  /// No description provided for @navigationPlanTrip.
  ///
  /// In en, this message translates to:
  /// **'Plan trip'**
  String get navigationPlanTrip;

  /// No description provided for @navigationProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navigationProfile;

  /// No description provided for @moreTitle.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreTitle;

  /// No description provided for @mapTilesOfflineCache.
  ///
  /// In en, this message translates to:
  /// **'Offline mode: the saved map and stations are available.'**
  String get mapTilesOfflineCache;

  /// No description provided for @mapAutoCacheDescription.
  ///
  /// In en, this message translates to:
  /// **'The map is saved automatically as you browse and will work offline in places you have already viewed.'**
  String get mapAutoCacheDescription;

  /// No description provided for @mapAutoCacheEnabled.
  ///
  /// In en, this message translates to:
  /// **'Automatic map saving is enabled.'**
  String get mapAutoCacheEnabled;

  /// No description provided for @mapAutoCacheUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Automatic offline map saving is unavailable on this platform.'**
  String get mapAutoCacheUnavailable;

  /// No description provided for @mapClearSaved.
  ///
  /// In en, this message translates to:
  /// **'Clear saved map'**
  String get mapClearSaved;

  /// No description provided for @mapCacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Saved map tiles cleared.'**
  String get mapCacheCleared;

  /// No description provided for @mapCacheClearFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not clear the saved map tiles.'**
  String get mapCacheClearFailed;

  /// No description provided for @mapDownloadArea.
  ///
  /// In en, this message translates to:
  /// **'Download map area'**
  String get mapDownloadArea;

  /// No description provided for @mapDownloadMinya.
  ///
  /// In en, this message translates to:
  /// **'Download Minya map for offline use'**
  String get mapDownloadMinya;

  /// No description provided for @mapOfflineMapStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline map status'**
  String get mapOfflineMapStatusTitle;

  /// No description provided for @mapOfflineMapStatus.
  ///
  /// In en, this message translates to:
  /// **'Offline map: {tiles} saved tiles · {megabytes} MB'**
  String mapOfflineMapStatus(int tiles, String megabytes);

  /// No description provided for @mapDownloadEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated: {tiles} tiles, about {megabytes} MB (20 KB per tile).'**
  String mapDownloadEstimate(int tiles, String megabytes);

  /// No description provided for @mapDownloadProgress.
  ///
  /// In en, this message translates to:
  /// **'{percent}% · {tiles} tiles attempted'**
  String mapDownloadProgress(int percent, int tiles);

  /// No description provided for @mapDownloadCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get mapDownloadCancel;

  /// No description provided for @mapDownloadProviderUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Downloads are unavailable. Configure a tile provider that permits storage and downloads; public OSM tiles cannot be bulk-downloaded.'**
  String get mapDownloadProviderUnavailable;

  /// No description provided for @mapDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'The map download failed. Check your connection and try again.'**
  String get mapDownloadFailed;

  /// No description provided for @mapDownloadCompleted.
  ///
  /// In en, this message translates to:
  /// **'The map area is ready for offline use.'**
  String get mapDownloadCompleted;

  /// No description provided for @whereTo.
  ///
  /// In en, this message translates to:
  /// **'Plan a trip'**
  String get whereTo;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @fromLabel.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromLabel;

  /// No description provided for @toLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toLabel;

  /// No description provided for @leaveAt.
  ///
  /// In en, this message translates to:
  /// **'When do you leave?'**
  String get leaveAt;

  /// No description provided for @leaveNow.
  ///
  /// In en, this message translates to:
  /// **'Leave now'**
  String get leaveNow;

  /// No description provided for @chooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get chooseTime;

  /// No description provided for @chooseStation.
  ///
  /// In en, this message translates to:
  /// **'Choose a place'**
  String get chooseStation;

  /// No description provided for @clearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get clearSelection;

  /// No description provided for @searchNoTripsFromStation.
  ///
  /// In en, this message translates to:
  /// **'No trips are available from this station.'**
  String get searchNoTripsFromStation;

  /// No description provided for @searchNoOriginsToStation.
  ///
  /// In en, this message translates to:
  /// **'No trips are available to this station.'**
  String get searchNoOriginsToStation;

  /// No description provided for @chooseBothPlaces.
  ///
  /// In en, this message translates to:
  /// **'Please choose where you start and where you are going.'**
  String get chooseBothPlaces;

  /// No description provided for @searchTrips.
  ///
  /// In en, this message translates to:
  /// **'Find trips'**
  String get searchTrips;

  /// No description provided for @swapPlaces.
  ///
  /// In en, this message translates to:
  /// **'Swap places'**
  String get swapPlaces;

  /// No description provided for @resultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your trips'**
  String get resultsTitle;

  /// No description provided for @fastestTag.
  ///
  /// In en, this message translates to:
  /// **'Fastest'**
  String get fastestTag;

  /// No description provided for @paretoCheapest.
  ///
  /// In en, this message translates to:
  /// **'Cheapest'**
  String get paretoCheapest;

  /// No description provided for @paretoGreenest.
  ///
  /// In en, this message translates to:
  /// **'Greenest'**
  String get paretoGreenest;

  /// No description provided for @paretoFastAndCheap.
  ///
  /// In en, this message translates to:
  /// **'Fast and cheap'**
  String get paretoFastAndCheap;

  /// No description provided for @aiChatPreferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Preference: {preference}'**
  String aiChatPreferenceLabel(String preference);

  /// No description provided for @resultsRouteSemantics.
  ///
  /// In en, this message translates to:
  /// **'Route result, {category}, {duration}'**
  String resultsRouteSemantics(String category, String duration);

  /// No description provided for @resultsRouteDuration.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String resultsRouteDuration(String minutes);

  /// No description provided for @resultsPredictedEta.
  ///
  /// In en, this message translates to:
  /// **'Predicted: {minutes} minutes based on your trip history'**
  String resultsPredictedEta(String minutes);

  /// No description provided for @paretoFewestTransfers.
  ///
  /// In en, this message translates to:
  /// **'Fewest transfers'**
  String get paretoFewestTransfers;

  /// No description provided for @paretoBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get paretoBalanced;

  /// No description provided for @noTrips.
  ///
  /// In en, this message translates to:
  /// **'No trips found. Try another time.'**
  String get noTrips;

  /// No description provided for @journeyNoRoute.
  ///
  /// In en, this message translates to:
  /// **'No route is available for this trip.'**
  String get journeyNoRoute;

  /// No description provided for @journeyTotalPrice.
  ///
  /// In en, this message translates to:
  /// **'Total price: EGP {price}'**
  String journeyTotalPrice(String price);

  /// No description provided for @journeyPriceUpdated.
  ///
  /// In en, this message translates to:
  /// **'Price updated'**
  String get journeyPriceUpdated;

  /// No description provided for @journeyOfflinePrice.
  ///
  /// In en, this message translates to:
  /// **'Offline FINAL price'**
  String get journeyOfflinePrice;

  /// No description provided for @journeyTotalDuration.
  ///
  /// In en, this message translates to:
  /// **'Total time: {duration}'**
  String journeyTotalDuration(String duration);

  /// No description provided for @journeyCarbonEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated CO2 saved vs. car (straight-line): {amount} kg'**
  String journeyCarbonEstimate(String amount);

  /// No description provided for @journeyTotalCarbonEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated total CO2 saved vs. car (straight-line): {amount} kg'**
  String journeyTotalCarbonEstimate(String amount);

  /// No description provided for @journeyCarbonUnavailable.
  ///
  /// In en, this message translates to:
  /// **'CO2 estimate unavailable for this route.'**
  String get journeyCarbonUnavailable;

  /// No description provided for @journeyFareGuidanceOnly.
  ///
  /// In en, this message translates to:
  /// **'Fare guidance only; schedules and journey durations are not verified.'**
  String get journeyFareGuidanceOnly;

  /// No description provided for @journeyFareCheckBooking.
  ///
  /// In en, this message translates to:
  /// **'Check the ENR booking site'**
  String get journeyFareCheckBooking;

  /// No description provided for @journeyFareFirstClass.
  ///
  /// In en, this message translates to:
  /// **'First class: {price}'**
  String journeyFareFirstClass(String price);

  /// No description provided for @journeyFareSecondClass.
  ///
  /// In en, this message translates to:
  /// **'Second class: {price}'**
  String journeyFareSecondClass(String price);

  /// No description provided for @journeyFareFirstTotal.
  ///
  /// In en, this message translates to:
  /// **'First-class total: EGP {price}'**
  String journeyFareFirstTotal(String price);

  /// No description provided for @journeyFareSecondTotal.
  ///
  /// In en, this message translates to:
  /// **'Second-class total: EGP {price}'**
  String journeyFareSecondTotal(String price);

  /// No description provided for @journeyFareFirstTotalUnknown.
  ///
  /// In en, this message translates to:
  /// **'First-class total unavailable; check ENR booking site.'**
  String get journeyFareFirstTotalUnknown;

  /// No description provided for @journeyFareSecondTotalUnknown.
  ///
  /// In en, this message translates to:
  /// **'Second-class total unavailable; check ENR booking site.'**
  String get journeyFareSecondTotalUnknown;

  /// No description provided for @minUnit.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minUnit;

  /// No description provided for @durationShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationShort(int minutes);

  /// No description provided for @waitMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{You wait 1 minute} other{You wait {minutes} minutes}}'**
  String waitMinutes(int minutes);

  /// No description provided for @transfersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No changes} =1{1 change} other{{count} changes}}'**
  String transfersCount(int count);

  /// No description provided for @departsAt.
  ///
  /// In en, this message translates to:
  /// **'Leaves at {time}'**
  String departsAt(String time);

  /// No description provided for @arriveAt.
  ///
  /// In en, this message translates to:
  /// **'Arrive at {time}'**
  String arriveAt(String time);

  /// No description provided for @statusLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get statusLive;

  /// No description provided for @statusScheduled.
  ///
  /// In en, this message translates to:
  /// **'By timetable'**
  String get statusScheduled;

  /// No description provided for @sourceLive.
  ///
  /// In en, this message translates to:
  /// **'live'**
  String get sourceLive;

  /// No description provided for @sourcePredicted.
  ///
  /// In en, this message translates to:
  /// **'estimated'**
  String get sourcePredicted;

  /// No description provided for @crowdLow.
  ///
  /// In en, this message translates to:
  /// **'Plenty of room'**
  String get crowdLow;

  /// No description provided for @crowdMedium.
  ///
  /// In en, this message translates to:
  /// **'Some standing'**
  String get crowdMedium;

  /// No description provided for @crowdHigh.
  ///
  /// In en, this message translates to:
  /// **'Very crowded'**
  String get crowdHigh;

  /// No description provided for @expectedCrowdingLabel.
  ///
  /// In en, this message translates to:
  /// **'Expected crowding (time-based)'**
  String get expectedCrowdingLabel;

  /// No description provided for @expectedCrowdingLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get expectedCrowdingLight;

  /// No description provided for @expectedCrowdingModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get expectedCrowdingModerate;

  /// No description provided for @expectedCrowdingBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get expectedCrowdingBusy;

  /// No description provided for @tripTitle.
  ///
  /// In en, this message translates to:
  /// **'Your trip'**
  String get tripTitle;

  /// No description provided for @stepNumber.
  ///
  /// In en, this message translates to:
  /// **'Step {n}'**
  String stepNumber(int n);

  /// No description provided for @modeMetro.
  ///
  /// In en, this message translates to:
  /// **'Metro'**
  String get modeMetro;

  /// No description provided for @modeWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get modeWalk;

  /// No description provided for @legInstruction.
  ///
  /// In en, this message translates to:
  /// **'Take the {mode} {line} from {origin} to {destination}'**
  String legInstruction(
    String mode,
    String line,
    String origin,
    String destination,
  );

  /// No description provided for @walkInstruction.
  ///
  /// In en, this message translates to:
  /// **'Walk to {destination}'**
  String walkInstruction(String destination);

  /// No description provided for @rateTitle.
  ///
  /// In en, this message translates to:
  /// **'How was the ride?'**
  String get rateTitle;

  /// No description provided for @rateThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you! This helps other riders.'**
  String get rateThanks;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Day mode'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Night mode'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get languageSystem;

  /// No description provided for @languageOptionArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageOptionArabic;

  /// No description provided for @languageOptionEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageOptionEnglish;

  /// No description provided for @languageOptionFrench.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get languageOptionFrench;

  /// No description provided for @languageOptionGerman.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get languageOptionGerman;

  /// No description provided for @languageOptionItalian.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get languageOptionItalian;

  /// No description provided for @largeText.
  ///
  /// In en, this message translates to:
  /// **'Large text'**
  String get largeText;

  /// No description provided for @largeTextHint.
  ///
  /// In en, this message translates to:
  /// **'Makes text bigger everywhere'**
  String get largeTextHint;

  /// No description provided for @adminTitle.
  ///
  /// In en, this message translates to:
  /// **'TransitSync Admin'**
  String get adminTitle;

  /// No description provided for @adminNavTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get adminNavTrips;

  /// No description provided for @adminNavReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get adminNavReports;

  /// No description provided for @adminSidebarMissingCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Missing Coordinates'**
  String get adminSidebarMissingCoordinates;

  /// No description provided for @adminSidebarTrains.
  ///
  /// In en, this message translates to:
  /// **'Trains'**
  String get adminSidebarTrains;

  /// No description provided for @adminTrainRoutesTitle.
  ///
  /// In en, this message translates to:
  /// **'Trains - schedules and fares'**
  String get adminTrainRoutesTitle;

  /// No description provided for @adminExpandSidebar.
  ///
  /// In en, this message translates to:
  /// **'Expand sidebar'**
  String get adminExpandSidebar;

  /// No description provided for @adminCollapseSidebar.
  ///
  /// In en, this message translates to:
  /// **'Collapse sidebar'**
  String get adminCollapseSidebar;

  /// No description provided for @adminWorkspaceLabel.
  ///
  /// In en, this message translates to:
  /// **'WORKSPACE'**
  String get adminWorkspaceLabel;

  /// No description provided for @adminDashboardSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search the dashboard...'**
  String get adminDashboardSearchHint;

  /// No description provided for @adminLastTrips.
  ///
  /// In en, this message translates to:
  /// **'Latest trips'**
  String get adminLastTrips;

  /// No description provided for @adminLastSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Trips in the last 7 days'**
  String get adminLastSevenDays;

  /// No description provided for @adminNoTripActivity.
  ///
  /// In en, this message translates to:
  /// **'No trips were recorded in the last 7 days.'**
  String get adminNoTripActivity;

  /// No description provided for @adminDashboardTrendUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get adminDashboardTrendUnavailable;

  /// No description provided for @adminDashboardFirestoreTotal.
  ///
  /// In en, this message translates to:
  /// **'Total from Firestore'**
  String get adminDashboardFirestoreTotal;

  /// No description provided for @adminDashboardTripCountSource.
  ///
  /// In en, this message translates to:
  /// **'Total documents in trips'**
  String get adminDashboardTripCountSource;

  /// No description provided for @adminDashboardReportCountSource.
  ///
  /// In en, this message translates to:
  /// **'Report records returned by API'**
  String get adminDashboardReportCountSource;

  /// No description provided for @adminDashboardUserCountUnavailable.
  ///
  /// In en, this message translates to:
  /// **'User count source is not connected'**
  String get adminDashboardUserCountUnavailable;

  /// No description provided for @adminViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get adminViewAll;

  /// No description provided for @adminRecordId.
  ///
  /// In en, this message translates to:
  /// **'Record ID'**
  String get adminRecordId;

  /// No description provided for @adminStationCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get adminStationCoordinates;

  /// No description provided for @adminStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get adminStatus;

  /// No description provided for @adminActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get adminActions;

  /// No description provided for @adminStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get adminStatusActive;

  /// No description provided for @adminStatusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get adminStatusInactive;

  /// No description provided for @adminAllOption.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get adminAllOption;

  /// No description provided for @adminStationSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search station name'**
  String get adminStationSearchHint;

  /// No description provided for @adminPageOfPages.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages}'**
  String adminPageOfPages(Object page, Object pages);

  /// No description provided for @adminPreviousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get adminPreviousPage;

  /// No description provided for @adminNextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get adminNextPage;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @navOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get navOverview;

  /// No description provided for @navDemand.
  ///
  /// In en, this message translates to:
  /// **'Demand'**
  String get navDemand;

  /// No description provided for @navLines.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get navLines;

  /// No description provided for @navFleet.
  ///
  /// In en, this message translates to:
  /// **'Fleet'**
  String get navFleet;

  /// No description provided for @navPerformance.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get navPerformance;

  /// No description provided for @kpiPassengers.
  ///
  /// In en, this message translates to:
  /// **'Passengers today'**
  String get kpiPassengers;

  /// No description provided for @kpiAvgWait.
  ///
  /// In en, this message translates to:
  /// **'Average wait'**
  String get kpiAvgWait;

  /// No description provided for @kpiBusyLines.
  ///
  /// In en, this message translates to:
  /// **'Busy lines'**
  String get kpiBusyLines;

  /// No description provided for @kpiFleetUse.
  ///
  /// In en, this message translates to:
  /// **'Fleet use'**
  String get kpiFleetUse;

  /// No description provided for @busiestLines.
  ///
  /// In en, this message translates to:
  /// **'Busiest lines right now'**
  String get busiestLines;

  /// No description provided for @demandTitle.
  ///
  /// In en, this message translates to:
  /// **'Expected passengers by hour'**
  String get demandTitle;

  /// No description provided for @legendPredicted.
  ///
  /// In en, this message translates to:
  /// **'Forecast'**
  String get legendPredicted;

  /// No description provided for @legendActual.
  ///
  /// In en, this message translates to:
  /// **'So far today'**
  String get legendActual;

  /// No description provided for @peakHourLabel.
  ///
  /// In en, this message translates to:
  /// **'Busiest hour: {time}'**
  String peakHourLabel(String time);

  /// No description provided for @loadPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% full'**
  String loadPercent(int percent);

  /// No description provided for @vehiclesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 vehicle} other{{count} vehicles}}'**
  String vehiclesCount(int count);

  /// No description provided for @healthNormal.
  ///
  /// In en, this message translates to:
  /// **'Running normally'**
  String get healthNormal;

  /// No description provided for @healthDelayed.
  ///
  /// In en, this message translates to:
  /// **'Delays'**
  String get healthDelayed;

  /// No description provided for @fleetTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicles per line'**
  String get fleetTitle;

  /// No description provided for @fleetNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get fleetNow;

  /// No description provided for @fleetSuggested.
  ///
  /// In en, this message translates to:
  /// **'TransitSync suggests'**
  String get fleetSuggested;

  /// No description provided for @fleetSummary.
  ///
  /// In en, this message translates to:
  /// **'TransitSync suggests moving {count, plural, =1{1 vehicle} other{{count} vehicles}} between lines.'**
  String fleetSummary(int count);

  /// No description provided for @perfTitle.
  ///
  /// In en, this message translates to:
  /// **'TransitSync vs. the traditional way'**
  String get perfTitle;

  /// No description provided for @perfTraditional.
  ///
  /// In en, this message translates to:
  /// **'Traditional'**
  String get perfTraditional;

  /// No description provided for @perfTransitSync.
  ///
  /// In en, this message translates to:
  /// **'TransitSync'**
  String get perfTransitSync;

  /// No description provided for @metricAvgWait.
  ///
  /// In en, this message translates to:
  /// **'Average wait (min)'**
  String get metricAvgWait;

  /// No description provided for @metricUtilization.
  ///
  /// In en, this message translates to:
  /// **'Vehicle use (%)'**
  String get metricUtilization;

  /// No description provided for @metricCrowded.
  ///
  /// In en, this message translates to:
  /// **'Crowded line-hours'**
  String get metricCrowded;

  /// No description provided for @improvedBy.
  ///
  /// In en, this message translates to:
  /// **'{percent}% better'**
  String improvedBy(int percent);

  /// No description provided for @modeTrain.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get modeTrain;

  /// No description provided for @chooseGovernorate.
  ///
  /// In en, this message translates to:
  /// **'Choose a governorate'**
  String get chooseGovernorate;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchHint;

  /// No description provided for @stationSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for a station'**
  String get stationSearchHint;

  /// No description provided for @chooseCityHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a city'**
  String get chooseCityHint;

  /// No description provided for @placesIn.
  ///
  /// In en, this message translates to:
  /// **'Places in {governorate}'**
  String placesIn(String governorate);

  /// No description provided for @noDataForGovernorate.
  ///
  /// In en, this message translates to:
  /// **'No transit data for this governorate yet.'**
  String get noDataForGovernorate;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData;

  /// No description provided for @exploreMap.
  ///
  /// In en, this message translates to:
  /// **'Explore map'**
  String get exploreMap;

  /// No description provided for @mapTitle.
  ///
  /// In en, this message translates to:
  /// **'Transit map'**
  String get mapTitle;

  /// No description provided for @priceNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Price not available'**
  String get priceNotAvailable;

  /// No description provided for @trainNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Train {number}'**
  String trainNumberLabel(String number);

  /// No description provided for @mapRegion.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get mapRegion;

  /// No description provided for @mapModes.
  ///
  /// In en, this message translates to:
  /// **'Transport types'**
  String get mapModes;

  /// No description provided for @mapStationCount.
  ///
  /// In en, this message translates to:
  /// **'{count} stations'**
  String mapStationCount(int count);

  /// No description provided for @mapLimitedCoverage.
  ///
  /// In en, this message translates to:
  /// **'Limited data'**
  String get mapLimitedCoverage;

  /// No description provided for @mapLineCount.
  ///
  /// In en, this message translates to:
  /// **'{count} mapped lines'**
  String mapLineCount(int count);

  /// No description provided for @mapNoStations.
  ///
  /// In en, this message translates to:
  /// **'No stations of these transport types are available in this region.'**
  String get mapNoStations;

  /// No description provided for @stationEnglishOnly.
  ///
  /// In en, this message translates to:
  /// **'English name only'**
  String get stationEnglishOnly;

  /// No description provided for @stationWithoutName.
  ///
  /// In en, this message translates to:
  /// **'Unnamed station'**
  String get stationWithoutName;

  /// No description provided for @mapNoLineRoutes.
  ///
  /// In en, this message translates to:
  /// **'No line routes are available for this city.'**
  String get mapNoLineRoutes;

  /// No description provided for @mapTilesError.
  ///
  /// In en, this message translates to:
  /// **'Map tiles could not load; stations and lines are still visible.'**
  String get mapTilesError;

  /// No description provided for @mapMeetingPointFirstPrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose the first point on the map.'**
  String get mapMeetingPointFirstPrompt;

  /// No description provided for @mapMeetingPointSecondPrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose the second point on the map.'**
  String get mapMeetingPointSecondPrompt;

  /// No description provided for @mapMeetingPointError.
  ///
  /// In en, this message translates to:
  /// **'Could not find a meeting station.'**
  String get mapMeetingPointError;

  /// No description provided for @mapMeetingPointDistanceFirst.
  ///
  /// In en, this message translates to:
  /// **'Distance from the first point: {distance}'**
  String mapMeetingPointDistanceFirst(String distance);

  /// No description provided for @mapMeetingPointDistanceSecond.
  ///
  /// In en, this message translates to:
  /// **'Distance from the second point: {distance}'**
  String mapMeetingPointDistanceSecond(String distance);

  /// No description provided for @mapDistanceKilometers.
  ///
  /// In en, this message translates to:
  /// **'{distance} km'**
  String mapDistanceKilometers(String distance);

  /// No description provided for @mapDistanceMeters.
  ///
  /// In en, this message translates to:
  /// **'{distance} m'**
  String mapDistanceMeters(int distance);

  /// No description provided for @mapCompareDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance: {distance}'**
  String mapCompareDistance(String distance);

  /// No description provided for @mapCompareWalkingTime.
  ///
  /// In en, this message translates to:
  /// **'Estimated walking time: {minutes} min'**
  String mapCompareWalkingTime(int minutes);

  /// No description provided for @mapComparePrice.
  ///
  /// In en, this message translates to:
  /// **'Price: {price}'**
  String mapComparePrice(String price);

  /// No description provided for @mapStartTrip.
  ///
  /// In en, this message translates to:
  /// **'Start trip'**
  String get mapStartTrip;

  /// No description provided for @mapMeetingPointButton.
  ///
  /// In en, this message translates to:
  /// **'Compare two points'**
  String get mapMeetingPointButton;

  /// No description provided for @mapOfflineNotice.
  ///
  /// In en, this message translates to:
  /// **'Offline mode - stations are available.'**
  String get mapOfflineNotice;

  /// No description provided for @mapOfflineRoadNotice.
  ///
  /// In en, this message translates to:
  /// **'Offline mode - stations are available; street maps may be unavailable.'**
  String get mapOfflineRoadNotice;

  /// No description provided for @mapReload.
  ///
  /// In en, this message translates to:
  /// **'Reload map'**
  String get mapReload;

  /// No description provided for @mapUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Maps are unavailable on this device.'**
  String get mapUnavailable;

  /// No description provided for @mapLoadFailure.
  ///
  /// In en, this message translates to:
  /// **'The map could not load. Check your connection and retry.'**
  String get mapLoadFailure;

  /// No description provided for @mapCancelLoading.
  ///
  /// In en, this message translates to:
  /// **'Cancel loading'**
  String get mapCancelLoading;

  /// No description provided for @mapLoadCancelled.
  ///
  /// In en, this message translates to:
  /// **'Map loading was cancelled.'**
  String get mapLoadCancelled;

  /// No description provided for @mapPickerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for a place or station...'**
  String get mapPickerSearchHint;

  /// No description provided for @mapPickerSearchFailure.
  ///
  /// In en, this message translates to:
  /// **'Address search failed.'**
  String get mapPickerSearchFailure;

  /// No description provided for @mapPickerResolvingAddress.
  ///
  /// In en, this message translates to:
  /// **'Finding the address...'**
  String get mapPickerResolvingAddress;

  /// No description provided for @mapPickerConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm place'**
  String get mapPickerConfirm;

  /// No description provided for @editPlace.
  ///
  /// In en, this message translates to:
  /// **'Edit place'**
  String get editPlace;

  /// No description provided for @placeNameExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. Gym, Grandma\'s house, class'**
  String get placeNameExample;

  /// No description provided for @placeOnMap.
  ///
  /// In en, this message translates to:
  /// **'Location on map'**
  String get placeOnMap;

  /// No description provided for @placeChooseOnMap.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose a location'**
  String get placeChooseOnMap;

  /// No description provided for @placeNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a place name.'**
  String get placeNameRequired;

  /// No description provided for @placeNameLength.
  ///
  /// In en, this message translates to:
  /// **'Place names must be between {min} and {max} characters.'**
  String placeNameLength(int min, int max);

  /// No description provided for @placeSelectOnMap.
  ///
  /// In en, this message translates to:
  /// **'Choose the place on the map first.'**
  String get placeSelectOnMap;

  /// No description provided for @placeOutsideEgypt.
  ///
  /// In en, this message translates to:
  /// **'Choose a location in Egypt.'**
  String get placeOutsideEgypt;

  /// No description provided for @placeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Place not found.'**
  String get placeNotFound;

  /// No description provided for @placeSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved {name}.'**
  String placeSaved(String name);

  /// No description provided for @placeDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete place?'**
  String get placeDeleteTitle;

  /// No description provided for @placeDeleteConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}?'**
  String placeDeleteConfirmation(String name);

  /// No description provided for @placesFixedTitle.
  ///
  /// In en, this message translates to:
  /// **'Fixed places'**
  String get placesFixedTitle;

  /// No description provided for @emptyCustomPlacesTitle.
  ///
  /// In en, this message translates to:
  /// **'No custom places yet'**
  String get emptyCustomPlacesTitle;

  /// No description provided for @emptyCustomPlacesHint.
  ///
  /// In en, this message translates to:
  /// **'Add your gym, class, or another place.'**
  String get emptyCustomPlacesHint;

  /// No description provided for @savedPlacesLimit.
  ///
  /// In en, this message translates to:
  /// **'You can save up to {count} custom places.'**
  String savedPlacesLimit(int count);

  /// No description provided for @nearbyLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'Enable location to find nearby stations.'**
  String get nearbyLocationRequired;

  /// No description provided for @nearbyDistanceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Distance is unavailable until location is enabled.'**
  String get nearbyDistanceUnavailable;

  /// No description provided for @preferencesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load settings: {error}'**
  String preferencesLoadError(String error);

  /// No description provided for @mapOsmAttribution.
  ///
  /// In en, this message translates to:
  /// **'© OpenStreetMap contributors'**
  String get mapOsmAttribution;

  /// No description provided for @mapSourceOfficial.
  ///
  /// In en, this message translates to:
  /// **'Official source'**
  String get mapSourceOfficial;

  /// No description provided for @mapSourceOpenData.
  ///
  /// In en, this message translates to:
  /// **'Open data'**
  String get mapSourceOpenData;

  /// No description provided for @mapSourceOsm.
  ///
  /// In en, this message translates to:
  /// **'OpenStreetMap · community'**
  String get mapSourceOsm;

  /// No description provided for @mapSourceGoogleMaps.
  ///
  /// In en, this message translates to:
  /// **'Google Maps'**
  String get mapSourceGoogleMaps;

  /// No description provided for @noSchedulesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No verified timetable data is available yet, so trip results cannot be displayed.'**
  String get noSchedulesAvailable;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up TransitSync'**
  String get onboardingTitle;

  /// No description provided for @onboardingIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose the options that make your trips easier. You can change them later in Settings.'**
  String get onboardingIntro;

  /// No description provided for @onboardingLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get onboardingLanguageTitle;

  /// No description provided for @onboardingTextSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose text size'**
  String get onboardingTextSizeTitle;

  /// No description provided for @textSizeHint.
  ///
  /// In en, this message translates to:
  /// **'Preview your choice as you change it.'**
  String get textSizeHint;

  /// No description provided for @textPreview.
  ///
  /// In en, this message translates to:
  /// **'A clearer trip starts with the right settings.'**
  String get textPreview;

  /// No description provided for @textSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get textSizeSmall;

  /// No description provided for @textSizeNormal.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get textSizeNormal;

  /// No description provided for @textSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textSizeLarge;

  /// No description provided for @textSizeVeryLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get textSizeVeryLarge;

  /// No description provided for @onboardingThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your appearance'**
  String get onboardingThemeTitle;

  /// No description provided for @themePreviewHint.
  ///
  /// In en, this message translates to:
  /// **'Preview the app style and follow your device if you prefer.'**
  String get themePreviewHint;

  /// No description provided for @onboardingWalkingTitle.
  ///
  /// In en, this message translates to:
  /// **'How do you like to walk?'**
  String get onboardingWalkingTitle;

  /// No description provided for @walkingTimeHint.
  ///
  /// In en, this message translates to:
  /// **'These choices estimate walking time to a station; distance is approximate.'**
  String get walkingTimeHint;

  /// No description provided for @walkingSpeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Walking pace'**
  String get walkingSpeedTitle;

  /// No description provided for @paceSlow.
  ///
  /// In en, this message translates to:
  /// **'Relaxed'**
  String get paceSlow;

  /// No description provided for @paceNormal.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get paceNormal;

  /// No description provided for @paceFast.
  ///
  /// In en, this message translates to:
  /// **'Brisk'**
  String get paceFast;

  /// No description provided for @maxWalkingDistanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Maximum walk to a station'**
  String get maxWalkingDistanceTitle;

  /// No description provided for @walkDistance.
  ///
  /// In en, this message translates to:
  /// **'{meters, plural, other{{meters} m}}'**
  String walkDistance(int meters);

  /// No description provided for @onboardingPlacesTitle.
  ///
  /// In en, this message translates to:
  /// **'Save useful places'**
  String get onboardingPlacesTitle;

  /// No description provided for @onboardingPlacesHint.
  ///
  /// In en, this message translates to:
  /// **'Optional: choose home or work from the existing station list.'**
  String get onboardingPlacesHint;

  /// No description provided for @homePlace.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homePlace;

  /// No description provided for @workPlace.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get workPlace;

  /// No description provided for @onboardingLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Use your location'**
  String get onboardingLocationTitle;

  /// No description provided for @locationRationale.
  ///
  /// In en, this message translates to:
  /// **'Location helps find nearby stations and update walking progress. It stays on this device.'**
  String get locationRationale;

  /// No description provided for @requestLocation.
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get requestLocation;

  /// No description provided for @locationGranted.
  ///
  /// In en, this message translates to:
  /// **'Location permission is ready.'**
  String get locationGranted;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location is unavailable or permission was denied. You can choose a station manually.'**
  String get locationDenied;

  /// No description provided for @chooseManually.
  ///
  /// In en, this message translates to:
  /// **'I’ll choose manually'**
  String get chooseManually;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get onboardingFinish;

  /// No description provided for @settingsFontSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get settingsFontSize;

  /// No description provided for @adminTextScaleSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get adminTextScaleSmall;

  /// No description provided for @adminTextScaleNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get adminTextScaleNormal;

  /// No description provided for @adminTextScaleLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get adminTextScaleLarge;

  /// No description provided for @adminTextScaleExtraLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get adminTextScaleExtraLarge;

  /// No description provided for @settingsWalking.
  ///
  /// In en, this message translates to:
  /// **'Walking preferences'**
  String get settingsWalking;

  /// No description provided for @resetOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Run setup again'**
  String get resetOnboarding;

  /// No description provided for @offlineBannerText.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. Using saved transit data.'**
  String get offlineBannerText;

  /// No description provided for @offlineBannerUpdated.
  ///
  /// In en, this message translates to:
  /// **'Offline mode - last updated: {time}'**
  String offlineBannerUpdated(String time);

  /// No description provided for @offlineBannerNoUpdate.
  ///
  /// In en, this message translates to:
  /// **'Offline mode - no saved update available'**
  String get offlineBannerNoUpdate;

  /// No description provided for @connectionStatusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Network status is unavailable.'**
  String get connectionStatusUnavailable;

  /// No description provided for @savedItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedItemsTitle;

  /// No description provided for @savedItemUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable in the current dataset'**
  String get savedItemUnavailable;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @savedPlacesTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved places'**
  String get savedPlacesTitle;

  /// No description provided for @savedRoutesTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved routes'**
  String get savedRoutesTitle;

  /// No description provided for @recentTripsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent trips'**
  String get recentTripsTitle;

  /// No description provided for @favoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorite stations and lines'**
  String get favoritesTitle;

  /// No description provided for @addPlace.
  ///
  /// In en, this message translates to:
  /// **'Add a place'**
  String get addPlace;

  /// No description provided for @placeName.
  ///
  /// In en, this message translates to:
  /// **'Place name'**
  String get placeName;

  /// No description provided for @emptySavedPlaces.
  ///
  /// In en, this message translates to:
  /// **'No saved places yet.'**
  String get emptySavedPlaces;

  /// No description provided for @emptySavedRoutes.
  ///
  /// In en, this message translates to:
  /// **'No saved routes yet.'**
  String get emptySavedRoutes;

  /// No description provided for @emptyRecentTrips.
  ///
  /// In en, this message translates to:
  /// **'Your recent searches will appear here.'**
  String get emptyRecentTrips;

  /// No description provided for @emptyFavorites.
  ///
  /// In en, this message translates to:
  /// **'No favorite stations or lines yet.'**
  String get emptyFavorites;

  /// No description provided for @saveRoute.
  ///
  /// In en, this message translates to:
  /// **'Save route'**
  String get saveRoute;

  /// No description provided for @routeSaved.
  ///
  /// In en, this message translates to:
  /// **'Route saved for offline access.'**
  String get routeSaved;

  /// No description provided for @clearRecentTrips.
  ///
  /// In en, this message translates to:
  /// **'Clear recent trips'**
  String get clearRecentTrips;

  /// No description provided for @deleteItem.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteItem;

  /// No description provided for @savePlace.
  ///
  /// In en, this message translates to:
  /// **'Save place'**
  String get savePlace;

  /// No description provided for @nearestStationButton.
  ///
  /// In en, this message translates to:
  /// **'Nearest station'**
  String get nearestStationButton;

  /// No description provided for @nearestStationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stations near me'**
  String get nearestStationsTitle;

  /// No description provided for @modeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get modeAll;

  /// No description provided for @locationServicesDisabled.
  ///
  /// In en, this message translates to:
  /// **'Turn on location services or choose a point on the map.'**
  String get locationServicesDisabled;

  /// No description provided for @locationPositionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not read your location. Choose a point on the map.'**
  String get locationPositionUnavailable;

  /// No description provided for @manualLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a location on the map'**
  String get manualLocationTitle;

  /// No description provided for @manualLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to set your starting point.'**
  String get manualLocationHint;

  /// No description provided for @noNearbyStations.
  ///
  /// In en, this message translates to:
  /// **'No stations match this transport filter.'**
  String get noNearbyStations;

  /// No description provided for @distanceEstimate.
  ///
  /// In en, this message translates to:
  /// **'About {meters} m in a straight line'**
  String distanceEstimate(int meters);

  /// No description provided for @walkingDuration.
  ///
  /// In en, this message translates to:
  /// **'About {minutes} min on foot'**
  String walkingDuration(int minutes);

  /// No description provided for @outsideWalkingRange.
  ///
  /// In en, this message translates to:
  /// **'Beyond your preferred walking distance'**
  String get outsideWalkingRange;

  /// No description provided for @arrivalNotification.
  ///
  /// In en, this message translates to:
  /// **'You’ve reached {station}.'**
  String arrivalNotification(String station);

  /// No description provided for @startWalking.
  ///
  /// In en, this message translates to:
  /// **'Walk to station'**
  String get startWalking;

  /// No description provided for @stopWalking.
  ///
  /// In en, this message translates to:
  /// **'Stop walking mode'**
  String get stopWalking;

  /// No description provided for @startTripFromStation.
  ///
  /// In en, this message translates to:
  /// **'Start a trip from here'**
  String get startTripFromStation;

  /// No description provided for @showStationOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show on map'**
  String get showStationOnMap;

  /// No description provided for @stationRegionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Station area information is unavailable; choose a start station manually.'**
  String get stationRegionUnavailable;

  /// No description provided for @mapTilesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Map tiles are unavailable offline. Stations and routes remain visible.'**
  String get mapTilesUnavailable;

  /// No description provided for @aiModelComparisonTitle.
  ///
  /// In en, this message translates to:
  /// **'Model WAPE comparison'**
  String get aiModelComparisonTitle;

  /// No description provided for @aiDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'AI insights'**
  String get aiDashboardTitle;

  /// No description provided for @aiArrivalReportButton.
  ///
  /// In en, this message translates to:
  /// **'The train arrived'**
  String get aiArrivalReportButton;

  /// No description provided for @aiChatWelcome.
  ///
  /// In en, this message translates to:
  /// **'Ask briefly, for example: “Maghagha to Matay” or “nearest station to me”.'**
  String get aiChatWelcome;

  /// No description provided for @aiChatQuickNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest station to me'**
  String get aiChatQuickNearest;

  /// No description provided for @startJourney.
  ///
  /// In en, this message translates to:
  /// **'Start journey'**
  String get startJourney;

  /// No description provided for @aiChatQuickCheapest.
  ///
  /// In en, this message translates to:
  /// **'Cheapest trip'**
  String get aiChatQuickCheapest;

  /// No description provided for @aiChatQuickFastest.
  ///
  /// In en, this message translates to:
  /// **'Fastest trip'**
  String get aiChatQuickFastest;

  /// No description provided for @aiChatStationSuggestions.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t find “{query}”. Did you mean: {stations}?'**
  String aiChatStationSuggestions(String query, String stations);

  /// No description provided for @aiChatNoFinalRoute.
  ///
  /// In en, this message translates to:
  /// **'No verified trip between these stations was found in the trip data.'**
  String get aiChatNoFinalRoute;

  /// No description provided for @carbonImpactEmptyExplainer.
  ///
  /// In en, this message translates to:
  /// **'Record journeys to see your trip count, distance, money saved and CO₂ impact.'**
  String get carbonImpactEmptyExplainer;

  /// No description provided for @aiChatNeedRoute.
  ///
  /// In en, this message translates to:
  /// **'Where are you starting and where do you want to go? Enter both places.'**
  String get aiChatNeedRoute;

  /// Asks for the origin after interpreting a single place as the destination.
  ///
  /// In en, this message translates to:
  /// **'I’ll treat {place} as your destination. Where are you starting from?'**
  String aiChatSinglePlaceDestination(String place);

  /// Asks for the destination after the user states their current location.
  ///
  /// In en, this message translates to:
  /// **'Got it. Your starting point is {place}. Where do you want to go?'**
  String aiChatCurrentPlaceNeedsDestination(String place);

  /// Asks for the destination after the user provides only an origin.
  ///
  /// In en, this message translates to:
  /// **'Got it. Your starting point is {place}. Enter your destination.'**
  String aiChatNeedDestination(String place);

  /// Displays the route endpoints provided by the passenger.
  ///
  /// In en, this message translates to:
  /// **'Start: {origin} · Destination: {destination}'**
  String aiChatRouteEndpoints(String origin, String destination);

  /// No description provided for @aiChatRouteDetailsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Verified line and transfer details are not available for this route.'**
  String get aiChatRouteDetailsUnavailable;

  /// No description provided for @aiChatClarifyFareOrTime.
  ///
  /// In en, this message translates to:
  /// **'Do you mean the fare or the arrival time?'**
  String get aiChatClarifyFareOrTime;

  /// No description provided for @aiChatNearestLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'To find the actual nearest station, enable location permission so the app can use your current location.'**
  String get aiChatNearestLocationRequired;

  /// Shows the nearest station and its straight-line distance from the current location.
  ///
  /// In en, this message translates to:
  /// **'Nearest station in the app data: {station}, about {distance} m away in a straight line.'**
  String aiChatNearestStation(String station, String distance);

  /// No description provided for @aiChatNearestUnavailable.
  ///
  /// In en, this message translates to:
  /// **'There is not enough station data to identify the nearest station right now.'**
  String get aiChatNearestUnavailable;

  /// No description provided for @aiChatLineStatusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'There is no verified live line-status data, so I can’t confirm service or suggest an alternative without reliable data.'**
  String get aiChatLineStatusUnavailable;

  /// No description provided for @aiArrivalReportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Thanks, your actual arrival report was sent.'**
  String get aiArrivalReportSuccess;

  /// No description provided for @aiArrivalReportFailure.
  ///
  /// In en, this message translates to:
  /// **'Could not send the report. Check your connection and try again.'**
  String get aiArrivalReportFailure;

  /// No description provided for @aiDelayReportButton.
  ///
  /// In en, this message translates to:
  /// **'Report a delay'**
  String get aiDelayReportButton;

  /// No description provided for @aiDelayReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a train delay'**
  String get aiDelayReportTitle;

  /// No description provided for @aiDelayMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Delay in minutes'**
  String get aiDelayMinutesLabel;

  /// No description provided for @aiDelayReportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Thanks, your delay report was sent.'**
  String get aiDelayReportSuccess;

  /// No description provided for @aiReportSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get aiReportSubmit;

  /// No description provided for @aiBestModel.
  ///
  /// In en, this message translates to:
  /// **'Lowest WAPE for this period: {model}'**
  String aiBestModel(String model);

  /// No description provided for @aiTestPeriod.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get aiTestPeriod;

  /// No description provided for @aiValidationPeriod.
  ///
  /// In en, this message translates to:
  /// **'Validation'**
  String get aiValidationPeriod;

  /// No description provided for @aiForecastCapacityTitle.
  ///
  /// In en, this message translates to:
  /// **'Predicted demand vs. capacity'**
  String get aiForecastCapacityTitle;

  /// No description provided for @aiForecastUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No hourly forecast or capacity file was provided.'**
  String get aiForecastUnavailable;

  /// No description provided for @aiForecastRunId.
  ///
  /// In en, this message translates to:
  /// **'Forecast run: {runId}'**
  String aiForecastRunId(String runId);

  /// No description provided for @aiForecastModelVersion.
  ///
  /// In en, this message translates to:
  /// **'Model: {model} · {version}'**
  String aiForecastModelVersion(String model, String version);

  /// No description provided for @aiForecastGeneratedAt.
  ///
  /// In en, this message translates to:
  /// **'Generated: {date}'**
  String aiForecastGeneratedAt(String date);

  /// No description provided for @aiForecastWape.
  ///
  /// In en, this message translates to:
  /// **'WAPE: {value}'**
  String aiForecastWape(String value);

  /// No description provided for @aiForecastPredictionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Predictions'**
  String get aiForecastPredictionsTitle;

  /// No description provided for @aiForecastLine.
  ///
  /// In en, this message translates to:
  /// **'Line: {lineId}'**
  String aiForecastLine(String lineId);

  /// No description provided for @aiForecastTargetStart.
  ///
  /// In en, this message translates to:
  /// **'Target time: {date}'**
  String aiForecastTargetStart(String date);

  /// No description provided for @aiForecastHorizonHours.
  ///
  /// In en, this message translates to:
  /// **'Horizon: {hours} hours'**
  String aiForecastHorizonHours(String hours);

  /// No description provided for @aiForecastPredictedPassengers.
  ///
  /// In en, this message translates to:
  /// **'Predicted passengers: {count}'**
  String aiForecastPredictedPassengers(String count);

  /// No description provided for @aiForecastCongestion.
  ///
  /// In en, this message translates to:
  /// **'Relative congestion: {level}'**
  String aiForecastCongestion(String level);

  /// No description provided for @aiForecastConfidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence: {value}'**
  String aiForecastConfidence(String value);

  /// No description provided for @aiForecastRealBadge.
  ///
  /// In en, this message translates to:
  /// **'Real data'**
  String get aiForecastRealBadge;

  /// No description provided for @aiForecastDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Congestion levels are relative estimates, not real occupancy measurements.'**
  String get aiForecastDisclaimer;

  /// No description provided for @aiForecastCongestionLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get aiForecastCongestionLow;

  /// No description provided for @aiForecastCongestionMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get aiForecastCongestionMedium;

  /// No description provided for @aiForecastCongestionHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get aiForecastCongestionHigh;

  /// No description provided for @aiHeatmapTitle.
  ///
  /// In en, this message translates to:
  /// **'Hourly demand heatmap'**
  String get aiHeatmapTitle;

  /// No description provided for @aiHourlyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Hourly, line-level forecast rows are not available yet.'**
  String get aiHourlyUnavailable;

  /// No description provided for @aiRouteFilter.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get aiRouteFilter;

  /// No description provided for @aiPeriodFilter.
  ///
  /// In en, this message translates to:
  /// **'Evaluation period'**
  String get aiPeriodFilter;

  /// No description provided for @aiTrainPeriod.
  ///
  /// In en, this message translates to:
  /// **'Training period: {start} – {end}'**
  String aiTrainPeriod(String start, String end);

  /// No description provided for @aiPeakHour.
  ///
  /// In en, this message translates to:
  /// **'{hour} · {passengers} passengers'**
  String aiPeakHour(String hour, String passengers);

  /// No description provided for @aiAveragePerHour.
  ///
  /// In en, this message translates to:
  /// **'Average per hour: {value}'**
  String aiAveragePerHour(String value);

  /// No description provided for @aiMaxHour.
  ///
  /// In en, this message translates to:
  /// **'Maximum in one hour: {value}'**
  String aiMaxHour(String value);

  /// No description provided for @comparisonTitle.
  ///
  /// In en, this message translates to:
  /// **'Traditional vs. TransitSync'**
  String get comparisonTitle;

  /// No description provided for @transparencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Data transparency'**
  String get transparencyTitle;

  /// No description provided for @sourceBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Transit records by source'**
  String get sourceBreakdownTitle;

  /// No description provided for @sourceCountPercent.
  ///
  /// In en, this message translates to:
  /// **'{count} records · {percent}%'**
  String sourceCountPercent(String count, String percent);

  /// No description provided for @sourceBreakdownNote.
  ///
  /// In en, this message translates to:
  /// **'Percentages count the source field on station, line, and route records; they do not represent passenger data.'**
  String get sourceBreakdownNote;

  /// No description provided for @sourceLicenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Sources and licenses'**
  String get sourceLicenseTitle;

  /// No description provided for @sourceAttribution.
  ///
  /// In en, this message translates to:
  /// **'Attribution'**
  String get sourceAttribution;

  /// No description provided for @shareTrip.
  ///
  /// In en, this message translates to:
  /// **'Share trip'**
  String get shareTrip;

  /// No description provided for @shareOrigin.
  ///
  /// In en, this message translates to:
  /// **'From: {place}'**
  String shareOrigin(String place);

  /// No description provided for @shareDestination.
  ///
  /// In en, this message translates to:
  /// **'To: {place}'**
  String shareDestination(String place);

  /// No description provided for @shareModes.
  ///
  /// In en, this message translates to:
  /// **'Modes: {modes}'**
  String shareModes(String modes);

  /// No description provided for @shareDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration: {minutes} min'**
  String shareDuration(int minutes);

  /// No description provided for @shareImportCode.
  ///
  /// In en, this message translates to:
  /// **'Import code: {code}'**
  String shareImportCode(String code);

  /// No description provided for @importRoute.
  ///
  /// In en, this message translates to:
  /// **'Import route code'**
  String get importRoute;

  /// No description provided for @routeCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Paste a TransitSync route code.'**
  String get routeCodeHint;

  /// No description provided for @invalidRouteCode.
  ///
  /// In en, this message translates to:
  /// **'This route code is invalid or unsupported.'**
  String get invalidRouteCode;

  /// No description provided for @routeImported.
  ///
  /// In en, this message translates to:
  /// **'Route imported and saved for offline access.'**
  String get routeImported;

  /// No description provided for @routeAlreadySaved.
  ///
  /// In en, this message translates to:
  /// **'This route is already saved.'**
  String get routeAlreadySaved;

  /// No description provided for @pasteRouteCode.
  ///
  /// In en, this message translates to:
  /// **'Paste from clipboard'**
  String get pasteRouteCode;

  /// No description provided for @pitchTitle.
  ///
  /// In en, this message translates to:
  /// **'TransitSync at a glance'**
  String get pitchTitle;

  /// No description provided for @pitchProblemTitle.
  ///
  /// In en, this message translates to:
  /// **'The problem'**
  String get pitchProblemTitle;

  /// No description provided for @pitchProblemBody.
  ///
  /// In en, this message translates to:
  /// **'Transit data is fragmented, and the current dataset has no complete timetables.'**
  String get pitchProblemBody;

  /// No description provided for @pitchSolutionTitle.
  ///
  /// In en, this message translates to:
  /// **'The solution'**
  String get pitchSolutionTitle;

  /// No description provided for @pitchBaseline.
  ///
  /// In en, this message translates to:
  /// **'Strongest baseline: {model} · WAPE {wape}%'**
  String pitchBaseline(String model, String wape);

  /// No description provided for @pitchBestModel.
  ///
  /// In en, this message translates to:
  /// **'Best evaluated model: {model} · WAPE {wape}%'**
  String pitchBestModel(String model, String wape);

  /// No description provided for @pitchRelativeImprovement.
  ///
  /// In en, this message translates to:
  /// **'Relative WAPE reduction vs. strongest baseline: {percent}%'**
  String pitchRelativeImprovement(String percent);

  /// No description provided for @pitchNoComparison.
  ///
  /// In en, this message translates to:
  /// **'No comparable test rows are available in the result files.'**
  String get pitchNoComparison;

  /// No description provided for @pitchViewAi.
  ///
  /// In en, this message translates to:
  /// **'View AI insights'**
  String get pitchViewAi;

  /// No description provided for @navPitch.
  ///
  /// In en, this message translates to:
  /// **'Pitch'**
  String get navPitch;

  /// No description provided for @sourceUnknown.
  ///
  /// In en, this message translates to:
  /// **'Source unavailable'**
  String get sourceUnknown;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @carbonTitle.
  ///
  /// In en, this message translates to:
  /// **'Green impact'**
  String get carbonTitle;

  /// No description provided for @carbonStraightLineEstimate.
  ///
  /// In en, this message translates to:
  /// **'Approximate (straight-line)'**
  String get carbonStraightLineEstimate;

  /// No description provided for @carbonEstimateDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'The savings shown use the actual values you enter after your trip.'**
  String get carbonEstimateDisclaimer;

  /// No description provided for @carbonUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Enter the actual trip details to calculate its impact.'**
  String get carbonUnavailable;

  /// No description provided for @carbonSavings.
  ///
  /// In en, this message translates to:
  /// **'Estimate: taking train instead of car is approximately {amount} kg CO2 less'**
  String carbonSavings(String amount);

  /// No description provided for @carbonAdded.
  ///
  /// In en, this message translates to:
  /// **'Estimated extra emissions versus a private car: {amount} kg CO2e'**
  String carbonAdded(String amount);

  /// No description provided for @carbonTreeEquivalent.
  ///
  /// In en, this message translates to:
  /// **'About {count} urban tree-years of CO2 uptake'**
  String carbonTreeEquivalent(String count);

  /// No description provided for @carbonRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Record a completed trip'**
  String get carbonRecordTitle;

  /// No description provided for @carbonRecordConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Enter the actual distance, duration, ticket fare, and car or taxi fare for the same distance.'**
  String get carbonRecordConfirmation;

  /// No description provided for @carbonRecordTrip.
  ///
  /// In en, this message translates to:
  /// **'I completed this trip'**
  String get carbonRecordTrip;

  /// No description provided for @carbonActualValuesHint.
  ///
  /// In en, this message translates to:
  /// **'After finishing the trip, enter the actual values. Missing values are never estimated.'**
  String get carbonActualValuesHint;

  /// No description provided for @carbonActualDistance.
  ///
  /// In en, this message translates to:
  /// **'Actual distance traveled (km)'**
  String get carbonActualDistance;

  /// No description provided for @carbonActualDuration.
  ///
  /// In en, this message translates to:
  /// **'Actual trip time (minutes)'**
  String get carbonActualDuration;

  /// No description provided for @carbonTicketFare.
  ///
  /// In en, this message translates to:
  /// **'Ticket fare paid (EGP)'**
  String get carbonTicketFare;

  /// No description provided for @carbonAlternativeFareInput.
  ///
  /// In en, this message translates to:
  /// **'Car/taxi fare for the same distance (EGP)'**
  String get carbonAlternativeFareInput;

  /// No description provided for @carbonSaveCompletedTrip.
  ///
  /// In en, this message translates to:
  /// **'Save trip impact'**
  String get carbonSaveCompletedTrip;

  /// No description provided for @carbonMoneySaved.
  ///
  /// In en, this message translates to:
  /// **'Money saved vs car/taxi: {amount} EGP'**
  String carbonMoneySaved(String amount);

  /// No description provided for @carbonMoneyExtra.
  ///
  /// In en, this message translates to:
  /// **'Spent {amount} EGP more than the car/taxi fare'**
  String carbonMoneyExtra(String amount);

  /// No description provided for @carbonCo2Saved.
  ///
  /// In en, this message translates to:
  /// **'CO2 saved: {amount} kg'**
  String carbonCo2Saved(String amount);

  /// No description provided for @carbonCo2Unavailable.
  ///
  /// In en, this message translates to:
  /// **'CO2 savings are unavailable because this mode has no verified emission factor.'**
  String get carbonCo2Unavailable;

  /// No description provided for @carbonTripDuration.
  ///
  /// In en, this message translates to:
  /// **'Trip time: {minutes} minutes'**
  String carbonTripDuration(String minutes);

  /// No description provided for @carbonTicketPaid.
  ///
  /// In en, this message translates to:
  /// **'Ticket paid: {amount} EGP'**
  String carbonTicketPaid(String amount);

  /// No description provided for @carbonAlternativeFare.
  ///
  /// In en, this message translates to:
  /// **'Car/taxi comparison: {amount} EGP'**
  String carbonAlternativeFare(String amount);

  /// No description provided for @carbonPositiveValueRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a number greater than zero.'**
  String get carbonPositiveValueRequired;

  /// No description provided for @carbonFareValueRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid fare of zero or more.'**
  String get carbonFareValueRequired;

  /// No description provided for @carbonDurationValueRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number of minutes.'**
  String get carbonDurationValueRequired;

  /// No description provided for @carbonRecordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Trip added to your on-device Green Impact.'**
  String get carbonRecordSuccess;

  /// No description provided for @carbonAlreadyRecorded.
  ///
  /// In en, this message translates to:
  /// **'This trip has already been recorded.'**
  String get carbonAlreadyRecorded;

  /// No description provided for @carbonRecordFailure.
  ///
  /// In en, this message translates to:
  /// **'The trip could not be saved locally. Check device storage and try again.'**
  String get carbonRecordFailure;

  /// No description provided for @carbonLedgerError.
  ///
  /// In en, this message translates to:
  /// **'Your local Green Impact data could not be read.'**
  String get carbonLedgerError;

  /// No description provided for @carbonHowCalculated.
  ///
  /// In en, this message translates to:
  /// **'How we estimate'**
  String get carbonHowCalculated;

  /// No description provided for @carbonFormula.
  ///
  /// In en, this message translates to:
  /// **'Money saved = car/taxi fare − ticket fare. CO2 saved = actual distance × (car emission factor − transit emission factor).'**
  String get carbonFormula;

  /// No description provided for @carbonFactorsSource.
  ///
  /// In en, this message translates to:
  /// **'CO2 estimate uses UK DESNZ / DEFRA 2024 per-passenger-kilometre factors.'**
  String get carbonFactorsSource;

  /// No description provided for @carbonImpactTitle.
  ///
  /// In en, this message translates to:
  /// **'My Green Impact'**
  String get carbonImpactTitle;

  /// No description provided for @myImpactTitle.
  ///
  /// In en, this message translates to:
  /// **'My Impact'**
  String get myImpactTitle;

  /// No description provided for @communityImpactTitle.
  ///
  /// In en, this message translates to:
  /// **'Our Impact'**
  String get communityImpactTitle;

  /// No description provided for @myImpactCo2Saved.
  ///
  /// In en, this message translates to:
  /// **'CO2 saved'**
  String get myImpactCo2Saved;

  /// No description provided for @myImpactCo2Amount.
  ///
  /// In en, this message translates to:
  /// **'{amount} kg CO2'**
  String myImpactCo2Amount(String amount);

  /// No description provided for @carbonJourneyCount.
  ///
  /// In en, this message translates to:
  /// **'{count} recorded trips'**
  String carbonJourneyCount(String count);

  /// No description provided for @carbonDistanceTotal.
  ///
  /// In en, this message translates to:
  /// **'Total distance: {amount} km'**
  String carbonDistanceTotal(String amount);

  /// No description provided for @carbonShareText.
  ///
  /// In en, this message translates to:
  /// **'TransitSync carbon estimate: approximately {amount} kg CO2 less'**
  String carbonShareText(String amount);

  /// No description provided for @carbonShareAction.
  ///
  /// In en, this message translates to:
  /// **'Share your impact'**
  String get carbonShareAction;

  /// No description provided for @myImpactShareText.
  ///
  /// In en, this message translates to:
  /// **'TransitSync estimate: {tripCount} trips, {co2Saved} kg CO2 difference'**
  String myImpactShareText(String savedEgp, String tripCount, String co2Saved);

  /// No description provided for @carbonTotal.
  ///
  /// In en, this message translates to:
  /// **'Recorded estimated net impact: {amount} kg CO2e'**
  String carbonTotal(String amount);

  /// No description provided for @carbonImpactEmpty.
  ///
  /// In en, this message translates to:
  /// **'No journeys have been recorded yet.'**
  String get carbonImpactEmpty;

  /// No description provided for @cityCarbonTitle.
  ///
  /// In en, this message translates to:
  /// **'City-wide green impact'**
  String get cityCarbonTitle;

  /// No description provided for @feedbackStationsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Station details for this trip are unavailable. Feedback cannot be submitted.'**
  String get feedbackStationsUnavailable;

  /// No description provided for @nearestStationOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'The nearest transit station is {distance} km away, beyond the 10 km coverage range. Station data may be incomplete.'**
  String nearestStationOutOfRange(String distance);

  /// No description provided for @chooseStationManually.
  ///
  /// In en, this message translates to:
  /// **'Choose a station manually'**
  String get chooseStationManually;

  /// No description provided for @helpAddYourStation.
  ///
  /// In en, this message translates to:
  /// **'Help us add your station'**
  String get helpAddYourStation;

  /// No description provided for @helpAddStationOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open OpenStreetMap. Please try again later.'**
  String get helpAddStationOpenFailed;

  /// No description provided for @fakeCallMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Fake Call'**
  String get fakeCallMenuTitle;

  /// No description provided for @fakeCallMenuSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap to place a fake call'**
  String get fakeCallMenuSubtitle;

  /// No description provided for @fakeCallEmergencyButton.
  ///
  /// In en, this message translates to:
  /// **'Emergency fake call'**
  String get fakeCallEmergencyButton;

  /// No description provided for @safetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get safetyTitle;

  /// No description provided for @fakeCallButton.
  ///
  /// In en, this message translates to:
  /// **'Schedule a call'**
  String get fakeCallButton;

  /// No description provided for @fakeCallSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up a scheduled call'**
  String get fakeCallSetupTitle;

  /// No description provided for @fakeCallSetupHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a caller label and delay. Settings stay on this device.'**
  String get fakeCallSetupHint;

  /// No description provided for @fakeCallCallerName.
  ///
  /// In en, this message translates to:
  /// **'Caller name'**
  String get fakeCallCallerName;

  /// No description provided for @fakeCallDelay.
  ///
  /// In en, this message translates to:
  /// **'Delay in seconds'**
  String get fakeCallDelay;

  /// No description provided for @fakeCallDelayRangeHint.
  ///
  /// In en, this message translates to:
  /// **'Choose from 1 to 3600 seconds.'**
  String get fakeCallDelayRangeHint;

  /// No description provided for @fakeCallStart.
  ///
  /// In en, this message translates to:
  /// **'Start countdown'**
  String get fakeCallStart;

  /// No description provided for @fakeCallCountdown.
  ///
  /// In en, this message translates to:
  /// **'Call starts in {seconds, plural, =1{1 second} other{{seconds} seconds}}.'**
  String fakeCallCountdown(int seconds);

  /// No description provided for @fakeCallIncoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming call'**
  String get fakeCallIncoming;

  /// No description provided for @fakeCallAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get fakeCallAnswer;

  /// No description provided for @fakeCallDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get fakeCallDecline;

  /// No description provided for @fakeCallEnd.
  ///
  /// In en, this message translates to:
  /// **'End call'**
  String get fakeCallEnd;

  /// No description provided for @fakeCallDuration.
  ///
  /// In en, this message translates to:
  /// **'Call duration: {time}'**
  String fakeCallDuration(String time);

  /// No description provided for @fakeCallBackgroundNotice.
  ///
  /// In en, this message translates to:
  /// **'The scheduled call timer ended while the app was in the background. No system notification was sent.'**
  String get fakeCallBackgroundNotice;

  /// No description provided for @fakeCallNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a caller name.'**
  String get fakeCallNameRequired;

  /// No description provided for @fakeCallDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Incoming call'**
  String get fakeCallDefaultName;

  /// No description provided for @fakeCallDelayInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a delay from 1 to 3600 seconds.'**
  String get fakeCallDelayInvalid;

  /// No description provided for @fakeCallSaveError.
  ///
  /// In en, this message translates to:
  /// **'Your call settings could not be saved on this device.'**
  String get fakeCallSaveError;

  /// No description provided for @meetingPointTitle.
  ///
  /// In en, this message translates to:
  /// **'Meeting point'**
  String get meetingPointTitle;

  /// No description provided for @meetingPointIntro.
  ///
  /// In en, this message translates to:
  /// **'Set both starting locations and the departure time. Estimates are approximate and based on straight-line walking only.'**
  String get meetingPointIntro;

  /// No description provided for @meetingPointFirst.
  ///
  /// In en, this message translates to:
  /// **'First location'**
  String get meetingPointFirst;

  /// No description provided for @meetingPointSecond.
  ///
  /// In en, this message translates to:
  /// **'Second location'**
  String get meetingPointSecond;

  /// No description provided for @meetingPointLocationNotSet.
  ///
  /// In en, this message translates to:
  /// **'No location selected.'**
  String get meetingPointLocationNotSet;

  /// No description provided for @meetingPointMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get meetingPointMyLocation;

  /// No description provided for @meetingPointSelectMap.
  ///
  /// In en, this message translates to:
  /// **'Choose on map'**
  String get meetingPointSelectMap;

  /// No description provided for @meetingPointCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Shareable location code'**
  String get meetingPointCodeLabel;

  /// No description provided for @meetingPointCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the code shared by the other person'**
  String get meetingPointCodeHint;

  /// No description provided for @meetingPointCodeApply.
  ///
  /// In en, this message translates to:
  /// **'Use code'**
  String get meetingPointCodeApply;

  /// No description provided for @meetingPointCodeShare.
  ///
  /// In en, this message translates to:
  /// **'Share selected location code'**
  String get meetingPointCodeShare;

  /// No description provided for @meetingPointCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Location code copied.'**
  String get meetingPointCodeCopied;

  /// No description provided for @meetingPointCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'This location code is invalid. Check it and try again.'**
  String get meetingPointCodeInvalid;

  /// No description provided for @meetingPointMissingFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose the first location to continue.'**
  String get meetingPointMissingFirst;

  /// No description provided for @meetingPointMissingBoth.
  ///
  /// In en, this message translates to:
  /// **'Choose both locations before calculating suggestions.'**
  String get meetingPointMissingBoth;

  /// No description provided for @meetingPointDeparture.
  ///
  /// In en, this message translates to:
  /// **'Departure time'**
  String get meetingPointDeparture;

  /// No description provided for @meetingPointChooseDeparture.
  ///
  /// In en, this message translates to:
  /// **'Change departure time'**
  String get meetingPointChooseDeparture;

  /// No description provided for @meetingPointFind.
  ///
  /// In en, this message translates to:
  /// **'Find best meeting points'**
  String get meetingPointFind;

  /// No description provided for @meetingPointNoStations.
  ///
  /// In en, this message translates to:
  /// **'No stations with verified coordinates are available near these locations, so no suggestion can be calculated.'**
  String get meetingPointNoStations;

  /// No description provided for @meetingPointStationsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The meeting-point stations could not be loaded.'**
  String get meetingPointStationsUnavailable;

  /// No description provided for @meetingPointApproximate.
  ///
  /// In en, this message translates to:
  /// **'Approximate straight-line walking estimate'**
  String get meetingPointApproximate;

  /// No description provided for @meetingPointWalkOnly.
  ///
  /// In en, this message translates to:
  /// **'Transit arrival times are unavailable from the trip data; only approximate walking times are shown.'**
  String get meetingPointWalkOnly;

  /// No description provided for @meetingPointMapFirst.
  ///
  /// In en, this message translates to:
  /// **'First location'**
  String get meetingPointMapFirst;

  /// No description provided for @meetingPointMapSecond.
  ///
  /// In en, this message translates to:
  /// **'Second location'**
  String get meetingPointMapSecond;

  /// No description provided for @meetingPointMapStation.
  ///
  /// In en, this message translates to:
  /// **'Meeting station'**
  String get meetingPointMapStation;

  /// No description provided for @meetingPointArrivalFirst.
  ///
  /// In en, this message translates to:
  /// **'First location arrival: {time}'**
  String meetingPointArrivalFirst(String time);

  /// No description provided for @meetingPointArrivalSecond.
  ///
  /// In en, this message translates to:
  /// **'Second location arrival: {time}'**
  String meetingPointArrivalSecond(String time);

  /// No description provided for @meetingPointWaiting.
  ///
  /// In en, this message translates to:
  /// **'Estimated waiting difference: {minutes} min'**
  String meetingPointWaiting(int minutes);

  /// No description provided for @meetingPointLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest expected arrival: {time}'**
  String meetingPointLatest(String time);

  /// No description provided for @meetingPointShareSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Share suggestion on WhatsApp'**
  String get meetingPointShareSuggestion;

  /// No description provided for @meetingPointCopySuggestion.
  ///
  /// In en, this message translates to:
  /// **'Copy message'**
  String get meetingPointCopySuggestion;

  /// No description provided for @meetingPointWhatsAppUnavailable.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp could not be opened. You can copy and share the message manually.'**
  String get meetingPointWhatsAppUnavailable;

  /// No description provided for @meetingPointCopySuccess.
  ///
  /// In en, this message translates to:
  /// **'Message copied.'**
  String get meetingPointCopySuccess;

  /// No description provided for @meetingPointCopyFailure.
  ///
  /// In en, this message translates to:
  /// **'The message could not be copied.'**
  String get meetingPointCopyFailure;

  /// No description provided for @meetingPointShareText.
  ///
  /// In en, this message translates to:
  /// **'Suggested meeting point: {station}\nExpected arrival: {arrival}\nThis is an approximate walking-only estimate.'**
  String meetingPointShareText(String station, String arrival);

  /// No description provided for @safeTripMode.
  ///
  /// In en, this message translates to:
  /// **'Rank trips by estimated safety'**
  String get safeTripMode;

  /// No description provided for @safeTripModeHint.
  ///
  /// In en, this message translates to:
  /// **'Approximate ranking based on walking, departure time, and station source; it is not a safety guarantee.'**
  String get safeTripModeHint;

  /// No description provided for @safetyScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated safety: {score}/100'**
  String safetyScoreLabel(int score);

  /// No description provided for @safetyConfidenceHigh.
  ///
  /// In en, this message translates to:
  /// **'High confidence'**
  String get safetyConfidenceHigh;

  /// No description provided for @safetyConfidenceMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium confidence'**
  String get safetyConfidenceMedium;

  /// No description provided for @safetyConfidenceLow.
  ///
  /// In en, this message translates to:
  /// **'Low confidence'**
  String get safetyConfidenceLow;

  /// No description provided for @safetyDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This is an estimate based on available data, not a guarantee of safety.'**
  String get safetyDisclaimer;

  /// No description provided for @safetyUnavailableDetails.
  ///
  /// In en, this message translates to:
  /// **'Driver ratings and live lighting are unavailable without verified server data.'**
  String get safetyUnavailableDetails;

  /// No description provided for @safetyFactorWalking.
  ///
  /// In en, this message translates to:
  /// **'Walk to nearest station'**
  String get safetyFactorWalking;

  /// No description provided for @safetyFactorTime.
  ///
  /// In en, this message translates to:
  /// **'Departure time'**
  String get safetyFactorTime;

  /// No description provided for @safetyFactorStation.
  ///
  /// In en, this message translates to:
  /// **'Selected station data source'**
  String get safetyFactorStation;

  /// No description provided for @safetyFactorLighting.
  ///
  /// In en, this message translates to:
  /// **'Selected station lighting'**
  String get safetyFactorLighting;

  /// No description provided for @safetyUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get safetyUnknown;

  /// No description provided for @safetyWalkingDistance.
  ///
  /// In en, this message translates to:
  /// **'{meters} m'**
  String safetyWalkingDistance(int meters);

  /// No description provided for @safetyDaytime.
  ///
  /// In en, this message translates to:
  /// **'Daytime'**
  String get safetyDaytime;

  /// No description provided for @safetyNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get safetyNight;

  /// No description provided for @safetyLit.
  ///
  /// In en, this message translates to:
  /// **'Reported as lit in the data'**
  String get safetyLit;

  /// No description provided for @safetyUnlit.
  ///
  /// In en, this message translates to:
  /// **'Reported as unlit in the data'**
  String get safetyUnlit;

  /// No description provided for @safetyStationSources.
  ///
  /// In en, this message translates to:
  /// **'Station data sources'**
  String get safetyStationSources;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate a recent trip'**
  String get feedbackTitle;

  /// No description provided for @feedbackMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedbackMenuTitle;

  /// No description provided for @feedbackOpenForm.
  ///
  /// In en, this message translates to:
  /// **'Rate a trip'**
  String get feedbackOpenForm;

  /// No description provided for @feedbackLatestTrip.
  ///
  /// In en, this message translates to:
  /// **'Latest trip'**
  String get feedbackLatestTrip;

  /// No description provided for @feedbackAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Passenger feedback'**
  String get feedbackAdminTitle;

  /// No description provided for @feedbackIntro.
  ///
  /// In en, this message translates to:
  /// **'Feedback is sent to admin.'**
  String get feedbackIntro;

  /// No description provided for @feedbackChooseTrip.
  ///
  /// In en, this message translates to:
  /// **'Choose a trip from your history'**
  String get feedbackChooseTrip;

  /// No description provided for @feedbackNoRecentTrips.
  ///
  /// In en, this message translates to:
  /// **'There are no recent trips to rate.'**
  String get feedbackNoRecentTrips;

  /// No description provided for @feedbackTripUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Station data for this trip is unavailable.'**
  String get feedbackTripUnavailable;

  /// No description provided for @feedbackRating.
  ///
  /// In en, this message translates to:
  /// **'Rate the trip from one to five stars'**
  String get feedbackRating;

  /// No description provided for @feedbackRatingLabel.
  ///
  /// In en, this message translates to:
  /// **'Rating: {rating} out of 5'**
  String feedbackRatingLabel(int rating);

  /// No description provided for @feedbackDriverQuestion.
  ///
  /// In en, this message translates to:
  /// **'Was the driver good?'**
  String get feedbackDriverQuestion;

  /// No description provided for @feedbackDriverGood.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get feedbackDriverGood;

  /// No description provided for @feedbackDriverNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get feedbackDriverNo;

  /// No description provided for @feedbackDriverNotApplicable.
  ///
  /// In en, this message translates to:
  /// **'Not applicable'**
  String get feedbackDriverNotApplicable;

  /// No description provided for @feedbackIssueQuestion.
  ///
  /// In en, this message translates to:
  /// **'Was there an issue?'**
  String get feedbackIssueQuestion;

  /// No description provided for @feedbackIssueCrowded.
  ///
  /// In en, this message translates to:
  /// **'Crowding'**
  String get feedbackIssueCrowded;

  /// No description provided for @feedbackIssueReckless.
  ///
  /// In en, this message translates to:
  /// **'Reckless driving'**
  String get feedbackIssueReckless;

  /// No description provided for @feedbackIssueAirConditioning.
  ///
  /// In en, this message translates to:
  /// **'Air conditioning'**
  String get feedbackIssueAirConditioning;

  /// No description provided for @feedbackIssueDarkStation.
  ///
  /// In en, this message translates to:
  /// **'Dark station'**
  String get feedbackIssueDarkStation;

  /// No description provided for @feedbackIssueNewRoute.
  ///
  /// In en, this message translates to:
  /// **'Suggest a new route'**
  String get feedbackIssueNewRoute;

  /// No description provided for @feedbackAffectedStation.
  ///
  /// In en, this message translates to:
  /// **'Station related to the feedback'**
  String get feedbackAffectedStation;

  /// No description provided for @feedbackLineOptional.
  ///
  /// In en, this message translates to:
  /// **'Line (optional)'**
  String get feedbackLineOptional;

  /// No description provided for @feedbackLineUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get feedbackLineUnknown;

  /// No description provided for @feedbackNote.
  ///
  /// In en, this message translates to:
  /// **'Short note (optional)'**
  String get feedbackNote;

  /// No description provided for @feedbackNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add brief details without personal information.'**
  String get feedbackNoteHint;

  /// No description provided for @feedbackSubmit.
  ///
  /// In en, this message translates to:
  /// **'Save feedback'**
  String get feedbackSubmit;

  /// No description provided for @feedbackLocalNotice.
  ///
  /// In en, this message translates to:
  /// **'If sending fails, feedback stays on this device and is sent when the connection returns.'**
  String get feedbackLocalNotice;

  /// No description provided for @feedbackSavedWaiting.
  ///
  /// In en, this message translates to:
  /// **'Your feedback was saved and will be sent when service is available.'**
  String get feedbackSavedWaiting;

  /// No description provided for @feedbackSaveFailure.
  ///
  /// In en, this message translates to:
  /// **'Feedback could not be saved on this device.'**
  String get feedbackSaveFailure;

  /// No description provided for @feedbackSubmitFailure.
  ///
  /// In en, this message translates to:
  /// **'Feedback is saved on this device, but could not be sent to admin.'**
  String get feedbackSubmitFailure;

  /// No description provided for @feedbackSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Your feedback was submitted successfully.'**
  String get feedbackSubmitted;

  /// No description provided for @adminRatingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip ratings'**
  String get adminRatingsTitle;

  /// No description provided for @adminPassengerRatingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get adminPassengerRatingsTitle;

  /// No description provided for @adminRatingsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No trip ratings have been submitted yet.'**
  String get adminRatingsEmpty;

  /// No description provided for @adminRatingTripLabel.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get adminRatingTripLabel;

  /// No description provided for @adminRatingDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get adminRatingDateLabel;

  /// No description provided for @adminRatingUserLabel.
  ///
  /// In en, this message translates to:
  /// **'Passenger'**
  String get adminRatingUserLabel;

  /// No description provided for @feedbackUserLabel.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get feedbackUserLabel;

  /// No description provided for @feedbackFilters.
  ///
  /// In en, this message translates to:
  /// **'Filter feedback'**
  String get feedbackFilters;

  /// No description provided for @feedbackFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get feedbackFilterAll;

  /// No description provided for @feedbackFilterIssue.
  ///
  /// In en, this message translates to:
  /// **'Issue'**
  String get feedbackFilterIssue;

  /// No description provided for @feedbackFilterRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get feedbackFilterRegion;

  /// No description provided for @feedbackFilterLine.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get feedbackFilterLine;

  /// No description provided for @feedbackNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No feedback matches these filters.'**
  String get feedbackNoMatches;

  /// No description provided for @feedbackNoMapCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Verified station coordinates are not available to map this feedback.'**
  String get feedbackNoMapCoordinates;

  /// No description provided for @feedbackAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'{issue} repeated in {count} reports'**
  String feedbackAlertTitle(String issue, int count);

  /// No description provided for @feedbackAlertGroup.
  ///
  /// In en, this message translates to:
  /// **'Region: {region} · Line: {line}'**
  String feedbackAlertGroup(String region, String line);

  /// No description provided for @trustedContactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trusted contacts'**
  String get trustedContactsTitle;

  /// No description provided for @trustedContactsLocalNotice.
  ///
  /// In en, this message translates to:
  /// **'Names and numbers are stored on this device only and are not sent to a server.'**
  String get trustedContactsLocalNotice;

  /// No description provided for @trustedContactsConsentNeeded.
  ///
  /// In en, this message translates to:
  /// **'Explicit consent is required before adding a contact.'**
  String get trustedContactsConsentNeeded;

  /// No description provided for @trustedContactsConsentGranted.
  ///
  /// In en, this message translates to:
  /// **'Consent is active; contact data stays on this device.'**
  String get trustedContactsConsentGranted;

  /// No description provided for @trustedContactsConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Consent to store contacts'**
  String get trustedContactsConsentTitle;

  /// No description provided for @trustedContactsConsentDescription.
  ///
  /// In en, this message translates to:
  /// **'If you agree, names and numbers are stored on this device for opening WhatsApp. No message is sent automatically. You can revoke consent to delete the saved data.'**
  String get trustedContactsConsentDescription;

  /// No description provided for @trustedContactsConsentAgree.
  ///
  /// In en, this message translates to:
  /// **'I agree'**
  String get trustedContactsConsentAgree;

  /// No description provided for @trustedContactsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add contact'**
  String get trustedContactsAdd;

  /// No description provided for @trustedContactsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No contacts yet.'**
  String get trustedContactsEmpty;

  /// No description provided for @trustedContactsRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke consent and delete data'**
  String get trustedContactsRevoke;

  /// No description provided for @trustedContactsRevokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Revoke consent?'**
  String get trustedContactsRevokeTitle;

  /// No description provided for @trustedContactsRevokeConfirmation.
  ///
  /// In en, this message translates to:
  /// **'All trusted contacts saved on this device will be deleted.'**
  String get trustedContactsRevokeConfirmation;

  /// No description provided for @trustedContactsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get trustedContactsName;

  /// No description provided for @trustedContactsPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get trustedContactsPhone;

  /// No description provided for @trustedContactsNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get trustedContactsNameRequired;

  /// No description provided for @trustedContactsPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an international phone number with 8 to 15 digits.'**
  String get trustedContactsPhoneInvalid;

  /// No description provided for @trustedContactsDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This number is already saved.'**
  String get trustedContactsDuplicate;

  /// No description provided for @trustedContactsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get trustedContactsEdit;

  /// No description provided for @trustedContactsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get trustedContactsDelete;

  /// No description provided for @trustedContactsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete contact?'**
  String get trustedContactsDeleteTitle;

  /// No description provided for @trustedContactsDeleteConfirmation.
  ///
  /// In en, this message translates to:
  /// **'The saved name and number will be removed from this device.'**
  String get trustedContactsDeleteConfirmation;

  /// No description provided for @trustedContactsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get trustedContactsSave;

  /// No description provided for @trustedContactsSaveError.
  ///
  /// In en, this message translates to:
  /// **'Contacts could not be saved on this device.'**
  String get trustedContactsSaveError;

  /// No description provided for @safeTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Safe-arrival check-in'**
  String get safeTripTitle;

  /// No description provided for @safeTripLocalLocationNotice.
  ///
  /// In en, this message translates to:
  /// **'Location is checked on this device only while this screen is open.'**
  String get safeTripLocalLocationNotice;

  /// No description provided for @safeTripManualSendNotice.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp opens a prepared message. The rider must press Send; nothing is sent automatically.'**
  String get safeTripManualSendNotice;

  /// No description provided for @safeTripDestinationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Reliable destination coordinates are unavailable in the station data.'**
  String get safeTripDestinationUnavailable;

  /// No description provided for @safeTripStartTracking.
  ///
  /// In en, this message translates to:
  /// **'Start arrival check-in'**
  String get safeTripStartTracking;

  /// No description provided for @safeTripStopTracking.
  ///
  /// In en, this message translates to:
  /// **'Stop check-in'**
  String get safeTripStopTracking;

  /// No description provided for @safeTripTracking.
  ///
  /// In en, this message translates to:
  /// **'Check-in started. Expected duration: {minutes} minutes; an alert appears after an additional 15-minute grace period.'**
  String safeTripTracking(int minutes);

  /// No description provided for @safeTripArrived.
  ///
  /// In en, this message translates to:
  /// **'Reached {destination}. You can open a message to let someone know.'**
  String safeTripArrived(String destination);

  /// No description provided for @safeTripLatePrompt.
  ///
  /// In en, this message translates to:
  /// **'The expected duration plus 15 minutes has passed. Would you like to open a message?'**
  String get safeTripLatePrompt;

  /// No description provided for @safeTripRecipient.
  ///
  /// In en, this message translates to:
  /// **'Message recipient'**
  String get safeTripRecipient;

  /// No description provided for @safeTripNoNumber.
  ///
  /// In en, this message translates to:
  /// **'Choose a recipient in WhatsApp'**
  String get safeTripNoNumber;

  /// No description provided for @safeTripOpenWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Open WhatsApp'**
  String get safeTripOpenWhatsApp;

  /// No description provided for @safeTripWhatsAppUnavailable.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp could not be opened. You can copy the message and send it manually.'**
  String get safeTripWhatsAppUnavailable;

  /// No description provided for @safeTripCopyMessage.
  ///
  /// In en, this message translates to:
  /// **'Copy message'**
  String get safeTripCopyMessage;

  /// No description provided for @safeTripMessageCopied.
  ///
  /// In en, this message translates to:
  /// **'Message copied.'**
  String get safeTripMessageCopied;

  /// No description provided for @safeTripCopyFailure.
  ///
  /// In en, this message translates to:
  /// **'The message could not be copied.'**
  String get safeTripCopyFailure;

  /// No description provided for @safeTripLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Location is unavailable. Check location permission and service, then try again.'**
  String get safeTripLocationUnavailable;

  /// No description provided for @safeTripArrivalMessage.
  ///
  /// In en, this message translates to:
  /// **'I arrived safely ✅'**
  String get safeTripArrivalMessage;

  /// No description provided for @safeTripLateMessage.
  ///
  /// In en, this message translates to:
  /// **'Still on the way; everything is okay.'**
  String get safeTripLateMessage;

  /// No description provided for @adminStationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Stations'**
  String get adminStationsLabel;

  /// No description provided for @adminUsersLabel.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminUsersLabel;

  /// No description provided for @adminSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin settings'**
  String get adminSettingsTitle;

  /// No description provided for @adminCairoMetroStations.
  ///
  /// In en, this message translates to:
  /// **'Cairo Metro stations'**
  String get adminCairoMetroStations;

  /// No description provided for @adminAddRealStation.
  ///
  /// In en, this message translates to:
  /// **'Add real station'**
  String get adminAddRealStation;

  /// No description provided for @adminEditStation.
  ///
  /// In en, this message translates to:
  /// **'Edit station'**
  String get adminEditStation;

  /// No description provided for @adminDeleteStationTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete station?'**
  String get adminDeleteStationTitle;

  /// No description provided for @adminRealStationName.
  ///
  /// In en, this message translates to:
  /// **'Real station name'**
  String get adminRealStationName;

  /// No description provided for @adminEnterStationName.
  ///
  /// In en, this message translates to:
  /// **'Enter a station name'**
  String get adminEnterStationName;

  /// No description provided for @adminMetroLine.
  ///
  /// In en, this message translates to:
  /// **'Metro line'**
  String get adminMetroLine;

  /// No description provided for @adminNoStations.
  ///
  /// In en, this message translates to:
  /// **'No stations yet.'**
  String get adminNoStations;

  /// No description provided for @adminRealStationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Real stations'**
  String get adminRealStationsLabel;

  /// No description provided for @adminMetroLinesLabel.
  ///
  /// In en, this message translates to:
  /// **'Metro lines'**
  String get adminMetroLinesLabel;

  /// No description provided for @adminNoUsers.
  ///
  /// In en, this message translates to:
  /// **'No users yet. User accounts will appear after the backend is connected.'**
  String get adminNoUsers;

  /// No description provided for @adminServerAdminToken.
  ///
  /// In en, this message translates to:
  /// **'Server admin access token'**
  String get adminServerAdminToken;

  /// No description provided for @adminServerAdminTokenHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter the token configured as TRANSITSYNC_ADMIN_TOKEN on the server.'**
  String get adminServerAdminTokenHelp;

  /// No description provided for @adminInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid admin credentials'**
  String get adminInvalidCredentials;

  /// No description provided for @adminFirebaseInitializing.
  ///
  /// In en, this message translates to:
  /// **'Initializing Firebase...'**
  String get adminFirebaseInitializing;

  /// No description provided for @adminFirebaseInitializationFailed.
  ///
  /// In en, this message translates to:
  /// **'Firebase could not initialize. Check the Web Firebase settings and reload the page.'**
  String get adminFirebaseInitializationFailed;

  /// No description provided for @adminServerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the admin server. Check your connection and try again.'**
  String get adminServerUnavailable;

  /// No description provided for @homeUrbanTransitButton.
  ///
  /// In en, this message translates to:
  /// **'Metro and electric transit lines'**
  String get homeUrbanTransitButton;

  /// No description provided for @stationDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Station details'**
  String get stationDetailsTitle;

  /// No description provided for @stationNoConfirmedDetails.
  ///
  /// In en, this message translates to:
  /// **'No confirmed details are available for this station.'**
  String get stationNoConfirmedDetails;

  /// No description provided for @stationCoordinatePending.
  ///
  /// In en, this message translates to:
  /// **'Coordinate under review'**
  String get stationCoordinatePending;

  /// No description provided for @stationOpenMap.
  ///
  /// In en, this message translates to:
  /// **'Open on map'**
  String get stationOpenMap;

  /// No description provided for @stationOfficialSchedules.
  ///
  /// In en, this message translates to:
  /// **'Fixed schedules from the official timetable'**
  String get stationOfficialSchedules;

  /// No description provided for @stationUnverifiedSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule not verified by an official source'**
  String get stationUnverifiedSchedule;

  /// No description provided for @stationDetailsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load station data right now.'**
  String get stationDetailsLoadError;

  /// No description provided for @stationAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get stationAddress;

  /// No description provided for @stationAreaCity.
  ///
  /// In en, this message translates to:
  /// **'Area / city'**
  String get stationAreaCity;

  /// No description provided for @stationNearbyLandmark.
  ///
  /// In en, this message translates to:
  /// **'Nearby landmark'**
  String get stationNearbyLandmark;

  /// No description provided for @stationUnavailableData.
  ///
  /// In en, this message translates to:
  /// **'Not available in the current data'**
  String get stationUnavailableData;

  /// No description provided for @stationCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get stationCoordinates;

  /// No description provided for @stationSchedulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Train schedules'**
  String get stationSchedulesTitle;

  /// No description provided for @stationTrainNumber.
  ///
  /// In en, this message translates to:
  /// **'Train {number}'**
  String stationTrainNumber(String number);

  /// No description provided for @stationNoSchedules.
  ///
  /// In en, this message translates to:
  /// **'No verified schedules are currently available for this station.'**
  String get stationNoSchedules;

  /// No description provided for @stationSchedulesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Train schedules could not be loaded.'**
  String get stationSchedulesLoadError;

  /// No description provided for @stationCountryName.
  ///
  /// In en, this message translates to:
  /// **'Egypt'**
  String get stationCountryName;

  /// No description provided for @currencyEgpShort.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get currencyEgpShort;

  /// No description provided for @weekdaySunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get weekdaySunday;

  /// No description provided for @weekdayMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get weekdayMonday;

  /// No description provided for @weekdayTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get weekdayTuesday;

  /// No description provided for @weekdayWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get weekdayWednesday;

  /// No description provided for @weekdayThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get weekdayThursday;

  /// No description provided for @weekdayFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get weekdayFriday;

  /// No description provided for @weekdaySaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get weekdaySaturday;

  /// No description provided for @listSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get listSeparator;

  /// No description provided for @urbanTransitTitle.
  ///
  /// In en, this message translates to:
  /// **'Metro and electric transit'**
  String get urbanTransitTitle;

  /// No description provided for @urbanTransitLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load line data.'**
  String get urbanTransitLoadError;

  /// No description provided for @urbanTransitLine.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get urbanTransitLine;

  /// No description provided for @fromStation.
  ///
  /// In en, this message translates to:
  /// **'From station'**
  String get fromStation;

  /// No description provided for @toStation.
  ///
  /// In en, this message translates to:
  /// **'To station'**
  String get toStation;

  /// No description provided for @nearbyStationDetails.
  ///
  /// In en, this message translates to:
  /// **'Station details'**
  String get nearbyStationDetails;

  /// No description provided for @stationPickerFoundCount.
  ///
  /// In en, this message translates to:
  /// **'Found {count} stations'**
  String stationPickerFoundCount(String count);

  /// No description provided for @navigationBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get navigationBack;

  /// No description provided for @urbanTransitChooseRoute.
  ///
  /// In en, this message translates to:
  /// **'Choose a mode, line, and two stations'**
  String get urbanTransitChooseRoute;

  /// No description provided for @urbanTransitNoLines.
  ///
  /// In en, this message translates to:
  /// **'No lines are available'**
  String get urbanTransitNoLines;

  /// No description provided for @urbanTransitStationCount.
  ///
  /// In en, this message translates to:
  /// **'Station count'**
  String get urbanTransitStationCount;

  /// No description provided for @urbanTransitNoVerifiedData.
  ///
  /// In en, this message translates to:
  /// **'No verified data is available for this mode.'**
  String get urbanTransitNoVerifiedData;

  /// No description provided for @urbanTransitChooseDifferentStations.
  ///
  /// In en, this message translates to:
  /// **'Choose two different stations'**
  String get urbanTransitChooseDifferentStations;

  /// No description provided for @urbanTransitCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get urbanTransitCoordinates;

  /// No description provided for @urbanTransitFare.
  ///
  /// In en, this message translates to:
  /// **'Fare'**
  String get urbanTransitFare;

  /// No description provided for @urbanTransitPounds.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get urbanTransitPounds;

  /// No description provided for @urbanTransitFirstTrip.
  ///
  /// In en, this message translates to:
  /// **'First trip'**
  String get urbanTransitFirstTrip;

  /// No description provided for @urbanTransitLastTrip.
  ///
  /// In en, this message translates to:
  /// **'Last trip'**
  String get urbanTransitLastTrip;

  /// No description provided for @urbanTransitPeakFrequency.
  ///
  /// In en, this message translates to:
  /// **'Peak frequency'**
  String get urbanTransitPeakFrequency;

  /// No description provided for @urbanTransitOffPeakFrequency.
  ///
  /// In en, this message translates to:
  /// **'Off-peak frequency'**
  String get urbanTransitOffPeakFrequency;

  /// No description provided for @urbanTransitEveryMinutes.
  ///
  /// In en, this message translates to:
  /// **'Every {count} minutes'**
  String urbanTransitEveryMinutes(String count);

  /// No description provided for @urbanTransitStationCountValue.
  ///
  /// In en, this message translates to:
  /// **'{count} stations'**
  String urbanTransitStationCountValue(String count);

  /// No description provided for @adminOverviewLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading dashboard data...'**
  String get adminOverviewLoading;

  /// No description provided for @adminStationSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} was saved successfully'**
  String adminStationSaved(String name);

  /// No description provided for @adminStationSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the station.'**
  String get adminStationSaveError;

  /// No description provided for @adminAddStationTitle.
  ///
  /// In en, this message translates to:
  /// **'Add station'**
  String get adminAddStationTitle;

  /// No description provided for @adminLatitudeOptional.
  ///
  /// In en, this message translates to:
  /// **'Latitude (optional)'**
  String get adminLatitudeOptional;

  /// No description provided for @adminLongitudeOptional.
  ///
  /// In en, this message translates to:
  /// **'Longitude (optional)'**
  String get adminLongitudeOptional;

  /// No description provided for @adminSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get adminSaving;

  /// No description provided for @adminFareSaved.
  ///
  /// In en, this message translates to:
  /// **'Fare saved successfully'**
  String get adminFareSaved;

  /// No description provided for @adminFareSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the fare.'**
  String get adminFareSaveError;

  /// No description provided for @adminAddTrainFareTitle.
  ///
  /// In en, this message translates to:
  /// **'Add train fare'**
  String get adminAddTrainFareTitle;

  /// No description provided for @adminLoadingStations.
  ///
  /// In en, this message translates to:
  /// **'Loading stations...'**
  String get adminLoadingStations;

  /// No description provided for @adminFarePriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price in EGP'**
  String get adminFarePriceLabel;

  /// No description provided for @adminFareDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get adminFareDateLabel;

  /// No description provided for @adminDateFormatHint.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get adminDateFormatHint;

  /// No description provided for @adminSaveFare.
  ///
  /// In en, this message translates to:
  /// **'Save fare'**
  String get adminSaveFare;

  /// No description provided for @adminMissingCoordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Missing coordinates'**
  String get adminMissingCoordsTitle;

  /// No description provided for @adminMissingCoordsProgress.
  ///
  /// In en, this message translates to:
  /// **'{completed} / {total} completed'**
  String adminMissingCoordsProgress(String completed, String total);

  /// No description provided for @adminMissingCoordsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No more stations are missing coordinates.'**
  String get adminMissingCoordsEmpty;

  /// No description provided for @adminAddCoordinate.
  ///
  /// In en, this message translates to:
  /// **'Add coordinate'**
  String get adminAddCoordinate;

  /// No description provided for @adminStationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Station name is required'**
  String get adminStationNameRequired;

  /// No description provided for @adminTransportModeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid transport mode'**
  String get adminTransportModeInvalid;

  /// No description provided for @adminCityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid city'**
  String get adminCityInvalid;

  /// No description provided for @adminSourceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid source'**
  String get adminSourceInvalid;

  /// No description provided for @adminLatitudeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Latitude must be within Egypt (22–32)'**
  String get adminLatitudeInvalid;

  /// No description provided for @adminLongitudeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Longitude must be within Egypt (24–36)'**
  String get adminLongitudeInvalid;

  /// No description provided for @adminCoordinatesBothRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter both latitude and longitude'**
  String get adminCoordinatesBothRequired;

  /// No description provided for @adminFareSelectStations.
  ///
  /// In en, this message translates to:
  /// **'Select both departure and arrival stations'**
  String get adminFareSelectStations;

  /// No description provided for @adminFareDifferentStations.
  ///
  /// In en, this message translates to:
  /// **'Departure and arrival stations must be different'**
  String get adminFareDifferentStations;

  /// No description provided for @adminFarePriceRange.
  ///
  /// In en, this message translates to:
  /// **'Price must be greater than 0 and no more than 1000'**
  String get adminFarePriceRange;

  /// No description provided for @adminFareDateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid date format (YYYY-MM-DD)'**
  String get adminFareDateInvalid;

  /// No description provided for @adminCityMinya.
  ///
  /// In en, this message translates to:
  /// **'Minya'**
  String get adminCityMinya;

  /// No description provided for @adminCityCairo.
  ///
  /// In en, this message translates to:
  /// **'Cairo'**
  String get adminCityCairo;

  /// No description provided for @adminCityGiza.
  ///
  /// In en, this message translates to:
  /// **'Giza'**
  String get adminCityGiza;

  /// No description provided for @adminCityAlexandria.
  ///
  /// In en, this message translates to:
  /// **'Alexandria'**
  String get adminCityAlexandria;

  /// No description provided for @adminCityAssiut.
  ///
  /// In en, this message translates to:
  /// **'Assiut'**
  String get adminCityAssiut;

  /// No description provided for @adminCitySohag.
  ///
  /// In en, this message translates to:
  /// **'Sohag'**
  String get adminCitySohag;

  /// No description provided for @adminCityQena.
  ///
  /// In en, this message translates to:
  /// **'Qena'**
  String get adminCityQena;

  /// No description provided for @adminCityLuxor.
  ///
  /// In en, this message translates to:
  /// **'Luxor'**
  String get adminCityLuxor;

  /// No description provided for @adminCityAswan.
  ///
  /// In en, this message translates to:
  /// **'Aswan'**
  String get adminCityAswan;

  /// No description provided for @adminCityBeniSuef.
  ///
  /// In en, this message translates to:
  /// **'Beni Suef'**
  String get adminCityBeniSuef;

  /// No description provided for @adminCityFaiyum.
  ///
  /// In en, this message translates to:
  /// **'Faiyum'**
  String get adminCityFaiyum;

  /// No description provided for @adminRegionGreaterCairo.
  ///
  /// In en, this message translates to:
  /// **'Greater Cairo region'**
  String get adminRegionGreaterCairo;

  /// No description provided for @adminRegionAlexandria.
  ///
  /// In en, this message translates to:
  /// **'Alexandria region'**
  String get adminRegionAlexandria;

  /// No description provided for @adminRegionDelta.
  ///
  /// In en, this message translates to:
  /// **'Delta region'**
  String get adminRegionDelta;

  /// No description provided for @adminRegionCanalSinai.
  ///
  /// In en, this message translates to:
  /// **'Canal and Sinai region'**
  String get adminRegionCanalSinai;

  /// No description provided for @adminRegionNorthUpperEgypt.
  ///
  /// In en, this message translates to:
  /// **'Northern Upper Egypt region'**
  String get adminRegionNorthUpperEgypt;

  /// No description provided for @adminRegionSouthUpperEgyptRedSea.
  ///
  /// In en, this message translates to:
  /// **'Southern Upper Egypt and Red Sea region'**
  String get adminRegionSouthUpperEgyptRedSea;

  /// No description provided for @adminRegionMatrouh.
  ///
  /// In en, this message translates to:
  /// **'Matrouh region'**
  String get adminRegionMatrouh;

  /// No description provided for @governorateCairo.
  ///
  /// In en, this message translates to:
  /// **'Cairo'**
  String get governorateCairo;

  /// No description provided for @governorateGiza.
  ///
  /// In en, this message translates to:
  /// **'Giza'**
  String get governorateGiza;

  /// No description provided for @governorateQalyubia.
  ///
  /// In en, this message translates to:
  /// **'Qalyubia'**
  String get governorateQalyubia;

  /// No description provided for @governorateAlexandria.
  ///
  /// In en, this message translates to:
  /// **'Alexandria'**
  String get governorateAlexandria;

  /// No description provided for @governorateAlexandriaDemo.
  ///
  /// In en, this message translates to:
  /// **'Alexandria (Demo - Estimated data)'**
  String get governorateAlexandriaDemo;

  /// No description provided for @governorateBeheira.
  ///
  /// In en, this message translates to:
  /// **'Beheira'**
  String get governorateBeheira;

  /// No description provided for @governorateMatrouh.
  ///
  /// In en, this message translates to:
  /// **'Matrouh'**
  String get governorateMatrouh;

  /// No description provided for @governorateDakahlia.
  ///
  /// In en, this message translates to:
  /// **'Dakahlia'**
  String get governorateDakahlia;

  /// No description provided for @governorateSharqia.
  ///
  /// In en, this message translates to:
  /// **'Sharqia'**
  String get governorateSharqia;

  /// No description provided for @governorateGharbia.
  ///
  /// In en, this message translates to:
  /// **'Gharbia'**
  String get governorateGharbia;

  /// No description provided for @governorateMonufia.
  ///
  /// In en, this message translates to:
  /// **'Monufia'**
  String get governorateMonufia;

  /// No description provided for @governorateKafrElSheikh.
  ///
  /// In en, this message translates to:
  /// **'Kafr El-Sheikh'**
  String get governorateKafrElSheikh;

  /// No description provided for @governorateDamietta.
  ///
  /// In en, this message translates to:
  /// **'Damietta'**
  String get governorateDamietta;

  /// No description provided for @governoratePortSaid.
  ///
  /// In en, this message translates to:
  /// **'Port Said'**
  String get governoratePortSaid;

  /// No description provided for @governorateIsmailia.
  ///
  /// In en, this message translates to:
  /// **'Ismailia'**
  String get governorateIsmailia;

  /// No description provided for @governorateSuez.
  ///
  /// In en, this message translates to:
  /// **'Suez'**
  String get governorateSuez;

  /// No description provided for @governorateNorthSinai.
  ///
  /// In en, this message translates to:
  /// **'North Sinai'**
  String get governorateNorthSinai;

  /// No description provided for @governorateSouthSinai.
  ///
  /// In en, this message translates to:
  /// **'South Sinai'**
  String get governorateSouthSinai;

  /// No description provided for @governorateRedSea.
  ///
  /// In en, this message translates to:
  /// **'Red Sea'**
  String get governorateRedSea;

  /// No description provided for @governorateFayoum.
  ///
  /// In en, this message translates to:
  /// **'Faiyum'**
  String get governorateFayoum;

  /// No description provided for @governorateBeniSuef.
  ///
  /// In en, this message translates to:
  /// **'Beni Suef'**
  String get governorateBeniSuef;

  /// No description provided for @governorateMinya.
  ///
  /// In en, this message translates to:
  /// **'Minya'**
  String get governorateMinya;

  /// No description provided for @governorateAssiut.
  ///
  /// In en, this message translates to:
  /// **'Assiut'**
  String get governorateAssiut;

  /// No description provided for @governorateSohag.
  ///
  /// In en, this message translates to:
  /// **'Sohag'**
  String get governorateSohag;

  /// No description provided for @governorateQena.
  ///
  /// In en, this message translates to:
  /// **'Qena'**
  String get governorateQena;

  /// No description provided for @governorateLuxor.
  ///
  /// In en, this message translates to:
  /// **'Luxor'**
  String get governorateLuxor;

  /// No description provided for @governorateAswan.
  ///
  /// In en, this message translates to:
  /// **'Aswan'**
  String get governorateAswan;

  /// No description provided for @governorateNewValley.
  ///
  /// In en, this message translates to:
  /// **'New Valley'**
  String get governorateNewValley;

  /// No description provided for @adminLinesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add line'**
  String get adminLinesAdd;

  /// No description provided for @adminLinesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit line'**
  String get adminLinesEdit;

  /// No description provided for @adminLinesDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete line'**
  String get adminLinesDelete;

  /// No description provided for @adminLinesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No lines'**
  String get adminLinesEmpty;

  /// No description provided for @adminLineName.
  ///
  /// In en, this message translates to:
  /// **'Line name'**
  String get adminLineName;

  /// No description provided for @adminLineColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get adminLineColor;

  /// No description provided for @adminLineActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get adminLineActive;

  /// No description provided for @adminOperationFailed.
  ///
  /// In en, this message translates to:
  /// **'The operation could not be completed. Check your connection and try again.'**
  String get adminOperationFailed;

  /// No description provided for @adminRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get adminRegion;

  /// No description provided for @adminGovernorate.
  ///
  /// In en, this message translates to:
  /// **'Governorate'**
  String get adminGovernorate;

  /// No description provided for @adminLatitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get adminLatitude;

  /// No description provided for @adminLongitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get adminLongitude;

  /// No description provided for @adminOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get adminOrder;

  /// No description provided for @adminCoordinatesUnverifiedEstimate.
  ///
  /// In en, this message translates to:
  /// **'Unverified — estimated'**
  String get adminCoordinatesUnverifiedEstimate;

  /// No description provided for @adminNoMatchingStations.
  ///
  /// In en, this message translates to:
  /// **'No matching stations'**
  String get adminNoMatchingStations;

  /// No description provided for @adminOpenDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Duplicate stations'**
  String get adminOpenDuplicates;

  /// No description provided for @adminExactCoordinatesRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the station\'s precise coordinates'**
  String get adminExactCoordinatesRequired;

  /// No description provided for @adminTrainDeleteRouteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete train route'**
  String get adminTrainDeleteRouteTitle;

  /// No description provided for @adminTrainDeleteRouteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete train number {number}?'**
  String adminTrainDeleteRouteConfirm(String number);

  /// No description provided for @adminTrainAddRoute.
  ///
  /// In en, this message translates to:
  /// **'Add route'**
  String get adminTrainAddRoute;

  /// No description provided for @adminTrainSearchNumber.
  ///
  /// In en, this message translates to:
  /// **'Search by train number'**
  String get adminTrainSearchNumber;

  /// No description provided for @adminTrainNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No routes match the current filters.'**
  String get adminTrainNoMatches;

  /// No description provided for @adminTrainRouteColumn.
  ///
  /// In en, this message translates to:
  /// **'From → to'**
  String get adminTrainRouteColumn;

  /// No description provided for @adminTrainNumberColumn.
  ///
  /// In en, this message translates to:
  /// **'Train number'**
  String get adminTrainNumberColumn;

  /// No description provided for @adminTrainTypeColumn.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get adminTrainTypeColumn;

  /// No description provided for @adminTrainClassColumn.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get adminTrainClassColumn;

  /// No description provided for @adminTrainDepartureColumn.
  ///
  /// In en, this message translates to:
  /// **'Departure'**
  String get adminTrainDepartureColumn;

  /// No description provided for @adminTrainArrivalColumn.
  ///
  /// In en, this message translates to:
  /// **'Arrival'**
  String get adminTrainArrivalColumn;

  /// No description provided for @adminTrainDurationColumn.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get adminTrainDurationColumn;

  /// No description provided for @adminTrainFareColumn.
  ///
  /// In en, this message translates to:
  /// **'Fare'**
  String get adminTrainFareColumn;

  /// No description provided for @adminTrainStopsColumn.
  ///
  /// In en, this message translates to:
  /// **'Stops'**
  String get adminTrainStopsColumn;

  /// No description provided for @adminTrainAcColumn.
  ///
  /// In en, this message translates to:
  /// **'Air-conditioned'**
  String get adminTrainAcColumn;

  /// No description provided for @adminTrainStatusColumn.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get adminTrainStatusColumn;

  /// No description provided for @adminTrainActionsColumn.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get adminTrainActionsColumn;

  /// No description provided for @adminTrainDataLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load train data.'**
  String get adminTrainDataLoadError;

  /// No description provided for @adminTrainFirebaseUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Firebase is not configured; no operation was performed.'**
  String get adminTrainFirebaseUnavailable;

  /// No description provided for @adminTrainSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the route. Check your connection.'**
  String get adminTrainSaveError;

  /// No description provided for @adminTrainDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the route. Check your connection.'**
  String get adminTrainDeleteError;

  /// No description provided for @adminTrainSaved.
  ///
  /// In en, this message translates to:
  /// **'Train route saved.'**
  String get adminTrainSaved;

  /// No description provided for @adminTrainEstimated.
  ///
  /// In en, this message translates to:
  /// **'Estimated'**
  String get adminTrainEstimated;

  /// No description provided for @adminTrainVerifiedViaEnr.
  ///
  /// In en, this message translates to:
  /// **'Verified via ENR'**
  String get adminTrainVerifiedViaEnr;

  /// No description provided for @adminTrainActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get adminTrainActive;

  /// No description provided for @adminTrainInactive.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get adminTrainInactive;

  /// No description provided for @adminTrainEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get adminTrainEdit;

  /// No description provided for @adminTrainDraftHidden.
  ///
  /// In en, this message translates to:
  /// **'Draft - hidden'**
  String get adminTrainDraftHidden;

  /// No description provided for @adminTrainAcYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get adminTrainAcYes;

  /// No description provided for @adminTrainAcNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get adminTrainAcNo;

  /// No description provided for @adminTrainFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add train route'**
  String get adminTrainFormAddTitle;

  /// No description provided for @adminTrainFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit train route'**
  String get adminTrainFormEditTitle;

  /// No description provided for @adminTrainFromStationId.
  ///
  /// In en, this message translates to:
  /// **'Departure station ID'**
  String get adminTrainFromStationId;

  /// No description provided for @adminTrainToStationId.
  ///
  /// In en, this message translates to:
  /// **'Arrival station ID'**
  String get adminTrainToStationId;

  /// No description provided for @adminTrainTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Train type'**
  String get adminTrainTypeLabel;

  /// No description provided for @adminTrainClassLabel.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get adminTrainClassLabel;

  /// No description provided for @adminTrainPriceOptional.
  ///
  /// In en, this message translates to:
  /// **'Price in EGP - optional until verified'**
  String get adminTrainPriceOptional;

  /// No description provided for @adminTrainFirstClassPrice.
  ///
  /// In en, this message translates to:
  /// **'First-class fare'**
  String get adminTrainFirstClassPrice;

  /// No description provided for @adminTrainSecondClassPrice.
  ///
  /// In en, this message translates to:
  /// **'Second-class fare'**
  String get adminTrainSecondClassPrice;

  /// No description provided for @adminTrainDepartureTime.
  ///
  /// In en, this message translates to:
  /// **'Departure time (24-hour)'**
  String get adminTrainDepartureTime;

  /// No description provided for @adminTrainArrivalTime.
  ///
  /// In en, this message translates to:
  /// **'Arrival time (24-hour)'**
  String get adminTrainArrivalTime;

  /// No description provided for @adminTrainDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration (example: 2h 30m)'**
  String get adminTrainDurationLabel;

  /// No description provided for @adminTrainSourceUrl.
  ///
  /// In en, this message translates to:
  /// **'Official source URL (HTTPS)'**
  String get adminTrainSourceUrl;

  /// No description provided for @adminTrainVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Data verified from source'**
  String get adminTrainVerifiedTitle;

  /// No description provided for @adminTrainVerifiedHelp.
  ///
  /// In en, this message translates to:
  /// **'The route stays a hidden draft until all data is verified from an official source.'**
  String get adminTrainVerifiedHelp;

  /// No description provided for @adminTrainStopsOrder.
  ///
  /// In en, this message translates to:
  /// **'Stops in order'**
  String get adminTrainStopsOrder;

  /// No description provided for @adminTrainAddStop.
  ///
  /// In en, this message translates to:
  /// **'Add stop'**
  String get adminTrainAddStop;

  /// No description provided for @adminTrainDeleteStop.
  ///
  /// In en, this message translates to:
  /// **'Delete stop'**
  String get adminTrainDeleteStop;

  /// No description provided for @adminTrainStopField.
  ///
  /// In en, this message translates to:
  /// **'Stop {number}'**
  String adminTrainStopField(String number);

  /// No description provided for @adminTrainStopsStatus.
  ///
  /// In en, this message translates to:
  /// **'Stop verification status'**
  String get adminTrainStopsStatus;

  /// No description provided for @adminTrainStopsVerified.
  ///
  /// In en, this message translates to:
  /// **'Officially verified'**
  String get adminTrainStopsVerified;

  /// No description provided for @adminTrainStopsPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting verification'**
  String get adminTrainStopsPending;

  /// No description provided for @adminTrainServiceStatus.
  ///
  /// In en, this message translates to:
  /// **'Service status'**
  String get adminTrainServiceStatus;

  /// No description provided for @adminTrainInvalidRouteData.
  ///
  /// In en, this message translates to:
  /// **'Train route data is invalid.'**
  String get adminTrainInvalidRouteData;

  /// No description provided for @adminTrainLengthLimit.
  ///
  /// In en, this message translates to:
  /// **'Maximum {count} characters'**
  String adminTrainLengthLimit(String count);

  /// No description provided for @adminTrainNumberValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter a train number or leave it as a draft'**
  String get adminTrainNumberValidation;

  /// No description provided for @adminTrainTimeValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter time in 24-hour HH:MM format'**
  String get adminTrainTimeValidation;

  /// No description provided for @adminTrainPriceValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid fare'**
  String get adminTrainPriceValidation;

  /// No description provided for @adminTrainDurationValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter duration like 2h 30m'**
  String get adminTrainDurationValidation;

  /// No description provided for @adminTrainSourceValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter an official HTTPS URL from enr.gov.eg'**
  String get adminTrainSourceValidation;

  /// No description provided for @adminScheduleSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Fixed train schedules'**
  String get adminScheduleSectionTitle;

  /// No description provided for @adminScheduleAdd.
  ///
  /// In en, this message translates to:
  /// **'Add train schedule'**
  String get adminScheduleAdd;

  /// No description provided for @adminScheduleVerificationNotice.
  ///
  /// In en, this message translates to:
  /// **'Only schedules verified with an official railway authority source are described as fixed official schedules.'**
  String get adminScheduleVerificationNotice;

  /// No description provided for @adminScheduleEmpty.
  ///
  /// In en, this message translates to:
  /// **'No verified train schedules are currently available.'**
  String get adminScheduleEmpty;

  /// No description provided for @adminScheduleDays.
  ///
  /// In en, this message translates to:
  /// **'Operating days'**
  String get adminScheduleDays;

  /// No description provided for @adminScheduleNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get adminScheduleNotVerified;

  /// No description provided for @adminScheduleDayRequired.
  ///
  /// In en, this message translates to:
  /// **'Select at least one operating day.'**
  String get adminScheduleDayRequired;

  /// No description provided for @adminScheduleWaitForStations.
  ///
  /// In en, this message translates to:
  /// **'Wait for stations to load before editing schedules.'**
  String get adminScheduleWaitForStations;

  /// No description provided for @adminScheduleSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the schedule.'**
  String get adminScheduleSaveError;

  /// No description provided for @adminScheduleDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the schedule.'**
  String get adminScheduleDeleteError;

  /// No description provided for @adminScheduleLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load train schedules.'**
  String get adminScheduleLoadError;

  /// No description provided for @adminPendingCoordinatesInstructions.
  ///
  /// In en, this message translates to:
  /// **'Enter a full Google Maps link for each station\'s precise location.'**
  String get adminPendingCoordinatesInstructions;

  /// No description provided for @adminPendingCoordinatesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No stations are marked as missing coordinates.'**
  String get adminPendingCoordinatesEmpty;

  /// No description provided for @adminPendingCoordinatesCount.
  ///
  /// In en, this message translates to:
  /// **'Stations: {count}'**
  String adminPendingCoordinatesCount(String count);

  /// No description provided for @adminGoogleMapsLink.
  ///
  /// In en, this message translates to:
  /// **'Google Maps link'**
  String get adminGoogleMapsLink;

  /// No description provided for @adminSaveCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Save coordinates'**
  String get adminSaveCoordinates;

  /// No description provided for @adminCoordinatesUrlError.
  ///
  /// In en, this message translates to:
  /// **'Could not extract coordinates. Enter a full Google Maps link.'**
  String get adminCoordinatesUrlError;

  /// No description provided for @adminCoordinatesSaved.
  ///
  /// In en, this message translates to:
  /// **'Coordinates saved for {name}'**
  String adminCoordinatesSaved(String name);

  /// No description provided for @adminCoordinatesSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save coordinates.'**
  String get adminCoordinatesSaveError;

  /// No description provided for @adminScheduleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit train schedule'**
  String get adminScheduleEdit;

  /// No description provided for @adminSchedulePriceValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter a fare from 0 to 10,000 EGP'**
  String get adminSchedulePriceValidation;

  /// No description provided for @adminUrbanNetworksTitle.
  ///
  /// In en, this message translates to:
  /// **'Metro and modern transit lines'**
  String get adminUrbanNetworksTitle;

  /// No description provided for @adminUrbanNetworksLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load network data.'**
  String get adminUrbanNetworksLoadError;

  /// No description provided for @adminUrbanNoLines.
  ///
  /// In en, this message translates to:
  /// **'There are no lines for this mode.'**
  String get adminUrbanNoLines;

  /// No description provided for @adminUrbanDraftHidden.
  ///
  /// In en, this message translates to:
  /// **'Draft - hidden'**
  String get adminUrbanDraftHidden;

  /// No description provided for @adminUrbanModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Transport mode'**
  String get adminUrbanModeLabel;

  /// No description provided for @adminUrbanSchedulesAndFares.
  ///
  /// In en, this message translates to:
  /// **'Schedules and fares'**
  String get adminUrbanSchedulesAndFares;

  /// No description provided for @adminUrbanMetroPreview.
  ///
  /// In en, this message translates to:
  /// **'Metro preview'**
  String get adminUrbanMetroPreview;

  /// No description provided for @adminUrbanStationAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'This station is already on this line.'**
  String get adminUrbanStationAlreadyExists;

  /// No description provided for @adminUrbanStationsSaved.
  ///
  /// In en, this message translates to:
  /// **'Stations saved.'**
  String get adminUrbanStationsSaved;

  /// No description provided for @adminUrbanStationsSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save stations to Firestore.'**
  String get adminUrbanStationsSaveError;

  /// No description provided for @adminUrbanServiceSaved.
  ///
  /// In en, this message translates to:
  /// **'Schedules and fares saved.'**
  String get adminUrbanServiceSaved;

  /// No description provided for @adminUrbanServiceSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save schedules and fares to Firestore.'**
  String get adminUrbanServiceSaveError;

  /// No description provided for @adminUrbanMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get adminUrbanMoveUp;

  /// No description provided for @adminUrbanMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get adminUrbanMoveDown;

  /// No description provided for @adminUrbanMapHelp.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to choose the station location and fill in its coordinates.'**
  String get adminUrbanMapHelp;

  /// No description provided for @adminUrbanStationNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'The maximum length is 120 characters'**
  String get adminUrbanStationNameTooLong;

  /// No description provided for @adminUrbanFirstTrip.
  ///
  /// In en, this message translates to:
  /// **'First trip'**
  String get adminUrbanFirstTrip;

  /// No description provided for @adminUrbanLastTrip.
  ///
  /// In en, this message translates to:
  /// **'Last trip'**
  String get adminUrbanLastTrip;

  /// No description provided for @adminUrbanPeakFrequency.
  ///
  /// In en, this message translates to:
  /// **'Peak frequency in minutes'**
  String get adminUrbanPeakFrequency;

  /// No description provided for @adminUrbanOffPeakFrequency.
  ///
  /// In en, this message translates to:
  /// **'Off-peak frequency in minutes'**
  String get adminUrbanOffPeakFrequency;

  /// No description provided for @adminUrbanFrequencyValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 1 to 180'**
  String get adminUrbanFrequencyValidation;

  /// No description provided for @adminUrbanStationBandOneOrMore.
  ///
  /// In en, this message translates to:
  /// **'{count} or more stations'**
  String adminUrbanStationBandOneOrMore(Object count);

  /// No description provided for @adminUrbanStationBandRange.
  ///
  /// In en, this message translates to:
  /// **'{min}-{max} stations'**
  String adminUrbanStationBandRange(Object max, Object min);

  /// No description provided for @adminUrbanDeleteStationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from this line?'**
  String adminUrbanDeleteStationConfirm(Object name);

  /// No description provided for @adminUrbanLatitudeOptional.
  ///
  /// In en, this message translates to:
  /// **'Latitude (optional)'**
  String get adminUrbanLatitudeOptional;

  /// No description provided for @adminUrbanLongitudeOptional.
  ///
  /// In en, this message translates to:
  /// **'Longitude (optional)'**
  String get adminUrbanLongitudeOptional;

  /// No description provided for @adminUrbanTimeFormat.
  ///
  /// In en, this message translates to:
  /// **'14:30'**
  String get adminUrbanTimeFormat;

  /// No description provided for @adminDemoLoginLabel.
  ///
  /// In en, this message translates to:
  /// **'Demo Admin - No Login Needed'**
  String get adminDemoLoginLabel;

  /// No description provided for @adminMetroPreviewLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the unified source data.'**
  String get adminMetroPreviewLoadError;

  /// No description provided for @adminMetroPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Metro data preview'**
  String get adminMetroPreviewTitle;

  /// No description provided for @adminPreviewOnly.
  ///
  /// In en, this message translates to:
  /// **'Preview only'**
  String get adminPreviewOnly;

  /// No description provided for @adminMetroPreviewNotice.
  ///
  /// In en, this message translates to:
  /// **'Metro data is for administrative preview only. Stations are unverified and are not shown to passengers. Times and fares are estimates, not live operating data.'**
  String get adminMetroPreviewNotice;

  /// No description provided for @adminMetroPositionCount.
  ///
  /// In en, this message translates to:
  /// **'Total station positions: {count}'**
  String adminMetroPositionCount(Object count);

  /// No description provided for @adminMetroUniqueStationCount.
  ///
  /// In en, this message translates to:
  /// **'Unique stations after counting transfers once: {count}'**
  String adminMetroUniqueStationCount(Object count);

  /// No description provided for @adminMetroLineStationCount.
  ///
  /// In en, this message translates to:
  /// **'Line {line}: {count} stations'**
  String adminMetroLineStationCount(Object count, Object line);

  /// No description provided for @adminMetroPlannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan the shortest route'**
  String get adminMetroPlannerTitle;

  /// No description provided for @adminMetroFromStation.
  ///
  /// In en, this message translates to:
  /// **'From station'**
  String get adminMetroFromStation;

  /// No description provided for @adminMetroToStation.
  ///
  /// In en, this message translates to:
  /// **'To station'**
  String get adminMetroToStation;

  /// No description provided for @adminMetroFareCategory.
  ///
  /// In en, this message translates to:
  /// **'Ticket category'**
  String get adminMetroFareCategory;

  /// No description provided for @adminMetroFareStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get adminMetroFareStandard;

  /// No description provided for @adminMetroFareSeniorMilitaryPolice.
  ///
  /// In en, this message translates to:
  /// **'Seniors 60+ / military / police'**
  String get adminMetroFareSeniorMilitaryPolice;

  /// No description provided for @adminMetroFareAccessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get adminMetroFareAccessibility;

  /// No description provided for @adminMetroTransferAt.
  ///
  /// In en, this message translates to:
  /// **'Transfer at {station}'**
  String adminMetroTransferAt(Object station);

  /// No description provided for @adminMetroExamples.
  ///
  /// In en, this message translates to:
  /// **'Validation examples'**
  String get adminMetroExamples;

  /// No description provided for @adminMetroOperatingHours.
  ///
  /// In en, this message translates to:
  /// **'Estimated operating times'**
  String get adminMetroOperatingHours;

  /// No description provided for @adminMetroFirstTripEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated first trip: 05:15 AM'**
  String get adminMetroFirstTripEstimate;

  /// No description provided for @adminMetroLastTripEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated last trip: 12:30 AM'**
  String get adminMetroLastTripEstimate;

  /// No description provided for @adminMetroPeakFrequencyEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated peak frequency: 4-6 minutes'**
  String get adminMetroPeakFrequencyEstimate;

  /// No description provided for @adminMetroNightFrequencyEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated nighttime frequency: 8-10 minutes'**
  String get adminMetroNightFrequencyEstimate;

  /// No description provided for @adminMetroJourneyDurationEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated full journey on line {line}: about {minutes} minutes'**
  String adminMetroJourneyDurationEstimate(Object line, Object minutes);

  /// No description provided for @adminMetroEstimatedFares.
  ///
  /// In en, this message translates to:
  /// **'Estimated fares for preview'**
  String get adminMetroEstimatedFares;

  /// No description provided for @adminMetroFareBandEstimate.
  ///
  /// In en, this message translates to:
  /// **'{min}-{max} stations: {standard} EGP, discounted {discounted} EGP (estimated)'**
  String adminMetroFareBandEstimate(
    Object discounted,
    Object max,
    Object min,
    Object standard,
  );

  /// No description provided for @adminMetroAccessibilityFareEstimate.
  ///
  /// In en, this message translates to:
  /// **'Accessibility fare: 5 EGP for any number of stations (estimated)'**
  String get adminMetroAccessibilityFareEstimate;

  /// No description provided for @adminMetroMonthlyPassEstimate.
  ///
  /// In en, this message translates to:
  /// **'Monthly pass - 60 trips (estimated)'**
  String get adminMetroMonthlyPassEstimate;

  /// No description provided for @adminMetroFareEstimate.
  ///
  /// In en, this message translates to:
  /// **'{price} EGP (estimated)'**
  String adminMetroFareEstimate(Object price);

  /// No description provided for @adminMetroStationGovernorate.
  ///
  /// In en, this message translates to:
  /// **'Governorate: {name}'**
  String adminMetroStationGovernorate(Object name);

  /// No description provided for @adminMetroStationType.
  ///
  /// In en, this message translates to:
  /// **'Type: {type}'**
  String adminMetroStationType(Object type);

  /// No description provided for @adminMetroStationLine.
  ///
  /// In en, this message translates to:
  /// **'Line: {line}'**
  String adminMetroStationLine(Object line);

  /// No description provided for @adminMetroStationTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer: {transfer}'**
  String adminMetroStationTransfer(Object transfer);

  /// No description provided for @adminMetroStationVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get adminMetroStationVerified;

  /// No description provided for @adminMetroStationUnverifiedEstimate.
  ///
  /// In en, this message translates to:
  /// **'Unverified - estimated'**
  String get adminMetroStationUnverifiedEstimate;

  /// No description provided for @adminMetroLineOneRoute.
  ///
  /// In en, this message translates to:
  /// **'Line 1 - Helwan - New Marg'**
  String get adminMetroLineOneRoute;

  /// No description provided for @adminMetroLineTwoRoute.
  ///
  /// In en, this message translates to:
  /// **'Line 2 - Shubra El-Kheima - El-Mounib'**
  String get adminMetroLineTwoRoute;

  /// No description provided for @adminMetroLineThreeRoute.
  ///
  /// In en, this message translates to:
  /// **'Line 3 - Adly Mansour - Cairo University / Kit Kat'**
  String get adminMetroLineThreeRoute;

  /// No description provided for @adminMetroLineTitle.
  ///
  /// In en, this message translates to:
  /// **'{route} ({count} stations)'**
  String adminMetroLineTitle(Object count, Object route);

  /// No description provided for @adminMetroLineThreeBranches.
  ///
  /// In en, this message translates to:
  /// **'Rod El-Farag branch: Kit Kat, Sudan, Imbaba, El Bohy, Arab El Qawmia, Ring Road, Rod El-Farag.\nCairo University branch: Kit Kat, Tewfikeya, Wadi El Nile, League of Arab States, Bolak El Dakrour, Cairo University.'**
  String get adminMetroLineThreeBranches;

  /// No description provided for @adminMetroJourneySummary.
  ///
  /// In en, this message translates to:
  /// **'From {from} to {to} = {count} stations = {fare}'**
  String adminMetroJourneySummary(
    Object count,
    Object fare,
    Object from,
    Object to,
  );

  /// No description provided for @adminMetroEstimatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated'**
  String get adminMetroEstimatedLabel;

  /// No description provided for @adminMetroFareBandFare.
  ///
  /// In en, this message translates to:
  /// **'{price} EGP'**
  String adminMetroFareBandFare(Object price);

  /// No description provided for @adminMetroYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get adminMetroYes;

  /// No description provided for @adminMetroNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get adminMetroNo;

  /// No description provided for @adminDuplicateReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Duplicate station report'**
  String get adminDuplicateReportTitle;

  /// No description provided for @adminDuplicateReportDescription.
  ///
  /// In en, this message translates to:
  /// **'Automatic merging is limited to unified-source stations with exactly matching names less than 100 metres apart. Only the alias record is hidden; no record is deleted. All other cases remain for manual review.'**
  String get adminDuplicateReportDescription;

  /// No description provided for @adminDuplicateSeedLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the unified station list.'**
  String get adminDuplicateSeedLoadError;

  /// No description provided for @adminDuplicateCloudLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load Firestore stations.'**
  String get adminDuplicateCloudLoadError;

  /// No description provided for @adminDuplicateAllRecords.
  ///
  /// In en, this message translates to:
  /// **'All station records'**
  String get adminDuplicateAllRecords;

  /// No description provided for @adminDuplicateAutoCandidates.
  ///
  /// In en, this message translates to:
  /// **'Candidates for automatic merge'**
  String get adminDuplicateAutoCandidates;

  /// No description provided for @adminDuplicateManualPairs.
  ///
  /// In en, this message translates to:
  /// **'Pairs for manual review'**
  String get adminDuplicateManualPairs;

  /// No description provided for @adminDuplicateBackToStations.
  ///
  /// In en, this message translates to:
  /// **'Back to stations'**
  String get adminDuplicateBackToStations;

  /// No description provided for @adminDuplicateMergeInProgress.
  ///
  /// In en, this message translates to:
  /// **'Merging safely...'**
  String get adminDuplicateMergeInProgress;

  /// No description provided for @adminDuplicateMergeAll.
  ///
  /// In en, this message translates to:
  /// **'Run safe bulk merge'**
  String get adminDuplicateMergeAll;

  /// No description provided for @adminDuplicateSuggestedMerges.
  ///
  /// In en, this message translates to:
  /// **'Suggested automatic merges'**
  String get adminDuplicateSuggestedMerges;

  /// No description provided for @adminDuplicateCanonicalExplanation.
  ///
  /// In en, this message translates to:
  /// **'The canonical station is selected by declared coordinate precision when available, then source priority, then OSM node type. A stable ID breaks ties to keep the result deterministic.'**
  String get adminDuplicateCanonicalExplanation;

  /// No description provided for @adminDuplicateNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'Needs manual review'**
  String get adminDuplicateNeedsReview;

  /// No description provided for @adminDuplicateNoReviewPairs.
  ///
  /// In en, this message translates to:
  /// **'There are no pairs needing manual review.'**
  String get adminDuplicateNoReviewPairs;

  /// No description provided for @adminDuplicateDistance.
  ///
  /// In en, this message translates to:
  /// **'{distance} m'**
  String adminDuplicateDistance(Object distance);

  /// No description provided for @adminDuplicateCanonicalId.
  ///
  /// In en, this message translates to:
  /// **'Canonical: {id}'**
  String adminDuplicateCanonicalId(Object id);

  /// No description provided for @adminDuplicateAliasId.
  ///
  /// In en, this message translates to:
  /// **'Will be hidden as an alias: {id}'**
  String adminDuplicateAliasId(Object id);

  /// No description provided for @adminDuplicateCanonicalCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Canonical coordinates: {lat}, {lng}'**
  String adminDuplicateCanonicalCoordinates(Object lat, Object lng);

  /// No description provided for @adminDuplicateNameUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Name unavailable'**
  String get adminDuplicateNameUnavailable;

  /// No description provided for @adminDuplicateGovernorate.
  ///
  /// In en, this message translates to:
  /// **'Governorate: {name}'**
  String adminDuplicateGovernorate(Object name);

  /// No description provided for @adminDuplicateGovernorateUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get adminDuplicateGovernorateUnknown;

  /// No description provided for @adminDuplicateCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Coordinates: {lat}, {lng}'**
  String adminDuplicateCoordinates(Object lat, Object lng);

  /// No description provided for @adminDuplicateId.
  ///
  /// In en, this message translates to:
  /// **'ID: {id}'**
  String adminDuplicateId(Object id);

  /// No description provided for @adminDuplicateFromSource.
  ///
  /// In en, this message translates to:
  /// **'From unified source'**
  String get adminDuplicateFromSource;

  /// No description provided for @adminDuplicateOtherRecord.
  ///
  /// In en, this message translates to:
  /// **'Other record'**
  String get adminDuplicateOtherRecord;

  /// No description provided for @adminDuplicateOutsideSource.
  ///
  /// In en, this message translates to:
  /// **'A record is outside the unified source'**
  String get adminDuplicateOutsideSource;

  /// No description provided for @adminDuplicateDistanceReview.
  ///
  /// In en, this message translates to:
  /// **'Distance is from 100 to under 500 metres'**
  String get adminDuplicateDistanceReview;

  /// No description provided for @adminDuplicateNamesDiffer.
  ///
  /// In en, this message translates to:
  /// **'Names do not match exactly'**
  String get adminDuplicateNamesDiffer;

  /// No description provided for @adminDuplicateSpatialOverlap.
  ///
  /// In en, this message translates to:
  /// **'Spatial overlap prevents automatic group merging'**
  String get adminDuplicateSpatialOverlap;

  /// No description provided for @adminDuplicateLastMergeResult.
  ///
  /// In en, this message translates to:
  /// **'Last bulk merge result'**
  String get adminDuplicateLastMergeResult;

  /// No description provided for @adminDuplicateMergedCount.
  ///
  /// In en, this message translates to:
  /// **'Pairs merged and aliases hidden: {count}'**
  String adminDuplicateMergedCount(Object count);

  /// No description provided for @adminDuplicateRemainingCount.
  ///
  /// In en, this message translates to:
  /// **'Pairs remaining for manual review: {count}'**
  String adminDuplicateRemainingCount(Object count);

  /// No description provided for @adminDuplicateFailedCount.
  ///
  /// In en, this message translates to:
  /// **'Operations not completed: {count}'**
  String adminDuplicateFailedCount(Object count);

  /// No description provided for @adminDuplicateConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm safe bulk merge'**
  String get adminDuplicateConfirmTitle;

  /// No description provided for @adminDuplicateConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Only {mergeCount} alias records will be hidden, with their links to canonical stations saved in the review log. No documents will be deleted. {reviewCount} pairs will remain for manual review.'**
  String adminDuplicateConfirmMessage(Object mergeCount, Object reviewCount);

  /// No description provided for @adminDuplicateGoBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get adminDuplicateGoBack;

  /// No description provided for @adminDuplicateExecute.
  ///
  /// In en, this message translates to:
  /// **'Run merge'**
  String get adminDuplicateExecute;

  /// No description provided for @adminDuplicateAdminRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in as an admin to run the merge.'**
  String get adminDuplicateAdminRequired;

  /// No description provided for @adminDuplicateMergeSuccess.
  ///
  /// In en, this message translates to:
  /// **'Hidden {count} aliases without deleting records.'**
  String adminDuplicateMergeSuccess(Object count);

  /// No description provided for @adminDuplicateMergePartial.
  ///
  /// In en, this message translates to:
  /// **'Hidden {count} aliases; {failedCount} operations failed. See the report for details.'**
  String adminDuplicateMergePartial(Object count, Object failedCount);

  /// No description provided for @adminDuplicateMergeError.
  ///
  /// In en, this message translates to:
  /// **'Merge failed.'**
  String get adminDuplicateMergeError;

  /// No description provided for @adminReportedDelayRoute.
  ///
  /// In en, this message translates to:
  /// **'Reported delay: {from} → {to}'**
  String adminReportedDelayRoute(Object from, Object to);

  /// No description provided for @mapApproximateLocationPending.
  ///
  /// In en, this message translates to:
  /// **'Approximate location - verification pending'**
  String get mapApproximateLocationPending;

  /// No description provided for @notificationsChannelName.
  ///
  /// In en, this message translates to:
  /// **'Trip alerts'**
  String get notificationsChannelName;

  /// No description provided for @notificationsChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Schedule reminders and local alerts for favorite trips'**
  String get notificationsChannelDescription;

  /// No description provided for @notificationsFavoriteTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder for your favorite trip'**
  String get notificationsFavoriteTripTitle;

  /// No description provided for @notificationsFavoriteTripBody.
  ///
  /// In en, this message translates to:
  /// **'A trip to {destination} is scheduled for {time}. Today\'s schedule may differ.'**
  String notificationsFavoriteTripBody(Object destination, Object time);

  /// No description provided for @notificationsCrowdTitle.
  ///
  /// In en, this message translates to:
  /// **'Crowding reports on a favorite line'**
  String get notificationsCrowdTitle;

  /// No description provided for @notificationsCrowdBody.
  ///
  /// In en, this message translates to:
  /// **'{count} local crowding reports were received for {line}.'**
  String notificationsCrowdBody(Object count, Object line);

  /// No description provided for @adminTrainEstimatedData.
  ///
  /// In en, this message translates to:
  /// **'Estimated data'**
  String get adminTrainEstimatedData;

  /// No description provided for @adminTrainExtraStops.
  ///
  /// In en, this message translates to:
  /// **'+ {count} stops'**
  String adminTrainExtraStops(String count);

  /// No description provided for @adminTrainFirstClassFare.
  ///
  /// In en, this message translates to:
  /// **'First class'**
  String get adminTrainFirstClassFare;

  /// No description provided for @adminTrainSecondClassFare.
  ///
  /// In en, this message translates to:
  /// **'Second class'**
  String get adminTrainSecondClassFare;

  /// No description provided for @adminTrainCurrency.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get adminTrainCurrency;

  /// No description provided for @adminOverviewLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load dashboard data.'**
  String get adminOverviewLoadError;

  /// No description provided for @adminOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Egypt Transit Dashboard'**
  String get adminOverviewTitle;

  /// No description provided for @adminOverviewStations.
  ///
  /// In en, this message translates to:
  /// **'Total stations'**
  String get adminOverviewStations;

  /// No description provided for @adminOverviewTrainPairs.
  ///
  /// In en, this message translates to:
  /// **'Train pairs'**
  String get adminOverviewTrainPairs;

  /// No description provided for @adminOverviewVerifiedFares.
  ///
  /// In en, this message translates to:
  /// **'Verified fares'**
  String get adminOverviewVerifiedFares;

  /// No description provided for @adminOverviewVerifiedCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Verified coordinates'**
  String get adminOverviewVerifiedCoordinates;

  /// No description provided for @adminOverviewManualReview.
  ///
  /// In en, this message translates to:
  /// **'Remaining for manual review'**
  String get adminOverviewManualReview;

  /// No description provided for @adminOverviewTransportModes.
  ///
  /// In en, this message translates to:
  /// **'Supported transport modes'**
  String get adminOverviewTransportModes;

  /// No description provided for @adminOverviewModeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} modes'**
  String adminOverviewModeCount(String count);

  /// No description provided for @adminOverviewAddStation.
  ///
  /// In en, this message translates to:
  /// **'Add station'**
  String get adminOverviewAddStation;

  /// No description provided for @adminOverviewAddFare.
  ///
  /// In en, this message translates to:
  /// **'Add fare'**
  String get adminOverviewAddFare;

  /// No description provided for @adminOverviewTotalTrips.
  ///
  /// In en, this message translates to:
  /// **'Total trips'**
  String get adminOverviewTotalTrips;

  /// No description provided for @adminOverviewLoadingTrips.
  ///
  /// In en, this message translates to:
  /// **'Loading trip total...'**
  String get adminOverviewLoadingTrips;

  /// No description provided for @adminOverviewTripsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the trip total.'**
  String get adminOverviewTripsLoadError;

  /// No description provided for @adminOverviewLoadingReports.
  ///
  /// In en, this message translates to:
  /// **'Loading reports...'**
  String get adminOverviewLoadingReports;

  /// No description provided for @adminOverviewLoadingRatings.
  ///
  /// In en, this message translates to:
  /// **'Loading ratings...'**
  String get adminOverviewLoadingRatings;

  /// No description provided for @adminLiveEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Live updates'**
  String get adminLiveEventsTitle;

  /// No description provided for @adminLiveFeedUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Live updates are unavailable. Check the server token and connection.'**
  String get adminLiveFeedUnavailable;

  /// No description provided for @adminLiveUpdatesDisabled.
  ///
  /// In en, this message translates to:
  /// **'Live updates are currently disabled.'**
  String get adminLiveUpdatesDisabled;

  /// No description provided for @adminLiveFeedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recent updates.'**
  String get adminLiveFeedEmpty;

  /// No description provided for @adminNewEventBadge.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get adminNewEventBadge;

  /// No description provided for @adminAiReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip and delay reports'**
  String get adminAiReportsTitle;

  /// No description provided for @adminAiReportDelay.
  ///
  /// In en, this message translates to:
  /// **'Reported delay'**
  String get adminAiReportDelay;

  /// No description provided for @adminAiReportArrival.
  ///
  /// In en, this message translates to:
  /// **'Actual arrival'**
  String get adminAiReportArrival;

  /// No description provided for @adminAiReportNoNote.
  ///
  /// In en, this message translates to:
  /// **'No note'**
  String get adminAiReportNoNote;

  /// No description provided for @adminMinuteSingular.
  ///
  /// In en, this message translates to:
  /// **'minute'**
  String get adminMinuteSingular;

  /// No description provided for @adminMinuteDual.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get adminMinuteDual;

  /// No description provided for @adminMinutePlural.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get adminMinutePlural;

  /// No description provided for @adminEventNewRating.
  ///
  /// In en, this message translates to:
  /// **'New rating'**
  String get adminEventNewRating;

  /// No description provided for @adminEventNewTripReport.
  ///
  /// In en, this message translates to:
  /// **'New trip report'**
  String get adminEventNewTripReport;

  /// No description provided for @adminEventNewCrowdReport.
  ///
  /// In en, this message translates to:
  /// **'New crowd report'**
  String get adminEventNewCrowdReport;

  /// No description provided for @adminEventNewJourney.
  ///
  /// In en, this message translates to:
  /// **'New journey'**
  String get adminEventNewJourney;

  /// No description provided for @adminEventNewUpdate.
  ///
  /// In en, this message translates to:
  /// **'New update'**
  String get adminEventNewUpdate;

  /// No description provided for @adminCouldNotLoadStations.
  ///
  /// In en, this message translates to:
  /// **'Could not load stations; please try again.'**
  String get adminCouldNotLoadStations;

  /// No description provided for @adminCouldNotLoadStationData.
  ///
  /// In en, this message translates to:
  /// **'Could not load station data; please try again.'**
  String get adminCouldNotLoadStationData;

  /// No description provided for @adminCairoMetroThreeLines.
  ///
  /// In en, this message translates to:
  /// **'Cairo Metro · 3 lines'**
  String get adminCairoMetroThreeLines;

  /// No description provided for @adminStationCount.
  ///
  /// In en, this message translates to:
  /// **'{count} stations'**
  String adminStationCount(int count);

  /// No description provided for @adminRealStationCount.
  ///
  /// In en, this message translates to:
  /// **'{count} real stations'**
  String adminRealStationCount(int count);

  /// No description provided for @adminLineOne.
  ///
  /// In en, this message translates to:
  /// **'Line 1'**
  String get adminLineOne;

  /// No description provided for @adminLineTwo.
  ///
  /// In en, this message translates to:
  /// **'Line 2'**
  String get adminLineTwo;

  /// No description provided for @adminLineThree.
  ///
  /// In en, this message translates to:
  /// **'Line 3'**
  String get adminLineThree;

  /// No description provided for @homeDelayCarbonEstimate.
  ///
  /// In en, this message translates to:
  /// **'Delay & carbon estimate'**
  String get homeDelayCarbonEstimate;

  /// No description provided for @homeConsultVerifiedTrip.
  ///
  /// In en, this message translates to:
  /// **'Check a verified trip'**
  String get homeConsultVerifiedTrip;

  /// No description provided for @homeCanCatchTrainYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, you should make it.'**
  String get homeCanCatchTrainYes;

  /// No description provided for @homeCanCatchTrainNo.
  ///
  /// In en, this message translates to:
  /// **'No, you may miss it.'**
  String get homeCanCatchTrainNo;

  /// No description provided for @homeNextTrainAlternative.
  ///
  /// In en, this message translates to:
  /// **'Alternative: the next train is at {time}.'**
  String homeNextTrainAlternative(String time);

  /// No description provided for @homeAddDistanceToEstimate.
  ///
  /// In en, this message translates to:
  /// **'Add distance to estimate'**
  String get homeAddDistanceToEstimate;

  /// No description provided for @homeEstimateSource.
  ///
  /// In en, this message translates to:
  /// **'Source: DEFRA 2024, IPCC'**
  String get homeEstimateSource;

  /// No description provided for @homeShowDetails.
  ///
  /// In en, this message translates to:
  /// **'Show details'**
  String get homeShowDetails;

  /// No description provided for @homeHideDetails.
  ///
  /// In en, this message translates to:
  /// **'Hide details'**
  String get homeHideDetails;

  /// No description provided for @mapNeedInternet.
  ///
  /// In en, this message translates to:
  /// **'The map needs an internet connection.'**
  String get mapNeedInternet;

  /// No description provided for @mapMyLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get mapMyLocation;

  /// No description provided for @mapLineLabel.
  ///
  /// In en, this message translates to:
  /// **'Line: {line}'**
  String mapLineLabel(String line);

  /// No description provided for @mapNearestTripSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching for the nearest recorded trip...'**
  String get mapNearestTripSearching;

  /// No description provided for @mapScheduleUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Trip schedules are currently unavailable.'**
  String get mapScheduleUnavailable;

  /// No description provided for @mapNoNearbyTrip.
  ///
  /// In en, this message translates to:
  /// **'No nearby recorded trip is currently available.'**
  String get mapNoNearbyTrip;

  /// No description provided for @mapStartHere.
  ///
  /// In en, this message translates to:
  /// **'Start here'**
  String get mapStartHere;

  /// No description provided for @mapGoThere.
  ///
  /// In en, this message translates to:
  /// **'Go there'**
  String get mapGoThere;

  /// No description provided for @mapOpenSearchFailure.
  ///
  /// In en, this message translates to:
  /// **'Could not open search for this station right now.'**
  String get mapOpenSearchFailure;

  /// No description provided for @mapOpenExternalMapsFailure.
  ///
  /// In en, this message translates to:
  /// **'Could not open the maps app right now.'**
  String get mapOpenExternalMapsFailure;

  /// No description provided for @mapPartialRouteUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Part of this route is missing from the current station data.'**
  String get mapPartialRouteUnavailable;

  /// No description provided for @mapNearestTripInfo.
  ///
  /// In en, this message translates to:
  /// **'Nearest recorded trip: {time} to {destination}'**
  String mapNearestTripInfo(String time, String destination);

  /// No description provided for @mapTimeUnspecified.
  ///
  /// In en, this message translates to:
  /// **'Time not specified'**
  String get mapTimeUnspecified;

  /// No description provided for @historicalScheduleNotice.
  ///
  /// In en, this message translates to:
  /// **'These times come from historical schedules and may differ from today\'s timetable.'**
  String get historicalScheduleNotice;

  /// No description provided for @aiChatStartRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select From and To'**
  String get aiChatStartRequired;

  /// No description provided for @aiChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip assistant'**
  String get aiChatTitle;

  /// No description provided for @aiChatFromHint.
  ///
  /// In en, this message translates to:
  /// **'Starting city'**
  String get aiChatFromHint;

  /// No description provided for @aiChatToHint.
  ///
  /// In en, this message translates to:
  /// **'Destination city'**
  String get aiChatToHint;

  /// No description provided for @aiChatRouteButton.
  ///
  /// In en, this message translates to:
  /// **'Show trip route'**
  String get aiChatRouteButton;

  /// No description provided for @aiChatQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'Ask a question about your trip'**
  String get aiChatQuestionHint;

  /// No description provided for @aiChatSendQuestion.
  ///
  /// In en, this message translates to:
  /// **'Send question'**
  String get aiChatSendQuestion;

  /// No description provided for @aiChatStationsCount.
  ///
  /// In en, this message translates to:
  /// **'Stations: {count}'**
  String aiChatStationsCount(int count);

  /// No description provided for @aiChatDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration: {minutes} min'**
  String aiChatDurationLabel(int minutes);

  /// No description provided for @aiChatTransfersLabel.
  ///
  /// In en, this message translates to:
  /// **'Transfers: {count}'**
  String aiChatTransfersLabel(int count);

  /// No description provided for @aiChatLineLabel.
  ///
  /// In en, this message translates to:
  /// **'Line {line}'**
  String aiChatLineLabel(String line);

  /// No description provided for @aiChatRouteLeg.
  ///
  /// In en, this message translates to:
  /// **'From {from} to {to}'**
  String aiChatRouteLeg(String from, String to);

  /// No description provided for @aiChatStationsOnLeg.
  ///
  /// In en, this message translates to:
  /// **'{count} stations'**
  String aiChatStationsOnLeg(int count);

  /// No description provided for @notificationsSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip notifications'**
  String get notificationsSettingsTitle;

  /// No description provided for @notificationsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get notificationsEnabled;

  /// No description provided for @notificationsEnabledSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily local reminders based on saved departure times. They can run while the app is closed.'**
  String get notificationsEnabledSubtitle;

  /// No description provided for @notificationReminderBeforeTrip.
  ///
  /// In en, this message translates to:
  /// **'Reminder before the trip'**
  String get notificationReminderBeforeTrip;

  /// No description provided for @notificationReminderMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String notificationReminderMinutes(int minutes);

  /// No description provided for @notificationSettingsUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update notification settings right now.'**
  String get notificationSettingsUpdateFailed;

  /// No description provided for @notificationReminderSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the reminder time right now.'**
  String get notificationReminderSaveFailed;

  /// No description provided for @notificationScheduleDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Saved times are historical and may differ from today\'s timetable. Crowd alerts are sent only after repeated local reports on a favorite line. There is currently no reliable source for delays, line changes, or live crowding, so speculative alerts are not sent. On Xiaomi phones, you may need to enable autostart and exclude the app from battery optimization.'**
  String get notificationScheduleDisclaimer;

  /// No description provided for @meetingPointShareAction.
  ///
  /// In en, this message translates to:
  /// **'Share location'**
  String get meetingPointShareAction;

  /// No description provided for @meetingPointLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Meeting point link copied.'**
  String get meetingPointLinkCopied;

  /// No description provided for @searchNearestMetroFailure.
  ///
  /// In en, this message translates to:
  /// **'Could not load the nearest metro station right now.'**
  String get searchNearestMetroFailure;

  /// No description provided for @searchSharedTransportChooseTwo.
  ///
  /// In en, this message translates to:
  /// **'There is no direct service between these stations. Try choosing two stations on the same mode.'**
  String get searchSharedTransportChooseTwo;

  /// No description provided for @searchMetroStationCodesFailure.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare station details for this trip right now.'**
  String get searchMetroStationCodesFailure;

  /// No description provided for @settingsNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip notifications'**
  String get settingsNotificationsTitle;

  /// No description provided for @settingsNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage reminders for favorite trips'**
  String get settingsNotificationsSubtitle;

  /// No description provided for @settingsAiAssistantTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip assistant'**
  String get settingsAiAssistantTitle;

  /// No description provided for @settingsMeetingPointTitle.
  ///
  /// In en, this message translates to:
  /// **'Meeting point'**
  String get settingsMeetingPointTitle;

  /// No description provided for @settingsGreenImpactTitle.
  ///
  /// In en, this message translates to:
  /// **'My Green Impact'**
  String get settingsGreenImpactTitle;

  /// No description provided for @tripFavoriteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get tripFavoriteAdd;

  /// No description provided for @tripFavoriteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get tripFavoriteRemove;

  /// No description provided for @tripDepartureTime.
  ///
  /// In en, this message translates to:
  /// **'Departure time: {time}'**
  String tripDepartureTime(String time);

  /// No description provided for @tripShowOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show on map'**
  String get tripShowOnMap;

  /// No description provided for @resultsSchedulesAdmin.
  ///
  /// In en, this message translates to:
  /// **'Schedules will be added by the administrator.'**
  String get resultsSchedulesAdmin;

  /// No description provided for @resultsOsmStations.
  ///
  /// In en, this message translates to:
  /// **'OSM stations'**
  String get resultsOsmStations;

  /// No description provided for @approximateTrainRoute.
  ///
  /// In en, this message translates to:
  /// **'Approximate train trip'**
  String get approximateTrainRoute;

  /// No description provided for @approximateDirectTrainRoute.
  ///
  /// In en, this message translates to:
  /// **'Approximate direct trip'**
  String get approximateDirectTrainRoute;

  /// No description provided for @approximateOneTransferTrainRoute.
  ///
  /// In en, this message translates to:
  /// **'Approximate trip with one transfer'**
  String get approximateOneTransferTrainRoute;

  /// No description provided for @noDirectTrainRoute.
  ///
  /// In en, this message translates to:
  /// **'No direct route is available.'**
  String get noDirectTrainRoute;

  /// No description provided for @approximateFromStation.
  ///
  /// In en, this message translates to:
  /// **'From: {station}'**
  String approximateFromStation(String station);

  /// No description provided for @approximateToStation.
  ///
  /// In en, this message translates to:
  /// **'To: {station}'**
  String approximateToStation(String station);

  /// No description provided for @approximateScheduleWarning.
  ///
  /// In en, this message translates to:
  /// **'Approximate times - check at the station.'**
  String get approximateScheduleWarning;

  /// No description provided for @approximateDurationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Estimated duration is unavailable because station coordinates are missing.'**
  String get approximateDurationUnavailable;

  /// No description provided for @approximateDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated duration: {duration}'**
  String approximateDurationLabel(String duration);

  /// No description provided for @approximateTransferAt.
  ///
  /// In en, this message translates to:
  /// **'Transfer at {station}'**
  String approximateTransferAt(String station);

  /// No description provided for @approximateLegLabel.
  ///
  /// In en, this message translates to:
  /// **'Leg {index}: {from} to {to}'**
  String approximateLegLabel(int index, String from, String to);

  /// No description provided for @homeOperationalPressureUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Forecasts are unavailable until verified timetables and recent real reports are available.'**
  String get homeOperationalPressureUnavailable;

  /// No description provided for @homeDelayScenarioTitle.
  ///
  /// In en, this message translates to:
  /// **'What if the train is 15 minutes late?'**
  String get homeDelayScenarioTitle;

  /// No description provided for @homeDelayLeaveAt.
  ///
  /// In en, this message translates to:
  /// **'If the train is {minutes} minutes late, leave home at {time}.'**
  String homeDelayLeaveAt(int minutes, String time);

  /// No description provided for @homeCarbonEstimateTitle.
  ///
  /// In en, this message translates to:
  /// **'Carbon estimate'**
  String get homeCarbonEstimateTitle;

  /// No description provided for @homeCarbonEstimateDescription.
  ///
  /// In en, this message translates to:
  /// **'Estimate based on DEFRA factors'**
  String get homeCarbonEstimateDescription;

  /// No description provided for @homeOsmCoverageTitle.
  ///
  /// In en, this message translates to:
  /// **'7.4% of governorates have fewer than 5 stations in OpenStreetMap'**
  String get homeOsmCoverageTitle;

  /// No description provided for @homeOsmCoverageDescription.
  ///
  /// In en, this message translates to:
  /// **'This is why we use passenger reports and local data, not maps alone.'**
  String get homeOsmCoverageDescription;

  /// No description provided for @resultsNoStations.
  ///
  /// In en, this message translates to:
  /// **'No stations are available.'**
  String get resultsNoStations;

  /// No description provided for @aiChatServerResponseUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Could not understand the server response. Try again.'**
  String get aiChatServerResponseUnreadable;

  /// No description provided for @aiChatShowRouteOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show route on map'**
  String get aiChatShowRouteOnMap;

  /// No description provided for @exploreStations.
  ///
  /// In en, this message translates to:
  /// **'Explore stations'**
  String get exploreStations;

  /// No description provided for @notificationPermissionNotice.
  ///
  /// In en, this message translates to:
  /// **'Allow app notifications and precise alerts to enable reminders.'**
  String get notificationPermissionNotice;

  /// No description provided for @adminAiDashboardDisclosure.
  ///
  /// In en, this message translates to:
  /// **'This uses average user-reported real delays from the last 7 days. It does not show a forecast until a verified timetable and recent reports are available for the route.'**
  String get adminAiDashboardDisclosure;

  /// No description provided for @adminPricesTitle.
  ///
  /// In en, this message translates to:
  /// **'Ticket prices'**
  String get adminPricesTitle;

  /// No description provided for @adminTransportSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Update prices and schedules'**
  String get adminTransportSettingsTitle;

  /// No description provided for @adminTransportSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Each mode\'s settings are saved and propagated to its stations.'**
  String get adminTransportSettingsDescription;

  /// No description provided for @adminTransportSettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings updated for {count} stations'**
  String adminTransportSettingsSaved(String count);

  /// No description provided for @transportLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {date}'**
  String transportLastUpdated(String date);

  /// No description provided for @transportPricesUpdated.
  ///
  /// In en, this message translates to:
  /// **'Prices updated on {date}'**
  String transportPricesUpdated(String date);

  /// No description provided for @transportModePriceLabel.
  ///
  /// In en, this message translates to:
  /// **'{mode}: EGP {price}'**
  String transportModePriceLabel(String mode, String price);

  /// No description provided for @transportPricesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Current prices could not be loaded.'**
  String get transportPricesUnavailable;

  /// No description provided for @adminAddPrice.
  ///
  /// In en, this message translates to:
  /// **'Add price'**
  String get adminAddPrice;

  /// No description provided for @adminEditPrice.
  ///
  /// In en, this message translates to:
  /// **'Edit price'**
  String get adminEditPrice;

  /// No description provided for @adminFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get adminFrom;

  /// No description provided for @adminTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get adminTo;

  /// No description provided for @adminTransportMode.
  ///
  /// In en, this message translates to:
  /// **'Transport mode'**
  String get adminTransportMode;

  /// No description provided for @adminGrade.
  ///
  /// In en, this message translates to:
  /// **'Class / type'**
  String get adminGrade;

  /// No description provided for @adminPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get adminPrice;

  /// No description provided for @adminFareDate.
  ///
  /// In en, this message translates to:
  /// **'Fare effective date'**
  String get adminFareDate;

  /// No description provided for @adminPriceSource.
  ///
  /// In en, this message translates to:
  /// **'Official price source (URL)'**
  String get adminPriceSource;

  /// No description provided for @adminConfirmCurrentOfficialPrice.
  ///
  /// In en, this message translates to:
  /// **'I confirm this is a current fare from an official source'**
  String get adminConfirmCurrentOfficialPrice;

  /// No description provided for @adminNoPrices.
  ///
  /// In en, this message translates to:
  /// **'No prices have been added.'**
  String get adminNoPrices;

  /// No description provided for @adminDeletePrice.
  ///
  /// In en, this message translates to:
  /// **'Delete price'**
  String get adminDeletePrice;

  /// No description provided for @adminDeletePriceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this price?'**
  String get adminDeletePriceConfirm;

  /// No description provided for @adminArabicName.
  ///
  /// In en, this message translates to:
  /// **'Arabic name'**
  String get adminArabicName;

  /// No description provided for @adminEnglishName.
  ///
  /// In en, this message translates to:
  /// **'English name'**
  String get adminEnglishName;

  /// No description provided for @adminCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get adminCity;

  /// No description provided for @adminSelectGovernorate.
  ///
  /// In en, this message translates to:
  /// **'Select a governorate'**
  String get adminSelectGovernorate;

  /// No description provided for @adminTransportTypes.
  ///
  /// In en, this message translates to:
  /// **'Transport modes'**
  String get adminTransportTypes;

  /// No description provided for @adminSelectTransportType.
  ///
  /// In en, this message translates to:
  /// **'Select at least one transport mode'**
  String get adminSelectTransportType;

  /// No description provided for @adminHideStation.
  ///
  /// In en, this message translates to:
  /// **'Hide station'**
  String get adminHideStation;

  /// No description provided for @adminHideStationConfirm.
  ///
  /// In en, this message translates to:
  /// **'This station will be hidden from passengers. Continue?'**
  String get adminHideStationConfirm;

  /// No description provided for @adminRequiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get adminRequiredField;

  /// No description provided for @adminFareInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the price, date, official source URL, and current-fare confirmation.'**
  String get adminFareInvalid;

  /// No description provided for @adminFareSameGovernorate.
  ///
  /// In en, this message translates to:
  /// **'Choose two different governorates.'**
  String get adminFareSameGovernorate;

  /// No description provided for @adminPriceUpdatedLive.
  ///
  /// In en, this message translates to:
  /// **'Updated live'**
  String get adminPriceUpdatedLive;

  /// No description provided for @adminFaresLabel.
  ///
  /// In en, this message translates to:
  /// **'Fares'**
  String get adminFaresLabel;

  /// No description provided for @adminSchedulesLabel.
  ///
  /// In en, this message translates to:
  /// **'Schedules'**
  String get adminSchedulesLabel;

  /// No description provided for @adminMinStations.
  ///
  /// In en, this message translates to:
  /// **'Minimum stations'**
  String get adminMinStations;

  /// No description provided for @adminMaxStations.
  ///
  /// In en, this message translates to:
  /// **'Maximum stations'**
  String get adminMaxStations;

  /// No description provided for @adminSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get adminSource;

  /// No description provided for @adminFirstTrip.
  ///
  /// In en, this message translates to:
  /// **'First trip'**
  String get adminFirstTrip;

  /// No description provided for @adminLastTrip.
  ///
  /// In en, this message translates to:
  /// **'Last trip'**
  String get adminLastTrip;

  /// No description provided for @adminPeakFrequency.
  ///
  /// In en, this message translates to:
  /// **'Peak frequency (min)'**
  String get adminPeakFrequency;

  /// No description provided for @adminOffpeakFrequency.
  ///
  /// In en, this message translates to:
  /// **'Off-peak frequency (min)'**
  String get adminOffpeakFrequency;

  /// No description provided for @adminNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get adminNotes;

  /// No description provided for @adminLineLabel.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get adminLineLabel;

  /// No description provided for @adminTransferStation.
  ///
  /// In en, this message translates to:
  /// **'Transfer station'**
  String get adminTransferStation;

  /// No description provided for @adminStationArabicName.
  ///
  /// In en, this message translates to:
  /// **'Arabic station name'**
  String get adminStationArabicName;

  /// No description provided for @adminStationEnglishName.
  ///
  /// In en, this message translates to:
  /// **'English station name'**
  String get adminStationEnglishName;

  /// No description provided for @adminNoSchedules.
  ///
  /// In en, this message translates to:
  /// **'No schedules have been added.'**
  String get adminNoSchedules;

  /// No description provided for @adminAddSchedule.
  ///
  /// In en, this message translates to:
  /// **'Add schedule'**
  String get adminAddSchedule;

  /// No description provided for @adminEditSchedule.
  ///
  /// In en, this message translates to:
  /// **'Edit schedule'**
  String get adminEditSchedule;

  /// No description provided for @adminDeleteSchedule.
  ///
  /// In en, this message translates to:
  /// **'Delete schedule'**
  String get adminDeleteSchedule;

  /// No description provided for @adminDeleteScheduleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this schedule?'**
  String get adminDeleteScheduleConfirm;

  /// No description provided for @adminBackendTokenRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the backend admin token to edit this data.'**
  String get adminBackendTokenRequired;

  /// No description provided for @modeMonorail.
  ///
  /// In en, this message translates to:
  /// **'Monorail'**
  String get modeMonorail;

  /// No description provided for @modeElectricTrain.
  ///
  /// In en, this message translates to:
  /// **'Electric train'**
  String get modeElectricTrain;

  /// No description provided for @modeBrt.
  ///
  /// In en, this message translates to:
  /// **'BRT'**
  String get modeBrt;

  /// No description provided for @offlinePlanTrainJourney.
  ///
  /// In en, this message translates to:
  /// **'Plan a train journey'**
  String get offlinePlanTrainJourney;

  /// No description provided for @offlineBundledDataDescription.
  ///
  /// In en, this message translates to:
  /// **'Search uses the bundled FINAL dataset offline.'**
  String get offlineBundledDataDescription;

  /// No description provided for @offlineTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'TOTAL'**
  String get offlineTotalLabel;

  /// No description provided for @offlineLegLabel.
  ///
  /// In en, this message translates to:
  /// **'Leg {index} · Train'**
  String offlineLegLabel(int index);

  /// No description provided for @offlineVerifiedStationLocations.
  ///
  /// In en, this message translates to:
  /// **'Verified station locations'**
  String get offlineVerifiedStationLocations;

  /// No description provided for @offlineCoordinatePlotSummary.
  ///
  /// In en, this message translates to:
  /// **'Offline coordinate plot · {count} verified locations'**
  String offlineCoordinatePlotSummary(int count);

  /// No description provided for @offlineVerifiedCoordinatesCount.
  ///
  /// In en, this message translates to:
  /// **'Stations with verified coordinates ({count})'**
  String offlineVerifiedCoordinatesCount(int count);

  /// No description provided for @offlineMissingCoordinatesCount.
  ///
  /// In en, this message translates to:
  /// **'Locations to add manually ({count})'**
  String offlineMissingCoordinatesCount(int count);

  /// No description provided for @offlineLocationPending.
  ///
  /// In en, this message translates to:
  /// **'Location to be added manually'**
  String get offlineLocationPending;

  /// No description provided for @offlineDemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Minya–Alexandria demo'**
  String get offlineDemoTitle;

  /// No description provided for @offlineDemoButton.
  ///
  /// In en, this message translates to:
  /// **'Demo: Minya → Alexandria'**
  String get offlineDemoButton;

  /// No description provided for @offlineDemoLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the demo: {error}'**
  String offlineDemoLoadError(String error);

  /// No description provided for @offlineDemoTotalRoute.
  ///
  /// In en, this message translates to:
  /// **'TOTAL = Minya–Cairo + Cairo–Alexandria'**
  String get offlineDemoTotalRoute;

  /// No description provided for @offlineLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the offline transit master: {message}'**
  String offlineLoadError(String message);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'de', 'en', 'fr', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
