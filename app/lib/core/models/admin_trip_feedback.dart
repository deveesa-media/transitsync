import 'package:cloud_firestore/cloud_firestore.dart';

class AdminTripFeedback {
  const AdminTripFeedback({
    required this.documentId,
    required this.tripId,
    required this.tripName,
    required this.rating,
    required this.userName,
    required this.submittedAt,
    this.email,
    this.note,
  });

  factory AdminTripFeedback.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final submittedAt = data['submittedAt'];
    final rating = data['rating'];
    if (data['tripId'] is! String ||
        data['tripName'] is! String ||
        rating is! int ||
        rating < 1 ||
        rating > 5 ||
        data['userName'] is! String ||
        submittedAt is! Timestamp ||
        (data['email'] != null && data['email'] is! String) ||
        (data['note'] != null && data['note'] is! String)) {
      throw const FormatException('Invalid Firestore trip feedback record.');
    }

    return AdminTripFeedback(
      documentId: document.id,
      tripId: data['tripId'] as String,
      tripName: data['tripName'] as String,
      rating: rating,
      userName: data['userName'] as String,
      email: data['email'] as String?,
      note: data['note'] as String?,
      submittedAt: submittedAt.toDate(),
    );
  }

  final String documentId;
  final String tripId;
  final String tripName;
  final int rating;
  final String userName;
  final String? email;
  final String? note;
  final DateTime submittedAt;

  String get userLabel => email?.isNotEmpty == true ? email! : userName;
}
