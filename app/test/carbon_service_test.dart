import 'package:app/core/config/emission_factors.dart';
import 'package:app/core/models/enums.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/trip.dart';
import 'package:app/core/services/carbon_service.dart';
import 'package:flutter_test/flutter_test.dart';

Trip _trip({required TransitMode mode, List<TripCoordinate>? geometry}) => Trip(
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
      from: const LocalizedText({'en': 'Start'}),
      to: const LocalizedText({'en': 'End'}),
      minutes: 20,
      geometry: geometry,
    ),
  ],
);

void main() {
  const service = CarbonService();
  const equatorRoute = [
    TripCoordinate(latitude: 0, longitude: 0),
    TripCoordinate(latitude: 0, longitude: 0.01),
  ];

  test('uses routed geometry and sourced factors for its estimate', () {
    final estimate = service.estimate(
      _trip(mode: TransitMode.train, geometry: equatorRoute),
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

  test(
    'does not replace missing route geometry with straight-line distance',
    () {
      expect(service.estimate(_trip(mode: TransitMode.train)), isNull);
    },
  );

  test('does not estimate modes without a cited factor', () {
    expect(EmissionFactors.forMode(TransitMode.microbus), isNull);
    expect(
      service.estimate(
        _trip(mode: TransitMode.microbus, geometry: equatorRoute),
      ),
      isNull,
    );
  });

  test('walking has zero operational emissions', () {
    expect(EmissionFactors.forMode(TransitMode.walk), 0);
    final estimate = service.estimate(
      _trip(mode: TransitMode.walk, geometry: equatorRoute),
    )!;
    expect(estimate.transitKgCo2e, 0);
  });

  test(
    'trip geometry survives serialization and invalid points are rejected',
    () {
      final leg = _trip(
        mode: TransitMode.train,
        geometry: equatorRoute,
      ).legs.single;

      expect(TripLeg.fromJson(leg.toJson()).geometry, equatorRoute);
      expect(
        () => TripLeg.fromJson({
          ...leg.toJson(),
          'geometry': [
            [0, 0],
            [91, 0],
          ],
        }),
        throwsFormatException,
      );
    },
  );
}
