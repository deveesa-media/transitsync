import 'package:app/core/models/enums.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/models/trip.dart';
import 'package:app/core/services/carbon_service.dart';
import 'package:app/core/services/nearest_station_service.dart';
import 'package:flutter_test/flutter_test.dart';

Trip _trip({
  required TransitMode mode,
  String from = 'Start',
  String to = 'End',
  List<TripCoordinate>? geometry,
}) => Trip(
  id: 'trip-1',
  departureMinuteOfDay: 480,
  totalMinutes: 20,
  waitMinutes: 0,
  transfers: 0,
  crowd: CrowdLevel.low,
  crowdSource: CrowdSource.predicted,
  isLive: false,
  legs: [
    TripLeg(
      mode: mode,
      lineCode: 'L1',
      from: LocalizedText({'en': from}),
      to: LocalizedText({'en': to}),
      minutes: 20,
      geometry: geometry,
    ),
  ],
);

void main() {
  const service = CarbonService();
  const stations = [
    Station(
      id: 'start',
      name: LocalizedText({'en': 'Start'}),
      governorateId: 'test',
      latitude: 30,
      longitude: 31,
    ),
    Station(
      id: 'end',
      name: LocalizedText({'en': 'End'}),
      governorateId: 'test',
      latitude: 30.01,
      longitude: 31,
    ),
  ];

  test('applies the distance-based CO2 savings formula', () {
    final estimate = service.estimate(
      _trip(mode: TransitMode.train),
      stations: stations,
    );
    final expectedDistance = NearestStationService.distanceMeters(
      30,
      31,
      30.01,
      31,
    );

    expect(estimate, isNotNull);
    expect(estimate!.distanceMeters, closeTo(expectedDistance, 0.01));
    expect(
      estimate.netSavingsKgCo2e,
      closeTo(expectedDistance / 1000 * 0.12, 0.000001),
    );
  });

  test('does not estimate when station names do not resolve uniquely', () {
    expect(
      service.estimate(
        _trip(mode: TransitMode.train),
        stations: const [
          ...stations,
          Station(
            id: 'another-end',
            name: LocalizedText({'en': 'End'}),
            governorateId: 'other',
            latitude: 1,
            longitude: 1,
          ),
        ],
      ),
      isNull,
    );
    expect(
      service.estimate(
        _trip(mode: TransitMode.train, from: 'Unknown'),
        stations: stations,
      ),
      isNull,
    );
  });

  test('applies the same formula to public transport modes', () {
    expect(
      service.estimate(_trip(mode: TransitMode.microbus), stations: stations),
      isNotNull,
    );
  });

  test('does not assign assumed zero emissions to walking', () {
    expect(
      service.estimate(_trip(mode: TransitMode.walk), stations: stations),
      isNull,
    );
  });

  test('sums the straight-line distance of each ride leg', () {
    final twoLegTrip = Trip(
      id: 'two-legs',
      departureMinuteOfDay: 480,
      totalMinutes: 40,
      waitMinutes: 0,
      transfers: 1,
      crowd: CrowdLevel.low,
      crowdSource: CrowdSource.predicted,
      isLive: false,
      legs: [
        _trip(mode: TransitMode.train).legs.single,
        const TripLeg(
          mode: TransitMode.train,
          lineCode: 'L2',
          from: LocalizedText({'en': 'End'}),
          to: LocalizedText({'en': 'Finish'}),
          minutes: 20,
        ),
      ],
    );
    final estimate = service.estimate(
      twoLegTrip,
      stations: [
        ...stations,
        const Station(
          id: 'finish',
          name: LocalizedText({'en': 'Finish'}),
          governorateId: 'test',
          latitude: 30.02,
          longitude: 31,
        ),
      ],
    );
    expect(estimate, isNotNull);
    expect(
      estimate!.distanceMeters,
      closeTo(NearestStationService.distanceMeters(30, 31, 30.01, 31) * 2, 0.1),
    );
  });
}
