import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/transit_data.dart';
import 'journey_planner.dart';

class RegionalJourneyPlannerSource {
  const RegionalJourneyPlannerSource({
    required this.assetPath,
    required this.governorateId,
    required this._bundle,
  });

  final String assetPath;
  final String governorateId;
  final AssetBundle _bundle;

  Future<JourneyPlanner> load() async {
    final decoded = jsonDecode(await _bundle.loadString(assetPath));
    if (decoded is! Map<String, dynamic>) {
      throw FormatException('$assetPath must contain a JSON object.');
    }
    final metadata = decoded['metadata'];
    if (metadata is! Map<String, dynamic> ||
        metadata['governorate_id'] != governorateId) {
      throw FormatException(
        '$assetPath does not describe governorate "$governorateId".',
      );
    }

    final dataset = TransitDataset(
      stations: _records(
        decoded['stations'],
        'stations',
      ).map(TransitStation.fromJson).toList(growable: false),
      lines: _records(
        decoded['lines'],
        'lines',
      ).map(TransitLine.fromJson).toList(growable: false),
      routes: _records(
        decoded['routes'],
        'routes',
      ).map(TransitRoute.fromJson).toList(growable: false),
    );
    return JourneyPlanner.fromMaster(decoded, datasetOverride: dataset);
  }

  List<Map<String, dynamic>> _records(Object? value, String field) {
    if (value is! List) {
      throw FormatException('$assetPath "$field" must be a list.');
    }
    return value
        .map((record) {
          if (record is! Map<String, dynamic>) {
            throw FormatException(
              '$assetPath "$field" contains an invalid entry.',
            );
          }
          return record;
        })
        .toList(growable: false);
  }
}
