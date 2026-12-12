import 'package:cloud_firestore/cloud_firestore.dart';

class PassengerRating {
  const PassengerRating({
    required this.id,
    required this.from,
    required this.to,
    required this.stars,
    required this.note,
    required this.createdAt,
    required this.userId,
  });

  factory PassengerRating.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final createdAt = data['createdAt'];
    final stars = data['stars'];
    if (data['from'] is! String ||
        (data['from'] as String).trim().isEmpty ||
        data['to'] is! String ||
        (data['to'] as String).trim().isEmpty ||
        stars is! int ||
        stars < 1 ||
        stars > 5 ||
        data['note'] is! String ||
        data['userId'] is! String ||
        createdAt is! Timestamp) {
      throw FormatException('Invalid passenger rating "${document.id}".');
    }

    return PassengerRating(
      id: document.id,
      from: data['from'] as String,
      to: data['to'] as String,
      stars: stars,
      note: data['note'] as String,
      createdAt: createdAt.toDate(),
      userId: data['userId'] as String,
    );
  }

  final String id;
  final String from;
  final String to;
  final int stars;
  final String note;
  final DateTime createdAt;
  final String userId;
}
