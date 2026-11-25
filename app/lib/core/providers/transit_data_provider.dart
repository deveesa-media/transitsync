import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/transit_data.dart';
import '../services/api_service.dart';
import 'settings_provider.dart';

/// Screens never create an [ApiService] themselves. They read this provider.
final apiServiceProvider = Provider<ApiService>((ref) {
  final preferences = ref.watch(sharedPreferencesProvider);
  return ApiService(
    readCache: () async => preferences.getString('transitsync.api_cache.v1'),
    writeCache: (body) async {
      final saved = await preferences.setString(
        'transitsync.api_cache.v1',
        body,
      );
      if (!saved) throw StateError('Could not cache the transit dataset');
    },
  );
});

/// The whole dataset (stations, lines, official routes). Loaded once.
final transitDatasetProvider = FutureProvider<TransitDataset>(
  (ref) => ref.watch(apiServiceProvider).fetchDataset(),
);
