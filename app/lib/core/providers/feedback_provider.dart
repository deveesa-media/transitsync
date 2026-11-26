import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/feedback_repository.dart';
import '../models/trip_feedback.dart';
import 'settings_provider.dart';

final feedbackRepositoryProvider = Provider<FeedbackRepository>(
  (ref) => LocalFeedbackRepository(ref.watch(sharedPreferencesProvider)),
);

final feedbackRecordsProvider = FutureProvider<List<TripFeedback>>(
  (ref) => ref.watch(feedbackRepositoryProvider).loadAll(),
);
