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
  static const int nearestStationLimit = 8;
  static const int nearbyStationCoverageWarningMeters = 10000;
  static const int meetingPointSuggestionLimit = 3;
  static const int arrivalRadiusMeters = 35;
  static const int safetyLateGraceMinutes = 15;
}
