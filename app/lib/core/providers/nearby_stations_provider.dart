import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../config/app_config.dart';
import '../models/enums.dart';
import '../models/network.dart';
import '../models/transit_data.dart';
import '../services/location_service.dart';
import '../services/nearest_station_service.dart';
import 'settings_provider.dart';
import 'transit_data_provider.dart';
import 'transit_providers.dart';

final locationServiceProvider = Provider<LocationService>(
  (ref) => LocationService(),
);

final nearestStationServiceProvider = Provider<NearestStationService>(
  (ref) => NearestStationService(),
);

class NearbyStationsState {
  const NearbyStationsState({
    this.position,
    this.isLoadingLocation = false,
    this.locationIssue,
    this.modeFilter,
    this.walkingStation,
    this.arrivedStationId,
  });

  final LatLng? position;
  final bool isLoadingLocation;
  final LocationIssue? locationIssue;
  final TransitMode? modeFilter;
  final Station? walkingStation;
  final String? arrivedStationId;

  NearbyStationsState copyWith({
    LatLng? position,
    bool clearPosition = false,
    bool? isLoadingLocation,
    LocationIssue? locationIssue,
    bool clearLocationIssue = false,
    TransitMode? modeFilter,
    bool clearModeFilter = false,
    Station? walkingStation,
    bool clearWalkingStation = false,
    String? arrivedStationId,
    bool clearArrivedStation = false,
  }) {
    return NearbyStationsState(
      position: clearPosition ? null : position ?? this.position,
      isLoadingLocation: isLoadingLocation ?? this.isLoadingLocation,
      locationIssue: clearLocationIssue
          ? null
          : locationIssue ?? this.locationIssue,
      modeFilter: clearModeFilter ? null : modeFilter ?? this.modeFilter,
      walkingStation: clearWalkingStation
          ? null
          : walkingStation ?? this.walkingStation,
      arrivedStationId: clearArrivedStation
          ? null
          : arrivedStationId ?? this.arrivedStationId,
    );
  }
}

class NearbyStationsNotifier extends Notifier<NearbyStationsState> {
  StreamSubscription<LatLng>? _positionSubscription;
  LocationService get _location => ref.read(locationServiceProvider);

  @override
  NearbyStationsState build() {
    ref.onDispose(_cancelTracking);
    return const NearbyStationsState();
  }

  Future<void> locate() async {
    state = state.copyWith(
      isLoadingLocation: true,
      clearPosition: true,
      clearLocationIssue: true,
    );
    try {
      final position = await _location.currentLocation();
      state = state.copyWith(
        position: position,
        isLoadingLocation: false,
        clearLocationIssue: true,
      );
    } on LocationAccessException catch (error) {
      state = state.copyWith(
        isLoadingLocation: false,
        locationIssue: error.issue,
      );
    } on Object catch (_) {
      state = state.copyWith(
        isLoadingLocation: false,
        locationIssue: LocationIssue.positionUnavailable,
      );
    }
  }

  void setManualLocation(LatLng position) {
    _cancelTracking();
    state = state.copyWith(
      position: position,
      isLoadingLocation: false,
      clearLocationIssue: true,
      clearWalkingStation: true,
      clearArrivedStation: true,
    );
  }

  void setModeFilter(TransitMode? mode) {
    state = mode == null
        ? state.copyWith(clearModeFilter: true)
        : state.copyWith(modeFilter: mode);
  }

  Future<void> startWalking(Station station) async {
    _cancelTracking();
    state = state.copyWith(
      walkingStation: station,
      clearArrivedStation: true,
      clearLocationIssue: true,
    );
    try {
      await _location.ensurePermission();
      _positionSubscription = _location.positionStream().listen(
        (position) => _updateWalkingPosition(position, station),
        onError: (Object error, StackTrace stackTrace) {
          final issue = switch (error) {
            LocationServiceDisabledException() => LocationIssue.serviceDisabled,
            PermissionDeniedException() => LocationIssue.permissionDenied,
            _ => LocationIssue.positionUnavailable,
          };
          state = state.copyWith(
            locationIssue: issue,
            clearWalkingStation: true,
          );
        },
      );
    } on LocationAccessException catch (error) {
      state = state.copyWith(
        locationIssue: error.issue,
        clearWalkingStation: true,
      );
    } on Object catch (_) {
      state = state.copyWith(
        locationIssue: LocationIssue.positionUnavailable,
        clearWalkingStation: true,
      );
    }
  }

  void stopWalking() {
    _cancelTracking();
    state = state.copyWith(
      clearWalkingStation: true,
      clearArrivedStation: true,
    );
  }

  void _updateWalkingPosition(LatLng position, Station station) {
    final arrived =
        NearestStationService.distanceMeters(
          position.latitude,
          position.longitude,
          station.latitude,
          station.longitude,
        ) <=
        AppConfig.arrivalRadiusMeters;
    state = state.copyWith(
      position: position,
      clearLocationIssue: true,
      arrivedStationId: arrived ? station.id : null,
      clearArrivedStation: !arrived,
    );
  }

  void _cancelTracking() {
    final subscription = _positionSubscription;
    _positionSubscription = null;
    if (subscription != null) unawaited(subscription.cancel());
  }
}

final nearbyStationsProvider =
    NotifierProvider<NearbyStationsNotifier, NearbyStationsState>(
      NearbyStationsNotifier.new,
    );

final nearestStationsProvider = Provider<AsyncValue<List<NearestStation>>>((
  ref,
) {
  final nearby = ref.watch(nearbyStationsProvider);
  final settings = ref.watch(settingsProvider);
  final stationList = ref.watch(localNearbyStationsProvider);
  final service = ref.watch(nearestStationServiceProvider);
  return stationList.whenData((stations) {
    final position = nearby.position;
    if (position == null) return const [];
    return service.findNearest(
      stations: stations,
      origin: position,
      walkingSpeedKmh: settings.walkingSpeedKmh,
      maxWalkingDistanceMeters: settings.maxWalkingDistanceMeters,
      mode: nearby.modeFilter,
      limit: AppConfig.nearestStationLimit,
      maxDistanceMeters: AppConfig.nearbyStationCoverageWarningMeters
          .toDouble(),
    );
  });
});

final homeNearestStationsProvider = FutureProvider<List<TransitStation>>((
  ref,
) async {
  final position = ref.watch(
    nearbyStationsProvider.select((state) => state.position),
  );
  try {
    final dataset = await ref.watch(passengerHomeDatasetProvider.future);
    return _orderHomeStations(dataset.stations, position);
  } on Object catch (_) {
    final fallback = await ref.watch(localTransitDatasetProvider.future);
    return _orderHomeStations(fallback.stations, position);
  }
}, retry: (_, _) => null);

List<TransitStation> _orderHomeStations(
  List<TransitStation> stations,
  LatLng? position,
) {
  final orderedStations = List<TransitStation>.of(stations);
  orderedStations.sort((first, second) {
    final firstHasCoordinates = _hasValidCoordinates(first);
    final secondHasCoordinates = _hasValidCoordinates(second);
    if (position != null && firstHasCoordinates != secondHasCoordinates) {
      return firstHasCoordinates ? -1 : 1;
    }
    if (position != null && firstHasCoordinates && secondHasCoordinates) {
      final distanceOrder =
          NearestStationService.distanceMeters(
            position.latitude,
            position.longitude,
            first.lat,
            first.lng,
          ).compareTo(
            NearestStationService.distanceMeters(
              position.latitude,
              position.longitude,
              second.lat,
              second.lng,
            ),
          );
      if (distanceOrder != 0) return distanceOrder;
    }
    final stationOrder = first.order.compareTo(second.order);
    return stationOrder != 0 ? stationOrder : first.id.compareTo(second.id);
  });
  return List.unmodifiable(orderedStations);
}

bool _hasValidCoordinates(TransitStation station) =>
    station.hasCoordinates &&
    station.lat.isFinite &&
    station.lng.isFinite &&
    station.lat >= -90 &&
    station.lat <= 90 &&
    station.lng >= -180 &&
    station.lng <= 180;
