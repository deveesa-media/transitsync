import 'dart:convert';

import 'package:app/core/services/station_rating_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('loads station colors from real rating aggregates', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/ratings/stations');
      return http.Response(
        jsonEncode({
          'count': 1,
          'stations': {
            'station-a': {
              'rating_count': 3,
              'average_rating': 3.33,
              'latest_rating': 1,
              'latest_issue': 'crowded',
              'updated_at': '2026-11-30T12:00:00+00:00',
              'status': 'bad',
            },
          },
        }),
        200,
      );
    });
    final service = StationRatingService(
      client: client,
      baseUrl: 'https://transit.example',
    );

    final ratings = await service.getStationRatings();
    client.close();

    expect(ratings['station-a']?.ratingCount, 3);
    expect(ratings['station-a']?.status, 'bad');
    expect(ratings['station-a']?.requiresAlert, isTrue);
  });
}
