import 'package:app/core/services/carbon_impact_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('records completed trips once and totals persisted estimates', () async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      'transitsync.carbon_impact.v1',
      '[{"tripId":"legacy","netSavingsKgCo2e":1.25,"recordedAt":"2026-11-29T00:00:00Z"}]',
    );
    final service = CarbonImpactService(preferences);

    expect(service.load(), isEmpty);
    expect(
      await service.recordOnce(tripId: 'trip-1', netSavingsKgCo2e: 1.25),
      isTrue,
    );
    expect(
      await service.recordOnce(tripId: 'trip-1', netSavingsKgCo2e: 1.25),
      isFalse,
    );
    expect(
      await service.recordOnce(tripId: 'trip-2', netSavingsKgCo2e: -0.5),
      isTrue,
    );

    final reopened = CarbonImpactService(await SharedPreferences.getInstance());
    expect(reopened.load(), hasLength(2));
    expect(reopened.totalKgCo2e(), closeTo(0.75, 0.0001));
  });

  test(
    'rejects invalid entries instead of storing success-shaped data',
    () async {
      final service = CarbonImpactService(
        await SharedPreferences.getInstance(),
      );

      await expectLater(
        service.recordOnce(tripId: '', netSavingsKgCo2e: 1),
        throwsArgumentError,
      );
      await expectLater(
        service.recordOnce(tripId: 'trip', netSavingsKgCo2e: double.nan),
        throwsArgumentError,
      );
    },
  );
}
