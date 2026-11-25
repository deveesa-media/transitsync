import 'trip.dart';
import 'preferred_place.dart';

class SavedPlace {
  const SavedPlace({
    required this.id,
    required this.name,
    required this.place,
    required this.position,
  });

  final String id;
  final String name;
  final PreferredPlace place;
  final int position;

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'place': place.toJson(),
    'position': position,
  };

  factory SavedPlace.fromJson(Map<String, Object?> json) {
    final place = json['place'];
    if (json['id'] is! String ||
        json['name'] is! String ||
        json['position'] is! int ||
        place is! Map<String, Object?>) {
      throw const FormatException('Invalid saved place');
    }
    return SavedPlace(
      id: json['id'] as String,
      name: json['name'] as String,
      place: PreferredPlace.fromJson(place),
      position: json['position'] as int,
    );
  }
}

class SavedRoute {
  const SavedRoute({
    required this.id,
    required this.fromId,
    required this.toId,
    required this.fromName,
    required this.toName,
    required this.trip,
    required this.source,
    required this.savedAt,
  });

  final String id;
  final String fromId;
  final String toId;
  final String fromName;
  final String toName;
  final Trip trip;
  final String source;
  final DateTime savedAt;

  Map<String, Object> toJson() => {
    'id': id,
    'from_id': fromId,
    'to_id': toId,
    'from_name': fromName,
    'to_name': toName,
    'trip': trip.toJson(),
    'source': source,
    'saved_at': savedAt.toIso8601String(),
  };

  factory SavedRoute.fromJson(Map<String, Object?> json) {
    final trip = json['trip'];
    if (json['id'] is! String ||
        json['from_id'] is! String ||
        json['to_id'] is! String ||
        json['from_name'] is! String ||
        json['to_name'] is! String ||
        json['source'] is! String ||
        !const {
          'official',
          'open_data',
          'osm',
          'simulation',
        }.contains(json['source']) ||
        json['saved_at'] is! String ||
        trip is! Map<String, Object?>) {
      throw const FormatException('Invalid saved route');
    }
    return SavedRoute(
      id: json['id'] as String,
      fromId: json['from_id'] as String,
      toId: json['to_id'] as String,
      fromName: json['from_name'] as String,
      toName: json['to_name'] as String,
      trip: Trip.fromJson(trip),
      source: json['source'] as String,
      savedAt: DateTime.parse(json['saved_at'] as String),
    );
  }
}

class RecentTrip {
  const RecentTrip({
    required this.fromId,
    required this.toId,
    required this.fromName,
    required this.toName,
    required this.usedAt,
  });

  final String fromId;
  final String toId;
  final String fromName;
  final String toName;
  final DateTime usedAt;

  Map<String, Object> toJson() => {
    'from_id': fromId,
    'to_id': toId,
    'from_name': fromName,
    'to_name': toName,
    'used_at': usedAt.toIso8601String(),
  };

  factory RecentTrip.fromJson(Map<String, Object?> json) {
    if (json['from_id'] is! String ||
        json['to_id'] is! String ||
        json['from_name'] is! String ||
        json['to_name'] is! String ||
        json['used_at'] is! String) {
      throw const FormatException('Invalid recent trip');
    }
    return RecentTrip(
      fromId: json['from_id'] as String,
      toId: json['to_id'] as String,
      fromName: json['from_name'] as String,
      toName: json['to_name'] as String,
      usedAt: DateTime.parse(json['used_at'] as String),
    );
  }
}
