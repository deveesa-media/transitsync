import 'package:app/core/config/emission_factors.dart';
import 'package:app/core/models/enums.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/models/trip.dart';
import 'package:app/core/services/carbon_service.dart';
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

  test('uses straight-line station coordinates and sourced factors', () {
    final estimate = service.estimate(
      _trip(mode: TransitMode.train),
      stations: stations,
    )!;
    final expectedDistance = 1111.949;

    expect(estimate.distanceMeters, closeTo(expectedDistance, 0.2));
    expect(
      estimate.transitKgCo2e,
      closeTo(
        expectedDistance /
            1000 *
            EmissionFactors.nationalRailKgCo2ePerPassengerKm,
        0.00001,
      ),
    );
    final expectedCarEmissions =
        expectedDistance / 1000 * EmissionFactors.privateCarKgCo2ePerKm;
    expect(estimate.privateCarKgCo2e, closeTo(expectedCarEmissions, 0.00001));
    expect(
      estimate.netSavingsKgCo2e,
      closeTo(expectedCarEmissions - estimate.transitKgCo2e, 0.00001),
    );
    expect(estimate.treeYearsEquivalent, greaterThan(0));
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

  test('does not estimate modes without a cited factor', () {
    expect(EmissionFactors.forMode(TransitMode.microbus), isNull);
    expect(
      service.estimate(_trip(mode: TransitMode.microbus), stations: stations),
      isNull,
    );
  });

  test('walking has zero operational emissions', () {
    expect(EmissionFactors.forMode(TransitMode.walk), 0);
    final estimate = service.estimate(
      _trip(mode: TransitMode.walk),
      stations: stations,
    )!;
    expect(estimate.transitKgCo2e, 0);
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
    )!;

    expect(estimate.distanceMeters, closeTo(2223.898, 0.4));
  });
}
