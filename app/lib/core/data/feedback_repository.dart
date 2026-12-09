import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/trip_feedback.dart';

abstract interface class FeedbackRepository {
  Future<List<TripFeedback>> loadAll();
  Future<void> save(TripFeedback feedback);
  Future<void> submitPending();
}

abstract interface class FeedbackRemoteStore {
  Future<void> submit(TripFeedback feedback);
}

class NotConnectedException implements Exception {
  const NotConnectedException(this.cause);

  final Object cause;
}

class FeedbackSubmissionException implements Exception {
  const FeedbackSubmissionException(this.cause);

  final Object cause;
}

class FirebaseTripFeedbackStore implements FeedbackRemoteStore {
  FirebaseTripFeedbackStore();

  static const _requestTimeout = Duration(seconds: 20);
  static const _transientFirebaseErrorCodes = {
    'deadline-exceeded',
    'network-request-failed',
    'unavailable',
  };

  @override
  Future<void> submit(TripFeedback feedback) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized.');
    }

    final auth = FirebaseAuth.instance;
    final firestore = FirebaseFirestore.instance;
    final User user;
    try {
      user =
          auth.currentUser ??
          (await auth.signInAnonymously().timeout(_requestTimeout)).user ??
          (throw StateError('Firebase authentication returned no user.'));
    } on TimeoutException catch (error) {
      throw NotConnectedException(error);
    } on FirebaseAuthException catch (error) {
      if (_isTransient(error.code)) {
        throw NotConnectedException(error);
      }
      throw FeedbackSubmissionException(error);
    }

    final email = user.email;
    final displayName = user.displayName?.trim();
    final userName = email?.trim().isNotEmpty == true
        ? email!.trim()
        : displayName?.isNotEmpty == true
        ? displayName!
        : 'Anonymous rider';
    final reference = firestore.collection('trip_feedback').doc(feedback.id);
    final data = <String, Object?>{
      'tripId': feedback.tripId,
      'tripName': feedback.tripName,
      'fromStationId': feedback.fromStationId,
      'toStationId': feedback.toStationId,
      'stationId': feedback.stationId,
      'regionId': feedback.regionId,
      'lineId': feedback.lineId,
      'rating': feedback.rating,
      'driverFeedback': feedback.driverFeedback.name,
      'issue': feedback.issue.name,
      'note': feedback.note,
      'userId': user.uid,
      'userName': userName,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
      'submittedAt': FieldValue.serverTimestamp(),
    };

    try {
      await firestore
          .runTransaction<void>((transaction) async {
            final existing = await transaction.get(reference);
            if (existing.exists) {
              final existingData = existing.data();
              if (existingData?['userId'] == user.uid &&
                  existingData?['tripId'] == feedback.tripId &&
                  existingData?['tripName'] == feedback.tripName &&
                  existingData?['fromStationId'] == feedback.fromStationId &&
                  existingData?['toStationId'] == feedback.toStationId &&
                  existingData?['stationId'] == feedback.stationId &&
                  existingData?['regionId'] == feedback.regionId &&
                  existingData?['lineId'] == feedback.lineId &&
                  existingData?['rating'] == feedback.rating &&
                  existingData?['driverFeedback'] ==
                      feedback.driverFeedback.name &&
                  existingData?['issue'] == feedback.issue.name &&
                  existingData?['note'] == feedback.note &&
                  existingData?['createdAt'] is Timestamp) {
                return;
              }
              throw StateError(
                'A different trip feedback record already uses this ID.',
              );
            }
            transaction.set(reference, data);
          })
          .timeout(_requestTimeout);
    } on TimeoutException catch (error) {
      throw NotConnectedException(error);
    } on FirebaseException catch (error) {
      if (_isTransient(error.code)) {
        throw NotConnectedException(error);
      }
      throw FeedbackSubmissionException(error);
    }
  }

  bool _isTransient(String code) => _transientFirebaseErrorCodes.contains(code);
}

class LocalFeedbackRepository implements FeedbackRepository {
  LocalFeedbackRepository(this._preferences, {FeedbackRemoteStore? remoteStore})
    : _remoteStore = remoteStore ?? FirebaseTripFeedbackStore();

  static const _storageKey = 'passenger.feedbackQueue.v1';
  final SharedPreferences _preferences;
  final FeedbackRemoteStore _remoteStore;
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
    await _saveQueue(queue);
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
    for (final feedback in pending) {
      await _remoteStore.submit(feedback);
      await _remove(feedback.id);
    }
  }

  Future<void> _remove(String id) async {
    final remaining = (await loadAll())
        .where((feedback) => feedback.id != id)
        .toList(growable: false);
    await _saveQueue(remaining);
  }

  Future<void> _saveQueue(List<TripFeedback> queue) async {
    final saved = await _preferences.setString(
      _storageKey,
      jsonEncode(queue.map((feedback) => feedback.toJson()).toList()),
    );
    if (!saved) throw StateError('Could not update the feedback queue.');
  }
}
