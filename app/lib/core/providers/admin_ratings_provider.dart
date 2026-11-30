import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../admin/auth_provider.dart';
import '../models/rating_record.dart';
import '../services/ratings_api_service.dart';

final adminRatingsApiClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final adminRatingsProvider = FutureProvider<List<RatingRecord>>(
  (ref) {
    ref.watch(adminAuthProvider);
    final token = ref.read(adminAuthProvider.notifier).apiToken;
    return RatingsApiService(
      client: ref.watch(adminRatingsApiClientProvider),
    ).getRatings(bearerToken: token);
  },
  retry: (_, _) => null,
);
