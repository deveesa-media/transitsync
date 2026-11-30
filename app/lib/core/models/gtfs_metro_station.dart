import 'package:flutter/foundation.dart';

@immutable
class GtfsMetroStation {
  const GtfsMetroStation({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.line,
    required this.latitude,
    required this.longitude,
  });

  factory GtfsMetroStation.fromJson(Object? value) {
    if (value is! Map<String, dynamic> ||
        value['id'] is! String ||
        value['name_ar'] is! String ||
        value['name_en'] is! String ||
        value['line'] is! String ||
        value['latitude'] is! num ||
        value['longitude'] is! num) {
      throw const FormatException('Invalid GTFS metro station');
    }

    final latitude = (value['latitude'] as num).toDouble();
    final longitude = (value['longitude'] as num).toDouble();
    if (!(value['id'] as String).trim().isNotEmpty ||
        !(value['name_ar'] as String).trim().isNotEmpty ||
        !(value['line'] as String).trim().isNotEmpty ||
        !latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw const FormatException('Invalid GTFS metro station');
    }

    return GtfsMetroStation(
      id: value['id'] as String,
      nameAr: value['name_ar'] as String,
      nameEn: value['name_en'] as String,
      line: value['line'] as String,
      latitude: latitude,
      longitude: longitude,
    );
  }

  final String id;
  final String nameAr;
  final String nameEn;
  final String line;
  final double latitude;
  final double longitude;
}
