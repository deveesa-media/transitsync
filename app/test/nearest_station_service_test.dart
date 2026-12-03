import 'package:app/core/models/enums.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/services/nearest_station_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

Station _station(
  String id,
  double latitude,
  double longitude, {
  TransitMode mode = TransitMode.metro,
}) {
  return Station(
    id: id,
    name: LocalizedText({'en': id}),
    governorateId: 'test',
    latitude: latitude,
    longitude: longitude,
    modes: [mode],
  );
}

void main() {
  final service = NearestStationService();

  test('Haversine distance is measured in meters', () {
    expect(
      NearestStationService.distanceMeters(0, 0, 0, 1),
      closeTo(111195, 2),
    );
  });

  test(
    'returns nearest stations, filters transport, and flags walk limits',
    () {
      final stations = [
        _station('far', 0, 0.02),
        _station('near', 0, 0.001),
        _station('bus', 0, 0.0005, mode: TransitMode.bus),
      ];

      final all = service.findNearest(
        stations: stations,
        origin: const LatLng(0, 0),
        walkingSpeedKmh: 5,
        maxWalkingDistanceMeters: 100,
        mode: TransitMode.metro,
        limit: 2,
      );
      final busOnly = service.findNearest(
        stations: stations,
        origin: const LatLng(0, 0),
        walkingSpeedKmh: 5,
        maxWalkingDistanceMeters: 600,
        mode: TransitMode.bus,
      );

      expect(all.map((station) => station.station.id), ['near', 'far']);
      expect(all.first.walkingMinutes, 2);
      expect(all.first.exceedsWalkingLimit, isTrue);
      expect(busOnly.map((station) => station.station.id), ['bus']);
    },
  );

  test('does not use a station without coordinates for distance searches', () {
    final result = service.findNearest(
      stations: [
        _station('no-gps', 0, 0),
        _station('located', 0, 0.001),
      ],
      origin: const LatLng(0, 0),
      walkingSpeedKmh: 5,
      maxWalkingDistanceMeters: 600,
      limit: 1,
    );

    expect(result, hasLength(1));
    expect(result.single.station.id, 'located');
  });

  test('includes nearest stations beyond 10 kilometers', () {
    final result = service.findNearest(
      stations: [_station('distant', 0, 1)],
      origin: const LatLng(0, 0),
      walkingSpeedKmh: 5,
      maxWalkingDistanceMeters: 600,
    );

    expect(result, hasLength(1));
    expect(result.single.station.id, 'distant');
    expect(result.single.distanceMeters, greaterThan(10000));
  });

  test('nearby search excludes stations farther than its configured radius', () {
    final result = service.findNearest(
      stations: [
        _station('near', 0, 0.05),
        _station('far', 0, 0.11),
      ],
      origin: const LatLng(0, 0),
      walkingSpeedKmh: 5,
      maxWalkingDistanceMeters: 600,
      maxDistanceMeters: 10000,
    );

    expect(result.map((item) => item.station.id), ['near']);
    expect(result.single.walkingMinutes, greaterThan(0));
  });

  test('narrows a 10000-station dataset before calculating distances', () {
    final stations = [
      for (var index = 0; index < 10000; index++)
        _station(
          's$index',
          (index ~/ 100 - 50) * 0.001,
          (index % 100 - 50) * 0.001,
        ),
    ];
    final stopwatch = Stopwatch()..start();

    final result = service.findNearest(
      stations: stations,
      origin: const LatLng(0, 0),
      walkingSpeedKmh: 5,
      maxWalkingDistanceMeters: 600,
    );
    stopwatch.stop();

    expect(result, hasLength(20));
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 1)));
  });
}
