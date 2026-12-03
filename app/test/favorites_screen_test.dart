import 'package:app/core/models/backend_trip.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/models/trip.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/providers/local_transit_provider.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/favorites_screen.dart';
import 'package:app/passenger/screens/results_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const query = TripQuery(fromId: 'M1-Shohadaa', toId: 'ENR-SIDI-GABER');
  const trip = BackendTrip(
    fromCode: 'M1-Shohadaa',
    fromNameAr: 'الشهداء',
    toCode: 'ENR-SIDI-GABER',
    toNameAr: 'سيدي جابر',
    line: 'M1',
    durationMin: 45,
    transfers: 1,
    departureTime: '08:30',
  );

  testWidgets('favorites toggle, persist, display, and can be removed', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    var container = ProviderContainer(
      overrides: [
        backendTripsProvider(query).overrideWith((ref) async => const [trip]),
        stationsProvider.overrideWith((ref) async => const <Station>[]),
        localTransitDatasetProvider.overrideWith(
          (ref) async => TransitDataset(stations: [], lines: [], routes: []),
        ),
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(query: query),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('أضف للمفضلة'));
    await tester.pumpAndSettle();
    expect(
      container.read(favoritesProvider).trips.single.favoriteId,
      trip.favoriteId,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        stationsProvider.overrideWith((ref) async => const <Station>[]),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const FavoritesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('البداية: الشهداء · الوجهة: سيدي جابر'), findsOneWidget);
    expect(find.text('45 د'), findsOneWidget);
    expect(
      find.text('هذه المواعيد من جداول تاريخية وقد تختلف عن جدول اليوم.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('إزالة من المفضلة'));
    await tester.pumpAndSettle();
    expect(find.text('لا توجد محطات أو خطوط مفضلة بعد'), findsOneWidget);
    expect(find.text('استكشف المحطات'), findsOneWidget);
    expect(container.read(favoritesProvider).trips, isEmpty);
  });
}
