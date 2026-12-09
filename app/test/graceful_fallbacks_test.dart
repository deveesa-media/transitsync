import 'package:app/core/models/network.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/models/trip.dart';
import 'package:app/core/providers/journey_planner_provider.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/providers/nearby_stations_provider.dart';
import 'package:app/core/services/journey_planner.dart';
import 'package:app/core/services/location_service.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/nearby_stations_screen.dart';
import 'package:app/passenger/screens/results_screen.dart';
import 'package:app/passenger/widgets/station_picker_sheet.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
  });

  testWidgets('GPS failure offers friendly recovery and manual station pick', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          locationServiceProvider.overrideWithValue(
            _UnavailableLocationService(),
          ),
          stationsProvider.overrideWith((ref) async => const <Station>[]),
          passengerFinalStationsProvider.overrideWith(
            (ref) => Stream.value(const <Station>[]),
          ),
        ],
        child: const _LocalizedApp(home: NearbyStationsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(NearbyStationsScreen)),
    );
    final semantics = tester.ensureSemantics();
    expect(find.text(l10n.locationServicesDisabled), findsOneWidget);
    expect(find.text(l10n.chooseManually), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.nearestStationsTitle), findsWidgets);
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Firestore lookup failure shows FINAL offline fallback badge', (
    tester,
  ) async {
    const routeId = 'cairo-giza-error-test';
    final firestore = FakeFirebaseFirestore(
      securityRules: '''
service cloud.firestore {
  match /databases/{database}/documents/{document=**} {
    allow read, write: if false;
  }
}''',
    );
    final planner = _journeyPlanner(withRoute: true, routeId: routeId);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          journeyPlannerProvider.overrideWith((ref) async => planner),
          effectiveJourneyRoutePriceProvider.overrideWith(
            (ref, query) => planner.getEffectivePrice(
              query.routeId,
              query.finalPrice,
              firestore: firestore,
              isOnline: true,
            ),
          ),
        ],
        child: const _LocalizedApp(
          home: ResultsScreen(
            query: TripQuery(fromId: 'cairo', toId: 'giza'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(ResultsScreen)),
    );
    expect(find.text(l10n.journeyOfflinePrice), findsOneWidget);
    expect(find.textContaining('10 EGP'), findsOneWidget);
    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel(l10n.resultsTitle), findsWidgets);
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty journey search displays a no-route state', (tester) async {
    final planner = _journeyPlanner(withRoute: false);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          journeyPlannerProvider.overrideWith((ref) async => planner),
        ],
        child: const _LocalizedApp(
          home: ResultsScreen(
            query: TripQuery(fromId: 'cairo', toId: 'giza'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(ResultsScreen)),
    );
    expect(find.text(l10n.journeyNoRoute), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('station picker exposes its localized semantics label', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          passengerFinalStationsProvider.overrideWith(
            (ref) => Stream.value(const <Station>[]),
          ),
        ],
        child: const _LocalizedApp(home: Scaffold(body: StationPickerSheet())),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(StationPickerSheet)),
    );
    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel(l10n.chooseStation), findsWidgets);
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });
}

class _LocalizedApp extends StatelessWidget {
  const _LocalizedApp({required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context) => MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}

class _UnavailableLocationService extends LocationService {
  @override
  Future<LatLng> currentLocation() async {
    throw const LocationAccessException(LocationIssue.serviceDisabled);
  }
}

JourneyPlanner _journeyPlanner({
  required bool withRoute,
  String routeId = 'cairo-giza-route',
}) => JourneyPlanner.fromMaster(
  {
    'journey_routes': [
      if (withRoute)
        {
          'id': routeId,
          'from_station_id': 'cairo',
          'to_station_id': 'giza',
          'mode': 'train',
          'line': 'Train 1',
          'price_egp': 10,
          'duration_minutes': 30,
          'first_trip': '06:00',
          'last_trip': '23:00',
          'frequency_minutes': 60,
          'verification_status': 'verified',
          'source_ref': 'FINAL test fixture',
        },
    ],
  },
  datasetOverride: TransitDataset(
    stations: [
      const TransitStation(
        id: 'cairo',
        nameAr: 'القاهرة',
        nameEn: 'Cairo',
        city: 'Cairo',
        country: 'EG',
        lat: null,
        lng: null,
        types: [TransportType.train],
        source: DataSource.unknown,
      ),
      const TransitStation(
        id: 'giza',
        nameAr: 'الجيزة',
        nameEn: 'Giza',
        city: 'Giza',
        country: 'EG',
        lat: null,
        lng: null,
        types: [TransportType.train],
        source: DataSource.unknown,
      ),
    ],
    lines: const [],
    routes: const [],
  ),
);
