import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../config.dart';
import '../models/ai_forecast.dart';
import '../services/ai_forecast_service.dart';

final aiForecastHttpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final aiForecastServiceProvider = Provider<AiForecastService>(
  (ref) => AiForecastService(
    baseUrl: getBaseUrl(),
    client: ref.watch(aiForecastHttpClientProvider),
  ),
);

final aiForecastBatchProvider = FutureProvider<AiForecastBatch>(
  (ref) => ref.watch(aiForecastServiceProvider).fetchLatestBatch(),
);
