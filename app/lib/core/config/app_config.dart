/// Build-time configuration. No secrets live here: values come from
/// `--dart-define` flags, for example:
/// `flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com`
abstract final class AppConfig {
  static const bool useMock = bool.fromEnvironment(
    'USE_MOCK',
    defaultValue: true,
  );
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );
  static const int nearestStationLimit = 20;
  static const int nearbyStationCoverageWarningMeters = 10000;
  static const int meetingPointSuggestionLimit = 3;
  static const double safetyWalkingDistanceWeight = 0.30;
  static const double safetyTimeOfDayWeight = 0.25;
  static const double safetyStationSourceWeight = 0.25;
  static const double safetyLightingWeight = 0.20;
  static const int safetyWalkingDistanceScoreRangeMeters = 2000;
  static const int safetyDaylightStartMinute = 360;
  static const int safetyNightStartMinute = 1200;
  static const int safetyDaylightScore = 90;
  static const int safetyNightScore = 60;
  static const int safetyOfficialStationScore = 100;
  static const int safetyOpenDataStationScore = 75;
  static const int safetyOsmStationScore = 55;
  static const int safetyLitStationScore = 100;
  static const int safetyUnlitStationScore = 35;
  static const double safetyConfidenceHighThreshold = 0.90;
  static const double safetyConfidenceMediumThreshold = 0.65;
  static const int feedbackAlertMinimumReports = 3;
  static const int feedbackAlertMaximumDiameterMeters = 500;
  static const int arrivalRadiusMeters = 35;
  static const int safetyLateGraceMinutes = 15;
}
