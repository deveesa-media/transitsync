import 'package:app/core/models/transit_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> stationJson(Object? approx) => {
    'id': 'station-test',
    'name_ar': 'محطة اختبار',
    'name_en': 'Test Station',
    'city': 'Cairo',
    'governorate': 'القاهرة',
    'last_updated': '2026-12-07',
    'country': 'EG',
    'lat': 30.0,
    'lng': 31.0,
    'types': ['train'],
    'source': 'official',
    'approx': approx,
  };

  test('station approximation accepts true and false only', () {
    expect(TransitStation.fromJson(stationJson(true)).approx, isTrue);
    expect(TransitStation.fromJson(stationJson(false)).approx, isFalse);
    expect(
      () => TransitStation.fromJson(stationJson('yes')),
      throwsFormatException,
    );
  });

  test('station source reference may be explicitly null', () {
    final station = stationJson(false)..['source_ref'] = null;
    expect(TransitStation.fromJson(station).sourceRef, isNull);
  });
}
