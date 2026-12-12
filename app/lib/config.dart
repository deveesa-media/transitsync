import 'core/config/app_config.dart';

String getBaseUrl() {
  if (AppConfig.apiBaseUrl.isNotEmpty) {
    return AppConfig.apiBaseUrl;
  }
  return AppConfig.tripsApiBaseUrl;
}
