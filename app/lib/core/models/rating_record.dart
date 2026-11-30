class RatingRecord {
  const RatingRecord({
    required this.ratingId,
    required this.tripId,
    required this.tripName,
    required this.rating,
    required this.userId,
    required this.createdAt,
    this.notes,
  });

  factory RatingRecord.fromJson(Map<String, dynamic> json) {
    final createdAt = json['createdAt'];
    final rating = json['rating'];
    if (json['ratingId'] is! String ||
        json['tripId'] is! String ||
        json['tripName'] is! String ||
        rating is! int ||
        rating < 1 ||
        rating > 5 ||
        json['userId'] is! String ||
        createdAt is! String ||
        DateTime.tryParse(createdAt) == null ||
        (json['notes'] != null && json['notes'] is! String)) {
      throw const FormatException('Invalid rating record.');
    }
    return RatingRecord(
      ratingId: json['ratingId'] as String,
      tripId: json['tripId'] as String,
      tripName: json['tripName'] as String,
      rating: rating,
      notes: json['notes'] as String?,
      userId: json['userId'] as String,
      createdAt: DateTime.parse(createdAt),
    );
  }

  final String ratingId;
  final String tripId;
  final String tripName;
  final int rating;
  final String? notes;
  final String userId;
  final DateTime createdAt;
}
