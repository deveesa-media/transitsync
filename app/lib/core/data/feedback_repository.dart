import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../models/trip_feedback.dart';

abstract interface class FeedbackRepository {
  Future<List<TripFeedback>> loadAll();
  Future<void> save(TripFeedback feedback);
  Future<void> submitPending();
}

class NotConnectedException implements Exception {
  const NotConnectedException(this.cause);

  final Object cause;
}

class FeedbackSubmissionException implements Exception {
  const FeedbackSubmissionException(this.statusCode, this.responseBody);

  final int statusCode;
  final String responseBody;
}

class LocalFeedbackRepository implements FeedbackRepository {
  LocalFeedbackRepository(
    this._preferences, {
    http.Client? client,
    String? baseUrl,
  }) : _client = client ?? http.Client(),
       _ratingsUri = Uri.parse(
         baseUrl ??
             (AppConfig.apiBaseUrl.isEmpty
                 ? AppConfig.tripsApiBaseUrl
                 : AppConfig.apiBaseUrl),
       ).resolve('/api/ratings');

  static const _storageKey = 'passenger.feedbackQueue.v1';
  static const _userIdKey = 'passenger.feedbackUserId.v1';
  static const _requestTimeout = Duration(seconds: 20);

  final SharedPreferences _preferences;
  final http.Client _client;
  final Uri _ratingsUri;
  Future<void>? _submission;

  @override
  Future<List<TripFeedback>> loadAll() async {
    final raw = _preferences.getString(_storageKey);
    if (raw == null) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('Feedback queue must be a list.');
    }
    return decoded.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Feedback queue item must be an object.');
        }
        return TripFeedback.fromJson(item);
      }).toList()
      ..sort((first, second) => second.createdAt.compareTo(first.createdAt));
  }

  @override
  Future<void> save(TripFeedback feedback) async {
    final queue = (await loadAll()).toList();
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
  Future<void> submitPending() async {
    final activeSubmission = _submission;
    if (activeSubmission != null) return activeSubmission;
    final submission = _flushPending();
    _submission = submission;
    try {
      await submission;
    } finally {
      if (identical(_submission, submission)) _submission = null;
    }
  }

  Future<void> _flushPending() async {
    final pending = await loadAll();
    if (pending.isEmpty) return;
    final userId = await _getOrCreateUserId();
    for (final feedback in pending) {
      await _submit(feedback, userId);
      await _remove(feedback.id);
    }
  }

  Future<String> _getOrCreateUserId() async {
    final existing = _preferences.getString(_userIdKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final userId = 'user_${DateTime.now().microsecondsSinceEpoch}';
    if (!await _preferences.setString(_userIdKey, userId)) {
      throw StateError('Could not save the feedback user ID.');
    }
    return userId;
  }

  Future<void> _submit(TripFeedback feedback, String userId) async {
    final payload = {
      'ratingId': feedback.id,
      'tripId': feedback.tripId.isEmpty
          ? '${feedback.fromStationId}>${feedback.toStationId}'
          : feedback.tripId,
      'tripName': feedback.tripName.isEmpty
          ? '${feedback.fromStationId} → ${feedback.toStationId}'
          : feedback.tripName,
      'rating': feedback.rating,
      'notes': feedback.note,
      'stationId': feedback.stationId,
      'issue': feedback.issue.name,
      'userId': feedback.userId.isEmpty ? userId : feedback.userId,
      'createdAt': feedback.createdAt.toUtc().toIso8601String(),
    };

    final http.Response response;
    try {
      response = await _client
          .post(
            _ratingsUri,
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(_requestTimeout);
    } on TimeoutException catch (error, stackTrace) {
      debugPrint('Submitting trip feedback timed out: $error\n$stackTrace');
      throw NotConnectedException(error);
    } on SocketException catch (error, stackTrace) {
      debugPrint('Submitting trip feedback failed: $error\n$stackTrace');
      throw NotConnectedException(error);
    } on http.ClientException catch (error, stackTrace) {
      debugPrint('Submitting trip feedback failed: $error\n$stackTrace');
      throw NotConnectedException(error);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      debugPrint(
        'Submitting trip feedback failed: HTTP ${response.statusCode}: '
        '${response.body}',
      );
      throw FeedbackSubmissionException(response.statusCode, response.body);
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic> ||
        decoded['status'] is! String ||
        decoded['rating'] is! Map<String, dynamic>) {
      throw const FormatException('Invalid ratings API response.');
    }
  }

  Future<void> _remove(String id) async {
    final remaining = (await loadAll())
        .where((feedback) => feedback.id != id)
        .toList(growable: false);
    final saved = await _preferences.setString(
      _storageKey,
      jsonEncode(remaining.map((feedback) => feedback.toJson()).toList()),
    );
    if (!saved) throw StateError('Could not update the feedback queue.');
  }
}
