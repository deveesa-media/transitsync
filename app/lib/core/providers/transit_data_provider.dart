import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/transit_data.dart';
import '../services/api_service.dart';

/// Screens never create an [ApiService] themselves. They read this provider.
final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

/// The whole dataset (stations, lines, official routes). Loaded once.
final transitDatasetProvider = FutureProvider<TransitDataset>(
  (ref) => ref.watch(apiServiceProvider).fetchDataset(),
);
