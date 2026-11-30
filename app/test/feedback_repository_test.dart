import 'dart:convert';
import 'dart:io';

import 'package:app/core/data/feedback_repository.dart';
import 'package:app/core/models/trip_feedback.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'keeps unsent feedback locally and removes it after API success',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      var online = false;
      final client = MockClient((request) async {
        expect(request.url.path, '/api/ratings');
        final payload = jsonDecode(request.body) as Map<String, dynamic>;
        expect(
          payload.keys,
          containsAll([
            'tripId',
            'tripName',
            'rating',
            'notes',
            'stationId',
            'issue',
            'userId',
            'createdAt',
          ]),
        );
        expect(payload['stationId'], 'from');
        expect(payload['issue'], 'crowded');
        expect(payload['userId'], isNotEmpty);
        if (!online) throw const SocketException('offline');
        return http.Response(
          jsonEncode({'status': 'stored', 'rating': payload}),
          200,
        );
      });
      addTearDown(client.close);
      final repository = LocalFeedbackRepository(
        preferences,
        client: client,
        baseUrl: 'https://api.example.test',
      );
      await repository.save(_feedback());

      await expectLater(
        repository.submitPending(),
        throwsA(isA<NotConnectedException>()),
      );
      expect(await repository.loadAll(), hasLength(1));

      online = true;
      await repository.submitPending();
      expect(await repository.loadAll(), isEmpty);
    },
  );

  test('retains the queue after an API error', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final client = MockClient(
      (_) async => http.Response('backend unavailable', 503),
    );
    addTearDown(client.close);
    final repository = LocalFeedbackRepository(
      preferences,
      client: client,
      baseUrl: 'https://api.example.test',
    );
    await repository.save(_feedback());

    await expectLater(
      repository.submitPending(),
      throwsA(isA<FeedbackSubmissionException>()),
    );
    expect(await repository.loadAll(), hasLength(1));
  });
}

TripFeedback _feedback() {
  final now = DateTime.utc(2026, 11, 30, 12);
  return TripFeedback(
    id: 'rating-${now.microsecondsSinceEpoch}',
    fromStationId: 'from',
    toStationId: 'to',
    stationId: 'from',
    regionId: 'region',
    rating: 5,
    driverFeedback: DriverFeedback.good,
    issue: FeedbackIssue.crowded,
    tripId: 'from:to',
    tripName: 'Central to Garden',
    note: 'On time',
    createdAt: now,
  );
}
