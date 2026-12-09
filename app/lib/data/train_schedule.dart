/// Verified timetable data for a named train between two stations.
class TrainSchedule {
  const TrainSchedule({
    required this.id,
    required this.trainNumber,
    required this.originStationId,
    required this.destinationStationId,
    required this.originNameAr,
    required this.destinationNameAr,
    required this.departureTime,
    required this.arrivalTime,
    required this.grade,
    required this.priceEgp,
    required this.serviceDays,
    required this.sourceUrl,
    required this.sourceVerified,
  });

  factory TrainSchedule.fromFirestore(String id, Map<String, dynamic> data) {
    final trainNumber = data['train_number'];
    final originId = data['origin_station_id'];
    final destinationId = data['destination_station_id'];
    final originName = data['origin_name_ar'];
    final destinationName = data['destination_name_ar'];
    final departure = data['departure_time'];
    final arrival = data['arrival_time'];
    final grade = data['grade'];
    final price = data['price_egp'];
    final days = data['service_days'];
    final sourceUrl = data['source_url'];
    final verified = data['source_verified'];
    if (trainNumber is! String ||
        trainNumber.trim().isEmpty ||
        originId is! String ||
        originId.isEmpty ||
        destinationId is! String ||
        destinationId.isEmpty ||
        originName is! String ||
        originName.trim().isEmpty ||
        destinationName is! String ||
        destinationName.trim().isEmpty ||
        departure is! String ||
        !_validClock(departure) ||
        arrival is! String ||
        !_validClock(arrival) ||
        grade is! String ||
        grade.trim().isEmpty ||
        price is! num ||
        !price.isFinite ||
        price < 0 ||
        days is! List ||
        days.isEmpty ||
        days.any((day) => day is! String) ||
        sourceUrl is! String ||
        sourceUrl.trim().isEmpty ||
        verified is! bool) {
      throw FormatException('train_schedules/$id contains invalid fields.');
    }
    return TrainSchedule(
      id: id,
      trainNumber: trainNumber,
      originStationId: originId,
      destinationStationId: destinationId,
      originNameAr: originName,
      destinationNameAr: destinationName,
      departureTime: departure,
      arrivalTime: arrival,
      grade: grade,
      priceEgp: price.toDouble(),
      serviceDays: List<String>.unmodifiable(days.cast<String>()),
      sourceUrl: sourceUrl,
      sourceVerified: verified,
    );
  }

  final String id;
  final String trainNumber;
  final String originStationId;
  final String destinationStationId;
  final String originNameAr;
  final String destinationNameAr;
  final String departureTime;
  final String arrivalTime;
  final String grade;
  final double priceEgp;
  final List<String> serviceDays;
  final String sourceUrl;
  final bool sourceVerified;

  Map<String, Object> toFirestore() => {
    'train_number': trainNumber,
    'origin_station_id': originStationId,
    'destination_station_id': destinationStationId,
    'origin_name_ar': originNameAr,
    'destination_name_ar': destinationNameAr,
    'departure_time': departureTime,
    'arrival_time': arrivalTime,
    'grade': grade,
    'price_egp': priceEgp,
    'service_days': serviceDays,
    'source_url': sourceUrl,
    'source_verified': sourceVerified,
  };
}

bool _validClock(String value) =>
    RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$').hasMatch(value);
