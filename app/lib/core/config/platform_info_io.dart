import 'dart:io';

bool get isAndroid => Platform.isAndroid;
bool get isIOS => Platform.isIOS;

bool get isIOSSimulator {
  if (!Platform.isIOS) {
    return false;
  }

  const simulatorEnvironmentKeys = [
    'SIMULATOR_DEVICE_NAME',
    'SIMULATOR_UDID',
    'SIMULATOR_MODEL_IDENTIFIER',
  ];
  return simulatorEnvironmentKeys.any(Platform.environment.containsKey);
}
