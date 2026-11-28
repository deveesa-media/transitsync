import 'package:app/models/saved_place.dart';
import 'package:app/services/saved_places_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

SavedPlace customPlace({
  String id = 'place_1',
  String name = 'الجيم',
  double lat = 30.0444,
  double lng = 31.2357,
}) => SavedPlace(
  id: id,
  name: name,
  address: 'القاهرة',
  lat: lat,
  lng: lng,
  type: PlaceType.custom,
  createdAt: DateTime.now(),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('seeds Home and Work and adds a custom place', () async {
    final prefs = await SharedPreferences.getInstance();
    final service = SavedPlacesService(preferences: prefs);

    final initial = await service.getAll();
    expect(initial.map((place) => place.type), [
      PlaceType.home,
      PlaceType.work,
    ]);

    await service.add(customPlace());
    expect(await service.getCustom(), hasLength(1));
  });

  test('updates and deletes a custom place', () async {
    final prefs = await SharedPreferences.getInstance();
    final service = SavedPlacesService(preferences: prefs);
    await service.add(customPlace());

    await service.update(customPlace(name: 'الدرس'));
    expect((await service.getCustom()).single.name, 'الدرس');

    await service.delete('place_1');
    expect(await service.getCustom(), isEmpty);
  });

  test('enforces the 10 custom place maximum', () async {
    final prefs = await SharedPreferences.getInstance();
    final service = SavedPlacesService(preferences: prefs);
    for (var i = 0; i < 10; i++) {
      await service.add(customPlace(id: 'place_$i', name: 'مكان$i'));
    }

    expect(
      () => service.add(customPlace(id: 'place_11', name: 'مكان11')),
      throwsA(isA<SavedPlaceException>()),
    );
  });

  test('validates name and Egypt bounds', () async {
    final prefs = await SharedPreferences.getInstance();
    final service = SavedPlacesService(preferences: prefs);

    expect(
      () => service.add(customPlace(name: '')),
      throwsA(isA<SavedPlaceException>()),
    );
    expect(
      () => service.add(customPlace(name: 'مكان', lat: 20)),
      throwsA(isA<SavedPlaceException>()),
    );
  });
}
