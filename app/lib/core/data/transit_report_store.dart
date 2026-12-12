import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

abstract interface class TransitReportStore {
  Future<void> submit({
    required String scheduleId,
    required String reportType,
    int? delayMinutes,
    DateTime? actualArrivalAt,
    String? note,
  });
}

class TransitReportSubmissionException implements Exception {
  const TransitReportSubmissionException(this.code);

  final String code;
}

class FirebaseTransitReportStore implements TransitReportStore {
  static const _timeout = Duration(seconds: 20);

  FirebaseTransitReportStore({this.firestore, this.userIdProvider});

  final FirebaseFirestore? firestore;
  final Future<String?> Function()? userIdProvider;

  @override
  Future<void> submit({
    required String scheduleId,
    required String reportType,
    int? delayMinutes,
    DateTime? actualArrivalAt,
    String? note,
  }) async {
    if (firestore == null && Firebase.apps.isEmpty) {
      throw const TransitReportSubmissionException('firebase-not-initialized');
    }

    try {
      final reporterUid = await _resolveReporterUid();
      if (reporterUid == null || reporterUid.isEmpty) {
        throw const TransitReportSubmissionException('missing-user');
      }

      final reportData = <String, Object?>{
        'report_type': reportType,
        'schedule_id': scheduleId,
        'reporter_uid': reporterUid,
        'submitted_at': FieldValue.serverTimestamp(),
      };
      if (delayMinutes != null) {
        reportData['delay_minutes'] = delayMinutes;
      }
      if (actualArrivalAt != null) {
        reportData['actual_arrival_at'] = Timestamp.fromDate(
          actualArrivalAt.toUtc(),
        );
      }
      final trimmedNote = note?.trim();
      if (trimmedNote != null && trimmedNote.isNotEmpty) {
        reportData['note'] = trimmedNote;
      }

      await (firestore ?? FirebaseFirestore.instance)
          .collection('reports')
          .add(reportData)
          .timeout(_timeout);
    } on FirebaseException catch (error) {
      throw TransitReportSubmissionException(error.code);
    } on TimeoutException {
      throw const TransitReportSubmissionException('timeout');
    }
  }

  Future<String?> _resolveReporterUid() async {
    final reporterIdProvider = userIdProvider;
    if (reporterIdProvider != null) {
      return reporterIdProvider().timeout(_timeout);
    }

    final auth = FirebaseAuth.instance;
    final user =
        auth.currentUser ??
        (await auth.signInAnonymously().timeout(_timeout)).user;
    return user?.uid;
  }
}
