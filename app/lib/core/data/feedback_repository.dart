import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/trip_feedback.dart';

abstract interface class FeedbackRepository {
  Future<List<TripFeedback>> loadAll();
  Future<void> save(TripFeedback feedback);
  Future<void> submitPending();
}

class NotConnectedException implements Exception {
  const NotConnectedException();
}

class LocalFeedbackRepository implements FeedbackRepository {
  LocalFeedbackRepository(this._preferences);

  static const _storageKey = 'passenger.feedbackQueue.v1';

  final SharedPreferences _preferences;

  @override
  Future<List<TripFeedback>> loadAll() async {
    final raw = _preferences.getString(_storageKey);
    if (raw == null) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('Feedback queue must be a list.');
    }
    return decoded
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Feedback queue item must be an object.');
          }
          return TripFeedback.fromJson(item);
        })
        .toList()
      ..sort((first, second) => second.createdAt.compareTo(first.createdAt));
  }

  @override
  Future<void> save(TripFeedback feedback) async {
    final queue = await loadAll();
    if (queue.any((item) => item.id == feedback.id)) {
      throw StateError('Feedback ${feedback.id} is already queued.');
    }
    queue.add(feedback);
    final saved = await _preferences.setString(
      _storageKey,
      jsonEncode(queue.map((item) => item.toJson()).toList()),
    );
    if (!saved) throw StateError('Could not save feedback locally.');
  }

  @override
  Future<void> submitPending() => Future.error(
    const NotConnectedException(),
    StackTrace.current,
  );
}
