import 'dart:convert';

import 'package:app/admin/admin_form_validation.dart';
import 'package:app/admin/admin_transit_catalog.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'loads the requested dashboard totals and pending coordinates',
    () async {
      final json = jsonDecode(
        await rootBundle.loadString('assets/data/egypt_transit_master.json'),
      ) as Map<String, dynamic>;
      final catalog = AdminTransitCatalog.fromJson(json);

      expect(catalog.metrics.stationCount, 973);
      expect(catalog.metrics.stationCount, (json['stations'] as List).length);
      expect(json['admin_dashboard_metrics']['total_stations'], 973);
      expect(catalog.metrics.trainPairCount, 625);
      expect(catalog.metrics.verifiedFareCount, 6);
      expect(catalog.metrics.verifiedCoordinateCount, 58);
      expect(catalog.metrics.coordinateTarget, 221);
      expect(catalog.metrics.todoManualCount, 125);
      expect(catalog.missingCoordinates, hasLength(125));
      final csv = await rootBundle.loadString('assets/data/missing_coords.csv');
      final csvLines = const LineSplitter().convert(csv.trim());
      expect(csvLines, hasLength(126));
      expect(
        csvLines.first.replaceFirst('\uFEFF', ''),
        'station_name,city,line_or_route,google_maps_link',
      );
      expect(
        catalog.stations.every(
          (station) => adminTransportModes.contains(station.mode),
        ),
        isTrue,
      );
      expect(catalog.missingCoordinates, isNotEmpty);
      expect(
        catalog.missingCoordinates.every(
          (station) =>
              station.lat == null && adminTransportModes.contains(station.mode),
        ),
        isTrue,
      );
    },
  );

  test('loads the merged train and metro trip sections', () async {
    final json = jsonDecode(
      await rootBundle.loadString('assets/data/egypt_transit_master.json'),
    ) as Map<String, dynamic>;
    final dataset = TransitDataset.fromJson(json);
    final train = json['train'] as Map<String, dynamic>;
    final metro = json['metro'] as Map<String, dynamic>;
    final trainSources = train['source_counts'] as Map<String, dynamic>;
    final missingRoute =
        (train['routes_without_data'] as List).single as Map<String, dynamic>;

    expect(dataset.stations.length, json['meta']['counts']['stations']);
    expect(train['total_trips'], 912);
    expect(train['trips'], hasLength(912));
    expect(trainSources['cairo-routes-obs (1).json'], 501);
    expect(trainSources['chat.txt_unique_target_trips'], 411);
    expect(missingRoute['from'], 'القاهرة');
    expect(missingRoute['to'], 'الإسماعيلية');
    expect(missingRoute['trip_count'], 0);
    expect(missingRoute['status'], 'needs_review');
    expect(missingRoute['note'], 'لا توجد بيانات في chat.txt، متألفش');
    expect(metro['total_trips'], 39);
    expect(metro['trips'], hasLength(39));
    expect(metro['needs_review_trips'], 39);
  });

  test('keeps network coordinates and fare certainty explicit', () async {
    final json = jsonDecode(
      await rootBundle.loadString('assets/data/egypt_transit_master.json'),
    ) as Map<String, dynamic>;
    final modes = json['other_modes'] as Map<String, dynamic>;
    final monorail =
        (modes['monorail'] as Map<String, dynamic>)['stations'] as List;
    final brt = (modes['brt'] as Map<String, dynamic>)['stations'] as List;
    final lrt = (modes['lrt'] as Map<String, dynamic>)['stations'] as List;

    expect(monorail, hasLength(22));
    expect(
      monorail.every(
        (station) =>
            station['verified'] == true &&
            station['lat'] is num &&
            station['lng'] is num &&
            (station['source_ref'] as String).contains(
              'openstreetmap.org/node/',
            ),
      ),
      isTrue,
    );
    expect(brt, hasLength(30));
    expect(brt.where((station) => station['verified'] == true), hasLength(21));
    expect(
      brt.where((station) => station['coordinate_status'] == 'needs_review'),
      hasLength(9),
    );
    expect(
      brt
          .where((station) => station['coordinate_status'] == 'needs_review')
          .every((station) => station['lat'] == null && station['lng'] == null),
      isTrue,
    );
    expect(lrt, hasLength(12));
    expect(lrt.where((station) => station['verified'] == true), hasLength(7));
    expect(
      lrt
          .where((station) => station['coordinate_status'] == 'needs_review')
          .every(
            (station) =>
                station['lat'] == null &&
                station['lng'] == null &&
                station['verified'] == false,
          ),
      isTrue,
    );

    final stations = json['stations'] as List;
    for (final governorate in ['القاهرة', 'المنيا', 'دمياط']) {
      expect(
        stations.where((station) => station['governorate'] == governorate),
        isNotEmpty,
        reason: '$governorate must have station records',
      );
    }

    final fares =
        (json['enr_fare_matrix'] as Map<String, dynamic>)['pairs'] as List;
    final verifiedPairs = fares
        .where(
          (pair) =>
              pair['from_station_id'] == 'enr-cairo-aswan-001' &&
              pair['price_first'] != null,
        )
        .toList();
    expect(verifiedPairs, hasLength(6));
    expect(
      verifiedPairs.map((pair) => pair['price_first']).toSet(),
      containsAll([480, 410, 330, 290, 230, 150]),
    );
  });

  test('validates station names and Egyptian coordinate bounds', () {
    expect(
      validateAdminStation(
        nameAr: '',
        nameEn: '',
        mode: 'train',
        city: 'Cairo',
        lat: '21',
        lng: '37',
        source: 'OpenStreetMap',
      ),
      containsAll([
        'اسم المحطة مطلوب',
        'Lat must be in Egypt 22-32',
        'Lng must be in Egypt 24-36',
      ]),
    );
    expect(
      validateAdminStation(
        nameAr: 'المنيا',
        nameEn: 'Minya',
        mode: 'train',
        city: 'Minya',
        lat: '28.1',
        lng: '30.7',
        source: 'OpenStreetMap',
      ),
      isEmpty,
    );
  });

  test('rejects same-station and invalid fare prices', () {
    expect(
      validateAdminFare(
        fromId: 'station-1',
        toId: 'station-1',
        priceText: '10',
      ),
      isNotNull,
    );
    expect(
      validateAdminFare(fromId: 'station-1', toId: 'station-2', priceText: '0'),
      isNotNull,
    );
    expect(
      validateAdminFare(
        fromId: 'station-1',
        toId: 'station-2',
        priceText: '1001',
      ),
      isNotNull,
    );
    expect(
      validateAdminFare(
        fromId: 'station-1',
        toId: 'station-2',
        priceText: '1000',
      ),
      isNull,
    );
  });
}
