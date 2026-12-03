import 'package:app/core/providers/settings_provider.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/onboarding_screen.dart';
import 'package:app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  ThemeData screenshotTheme(bool isDark) =>
      isDark ? AppTheme.darkTheme : AppTheme.lightTheme;

  testWidgets('onboarding language card switches language without ghost text', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            theme: AppTheme.lightTheme,
            locale: ref.watch(settingsProvider).locale ?? const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const OnboardingScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Choose your language'), findsOneWidget);
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    expect(find.text('اختر لغتك'), findsOneWidget);
    expect(find.text('Choose your language'), findsNothing);
    expect(find.text('Skip'), findsNothing);
    expect(find.text('Next'), findsNothing);
    expect(find.text('تخطي'), findsOneWidget);
    expect(find.text('التالي'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('اختر لغتك'))),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('onboarding appearance page stays legible in both themes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    for (final isDark in [false, true]) {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
          child: MaterialApp(
            theme: screenshotTheme(isDark),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: OnboardingScreen(key: ValueKey(isDark)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(OnboardingScreen)),
      );
      await tester.tap(find.text(l10n.onboardingNext));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.onboardingNext));
      await tester.pumpAndSettle();

      final title = tester.widget<Text>(find.text(l10n.onboardingThemeTitle));
      // Updated: old expectation violated WCAG AA / dark palette
      expect(
        title.style?.color,
        isDark ? AppColors.textOnScaffoldDark : AppColors.tealColor,
      );
      expect(find.text(l10n.appName), findsOneWidget);
      expect(
        tester.widget<Text>(find.text(l10n.appName)).style?.color,
        isDark ? AppColors.textOnScaffoldDark : AppColors.textOnCard,
      );
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          isDark
              ? 'goldens/onboarding_theme_dark.png'
              : 'goldens/onboarding_theme_light.png',
        ),
      );
    }
  });
}
