import 'dart:convert';
import 'dart:io';

import 'package:app/core/models/trip.dart';
import 'package:app/core/services/trips_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'requests trips with backend station codes and parses the response',
    () async {
      late Uri requestUri;
      final client = MockClient((request) async {
        requestUri = request.url;
        return http.Response.bytes(
          utf8.encode(
            jsonEncode([
              {
                'from_code': 'M1-Shohadaa',
                'from_name_ar': 'الشهداء',
                'to_code': 'ENR-SIDI-GABER',
                'to_name_ar': 'سيدي جابر',
                'line': 'M1',
                'duration_min': 45,
                'transfers': 1,
              },
            ]),
          ),
          200,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final service = TripsApiService(
        client: client,
        baseUrl: 'http://localhost:8000',
      );
      final trips = await service.getTrips(
        const TripQuery(fromId: 'eg-metro-ramses', toId: 'osm-node-3605745439'),
      );
      client.close();

      expect(requestUri.path, '/trips');
      expect(requestUri.queryParameters, {
        'from_code': 'M1-Shohadaa',
        'to_code': 'ENR-SIDI-GABER',
      });
      expect(trips, hasLength(1));
      expect(trips.single.fromNameAr, 'الشهداء');
      expect(trips.single.toNameAr, 'سيدي جابر');
      expect(trips.single.durationMin, 45);
      expect(trips.single.transfers, 1);
    },
  );

  test('returns an empty list when the endpoint has no journeys', () async {
    final client = MockClient((_) async => http.Response('[]', 200));
    final service = TripsApiService(
      client: client,
      baseUrl: 'http://localhost:8000',
    );

    final trips = await service.getTrips(
      const TripQuery(fromId: 'M1-Shohadaa', toId: 'ENR-SIDI-GABER'),
    );
    client.close();

    expect(trips, isEmpty);
  });

  test(
    'uses the last successful route schedule when the network is offline',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      var online = true;
      var cacheUpdates = 0;
      final client = MockClient((_) async {
        if (!online) throw const SocketException('offline');
        return http.Response.bytes(
          utf8.encode(
            jsonEncode([
              {
                'from_code': 'A',
                'from_name_ar': 'مغاغة',
                'to_code': 'B',
                'to_name_ar': 'القاهرة',
                'line': 'ENR',
                'duration_min': 120,
                'transfers': 0,
              },
            ]),
          ),
          200,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      });
      final service = TripsApiService(
        client: client,
        preferences: preferences,
        onCacheWritten: () async {
          cacheUpdates++;
        },
        baseUrl: 'http://localhost:8000',
      );
      const query = TripQuery(fromId: 'A', toId: 'B');

      final onlineTrips = await service.getTrips(query);
      online = false;
      final offlineTrips = await service.getTrips(query);
      client.close();

      expect(onlineTrips, hasLength(1));
      expect(offlineTrips.single.fromNameAr, 'مغاغة');
      expect(offlineTrips.single.toNameAr, 'القاهرة');
      expect(cacheUpdates, 1);
    },
  );
}
