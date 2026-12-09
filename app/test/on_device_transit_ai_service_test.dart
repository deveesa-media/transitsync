import 'package:app/core/services/journey_planner.dart';
import 'package:app/core/services/on_device_transit_ai_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
  });

  test('learns the most frequently selected Pareto category locally', () async {
    final service = OnDeviceTransitAiService(preferences);

    await service.recordRouteChoice(JourneyParetoCategory.cheapest);
    await service.recordRouteChoice(JourneyParetoCategory.fastest);
    await service.recordRouteChoice(JourneyParetoCategory.cheapest);

    expect(
      OnDeviceTransitAiService(preferences).preferredCategory,
      JourneyParetoCategory.cheapest,
    );
  });

  test('averages saved route durations and adjusts by time of day', () async {
    final service = OnDeviceTransitAiService(preferences);
    final firstStart = DateTime(2026, 1, 1, 12);

    await service.recordStartedJourney(
      fromId: 'minya',
      toId: 'assiut',
      regionId: null,
      plannedMinutes: 40,
      category: JourneyParetoCategory.fastest,
      startedAt: firstStart,
    );
    await service.recordStartedJourney(
      fromId: 'minya',
      toId: 'assiut',
      regionId: null,
      plannedMinutes: 50,
      category: JourneyParetoCategory.cheapest,
      startedAt: firstStart.add(const Duration(days: 1)),
    );

    expect(
      service.predictDurationMinutes(
        fromId: 'minya',
        toId: 'assiut',
        regionId: null,
        minuteOfDay: 12 * 60,
      ),
      45,
    );
    expect(
      service.predictDurationMinutes(
        fromId: 'minya',
        toId: 'assiut',
        regionId: null,
        minuteOfDay: 7 * 60,
      ),
      52,
    );
    expect(
      service.predictDurationMinutes(
        fromId: 'minya',
        toId: 'assiut',
        regionId: null,
        minuteOfDay: 23 * 60,
      ),
      41,
    );
    expect(
      service.predictDurationMinutes(
        fromId: 'cairo',
        toId: 'giza',
        regionId: null,
        minuteOfDay: 12 * 60,
      ),
      isNull,
    );
  });

  test('keeps history isolated by region and route direction', () async {
    final service = OnDeviceTransitAiService(preferences);
    await service.recordStartedJourney(
      fromId: 'from',
      toId: 'to',
      regionId: 'alexandria',
      plannedMinutes: 35,
      category: JourneyParetoCategory.balanced,
    );

    expect(
      service.predictDurationMinutes(
        fromId: 'from',
        toId: 'to',
        regionId: null,
        minuteOfDay: 12 * 60,
      ),
      isNull,
    );
    expect(
      service.predictDurationMinutes(
        fromId: 'to',
        toId: 'from',
        regionId: 'alexandria',
        minuteOfDay: 12 * 60,
      ),
      isNull,
    );
  });
}
