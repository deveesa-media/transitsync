import 'dart:convert';

import 'package:app/core/data/transit_report_store.dart';
import 'package:app/services/ai_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final _testTripsBaseUri = Uri.parse('http://127.0.0.1:8000');

http.Response _jsonResponse(Object body) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  200,
  headers: const {'content-type': 'application/json; charset=utf-8'},
);

class _MemoryTransitReportStore implements TransitReportStore {
  _MemoryTransitReportStore({this.failure});

  final Object? failure;
  Map<String, Object?>? lastReport;

  @override
  Future<void> submit({
    required String scheduleId,
    required String reportType,
    int? delayMinutes,
    DateTime? actualArrivalAt,
    String? note,
  }) async {
    if (failure case final error?) throw error;
    final report = <String, Object?>{
      'schedule_id': scheduleId,
      'report_type': reportType,
    };
    if (delayMinutes != null) report['delay_minutes'] = delayMinutes;
    if (actualArrivalAt != null) {
      report['actual_arrival_at'] = actualArrivalAt.toUtc();
    }
    final trimmedNote = note?.trim();
    if (trimmedNote != null && trimmedNote.isNotEmpty) {
      report['note'] = trimmedNote;
    }
    lastReport = report;
  }
}

void main() {
  test(
    'route assistant does not request a backend when none is configured',
    () async {
      var requestCount = 0;
      final client = MockClient((_) async {
        requestCount++;
        return http.Response('', 500);
      });

      final result = await AiService(
        client: client,
        tripsBaseUri: Uri.parse(''),
      ).askRoute('من الشهداء إلى مصر الجديدة');
      client.close();

      expect(requestCount, 0);
      expect(result.routeFound, isFalse);
      expect(result.source, 'unavailable');
    },
  );

  test(
    'shows verified schedules and rule-based estimates for a route',
    () async {
      final requests = <Uri>[];
      final departure = DateTime.utc(2026, 11, 30, 12);
      final arrival = departure.add(const Duration(minutes: 27));
      final predictedDeparture = departure.add(const Duration(minutes: 10));
      final predictedArrival = arrival.add(const Duration(minutes: 10));
      final client = MockClient((request) async {
        requests.add(request.url);
        if (request.url.path == '/api/trips/compare') {
          return _jsonResponse({
            'status': 'available',
            'modes': [
              {
                'transport_type': 'train',
                'schedule': {
                  'departure_at': departure.toIso8601String(),
                  'verified': true,
                },
                'fare': {'amount': 10, 'currency': 'EGP', 'verified': true},
              },
              {'transport_type': 'bus', 'schedule': null, 'fare': null},
            ],
            'recommendation': {
              'transport_type': 'train',
              'reason': 'lowest_verified_fare_with_verified_schedule',
            },
          });
        }
        if (request.url.path == '/api/trips/next') {
          return _jsonResponse({
            'status': 'available',
            'schedules': [
              {
                'id': 'schedule-1',
                'from_code': 'الشهداء',
                'to_code': 'مصر الجديدة',
                'departure_at': departure.toIso8601String(),
                'arrival_at': arrival.toIso8601String(),
                'verified': true,
                'source_url': 'https://official.example/schedule',
              },
            ],
          });
        }
        return _jsonResponse({
          'model': AiService.modelIdentity,
          'model_type': 'rule_based_not_lstm',
          'status': 'available',
          'prediction': {
            'predicted_departure_at': predictedDeparture.toIso8601String(),
            'predicted_arrival_at': predictedArrival.toIso8601String(),
            'delay_seconds': 600,
            'expected_delay_minutes': 10,
            'crowd_label': 'متوسط',
            'confidence_percent': 85,
            'label': '[AI] متوقع',
            'based_on_report_count': 3,
          },
        });
      });

      final result = await AiService(
        client: client,
        tripsBaseUri: _testTripsBaseUri,
      ).askRoute('من الشهداء إلى مصر الجديدة الساعة 10:15');

      expect(requests, hasLength(3));
      expect(requests.first.path, '/api/trips/compare');
      expect(requests.first.queryParameters['from'], 'الشهداء');
      expect(requests.first.queryParameters['to'], 'مصر الجديدة');
      expect(requests.first.queryParameters.containsKey('at'), isTrue);
      expect(requests[1].path, '/api/trips/next');
      expect(
        DateTime.parse(requests.first.queryParameters['at']!).toLocal().hour,
        10,
      );
      expect(
        DateTime.parse(requests.first.queryParameters['at']!).toLocal().minute,
        15,
      );
      expect(requests.last.path, '/api/ai/prediction');
      expect(result.routeFound, isTrue);
      expect(result.durationMin, 27);
      expect(result.nextDepartureAt, departure);
      expect(result.predictedDepartureAt, predictedDeparture);
      expect(result.predictedArrivalAt, predictedArrival);
      expect(result.predictedDelaySeconds, 600);
      expect(result.expectedDelayMinutes, 10);
      expect(result.crowdLabel, 'متوسط');
      expect(result.aiReportCount, 3);
      expect(result.aiModel, AiService.modelIdentity);
      expect(result.reply, contains('[AI] متوقع'));
      expect(result.reply, contains('تأخير متوقع 10 دقيقة'));
      expect(result.reply, contains('متوسط'));
      expect(result.reply, isNot(contains('أكيد')));
      expect(result.comparisonOptions, hasLength(3));
      expect(result.recommendedMode, 'train');
      expect(
        result.recommendationReason,
        'lowest_verified_fare_with_verified_schedule',
      );
      client.close();
    },
  );

  test('does not request an AI estimate without a verified schedule', () async {
    var requestCount = 0;
    final client = MockClient((request) async {
      requestCount++;
      return _jsonResponse({'status': 'unavailable', 'schedules': []});
    });

    final result = await AiService(
      client: client,
      tripsBaseUri: _testTripsBaseUri,
    ).askRoute('من الشهداء إلى مصر الجديدة');

    expect(requestCount, 2);
    expect(result.routeFound, isFalse);
    expect(result.steps, isEmpty);
    expect(result.durationMin, isNull);
    expect(result.reply, contains('لا أملك مواعيد موثقة لهذا المسار.'));
    client.close();
  });

  test('compares train and bus for an arrow-form route', () async {
    final requests = <Uri>[];
    final client = MockClient((request) async {
      requests.add(request.url);
      if (request.url.path == '/api/trips/compare') {
        return _jsonResponse({
          'status': 'unavailable',
          'modes': [
            {'transport_type': 'train', 'schedule': null, 'fare': null},
            {'transport_type': 'bus', 'schedule': null, 'fare': null},
          ],
          'recommendation': null,
        });
      }
      return _jsonResponse({'status': 'unavailable', 'schedules': []});
    });

    final result = await AiService(
      client: client,
      tripsBaseUri: _testTripsBaseUri,
    ).askRoute('مغاغة -> القاهرة');
    client.close();

    expect(requests.first.queryParameters['from'], 'مغاغة');
    expect(requests.first.queryParameters['to'], 'القاهرة');
    expect(result.routeFound, isFalse);
    expect(result.comparisonOptions.map((option) => option.mode), [
      'train',
      'bus',
    ]);
    expect(result.recommendedMode, isNull);
  });

  test(
    'does not invent a route when the transit server is unreachable',
    () async {
      final client = MockClient(
        (_) async => throw http.ClientException('Connection refused'),
      );

      final result = await AiService(
        client: client,
        tripsBaseUri: _testTripsBaseUri,
      ).askRoute('من الشهداء إلى مصر الجديدة');

      expect(result.routeFound, isFalse);
      expect(result.source, 'unavailable');
      expect(result.steps, isEmpty);
      expect(result.durationMin, isNull);
      expect(
        result.reply,
        contains('تعذر تحميل بيانات الرحلات دون اتصال بالإنترنت.'),
      );
      client.close();
    },
  );

  test('reports transit API errors explicitly', () {
    final client = MockClient(
      (_) async => http.Response('{"detail":"unavailable"}', 503),
    );

    expect(
      AiService(
        client: client,
        tripsBaseUri: _testTripsBaseUri,
      ).askRoute('من الشهداء إلى مصر الجديدة'),
      throwsA(isA<AiServiceException>()),
    );
    client.close();
  });

  test(
    'submits the passenger-reported actual arrival for a schedule',
    () async {
      final actualArrival = DateTime.utc(2026, 11, 30, 12, 45);
      final reportStore = _MemoryTransitReportStore();
      final client = MockClient((_) async => http.Response('{}', 200));

      await AiService(
        client: client,
        tripsBaseUri: Uri.parse('https://transit.example'),
        reportStore: reportStore,
      ).reportActualArrival(
        scheduleId: 'schedule-1',
        actualArrivalAt: actualArrival,
      );

      expect(reportStore.lastReport, {
        'schedule_id': 'schedule-1',
        'report_type': 'arrival',
        'actual_arrival_at': actualArrival,
      });
      client.close();
    },
  );

  test('reports failed actual-arrival submissions explicitly', () async {
    final client = MockClient((_) async => http.Response('{}', 200));

    expect(
      AiService(
        client: client,
        reportStore: _MemoryTransitReportStore(
          failure: const TransitReportSubmissionException('permission-denied'),
        ),
      ).reportActualArrival(scheduleId: 'unknown-schedule'),
      throwsA(isA<AiServiceException>()),
    );
    client.close();
  });

  test(
    'submits a delay report with validated minutes and an optional note',
    () async {
      final reportStore = _MemoryTransitReportStore();
      final client = MockClient((_) async => http.Response('{}', 200));

      await AiService(
        client: client,
        tripsBaseUri: Uri.parse('https://transit.example'),
        reportStore: reportStore,
      ).reportDelay(
        scheduleId: 'schedule-1',
        delayMinutes: 10,
        note: 'التأخير مستمر',
      );

      expect(reportStore.lastReport, {
        'schedule_id': 'schedule-1',
        'report_type': 'delay',
        'delay_minutes': 10,
        'note': 'التأخير مستمر',
      });
      client.close();
    },
  );

  test('rejects delay reports outside the supported range', () {
    final client = MockClient((_) async => http.Response('{}', 201));
    final service = AiService(client: client);

    expect(
      service.reportDelay(scheduleId: 'schedule-1', delayMinutes: 0),
      throwsArgumentError,
    );
    expect(
      service.reportDelay(scheduleId: 'schedule-1', delayMinutes: 1441),
      throwsArgumentError,
    );
    client.close();
  });
}
