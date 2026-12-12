import 'package:cloud_firestore/cloud_firestore.dart';

abstract interface class PassengerRatingStore {
  Future<void> saveDemoRating({
    required String from,
    required String to,
    required int stars,
    required String note,
  });
}

class FirebasePassengerRatingStore implements PassengerRatingStore {
  FirebasePassengerRatingStore(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<void> saveDemoRating({
    required String from,
    required String to,
    required int stars,
    required String note,
  }) async {
    if (from.trim().isEmpty || to.trim().isEmpty) {
      throw ArgumentError('Rating route endpoints must not be empty.');
    }
    if (stars < 1 || stars > 5) {
      throw RangeError.range(stars, 1, 5, 'stars');
    }

    await _firestore.collection('ratings').add({
      'from': from.trim(),
      'to': to.trim(),
      'stars': stars,
      'note': note.trim(),
      'createdAt': FieldValue.serverTimestamp(),
      'userId': 'demo',
    });
  }
}
