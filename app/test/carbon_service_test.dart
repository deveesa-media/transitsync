import 'package:app/core/models/enums.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/trip.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/services/carbon_service.dart';
import 'package:app/core/services/journey_planner.dart';
import 'package:flutter_test/flutter_test.dart';

Trip _trip(List<TransitMode> modes) => Trip(
  id: 'trip-1',
  departureMinuteOfDay: 480,
  totalMinutes: 20,
  waitMinutes: 0,
  transfers: 0,
  crowd: CrowdLevel.low,
  crowdSource: CrowdSource.predicted,
  isLive: false,
  legs: [
    for (final mode in modes)
      TripLeg(
        mode: mode,
        lineCode: 'L1',
        from: const LocalizedText({'en': 'Start'}),
        to: const LocalizedText({'en': 'End'}),
        minutes: 20,
      ),
  ],
);

TransitStation _station(String id, double? latitude, double? longitude) =>
    TransitStation(
      id: id,
      nameAr: id,
      nameEn: id,
      city: 'Cairo',
      country: 'EG',
      lat: latitude,
      lng: longitude,
      types: const [TransportType.train],
      source: DataSource.official,
    );

JourneyLeg _journeyLeg({
  required String mode,
  required TransitStation from,
  required TransitStation to,
}) => JourneyLeg(
  route: JourneyRoute(
    id: 'route-$mode',
    fromStationId: from.id,
    toStationId: to.id,
    mode: mode,
    line: 'Test route',
    priceEgp: 10,
    durationMinutes: 60,
    firstTrip: '08:00',
    lastTrip: '18:00',
    frequencyMinutes: 60,
    isEstimated: false,
    sourceRef: 'test',
  ),
  fromStation: from,
  toStation: to,
  durationMinutes: 60,
);

void main() {
  const service = CarbonService();

  test('uses the entered distance and sourced factors for train CO2', () {
    final savedKg = service.co2SavedKg(
      trip: _trip([TransitMode.train]),
      actualDistanceKm: 10,
    );

    expect(savedKg, closeTo((0.16984 - 0.03546) * 10, 0.000001));
  });

  test('uses the public-transport factor for metro and bus', () {
    expect(
      service.co2SavedKg(trip: _trip([TransitMode.metro]), actualDistanceKm: 8),
      closeTo((0.16984 - 0.02780) * 8, 0.000001),
    );
    expect(
      service.co2SavedKg(trip: _trip([TransitMode.bus]), actualDistanceKm: 8),
      closeTo((0.16984 - 0.10846) * 8, 0.000001),
    );
  });

  test('does not invent factors for unsupported or mixed modes', () {
    expect(
      service.co2SavedKg(trip: _trip([TransitMode.walk]), actualDistanceKm: 10),
      isNull,
    );
    expect(
      service.co2SavedKg(
        trip: _trip([TransitMode.train, TransitMode.bus]),
        actualDistanceKm: 10,
      ),
      isNull,
    );
  });

  test('rejects invalid actual distances', () {
    expect(
      service.co2SavedKg(
        trip: _trip([TransitMode.train]),
        actualDistanceKm: double.nan,
      ),
      isNull,
    );
    expect(
      service.co2SavedKg(trip: _trip([TransitMode.train]), actualDistanceKm: 0),
      isNull,
    );
  });

  test('estimates route CO2 savings from straight-line distance', () {
    final leg = _journeyLeg(
      mode: 'train',
      from: _station('from', 0, 1),
      to: _station('to', 0, 2),
    );
    final savedKg = service.estimatedLegCo2SavingsKg(leg);

    expect(savedKg, closeTo((0.16984 - 0.03546) * 111.195, 0.01));
  });

  test(
    'does not estimate route savings without coordinates or a mode factor',
    () {
      final from = _station('from', null, null);
      final to = _station('to', 0, 2);
      expect(
        service.estimatedLegCo2SavingsKg(
          _journeyLeg(mode: 'train', from: from, to: to),
        ),
        isNull,
      );

      expect(
        service.estimatedLegCo2SavingsKg(
          _journeyLeg(mode: 'tram_ferry', from: _station('from', 0, 1), to: to),
        ),
        isNull,
      );
    },
  );

  test('totals supported leg estimates and rejects incomplete journeys', () {
    final first = _journeyLeg(
      mode: 'train',
      from: _station('first', 0, 1),
      to: _station('transfer', 0, 2),
    );
    final second = _journeyLeg(
      mode: 'bus_brt',
      from: _station('transfer', 0, 2),
      to: _station('last', 0, 3),
    );
    final plan = JourneyPlan(
      legs: [first, second],
      totalPriceEgp: 20,
      totalMinutes: 120,
    );
    final expected =
        (0.16984 - 0.03546) * 111.195 + (0.16984 - 0.10846) * 111.195;

    expect(service.estimatedJourneyCo2SavingsKg(plan), closeTo(expected, 0.02));
    expect(
      service.estimatedJourneyCo2SavingsKg(
        const JourneyPlan(legs: [], totalPriceEgp: 0, totalMinutes: 0),
      ),
      isNull,
    );
    expect(
      service.estimatedJourneyCo2SavingsKg(
        JourneyPlan(
          legs: [
            first,
            _journeyLeg(
              mode: 'tram_ferry',
              from: _station('x', 0, 2),
              to: _station('y', 0, 3),
            ),
          ],
          totalPriceEgp: 20,
          totalMinutes: 120,
        ),
      ),
      isNull,
    );
  });
}
