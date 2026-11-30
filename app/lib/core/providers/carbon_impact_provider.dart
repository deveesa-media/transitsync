import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../services/carbon_api_service.dart';
import '../services/carbon_impact_service.dart';
import 'settings_provider.dart';

final carbonImpactServiceProvider = Provider<CarbonImpactService>(
  (ref) => CarbonImpactService(ref.watch(sharedPreferencesProvider)),
);

final carbonImpactProvider = FutureProvider<List<CarbonImpactEntry>>(
  (ref) => ref.watch(carbonImpactServiceProvider).load(),
);

final carbonApiClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final carbonApiServiceProvider = Provider<CarbonApiService>(
  (ref) => CarbonApiService(
    ref.watch(sharedPreferencesProvider),
    client: ref.watch(carbonApiClientProvider),
  ),
);

final personalCarbonImpactProvider = FutureProvider<CarbonImpactSummary>(
  (ref) => ref.watch(carbonApiServiceProvider).getPersonalSummary(),
);

final communityCarbonImpactProvider = FutureProvider<CarbonImpactSummary>(
  (ref) => ref.watch(carbonApiServiceProvider).getCommunitySummary(),
);
