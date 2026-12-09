import 'package:app/core/models/transit_data.dart';
import 'package:app/core/models/trip.dart';
import 'package:app/core/services/journey_planner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('does not use Firestore routes marked route_only', () {
    final stations = [
      _station('station-a', 'محطة أ'),
      _station('station-b', 'محطة ب'),
    ];
    final dataset = TransitDataset.fromFirestore(
      stations: stations,
      routes: const [],
    );
    final planner = JourneyPlanner.fromMaster(
      const {'journey_routes': [], 'journey_transfers': []},
      datasetOverride: dataset,
      firestoreRoutes: [
        {
          'document_id': 'station-a-to-station-b-route-only',
          'from_station_id': 'station-a',
          'to_station_id': 'station-b',
          'mode': 'train',
          'line': 'Test Line',
          'price_egp': 100,
          'duration_minutes': 90,
          'first_trip': '07:00',
          'last_trip': '08:00',
          'headway_min': 30,
          'verification_status': 'verified',
          'source_ref': 'https://www.enr.gov.eg/',
          'route_only': true,
        },
      ],
    );

    expect(
      planner.findRoute(
        const TripQuery(fromId: 'station-a', toId: 'station-b'),
      ),
      isNull,
    );
  });
}

TransitStation _station(String id, String name) => TransitStation(
  id: id,
  nameAr: name,
  nameEn: id,
  city: 'Cairo',
  country: 'EG',
  lat: 30,
  lng: 31,
  types: const [TransportType.train],
  source: DataSource.official,
);
