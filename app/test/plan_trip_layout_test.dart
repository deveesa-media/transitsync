import 'package:app/core/models/governorate.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('trip form fits a six-inch width and keeps all actions visible', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          stationsProvider.overrideWith((ref) async => <Station>[]),
          governoratesProvider.overrideWith((ref) async => <Governorate>[]),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SearchScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(SearchScreen)));
    expect(find.text(l10n.leaveAt), findsOneWidget);
    expect(find.text('الكل'), findsOneWidget);
    expect(find.text('مترو'), findsOneWidget);
    expect(find.text('قطار'), findsOneWidget);
    expect(find.text('مونوريل'), findsOneWidget);
    expect(find.text('قطار كهربائي'), findsOneWidget);
    expect(find.text('ترددي'), findsOneWidget);
    expect(find.text('ترام'), findsOneWidget);
    expect(find.text(l10n.searchTrips), findsOneWidget);
    expect(find.text(l10n.safeTripMode), findsOneWidget);
    expect(find.text(l10n.fakeCallEmergencyButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
