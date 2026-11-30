import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../data/feedback_repository.dart';
import '../models/trip_feedback.dart';
import 'connectivity_provider.dart';
import 'settings_provider.dart';
import 'transit_providers.dart';

final feedbackRepositoryProvider = Provider<FeedbackRepository>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  final repository = LocalFeedbackRepository(
    ref.watch(sharedPreferencesProvider),
    client: client,
  );
  ref.listen<AsyncValue<bool>>(connectivityProvider, (previous, next) {
    next.whenData((online) {
      if (!online) return;
      unawaited(
        repository
            .submitPending()
            .then((_) => ref.invalidate(stationRatingsProvider))
            .catchError((Object error, StackTrace stack) {
              debugPrint('Retrying queued feedback failed: $error\n$stack');
            }),
      );
    });
  });
  return repository;
});

final feedbackRecordsProvider = FutureProvider<List<TripFeedback>>(
  (ref) => ref.watch(feedbackRepositoryProvider).loadAll(),
);
