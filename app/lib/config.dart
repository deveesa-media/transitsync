import 'core/config/app_config.dart';

String getBaseUrl() {
  if (AppConfig.apiBaseUrl.isNotEmpty) {
    return AppConfig.apiBaseUrl;
  }
  if (AppConfig.tripsApiBaseUrlOverride.isNotEmpty) {
    return AppConfig.tripsApiBaseUrlOverride;
  }
  return AppConfig.tripsApiBaseUrl;
}
