import 'package:app/core/models/enums.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/trip.dart';
import 'package:app/core/services/carbon_service.dart';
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
      service.co2SavedKg(
        trip: _trip([TransitMode.microbus]),
        actualDistanceKm: 10,
      ),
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
}
