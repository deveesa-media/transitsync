import 'package:app/core/models/enums.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/models/trip.dart';
import 'package:app/core/services/safety_scoring_service.dart';
import 'package:flutter_test/flutter_test.dart';

Station _station(
  String id,
  double latitude,
  double longitude, {
  DataSource source = DataSource.official,
  bool? lit,
}) => Station(
  id: id,
  name: LocalizedText({'en': id}),
  governorateId: 'cairo',
  latitude: latitude,
  longitude: longitude,
  source: source,
  lit: lit,
);

Trip _trip(String id, int departureMinuteOfDay) => Trip(
  id: id,
  departureMinuteOfDay: departureMinuteOfDay,
  totalMinutes: 30,
  waitMinutes: 5,
  transfers: 0,
  crowd: CrowdLevel.low,
  crowdSource: CrowdSource.predicted,
  isLive: false,
  legs: [
    const TripLeg(
      mode: TransitMode.metro,
      lineCode: 'M1',
      from: LocalizedText({'en': 'Origin'}),
      to: LocalizedText({'en': 'Destination'}),
      minutes: 30,
    ),
  ],
);

void main() {
  const service = SafetyScoringService();
  final origin = _station('origin', 30, 31, lit: true);
  final destination = _station('destination', 30, 31.02, lit: true);
  final stations = [origin, destination];

  test('uses the trip time and selected station data in its score', () {
    final result = service.scoreTrip(
      trip: _trip('day', 12 * 60),
      stations: stations,
      originStation: origin,
      destinationStation: destination,
      walkingSpeedKmh: 5,
    );

    expect(result.score, isNotNull);
    expect(result.confidence, SafetyConfidence.high);
    expect(result.coverage, 1);
    expect(
      result.factors
          .singleWhere((factor) => factor.kind == SafetyFactorKind.timeOfDay)
          .isDaytime,
      isTrue,
    );
    expect(
      result.factors
          .singleWhere((factor) => factor.kind == SafetyFactorKind.lighting)
          .isLit,
      isTrue,
    );
  });

  test('missing lighting is unknown and lowers confidence', () {
    final unverifiedOrigin = _station('origin', 30, 31);
    final unverifiedDestination = _station('destination', 30, 31.02);
    final result = service.scoreTrip(
      trip: _trip('night', 23 * 60),
      stations: [unverifiedOrigin, unverifiedDestination],
      originStation: unverifiedOrigin,
      destinationStation: unverifiedDestination,
      walkingSpeedKmh: 5,
    );

    final lighting = result.factors.singleWhere(
      (factor) => factor.kind == SafetyFactorKind.lighting,
    );
    expect(lighting.score, isNull);
    expect(result.confidence, SafetyConfidence.medium);
  });

  test('ranks higher estimated scores first', () {
    final ranked = service.rankTrips(
      trips: [_trip('night', 23 * 60), _trip('day', 12 * 60)],
      stations: stations,
      originStation: origin,
      destinationStation: destination,
      walkingSpeedKmh: 5,
    );

    expect(ranked.map((item) => item.trip.id), ['day', 'night']);
  });

  test('missing endpoint data is not treated as a positive score factor', () {
    final result = service.scoreTrip(
      trip: _trip('unknown', 12 * 60),
      stations: const [],
      originStation: null,
      destinationStation: null,
      walkingSpeedKmh: 5,
    );

    expect(result.confidence, SafetyConfidence.low);
    expect(
      result.factors
          .where((factor) => factor.kind != SafetyFactorKind.timeOfDay)
          .every((factor) => factor.score == null),
      isTrue,
    );
  });
}
