import 'package:app/core/models/gtfs_metro_station.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/providers/connectivity_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/app_map.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('renders all bundled GTFS metro stations and pin details', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectivityProvider.overrideWith((ref) => Stream.value(false)),
          homeNearestStationsProvider.overrideWith((ref) async => []),
          localTransitDatasetProvider.overrideWith(
            (ref) async => TransitDataset(stations: [], lines: [], routes: []),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MapScreen(gtfsMetroOnly: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final map = tester.widget<AppMap>(find.byType(AppMap));
    expect(map.stations, hasLength(53));
    expect(map.clusterStations, isFalse);
    expect(map.stations.every((station) => station.mode == 'metro'), isTrue);
    expect(find.text('الخريطة تحتاج إلى اتصال بالإنترنت.'), findsOneWidget);

    final shohadaa = map.stations.singleWhere(
      (station) => station.id == 'M1-Shohadaa',
    );
    map.onTap!(shohadaa.latitude, shohadaa.longitude);
    await tester.pumpAndSettle();

    expect(find.text('الشهداء'), findsOneWidget);
    expect(find.text('الخط: M1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the internet message if GTFS map data fails', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectivityProvider.overrideWith((ref) => Stream.value(true)),
          homeNearestStationsProvider.overrideWith((ref) async => []),
          localTransitDatasetProvider.overrideWith(
            (ref) async => TransitDataset(stations: [], lines: [], routes: []),
          ),
          gtfsMetroStationsProvider.overrideWith(
            (ref) async => throw StateError('asset load failed'),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MapScreen(gtfsMetroOnly: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('الخريطة تحتاج إلى اتصال بالإنترنت.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the internet message when map tiles cannot load', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectivityProvider.overrideWith((ref) => Stream.value(true)),
          homeNearestStationsProvider.overrideWith((ref) async => []),
          localTransitDatasetProvider.overrideWith(
            (ref) async => TransitDataset(stations: [], lines: [], routes: []),
          ),
          gtfsMetroStationsProvider.overrideWith(
            (ref) async => const [
              GtfsMetroStation(
                id: 'M1-Shohadaa',
                nameAr: 'الشهداء',
                nameEn: 'Al-Shohadaa',
                line: 'M1',
                latitude: 30.061,
                longitude: 31.246,
              ),
            ],
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MapScreen(gtfsMetroOnly: true),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final map = tester.widget<AppMap>(find.byType(AppMap));
    map.onFallbackChanged!(true);
    await tester.pump();

    expect(find.text('الخريطة تحتاج إلى اتصال بالإنترنت.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
