import 'package:app/services/ai_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('backend errors do not produce an unverified fallback route', () async {
    final client = MockClient((_) async => http.Response('error', 503));
    await expectLater(
      AiService(client: client).askRoute('عايز اروح القاهره وانا في المنيا'),
      throwsA(isA<AiServiceException>()),
    );
    client.close();
  });

  test(
    'two governorates return unavailable until verified schedules exist',
    () async {
      var requestCount = 0;
      final client = MockClient((request) async {
        expect(
          request.url.path,
          anyOf('/api/trips/compare', '/api/trips/next'),
        );
        requestCount++;
        return http.Response(
          request.url.path == '/api/trips/compare'
              ? '{"status":"unavailable","modes":[],"recommendation":null}'
              : '{"status":"unavailable","schedules":[]}',
          200,
          headers: const {'content-type': 'application/json'},
        );
      });
      final result = await AiService(client: client).askRoute('اسيوط سوهاج');
      expect(requestCount, 2);
      expect(result.routeFound, isFalse);
      expect(result.durationMin, isNull);
      expect(result.steps, isEmpty);
      client.close();
    },
  );
}
