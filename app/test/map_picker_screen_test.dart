import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/theme/app_button.dart';
import 'package:app/core/widgets/app_map.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/map_picker_screen.dart';
import 'package:app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('map picker hides a station name unavailable in the locale', (
    tester,
  ) async {
    const station = Station(
      id: 'cairo',
      name: LocalizedText({'ar': 'القاهرة'}),
      governorateId: 'cairo',
      latitude: 30,
      longitude: 31,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localNearbyStationsProvider.overrideWith((ref) async => [station]),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const MapPickerScreen(),
        ),
      ),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'Cairo');
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();

    expect(find.text('القاهرة'), findsNothing);
    expect(find.text('Place not found.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('map picker has a shared map and spaced search controls', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('ar'),
          home: const MapPickerScreen(),
        ),
      ),
    );
    await tester.pump();

    final searchRow = tester.widget<Row>(
      find
          .ancestor(of: find.byIcon(Icons.search), matching: find.byType(Row))
          .first,
    );
    expect(searchRow.children, hasLength(3));
    expect(searchRow.children.first, isA<Expanded>());
    expect((searchRow.children[1] as SizedBox).width, 12);
    final searchButton = searchRow.children.last as AppButton;
    expect(searchButton.width, 48);
    expect(searchButton.height, 48);
    expect(find.byType(AppMap), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
