import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/ai_results_repository.dart';
import '../models/ai_results.dart';
import '../services/transparency_service.dart';
import 'transit_data_provider.dart';

final aiResultsRepositoryProvider = Provider<AiResultsRepository>(
  (ref) => AiResultsRepository(),
);

final aiResultsProvider = FutureProvider<AiResultsBundle>(
  (ref) => ref.watch(aiResultsRepositoryProvider).loadResults(),
);

final sourceConfigurationProvider = FutureProvider<SourceConfiguration>(
  (ref) => ref.watch(aiResultsRepositoryProvider).loadSourceConfiguration(),
);

final transparencyServiceProvider = Provider<TransparencyService>(
  (ref) => TransparencyService(),
);

final sourceRecordCountsProvider =
    Provider<AsyncValue<List<SourceRecordCount>>>((ref) {
      final dataset = ref.watch(transitDatasetProvider);
      final service = ref.watch(transparencyServiceProvider);
      return dataset.whenData(service.countTransitRecords);
    });
