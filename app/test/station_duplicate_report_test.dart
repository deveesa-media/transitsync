import 'package:app/admin/firestore_admin_service.dart';
import 'package:app/admin/station_duplicate_report.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'matches normalized station name, governorate, and distance below 500m',
    () {
      final pairs = findStationDuplicatePairs([
        _station(
          id: 'manual-1',
          name: 'محطة القَاهرة',
          governorate: 'القاهرة',
          lat: 30,
          lng: 31,
        ),
        _station(
          id: 'manual-2',
          name: 'محطة القاهرة',
          governorate: 'القاهره',
          lat: 30,
          lng: 31.004,
        ),
      ]);

      expect(pairs, hasLength(1));
      expect(pairs.single.distanceMeters, lessThan(500));
    },
  );

  test(
    'does not match different governorates, missing coordinates, or >=500m',
    () {
      final pairs = findStationDuplicatePairs([
        _station(
          id: 'first',
          name: 'Cairo Station',
          governorate: 'القاهرة',
          lat: 30,
          lng: 31,
        ),
        _station(
          id: 'far',
          name: 'Cairo Station',
          governorate: 'القاهرة',
          lat: 30,
          lng: 31.006,
        ),
        _station(
          id: 'other-governorate',
          name: 'Cairo Station',
          governorate: 'الجيزة',
          lat: 30,
          lng: 31.001,
        ),
        _station(
          id: 'no-coordinates',
          name: 'Cairo Station',
          governorate: 'القاهرة',
          lat: null,
          lng: null,
        ),
      ]);

      expect(pairs, isEmpty);
    },
  );

  test('does not return the same pair twice when both names match', () {
    final pairs = findStationDuplicatePairs([
      _station(
        id: 'first',
        name: 'محطة مصر',
        englishName: 'Misr Station',
        governorate: 'الإسكندرية',
        lat: 31.2,
        lng: 29.9,
      ),
      _station(
        id: 'second',
        name: 'محطة مصر',
        englishName: 'Misr Station',
        governorate: 'الإسكندرية',
        lat: 31.2,
        lng: 29.901,
      ),
    ]);

    expect(pairs, hasLength(1));
  });

  test('protects every seed ID from manual deletion', () {
    expect(
      isProtectedSeedStationId('osm-node-123', const {'osm-node-123'}),
      isTrue,
    );
    expect(
      isProtectedSeedStationId('osm-relation-456', const <String>{}),
      isTrue,
    );
    expect(
      isProtectedSeedStationId('manual-station-1', const <String>{}),
      isFalse,
    );
  });

  test(
    'plans seed merges with exact names and prefers explicit point coordinates',
    () {
      final plan = buildStationAutoMergePlan(
        [
          _station(
            id: 'osm-way-2',
            name: 'محطة الجيزة',
            governorate: 'الجيزة',
            lat: 30,
            lng: 31,
            osmElementType: 'way',
          ),
          _station(
            id: 'osm-node-1',
            name: 'محطة الجيزة',
            governorate: 'الجيزة',
            lat: 30,
            lng: 31.0005,
            osmElementType: 'node',
          ),
        ],
        const {'osm-way-2', 'osm-node-1'},
      );

      expect(plan.autoMerges, hasLength(1));
      expect(plan.autoMerges.single.canonical.id, 'osm-node-1');
      expect(plan.autoMerges.single.alias.id, 'osm-way-2');
      expect(plan.reviewPairs, isEmpty);
    },
  );

  test('uses declared coordinate accuracy before OSM geometry type', () {
    final plan = buildStationAutoMergePlan(
      [
        _station(
          id: 'osm-node',
          name: 'محطة بنها',
          governorate: 'القليوبية',
          lat: 30,
          lng: 31,
          osmElementType: 'node',
          coordinateAccuracyMeters: 20,
        ),
        _station(
          id: 'osm-way',
          name: 'محطة بنها',
          governorate: 'القليوبية',
          lat: 30,
          lng: 31.0001,
          osmElementType: 'way',
          coordinateAccuracyMeters: 5,
        ),
      ],
      const {'osm-node', 'osm-way'},
    );

    expect(plan.autoMerges.single.canonical.id, 'osm-way');
  });

  test('keeps 100-500m pairs and non-seed pairs for manual review', () {
    final stations = [
      _station(
        id: 'osm-first',
        name: 'محطة أسيوط',
        governorate: 'أسيوط',
        lat: 27,
        lng: 31,
        osmElementType: 'node',
      ),
      _station(
        id: 'osm-second',
        name: 'محطة أسيوط',
        governorate: 'أسيوط',
        lat: 27,
        lng: 31.002,
        osmElementType: 'node',
      ),
      _station(
        id: 'manual-nearby',
        name: 'محطة أسيوط',
        governorate: 'أسيوط',
        lat: 27,
        lng: 31.0002,
      ),
    ];

    final plan = buildStationAutoMergePlan(stations, const {
      'osm-first',
      'osm-second',
    });

    expect(plan.autoMerges, isEmpty);
    expect(plan.reviewPairs, hasLength(3));
  });

  test('does not auto-merge seed records unless their names match exactly', () {
    final plan = buildStationAutoMergePlan(
      [
        _station(
          id: 'osm-first',
          name: 'محطة القاهرة',
          governorate: 'القاهرة',
          lat: 30,
          lng: 31,
          osmElementType: 'node',
        ),
        _station(
          id: 'osm-second',
          name: 'محطة  القاهرة',
          governorate: 'القاهرة',
          lat: 30,
          lng: 31.0001,
          osmElementType: 'node',
        ),
      ],
      const {'osm-first', 'osm-second'},
    );

    expect(plan.autoMerges, isEmpty);
    expect(plan.reviewPairs, hasLength(1));
  });

  test('does not chain a merge across a cluster wider than 100m', () {
    final plan = buildStationAutoMergePlan(
      [
        _station(
          id: 'osm-a',
          name: 'محطة أسيوط',
          governorate: 'أسيوط',
          lat: 27,
          lng: 31,
          osmElementType: 'node',
        ),
        _station(
          id: 'osm-b',
          name: 'محطة أسيوط',
          governorate: 'أسيوط',
          lat: 27,
          lng: 31.0008,
          osmElementType: 'node',
        ),
        _station(
          id: 'osm-c',
          name: 'محطة أسيوط',
          governorate: 'أسيوط',
          lat: 27,
          lng: 31.0016,
          osmElementType: 'node',
        ),
      ],
      const {'osm-a', 'osm-b', 'osm-c'},
    );

    expect(plan.autoMerges, hasLength(1));
    expect(plan.autoMerges.single.alias.id, 'osm-b');
    expect(plan.reviewPairs, hasLength(2));
  });

  test('excludes already hidden aliases from duplicate candidates', () {
    final pairs = findStationDuplicatePairs([
      _station(
        id: 'osm-canonical',
        name: 'محطة المنيا',
        governorate: 'المنيا',
        lat: 28,
        lng: 30,
      ),
      _station(
        id: 'osm-hidden-alias',
        name: 'محطة المنيا',
        governorate: 'المنيا',
        lat: 28,
        lng: 30.0001,
        isHidden: true,
      ),
    ]);

    expect(pairs, isEmpty);
  });
}

StationDuplicateCandidate _station({
  required String id,
  required String? name,
  String? englishName,
  required String? governorate,
  required double? lat,
  required double? lng,
  String? source = 'osm',
  String? osmElementType,
  double? coordinateAccuracyMeters,
  bool isHidden = false,
}) => StationDuplicateCandidate(
  id: id,
  name: name,
  englishName: englishName,
  governorate: governorate,
  lat: lat,
  lng: lng,
  source: source,
  osmElementType: osmElementType,
  coordinateAccuracyMeters: coordinateAccuracyMeters,
  isHidden: isHidden,
);
