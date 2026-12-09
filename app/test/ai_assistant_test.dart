import 'package:app/core/models/transit_data.dart';
import 'package:app/services/ai_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';

TransitDataset _stationDataset() => TransitDataset(
  meta: const TransitMeta(
    schemaVersion: '1.0',
    datasetId: 'assistant-test',
    generatedAt: '2026-12-01',
    sources: [],
    stationCount: 2,
    lineCount: 0,
    routeCount: 0,
  ),
  stations: const [
    TransitStation(
      id: 'minya-nearby',
      nameAr: 'مغاغة',
      nameEn: 'Maghagha',
      city: 'Minya',
      governorate: 'المنيا',
      country: 'EG',
      lat: 28.647,
      lng: 30.842,
      types: [TransportType.train],
      source: DataSource.official,
    ),
    TransitStation(
      id: 'cairo-far',
      nameAr: 'الشهداء',
      nameEn: 'El-Shohadaa',
      city: 'Cairo',
      governorate: 'القاهرة',
      country: 'EG',
      lat: 30.062,
      lng: 31.247,
      types: [TransportType.metro],
      source: DataSource.official,
    ),
  ],
  lines: [],
  routes: [],
);

void main() {
  test(
    'Arabic route phrases never fabricate results without schedules',
    () async {
      final requests = <Uri>[];
      final client = MockClient((request) async {
        requests.add(request.url);
        return http.Response(
          '{"status":"unavailable","schedules":[]}',
          200,
          headers: const {'content-type': 'application/json'},
        );
      });
      final service = AiService(
        client: client,
        tripsBaseUri: Uri.parse('http://localhost:8001'),
      );

      for (final question in const [
        'عايز اروح القاهره وانا في المنيا',
        'من القاهره إلى الجيزه',
        'من القاهرة إلى المنيا',
        'ازاي اروح اسكندرية من المنيا',
      ]) {
        final result = await service.askRoute(question);
        expect(result.routeFound, isFalse, reason: question);
        expect(result.durationMin, isNull, reason: question);
        expect(result.steps, isEmpty, reason: question);
      }
      expect(requests, hasLength(8));
      for (var index = 0; index < requests.length; index += 2) {
        expect(requests[index].path, '/api/trips/compare');
        expect(requests[index + 1].path, '/api/trips/next');
      }
      client.close();
    },
  );

  test('uses the last route and fare intent for a short follow-up', () async {
    final requests = <Uri>[];
    final client = MockClient((request) async {
      requests.add(request.url);
      return http.Response(
        request.url.path == '/api/trips/compare'
            ? '{"status":"unavailable","modes":[],"recommendation":null}'
            : '{"status":"unavailable","schedules":[]}',
        200,
        headers: const {'content-type': 'application/json'},
      );
    });
    final service = AiService(
      client: client,
      tripsBaseUri: Uri.parse('http://localhost:8001'),
    );

    final route = await service.askRoute('من مغاغه لمطاي');
    final context = [
      const AiConversationMessage(text: 'من مغاغه لمطاي', isUser: true),
      AiConversationMessage(text: route.reply, isUser: false, route: route),
    ];
    final followUp = await service.askRoute(
      'كام الأجرة؟',
      conversationContext: context,
    );

    expect(requests, hasLength(4));
    expect(requests[2].queryParameters['from'], 'مغاغة');
    expect(requests[2].queryParameters['to'], 'مطاي');
    expect(followUp.reply, contains('لا أملك مواعيد موثقة لهذا المسار.'));

    final ambiguous = await service.askRoute(
      'كام',
      conversationContext: context,
    );
    expect(ambiguous.assistantReplyKind, AssistantReplyKind.clarifyFareOrTime);
    expect(requests, hasLength(4));
    client.close();
  });

  test('completes a one-place request from the next message', () async {
    final requests = <Uri>[];
    final client = MockClient((request) async {
      requests.add(request.url);
      return http.Response(
        request.url.path == '/api/trips/compare'
            ? '{"status":"unavailable","modes":[],"recommendation":null}'
            : '{"status":"unavailable","schedules":[]}',
        200,
        headers: const {'content-type': 'application/json'},
      );
    });
    final service = AiService(
      client: client,
      tripsBaseUri: Uri.parse('http://localhost:8001'),
    );

    final destination = await service.askRoute('المنيا');
    expect(destination.assistantReplyKind, AssistantReplyKind.singlePlace);
    final route = await service.askRoute(
      'مغاغه',
      conversationContext: [
        const AiConversationMessage(text: 'المنيا', isUser: true),
        AiConversationMessage(
          text: destination.reply,
          isUser: false,
          route: destination,
        ),
      ],
    );

    expect(requests, hasLength(2));
    expect(requests.first.queryParameters['from'], 'مغاغة');
    expect(requests.first.queryParameters['to'], 'المنيا');
    expect(route.origin, 'مغاغة');
    expect(route.destination, 'المنيا');
    client.close();
  });

  test(
    'uses current GPS and real station coordinates for nearest requests',
    () async {
      final client = MockClient(
        (_) async => throw StateError('No API expected'),
      );
      final response = await AiService(
        client: client,
        currentLocation: () async => const LatLng(28.647, 30.842),
        loadTransitDataset: () async => _stationDataset(),
      ).askRoute('اقرب محطة ليا');

      expect(response.assistantReplyKind, AssistantReplyKind.nearestStation);
      expect(response.nearestStationName, 'مغاغة');
      expect(response.nearestDistanceMeters, 0);
      expect(response.source, 'local_station_dataset');
      client.close();
    },
  );

  test(
    'does not claim a line is running without a live status source',
    () async {
      var requestCount = 0;
      final client = MockClient((_) async {
        requestCount++;
        return http.Response('{}', 200);
      });
      final response = await AiService(client: client)
          .askRoute('الخط ده شغال ولا لأ؟');

      expect(
        response.assistantReplyKind,
        AssistantReplyKind.lineStatusUnavailable,
      );
      expect(requestCount, 0);
      client.close();
    },
  );
}
