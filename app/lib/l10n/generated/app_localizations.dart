import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';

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
    Locale('en'),
    Locale('es'),
    Locale('fr'),
  ];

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
  /// **'Please check your internet connection and try again.'**
  String get errorBody;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Where are you going today?'**
  String get homeGreeting;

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

  /// No description provided for @noTrips.
  ///
  /// In en, this message translates to:
  /// **'No trips found. Try another time.'**
  String get noTrips;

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

  /// No description provided for @modeBus.
  ///
  /// In en, this message translates to:
  /// **'Bus'**
  String get modeBus;

  /// No description provided for @modeMicrobus.
  ///
  /// In en, this message translates to:
  /// **'Microbus'**
  String get modeMicrobus;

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
  /// **'Day'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Night'**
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

  /// No description provided for @demoLoginNote.
  ///
  /// In en, this message translates to:
  /// **'Demo mode: any email and password will work. Real sign-in is handled by the backend.'**
  String get demoLoginNote;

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

  /// No description provided for @simulatedNote.
  ///
  /// In en, this message translates to:
  /// **'Results come from a simulated network, not live data.'**
  String get simulatedNote;

  /// No description provided for @modeTrain.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get modeTrain;

  /// No description provided for @reduceMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get reduceMotion;

  /// No description provided for @reduceMotionHint.
  ///
  /// In en, this message translates to:
  /// **'Turns off animations'**
  String get reduceMotionHint;

  /// No description provided for @demoDataNote.
  ///
  /// In en, this message translates to:
  /// **'Demo data: times and crowding are simulated.'**
  String get demoDataNote;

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

  /// No description provided for @mapRegion.
  ///
  /// In en, this message translates to:
  /// **'City and country'**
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

  /// No description provided for @mapOsmAttribution.
  ///
  /// In en, this message translates to:
  /// **'Community-mapped OpenStreetMap data; not official'**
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

  /// No description provided for @noSchedulesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No verified timetable data is available yet, so trip results cannot be displayed.'**
  String get noSchedulesAvailable;

  /// No description provided for @modeTram.
  ///
  /// In en, this message translates to:
  /// **'Tram'**
  String get modeTram;

  /// No description provided for @modeFerry.
  ///
  /// In en, this message translates to:
  /// **'Ferry'**
  String get modeFerry;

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
  /// **'{meters, select, 300{300 m} 600{600 m} 1000{1 km} 1500{1.5 km} other{{meters} m}}'**
  String walkDistance(String meters);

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

  /// No description provided for @connectionStatusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Network status is unavailable.'**
  String get connectionStatusUnavailable;

  /// No description provided for @simulationBadge.
  ///
  /// In en, this message translates to:
  /// **'Simulation · synthetic data'**
  String get simulationBadge;

  /// No description provided for @savedItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedItemsTitle;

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
      <String>['ar', 'en', 'es', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
