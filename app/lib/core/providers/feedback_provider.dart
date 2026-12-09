import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/feedback_repository.dart';
import '../models/trip_feedback.dart';
import 'connectivity_provider.dart';
import 'settings_provider.dart';
import 'transit_providers.dart';

final Provider<FeedbackRepository> feedbackRepositoryProvider =
    Provider<FeedbackRepository>((ref) {
      final repository = LocalFeedbackRepository(
        ref.watch(sharedPreferencesProvider),
        remoteStore: FirebaseTripFeedbackStore(),
      );
      ref.listen<AsyncValue<bool>>(connectivityProvider, (previous, next) {
        next.whenData((online) {
          if (!online) return;
          unawaited(
            repository
                .submitPending()
                .then((_) {
                  ref.invalidate(feedbackRecordsProvider);
                  ref.invalidate(stationRatingsProvider);
                })
                .catchError((Object error, StackTrace stack) {
                  debugPrint('Retrying queued feedback failed: $error\n$stack');
                }),
          );
        });
      });
      return repository;
    });

final FutureProvider<List<TripFeedback>> feedbackRecordsProvider =
    FutureProvider<List<TripFeedback>>(
      (ref) => ref.watch(feedbackRepositoryProvider).loadAll(),
    );
