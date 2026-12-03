import 'package:flutter/foundation.dart' show kIsWeb;

import 'core/config/app_config.dart';
import 'core/config/platform_info_stub.dart'
    if (dart.library.io) 'core/config/platform_info_io.dart' as platform;

const bool _androidEmulator = bool.fromEnvironment(
  'ANDROID_EMULATOR',
  defaultValue: true,
);

String getBaseUrl() {
  if (AppConfig.apiBaseUrl.isNotEmpty) {
    return AppConfig.apiBaseUrl;
  }
  if (AppConfig.tripsApiBaseUrlOverride.isNotEmpty) {
    return AppConfig.tripsApiBaseUrlOverride;
  }
  if (kIsWeb) {
    return AppConfig.tripsApiBaseUrl;
  }

  if (platform.isAndroid) {
    return _androidEmulator
        ? 'http://10.0.2.2:8000'
        : 'http://${AppConfig.backendLanHost}:8000';
  }
  if (platform.isIOS) {
    return platform.isIOSSimulator
        ? 'http://localhost:8000'
        : 'http://${AppConfig.backendLanHost}:8000';
  }
  return AppConfig.tripsApiBaseUrl;
}
