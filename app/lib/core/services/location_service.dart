import 'dart:async';

import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

enum LocationPermissionResult {
  granted,
  denied,
  permanentlyDenied,
  serviceDisabled,
  unavailable,
}

enum LocationIssue { permissionDenied, serviceDisabled, positionUnavailable }

class LocationAccessException implements Exception {
  const LocationAccessException(this.issue);

  final LocationIssue issue;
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
      if (permission == LocationPermission.unableToDetermine) {
        return LocationPermissionResult.unavailable;
      }
      return LocationPermissionResult.granted;
    } on PlatformException {
      return LocationPermissionResult.unavailable;
    } on MissingPluginException {
      return LocationPermissionResult.unavailable;
    }
  }

  Future<void> ensurePermission() async {
    final result = await requestPermission();
    switch (result) {
      case LocationPermissionResult.granted:
        return;
      case LocationPermissionResult.denied:
      case LocationPermissionResult.permanentlyDenied:
        throw const LocationAccessException(LocationIssue.permissionDenied);
      case LocationPermissionResult.serviceDisabled:
        throw const LocationAccessException(LocationIssue.serviceDisabled);
      case LocationPermissionResult.unavailable:
        throw const LocationAccessException(LocationIssue.positionUnavailable);
    }
  }

  Future<LatLng> currentLocation() async {
    await ensurePermission();
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      ).timeout(const Duration(seconds: 15));
      return LatLng(position.latitude, position.longitude);
    } on LocationServiceDisabledException {
      throw const LocationAccessException(LocationIssue.serviceDisabled);
    } on PermissionDeniedException {
      throw const LocationAccessException(LocationIssue.permissionDenied);
    } on TimeoutException {
      throw const LocationAccessException(LocationIssue.positionUnavailable);
    } on PlatformException {
      throw const LocationAccessException(LocationIssue.positionUnavailable);
    }
  }

  Stream<LatLng> positionStream() => Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    ),
  ).map((position) => LatLng(position.latitude, position.longitude));
}
