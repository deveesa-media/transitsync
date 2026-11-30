import 'package:app/services/ai_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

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
}
