import 'package:app/core/models/enums.dart';
import 'package:app/core/models/local_transit_data.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/preferred_place.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/models/trip.dart';
import 'package:app/core/services/local_transit_services.dart';
import 'package:app/core/services/saved_route_codec.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

PreferredPlace _place(String id) => PreferredPlace(
  stationId: id,
  governorateId: 'cairo',
  names: {'en': id, 'ar': id},
  latitude: 30,
  longitude: 31,
  source: DataSource.openData,
);

Trip _trip(String id) => Trip(
  id: id,
  departureMinuteOfDay: 480,
  totalMinutes: 25,
  waitMinutes: 5,
  transfers: 1,
  crowd: CrowdLevel.medium,
  crowdSource: CrowdSource.predicted,
  isLive: false,
  legs: [
    const TripLeg(
      mode: TransitMode.metro,
      lineCode: 'M1',
      from: LocalizedText({'en': 'Start'}),
      to: LocalizedText({'en': 'End'}),
      minutes: 25,
    ),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('saved places persist and reorder', () async {
    final service = PlacesService(await SharedPreferences.getInstance());
    await service.upsert(
      SavedPlace(id: 'a', name: 'Home', place: _place('a'), position: 0),
    );
    await service.upsert(
      SavedPlace(id: 'b', name: 'Work', place: _place('b'), position: 1),
    );
    await service.reorder(0, 1);

    expect(service.load().map((place) => place.id), ['b', 'a']);
    await service.remove('a');
    expect(service.load().map((place) => place.id), ['b']);
  });

  test('saved routes round-trip a full trip snapshot', () async {
    final service = SavedRoutesService(await SharedPreferences.getInstance());
    final savedAt = DateTime.utc(2025, 1, 1);
    final route = SavedRoute(
      id: 'a|b|trip',
      fromId: 'a',
      toId: 'b',
      fromName: 'Start',
      toName: 'End',
      trip: _trip('trip'),
      source: 'simulation',
      savedAt: savedAt,
    );

    await service.save(route);
    final loaded = service.load().single;

    expect(loaded.trip.toJson(), route.trip.toJson());
    expect(loaded.savedAt, savedAt);
    expect(loaded.source, 'simulation');
  });

  test('shared route codes preserve the complete saved trip snapshot', () {
    final route = SavedRoute(
      id: 'a|b|trip',
      fromId: 'a',
      toId: 'b',
      fromName: 'Start',
      toName: 'End',
      trip: _trip('trip'),
      source: 'simulation',
      savedAt: DateTime.utc(2025, 1, 1),
    );
    final codec = SavedRouteCodec();

    final imported = codec.decode(codec.encode(route));

    expect(imported.toJson(), route.toJson());
    expect(() => codec.decode('not-a-route-code'), throwsFormatException);
  });

  test('favorites toggle stations and lines independently', () async {
    final service = FavoritesService(await SharedPreferences.getInstance());

    expect(await service.toggleStation('s1'), {'s1'});
    expect(await service.toggleLine('l1'), {'l1'});
    expect(await service.toggleStation('s1'), isEmpty);
    expect(service.loadLines(), {'l1'});
  });

  test(
    'recent trips deduplicate endpoints and keep only the latest twenty',
    () async {
      final service = RecentTripsService(await SharedPreferences.getInstance());
      final firstTime = DateTime.utc(2025, 1, 1);
      await service.add(
        RecentTrip(
          fromId: 'from',
          toId: 'to',
          fromName: 'Old name',
          toName: 'Destination',
          usedAt: firstTime,
        ),
      );
      await service.add(
        RecentTrip(
          fromId: 'from',
          toId: 'to',
          fromName: 'Updated name',
          toName: 'Destination',
          usedAt: firstTime.add(const Duration(minutes: 1)),
        ),
      );
      for (var index = 0; index < 21; index++) {
        await service.add(
          RecentTrip(
            fromId: 'from-$index',
            toId: 'to-$index',
            fromName: 'Start',
            toName: 'End',
            usedAt: firstTime.add(Duration(minutes: index + 2)),
          ),
        );
      }

      final trips = service.load();
      expect(trips, hasLength(RecentTripsService.maxTrips));
      expect(trips.where((trip) => trip.fromId == 'from'), isEmpty);
      expect(trips.first.fromId, 'from-20');
    },
  );
}
