import 'package:flutter/foundation.dart';

import 'network.dart';

@immutable
class PreferredPlace {
  const PreferredPlace({
    required this.stationId,
    required this.governorateId,
    required this.names,
    required this.latitude,
    required this.longitude,
  });

  factory PreferredPlace.fromStation(Station station) {
    return PreferredPlace(
      stationId: station.id,
      governorateId: station.governorateId,
      names: station.name.values,
      latitude: station.latitude,
      longitude: station.longitude,
    );
  }

  factory PreferredPlace.fromJson(Map<String, dynamic> json) {
    final names = json['names'];
    if (json['station_id'] is! String ||
        json['governorate_id'] is! String ||
        names is! Map<String, dynamic> ||
        json['latitude'] is! num ||
        json['longitude'] is! num) {
      throw const FormatException('Invalid saved preferred place.');
    }
    return PreferredPlace(
      stationId: json['station_id'] as String,
      governorateId: json['governorate_id'] as String,
      names: names.map((key, value) {
        if (value is! String) {
          throw const FormatException('Invalid saved place name.');
        }
        return MapEntry(key, value);
      }),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  final String stationId;
  final String governorateId;
  final Map<String, String> names;
  final double latitude;
  final double longitude;

  String nameFor(String languageCode) =>
      names[languageCode] ?? names['en'] ?? names.values.first;

  Map<String, Object> toJson() => {
    'station_id': stationId,
    'governorate_id': governorateId,
    'names': names,
    'latitude': latitude,
    'longitude': longitude,
  };
}
