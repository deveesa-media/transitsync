import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/carbon_impact_service.dart';
import 'settings_provider.dart';

final carbonImpactServiceProvider = Provider<CarbonImpactService>(
  (ref) => CarbonImpactService(ref.watch(sharedPreferencesProvider)),
);

final carbonImpactProvider = FutureProvider<List<CarbonImpactEntry>>(
  (ref) => ref.watch(carbonImpactServiceProvider).load(),
);
