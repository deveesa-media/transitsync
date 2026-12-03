import 'dart:convert';

import 'package:app/core/services/carbon_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'records distance journeys idempotently and loads backend totals',
    () async {
      final preferences = await SharedPreferences.getInstance();
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        if (request.url.path == '/api/carbon/journeys') {
          return http.Response('{"status":"stored"}', 201);
        }
        return http.Response(
          jsonEncode({
            'journey_count': 1,
            'total_co2_saved_kg': 1.2,
            'total_distance_km': 10,
            'trip_ids': ['trip-1'],
          }),
          200,
        );
      });
      final service = CarbonApiService(
        preferences,
        client: client,
        baseUrl: 'https://transit.example',
      );

      expect(
        await service.recordJourney(
          tripId: 'trip-1',
          fromCode: 'مغاغة',
          toCode: 'القاهرة',
          mode: 'train',
          distanceKm: 10,
        ),
        isTrue,
      );
      final summary = await service.getPersonalSummary();
      final payload = jsonDecode(requests.first.body) as Map<String, dynamic>;
      client.close();

      expect(payload['journey_id'], startsWith('${payload['user_id']}:'));
      expect(payload['trip_id'], 'trip-1');
      expect(payload['distance_km'], 10);
      expect(requests.last.url.queryParameters['user_id'], payload['user_id']);
      expect(summary.co2SavedKg, 1.2);
      expect(summary.distanceKm, 10);
      expect(summary.tripIds, {'trip-1'});
    },
  );
}
