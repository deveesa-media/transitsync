import 'dart:convert';
import 'dart:io';

import 'package:app/core/models/transit_data.dart';
import 'package:app/core/providers/connectivity_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TransitDataset dataset;

  setUpAll(() {
    final json = jsonDecode(
      File('assets/data/transit_data.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    dataset = TransitDataset.fromJson(json);
  });

  testWidgets(
    'tile failures keep local map layers and report missing geometry',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            transitDatasetProvider.overrideWith((ref) async => dataset),
            connectivityProvider.overrideWith((ref) => Stream.value(true)),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: const MapScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final tileLayer = tester.widget<TileLayer>(find.byType(TileLayer));
      final errorCallback = tileLayer.errorTileCallback!;
      for (var index = 0; index < 3; index++) {
        errorCallback(_FakeTileImage(), Exception('tile failure'), null);
      }
      await tester.pump();

      expect(find.byType(TileLayer), findsNothing);
      expect(find.byType(PolylineLayer), findsOneWidget);
      expect(find.byType(MarkerLayer), findsOneWidget);
      expect(
        find.textContaining('No line routes are available for this city.'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Map tiles could not load; stations and lines are still visible.',
        ),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(find.byType(TileLayer), findsOneWidget);
    },
  );
}

class _FakeTileImage implements TileImage {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
