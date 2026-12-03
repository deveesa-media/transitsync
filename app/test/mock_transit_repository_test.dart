import 'dart:convert';
import 'dart:io';

import 'package:app/core/data/mock_transit_repository.dart';
import 'package:app/core/models/enums.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/models/trip.dart';
import 'package:flutter_test/flutter_test.dart';

final _arabicLetters = RegExp(r'[\u0600-\u06ff]');
final _latinLetters = RegExp(r'[A-Za-z]');

void main() {
  final repo = MockTransitRepository(latency: Duration.zero);

  test('searchTrips returns options for two different stations', () async {
    final trips = await repo.searchTrips(
      const TripQuery(
        fromId: 'maadi',
        toId: 'sadat',
        departMinuteOfDay: 8 * 60,
      ),
    );
    expect(trips, isNotEmpty);
    expect(trips.first.totalMinutes, greaterThan(0));
  });

  test('searchTrips returns nothing when from == to', () async {
    final trips = await repo.searchTrips(
      const TripQuery(fromId: 'maadi', toId: 'maadi', departMinuteOfDay: 480),
    );
    expect(trips, isEmpty);
  });

  test('getTrip rebuilds the same trip from its id', () async {
    final trips = await repo.searchTrips(
      const TripQuery(fromId: 'helwan', toId: 'giza', departMinuteOfDay: 600),
    );
    final again = await repo.getTrip(trips.first.id);
    expect(again?.id, trips.first.id);
  });

  test('getTrip returns null for a broken id', () async {
    expect(await repo.getTrip('nonsense'), isNull);
  });

  test('LocalizedText falls back to English', () {
    const name = LocalizedText({'en': 'Maadi', 'ar': 'المعادي'});
    expect(name.of('ar'), 'المعادي');
    expect(name.of('fr'), 'Maadi');
  });

  test('LocalizedText keeps station names in the requested script', () {
    const arabicOnly = LocalizedText({'ar': 'القاهرة'});
    const arabicTermOnly = LocalizedText({'ar': 'موقف حافلات'});
    const englishOnly = LocalizedText({'en': 'Sudan'});

    expect(arabicOnly.of('en'), 'Cairo');
    expect(arabicTermOnly.of('en'), 'Bus Stop');
    expect(englishOnly.of('ar'), 'السودان');
  });

  test('all transit stations render names in the selected script', () {
    final json =
        jsonDecode(File('assets/data/transit_data.json').readAsStringSync())
            as Map<String, dynamic>;
    final dataset = TransitDataset.fromJson(json);

    for (final station in dataset.stations) {
      expect(
        _arabicLetters.hasMatch(station.name('en')),
        isFalse,
        reason: '${station.id} should display a Latin name in English',
      );
      expect(
        _latinLetters.hasMatch(station.name('ar')),
        isFalse,
        reason: '${station.id} should display an Arabic name in Arabic',
      );
    }
  });

  test('performance metrics report a positive improvement', () async {
    final metrics = await repo.getPerformance();
    for (final metric in metrics) {
      expect(metric.improvementPercent, greaterThan(0));
    }
  });

  group('governorates', () {
    test('all 27 governorates exist, with names in four languages', () async {
      final governorates = await repo.getGovernorates();
      expect(governorates, hasLength(27));
      for (final g in governorates) {
        for (final lang in ['en', 'ar', 'fr', 'es']) {
          expect(g.name.values[lang], isNotEmpty, reason: '${g.id} / $lang');
        }
      }
    });

    test('every governorate has at least two places', () async {
      final governorates = await repo.getGovernorates();
      final stations = await repo.getStations();
      for (final g in governorates) {
        final count = stations.where((s) => s.governorateId == g.id).length;
        expect(count, greaterThanOrEqualTo(2), reason: g.id);
      }
    });

    test('station ids are unique and never contain "~"', () async {
      final stations = await repo.getStations();
      final ids = stations.map((s) => s.id).toList();
      expect(ids.toSet().length, ids.length);
      expect(ids.any((id) => id.contains('~')), isFalse);
    });

    test('Alexandria to Aswan offers a train', () async {
      final trips = await repo.searchTrips(
        const TripQuery(
          fromId: 'alex-misr',
          toId: 'aswan-main',
          departMinuteOfDay: 480,
        ),
      );
      expect(
        trips.any((t) => t.legs.any((l) => l.mode == TransitMode.train)),
        isTrue,
      );
    });

    test('Red Sea to Cairo has no train in the simulation', () async {
      final trips = await repo.searchTrips(
        const TripQuery(
          fromId: 'red-sea-main',
          toId: 'sadat',
          departMinuteOfDay: 480,
        ),
      );
      expect(trips, isNotEmpty);
      expect(
        trips.any((t) => t.legs.any((l) => l.mode == TransitMode.train)),
        isFalse,
      );
    });

    test('same inputs always give the same trips', () async {
      const query = TripQuery(
        fromId: 'tanta-main',
        toId: 'luxor-center',
        departMinuteOfDay: 600,
      );
      final a = await repo.searchTrips(query);
      final b = await repo.searchTrips(query);
      expect(a.map((t) => t.id), b.map((t) => t.id));
      expect(a.map((t) => t.totalMinutes), b.map((t) => t.totalMinutes));
    });
  });

  group('metro', () {
    test('84 metro stations, every one belongs to a governorate', () async {
      final stations = await repo.getStations();
      final metro = stations.where((s) => s.metroLines.isNotEmpty).toList();
      expect(metro, hasLength(84));
      final governorates = (await repo.getGovernorates())
          .map((g) => g.id)
          .toSet();
      for (final station in metro) {
        expect(
          governorates,
          contains(station.governorateId),
          reason: station.id,
        );
      }
    });

    test('interchange stations serve two lines', () async {
      final stations = await repo.getStations();
      List<String> linesOf(String id) =>
          stations.firstWhere((s) => s.id == id).metroLines;
      expect(linesOf('sadat'), containsAll(['M1', 'M2']));
      expect(linesOf('ramses'), containsAll(['M1', 'M2']));
      expect(linesOf('nasser'), containsAll(['M1', 'M3']));
      expect(linesOf('attaba'), containsAll(['M2', 'M3']));
      expect(linesOf('cairo-university'), containsAll(['M2', 'M3']));
    });

    test('Maadi to Sadat is one ride on Line 1, no transfer', () async {
      final trips = await repo.searchTrips(
        const TripQuery(fromId: 'maadi', toId: 'sadat', departMinuteOfDay: 600),
      );
      final metro = trips.first;
      expect(metro.legs, hasLength(1));
      expect(metro.legs.single.lineCode, 'M1');
      expect(metro.transfers, 0);
    });

    test('Helwan to Giza changes from Line 1 to Line 2', () async {
      final trips = await repo.searchTrips(
        const TripQuery(fromId: 'helwan', toId: 'giza', departMinuteOfDay: 600),
      );
      final metro = trips.first;
      expect(metro.legs.map((l) => l.lineCode), ['M1', 'M2']);
      expect(metro.transfers, 1);
      expect(
        metro.totalMinutes,
        metro.waitMinutes +
            metro.legs.fold<int>(0, (sum, l) => sum + l.minutes),
      );
    });

    test('Rod El-Farag Corridor to Kit Kat stays on Line 3', () async {
      final trips = await repo.searchTrips(
        const TripQuery(
          fromId: 'rod-el-farag-corridor',
          toId: 'kit-kat',
          departMinuteOfDay: 600,
        ),
      );
      expect(trips.first.legs.single.lineCode, 'M3');
    });

    test('every metro station can reach every other metro station', () async {
      final stations = await repo.getStations();
      final ids = stations
          .where((s) => s.metroLines.isNotEmpty)
          .map((s) => s.id)
          .toList();
      final first = ids.first;
      for (final id in ids.skip(1)) {
        final trips = await repo.searchTrips(
          TripQuery(fromId: first, toId: id, departMinuteOfDay: 600),
        );
        expect(trips.first.legs.first.mode, TransitMode.metro, reason: id);
      }
    });
  });
}
