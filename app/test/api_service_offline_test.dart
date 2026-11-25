import 'package:app/core/services/api_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('uses the saved dataset when the server is unavailable', () async {
    final body = await rootBundle.loadString(ApiConfig.assetPath);
    final source = HttpTransitDataSource(
      endpoint: Uri.parse('https://example.invalid/transit'),
      client: MockClient((_) async => http.Response('', 503)),
      readCache: () async => body,
    );

    final dataset = await source.load();

    expect(dataset.stations, isNotEmpty);
  });
}
