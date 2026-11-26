import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/services/meeting_point_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

Station _station(String id, double latitude, double longitude) => Station(
  id: id,
  name: LocalizedText({'en': id}),
  governorateId: 'cairo',
  latitude: latitude,
  longitude: longitude,
  source: DataSource.official,
);

void main() {
  const service = MeetingPointService();
  const firstLocation = LatLng(30, 31);
  const secondLocation = LatLng(30, 31.02);
  final departure = DateTime(2026, 11, 5, 9);

  test('ranks actual stations by latest walking arrival then waiting gap', () {
    final suggestions = service.findSuggestions(
      stations: [
        _station('near-first', 30, 31.005),
        _station('center', 30, 31.01),
        _station('north', 30.01, 31.01),
      ],
      firstLocation: firstLocation,
      secondLocation: secondLocation,
      walkingSpeedKmh: 5,
      departureTime: departure,
    );

    expect(suggestions, hasLength(3));
    expect(suggestions.first.station.id, 'center');
    expect(
      suggestions.first.firstArrival,
      departure.add(const Duration(minutes: 12)),
    );
    expect(
      suggestions.first.secondArrival,
      departure.add(const Duration(minutes: 12)),
    );
    expect(suggestions.first.waitingDifferenceMinutes, 0);
  });

  test('does not return stations without coordinates', () {
    final suggestions = service.findSuggestions(
      stations: [_station('missing', 0, 0)],
      firstLocation: firstLocation,
      secondLocation: secondLocation,
      walkingSpeedKmh: 5,
      departureTime: departure,
    );

    expect(suggestions, isEmpty);
  });

  test('location codes preserve coordinates to five decimal places', () {
    const location = LatLng(30.123456, 31.987654);

    final decoded = service.decodeLocationCode(
      service.encodeLocationCode(location),
    );

    expect(decoded.latitude, 30.12346);
    expect(decoded.longitude, 31.98765);
  });

  test('rejects malformed or out-of-range location codes', () {
    expect(() => service.decodeLocationCode('unknown'), throwsFormatException);
    expect(() => service.decodeLocationCode('TSM1:91,31'), throwsArgumentError);
  });
}
