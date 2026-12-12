import 'package:cloud_firestore/cloud_firestore.dart';

class AdminTransitReport {
  const AdminTransitReport({
    required this.id,
    required this.reportType,
    required this.scheduleId,
    required this.submittedAt,
    this.delayMinutes,
    this.actualArrivalAt,
    this.note,
  });

  factory AdminTransitReport.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final reportType = data['report_type'];
    final scheduleId = data['schedule_id'];
    final submittedAt = data['submitted_at'];
    final delayMinutes = data['delay_minutes'];
    final actualArrivalAt = data['actual_arrival_at'];
    final note = data['note'];
    if ((reportType != 'delay' && reportType != 'arrival') ||
        scheduleId is! String ||
        scheduleId.isEmpty ||
        submittedAt is! Timestamp ||
        (delayMinutes != null && delayMinutes is! int) ||
        (actualArrivalAt != null && actualArrivalAt is! Timestamp) ||
        (note != null && note is! String) ||
        (reportType == 'delay' &&
            (delayMinutes is! int || actualArrivalAt != null)) ||
        (reportType == 'arrival' &&
            (actualArrivalAt is! Timestamp || delayMinutes != null))) {
      throw FormatException('Invalid Firestore report "${document.id}".');
    }

    return AdminTransitReport(
      id: document.id,
      reportType: reportType as String,
      scheduleId: scheduleId,
      submittedAt: submittedAt.toDate(),
      delayMinutes: delayMinutes as int?,
      actualArrivalAt: (actualArrivalAt as Timestamp?)?.toDate(),
      note: note as String?,
    );
  }

  final String id;
  final String reportType;
  final String scheduleId;
  final DateTime submittedAt;
  final int? delayMinutes;
  final DateTime? actualArrivalAt;
  final String? note;
}
