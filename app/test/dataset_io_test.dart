import 'package:flutter_test/flutter_test.dart';

import '../tool/src/dataset_io.dart' as dataset_io;

void main() {
  test('source merge drops placeholders and enriches retained stations', () {
    final data = dataset_io.emptyDataset();
    const sourceInfo = <String, dynamic>{
      'id': 'osm_test',
      'name': 'OpenStreetMap test data',
      'publisher': 'OpenStreetMap contributors',
      'url': 'https://www.openstreetmap.org/copyright',
      'license': 'ODbL 1.0',
      'type': 'osm',
      'retrieved_at': '2026-11-24',
    };

    dataset_io.mergeSource(
      data,
      sourceInfo: sourceInfo,
      stations: [
        {
          'id': 'cairo-station',
          'name_ar': 'محطة القاهرة',
          'name_en': 'Cairo Station',
          'city': 'Cairo',
          'country': 'EG',
          'lat': 30.04,
          'lng': 31.24,
          'types': ['train'],
          'source': 'osm',
          'source_ref': 'osm_test:station-1',
        },
        {
          'id': 'unnamed-station',
          'name_ar': '',
          'name_en': 'Unnamed',
          'city': 'Cairo',
          'country': 'EG',
          'lat': 30.04,
          'lng': 31.24,
          'types': ['train'],
          'source': 'osm',
          'source_ref': 'osm_test:station-2',
        },
        {
          'id': 'numbered-station',
          'name_ar': 'محطة القاهرة',
          'name_en': 'Train Station 1',
          'city': 'Cairo',
          'country': 'EG',
          'lat': 30.04,
          'lng': 31.24,
          'types': ['train'],
          'source': 'osm',
          'source_ref': 'osm_test:station-3',
        },
        {
          'id': 'generic-station',
          'name_ar': 'محطة الحافلات',
          'name_en': 'Bus Station',
          'city': 'Cairo',
          'country': 'EG',
          'lat': 30.04,
          'lng': 31.24,
          'types': ['bus'],
          'source': 'osm',
          'source_ref': 'osm_test:station-4',
        },
      ],
      lines: const [],
      routes: const [],
    );

    final stations = (data['stations'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    expect(stations, hasLength(1));
    expect(stations.single['governorate'], 'القاهرة');
    expect(stations.single['last_updated'], '2026-11-24');
    expect(dataset_io.validateDataset(data), isEmpty);
  });

  test('source merge keeps Arabic names and remaps duplicate station refs', () {
    final data = dataset_io.emptyDataset();
    const sourceInfo = <String, dynamic>{
      'id': 'osm_test',
      'name': 'OpenStreetMap test data',
      'publisher': 'OpenStreetMap contributors',
      'url': 'https://www.openstreetmap.org/copyright',
      'license': 'ODbL 1.0',
      'type': 'osm',
      'retrieved_at': '2026-11-24',
    };

    dataset_io.mergeSource(
      data,
      sourceInfo: sourceInfo,
      stations: [
        {
          'id': 'a-metro',
          'name_ar': 'محطة القاهرة\u200e',
          'name_en': 'Cairo Station',
          'city': 'Cairo',
          'country': 'EG',
          'lat': 30.04,
          'lng': 31.24,
          'types': ['metro'],
          'source': 'osm',
          'source_ref': 'osm_test:metro',
        },
        {
          'id': 'b-bus',
          'name_ar': 'محطة القاهرة',
          'name_en': 'Cairo Station',
          'city': 'Cairo',
          'country': 'EG',
          'lat': 30.04001,
          'lng': 31.24,
          'types': ['bus'],
          'source': 'osm',
          'source_ref': 'osm_test:bus',
        },
        {
          'id': 'mixed-name',
          'name_ar': 'محطة Cairo',
          'name_en': 'Cairo Station',
          'city': 'Cairo',
          'country': 'EG',
          'lat': 30.04,
          'lng': 31.24,
          'types': ['train'],
          'source': 'osm',
          'source_ref': 'osm_test:mixed',
        },
        {
          'id': 'numbered-name',
          'name_ar': 'محطة القاهرة ١',
          'name_en': 'Cairo Station',
          'city': 'Cairo',
          'country': 'EG',
          'lat': 30.04,
          'lng': 31.24,
          'types': ['train'],
          'source': 'osm',
          'source_ref': 'osm_test:numbered',
        },
        {
          'id': 'next-station',
          'name_ar': 'الجيزة',
          'name_en': 'Giza',
          'city': 'Giza',
          'country': 'EG',
          'lat': 30.01,
          'lng': 31.2,
          'types': ['metro'],
          'source': 'osm',
          'source_ref': 'osm_test:next',
        },
      ],
      lines: [
        {
          'id': 'test-line',
          'name_ar': 'الخط الأول',
          'name_en': 'Line 1',
          'transport_type': 'metro',
          'company': '',
          'city': 'Cairo',
          'country': 'EG',
          'station_ids': ['a-metro', 'b-bus', 'next-station'],
          'source': 'osm',
          'source_ref': 'osm_test:line',
        },
      ],
      routes: const [],
    );

    final stations = (data['stations'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    final line = (data['lines'] as List<dynamic>).single as Map<String, dynamic>;
    expect(stations, hasLength(2));
    expect(stations.first['name_ar'], 'محطة القاهرة');
    expect(stations.first['types'], ['metro', 'bus']);
    expect(line['station_ids'], ['a-metro', 'next-station']);
    expect(dataset_io.validateDataset(data), isEmpty);
  });
}
