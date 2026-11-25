import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

enum LocationPermissionResult {
  granted,
  denied,
  permanentlyDenied,
  serviceDisabled,
  unavailable,
}

class LocationService {
  Future<LocationPermissionResult> requestPermission() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return LocationPermissionResult.serviceDisabled;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return LocationPermissionResult.permanentlyDenied;
      }
      if (permission == LocationPermission.denied) {
        return LocationPermissionResult.denied;
      }
      return LocationPermissionResult.granted;
    } on PlatformException {
      return LocationPermissionResult.unavailable;
    }
  }
}
