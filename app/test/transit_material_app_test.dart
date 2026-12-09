import 'package:app/core/app/transit_material_app.dart';
import 'package:app/core/providers/connectivity_provider.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/widgets/offline_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows the offline banner on plan-trip but not map screens', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final router = GoRouter(
      initialLocation: '/map',
      routes: [
        for (final path in ['/map', '/search', '/other'])
          GoRoute(
            path: path,
            builder: (context, state) => Scaffold(body: Text(path)),
          ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          connectivityProvider.overrideWith((ref) => Stream.value(false)),
        ],
        child: TransitMaterialApp(
          router: router,
          settingsOverride: const TransitAppSettingsOverride(
            locale: Locale('ar'),
            themeMode: ThemeMode.light,
          ),
          showSplashOverlay: false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(OfflineBanner), findsNothing);

    router.go('/search');
    await tester.pumpAndSettle();
    expect(find.byType(OfflineBanner), findsOneWidget);

    router.go('/other');
    await tester.pumpAndSettle();
    expect(find.byType(OfflineBanner), findsOneWidget);

    router.dispose();
  });
}
