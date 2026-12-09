import 'package:app/core/models/transit_data.dart';
import 'package:app/core/models/transport_mode_settings.dart';
import 'package:app/core/providers/connectivity_provider.dart';
import 'package:app/core/providers/nearby_stations_provider.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/providers/transport_mode_settings_provider.dart';
import 'package:app/core/services/api_service.dart';
import 'package:app/core/services/station_rating_service.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/home_screen.dart';
import 'package:app/passenger/screens/map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TransitDataset dataset;

  setUpAll(() async {
    final body = await rootBundle.loadString(ApiConfig.assetPath);
    dataset = parseTransitDataset(body);
  });

  test('passenger fare summary reads verified prices from FINAL', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final settings = await container.read(
      passengerTransportModeSettingsProvider.future,
    );

    expect(settings, hasLength(1));
    expect(settings.single.transportType, TransportType.train);
    expect(settings.single.priceEgp, 15);
  });

  testWidgets('Home reports all 415 stations and renders FINAL train lines', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          transitDatasetProvider.overrideWith((ref) async => dataset),
          localTransitDatasetProvider.overrideWith((ref) async => dataset),
          homeNearestStationsProvider.overrideWith(
            (ref) async => [dataset.stations.first],
          ),
          passengerTransportModeSettingsProvider.overrideWith(
            (ref) async => [
              TransportModeSettings(
                transportType: TransportType.train,
                priceEgp: 15,
                lastUpdated: DateTime(2026, 12, 7),
              ),
            ],
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Train 911'), findsOneWidget);
    expect(find.text('415 stations'), findsOneWidget);
    expect(find.text('No transit lines are available.'), findsNothing);
    expect(find.text('Unnamed station'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Home opens with zero stations and unavailable prices on data failure',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            apiServiceProvider.overrideWithValue(
              ApiService(finalSource: _FailingFinalDataSource()),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('home-nearest-empty-action')),
        findsOneWidget,
      );
      expect(find.text('Price not available'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Map reports all 415 stations from FINAL', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectivityProvider.overrideWith((ref) => Stream.value(false)),
          mapTransitDatasetProvider.overrideWith((ref) async => dataset),
          mapReferenceDatasetProvider.overrideWith((ref) async => dataset),
          stationRatingsProvider.overrideWith(
            (ref) async => <String, StationRatingSummary>{},
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MapScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('415 stations'), findsOneWidget);
    expect(find.textContaining('OpenStreetMap'), findsNothing);
    expect(find.text('Unnamed station'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

class _FailingFinalDataSource implements FinalTransitDataSource {
  @override
  Future<FinalTransitDataset> load() async {
    throw const ApiException('Test FINAL asset failure.');
  }
}
