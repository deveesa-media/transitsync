import 'dart:convert';
import 'dart:io';

import 'package:app/admin/auth_provider.dart';
import 'package:app/admin/admin_settings_provider.dart';
import 'package:app/admin/admin_strings.dart';
import 'package:app/admin/firestore_admin_provider.dart';
import 'package:app/admin/firestore_admin_service.dart';
import 'package:app/admin/router.dart';
import 'package:app/admin/screens/admin_settings_screen.dart';
import 'package:app/admin/screens/admin_shell.dart';
import 'package:app/admin/screens/overview_screen.dart';
import 'package:app/admin/screens/stations_screen.dart';
import 'package:app/core/app/transit_material_app.dart';
import 'package:app/core/localization/app_languages.dart';
import 'package:app/core/providers/admin_live_provider.dart';
import 'package:app/core/providers/admin_ratings_provider.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/admin/admin_transit_catalog.dart';
import 'package:app/core/widgets/language_picker_options.dart';
import 'package:app/core/widgets/settings_panel.dart';
import 'package:app/core/widgets/theme_picker_options.dart';
import 'package:app/data/real_stations.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/theme/app_theme.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'all five ARB resources have matching keys and placeholder metadata',
    () {
      final template = jsonDecode(
        File('lib/l10n/app_en.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      const localeCodes = ['ar', 'en', 'fr', 'de', 'it'];

      for (final localeCode in localeCodes) {
        final resource = jsonDecode(
          File('lib/l10n/app_$localeCode.arb').readAsStringSync(),
        ) as Map<String, dynamic>;

        expect(
          resource.keys.toSet(),
          template.keys.toSet(),
          reason: localeCode,
        );
        expect(resource['@@locale'], localeCode, reason: localeCode);
        for (final key in template.keys.where(
          (key) => key.startsWith('@') && key != '@@locale',
        )) {
          expect(resource[key], template[key], reason: '$localeCode: $key');
        }
      }
    },
  );

  testWidgets('admin Arabic strings and station names are fully localized', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ar'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: _AdminStringsProbe(),
      ),
    );
    final strings = AdminStrings.of(
      tester.element(find.byType(_AdminStringsProbe)),
    );

    expect(strings.overview, 'نظرة عامة');
    expect(strings.stations, 'المحطات');
    expect(strings.users, 'المستخدمون');
    expect(strings.cairoMetroStations, 'محطات مترو القاهرة');
    expect(strings.addRealStation, 'إضافة محطة حقيقية');
    expect(strings.realStationCount(84), '84 محطة حقيقية');
    expect(strings.cairoMetroThreeLines, 'مترو القاهرة - 3 خطوط');
    expect(strings.lineName('m1'), 'الخط الأول');
    expect(strings.lineName('m2'), 'الخط الثاني');
    expect(strings.lineName('m3'), 'الخط الثالث');
    expect(strings.stationCount(35), '35 محطة');
    expect(strings.noUsers, 'لم تُربط حسابات المستخدمين بالخادم بعد.');
    expect(
      realCairoMetroStations.every(
        (station) => arabicStationNames.containsKey(station.name),
      ),
      isTrue,
    );
    expect(strings.stationName(realCairoMetroStations.first), 'حلوان');
  });

  testWidgets('admin labels are localized in all supported languages', (
    tester,
  ) async {
    const expectedUsers = <String, String>{
      'ar': 'المستخدمون',
      'en': 'Users',
      'fr': 'Utilisateurs',
      'de': 'Benutzer',
      'it': 'Utenti',
    };
    for (final entry in expectedUsers.entries) {
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(entry.key),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const _AdminStringsProbe(),
        ),
      );
      await tester.pumpAndSettle();
      final strings = AdminStrings.of(
        tester.element(find.byType(_AdminStringsProbe)),
      );
      expect(strings.users, entry.value);
      expect(strings.title, isNotEmpty);
      expect(
        strings.stationName(realCairoMetroStations.first),
        entry.key == 'ar' ? 'حلوان' : 'Helwan',
      );
    }
  });

  testWidgets('admin shell uses passenger theme colors and Arabic RTL', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.lightTheme,
          home: const AdminShell(
            location: '/overview',
            child: SizedBox.shrink(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Directionality &&
            widget.textDirection == TextDirection.rtl,
      ),
      findsWidgets,
    );
    expect(
      find.byKey(const ValueKey<String>('logo-mark-circle')),
      findsNothing,
    );
    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(find.byKey(const ValueKey<String>('admin_sidebar')), findsOneWidget);
    expect(find.byTooltip('توسيع الشريط الجانبي'), findsNothing);
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
    expect(find.byIcon(Icons.logout_outlined), findsNothing);
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      AppTheme.lightTheme.colorScheme.surfaceContainerLowest,
    );
    expect(
      AppTheme.lightTheme.scaffoldBackgroundColor,
      AppColors.scaffoldLight,
    );
    expect(AppTheme.darkTheme.scaffoldBackgroundColor, AppColors.scaffoldDark);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          home: const AdminShell(
            location: '/overview',
            child: SizedBox.shrink(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      AppTheme.darkTheme.colorScheme.surfaceContainerLowest,
    );
  });

  testWidgets('admin sidebar labels are translated in all app languages', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const labels = <String, List<String>>{
      'ar': [
        'نظرة عامة',
        'المحطات',
        'الأسعار',
        'الإحداثيات الناقصة',
        'القطارات',
        'الإعدادات',
      ],
      'en': [
        'Overview',
        'Stations',
        'Fares',
        'Missing Coordinates',
        'Trains',
        'Settings',
      ],
      'fr': [
        'Vue d’ensemble',
        'Stations',
        'Tarifs',
        'Coordonnées manquantes',
        'Trains',
        'Réglages',
      ],
      'de': [
        'Übersicht',
        'Stationen',
        'Fahrpreise',
        'Fehlende Koordinaten',
        'Züge',
        'Einstellungen',
      ],
      'it': [
        'Panoramica',
        'Stazioni',
        'Tariffe',
        'Coordinate mancanti',
        'Treni',
        'Impostazioni',
      ],
    };

    for (final entry in labels.entries) {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: Locale(entry.key),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const AdminShell(
              location: '/overview',
              child: SizedBox.shrink(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final label in entry.value) {
        expect(find.text(label), findsOneWidget, reason: entry.key);
      }
      expect(find.byType(CircleAvatar), findsNothing, reason: entry.key);
      expect(
        find.textContaining('Bulk Import'),
        findsNothing,
        reason: entry.key,
      );
      expect(find.textContaining('Excel'), findsNothing, reason: entry.key);
    }
  });

  testWidgets('legacy bulk import URL redirects to the admin overview', (
    tester,
  ) async {
    const catalog = AdminTransitCatalog(
      metrics: AdminTransitMetrics(
        stationCount: 0,
        trainPairCount: 0,
        verifiedFareCount: 0,
        verifiedCoordinateCount: 0,
        coordinateTarget: 0,
        todoManualCount: 0,
      ),
      stations: [],
      missingCoordinates: [],
    );
    final container = ProviderContainer(
      overrides: [
        adminAuthProvider.overrideWith(_SignedInAdminAuthNotifier.new),
        adminTransitCatalogProvider.overrideWith((ref) async => catalog),
        adminLiveEventsProvider.overrideWith((ref) => Stream.value([])),
        adminAiReportsProvider.overrideWith((ref) async => []),
        adminRatingsProvider.overrideWith((ref) async => []),
        firestoreAdminTripCountProvider.overrideWith((ref) async => 0),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(adminRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: const Locale('ar'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    router.go('/bulk-import');
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/overview');
    expect(find.text('استيراد جماعي'), findsNothing);
    expect(find.byType(CircleAvatar), findsNothing);
    expect(find.text('deveesa.media@gmail.com'), findsOneWidget);
    expect(
      find.byTooltip(
        AdminStrings.of(
          tester.element(
            find.byKey(const ValueKey<String>('admin_web_header')),
          ),
        ).signOut,
      ),
      findsOneWidget,
    );
  });

  testWidgets('Arabic station table uses the web data-table styling', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          firestoreAdminStationsProvider.overrideWith(
            (ref) => Stream.value(_adminStations()),
          ),
          firestoreAdminLinesProvider.overrideWith((ref) => Stream.value([])),
        ],
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: StationsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('المحطات'), findsWidgets);
    expect(find.text('حلوان'), findsOneWidget);
    expect(find.text('Helwan'), findsNothing);
    expect(find.byType(DataTable2), findsOneWidget);
    final firstStationId = 'station-0';
    final editIcon = find.descendant(
      of: find.byKey(ValueKey<String>('admin_station_edit_$firstStationId')),
      matching: find.byType(Icon),
    );
    final deleteIcon = find.descendant(
      of: find.byKey(ValueKey<String>('admin_station_delete_$firstStationId')),
      matching: find.byType(Icon),
    );
    expect(editIcon, findsOneWidget);
    expect(deleteIcon, findsOneWidget);
  });

  testWidgets('station table paginates at 20 rows', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          firestoreAdminStationsProvider.overrideWith(
            (ref) => Stream.value(_adminStations(21)),
          ),
          firestoreAdminLinesProvider.overrideWith((ref) => Stream.value([])),
        ],
        child: const MaterialApp(
          locale: Locale('ar'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(body: StationsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<DataTable2>(find.byType(DataTable2)).rows,
      hasLength(20),
    );
    expect(
      find.byKey(const ValueKey<String>('admin_station_station-20')),
      findsNothing,
    );
    final nextPage = find.byKey(
      const ValueKey<String>('admin_station_next_page'),
    );
    await tester.ensureVisible(nextPage);
    await tester.tap(nextPage);
    await tester.pumpAndSettle();

    final lastPage = tester.widget<DataTable2>(find.byType(DataTable2));
    expect(lastPage.rows, hasLength(1));
    expect(
      lastPage.rows.single.key,
      const ValueKey<String>('admin_station_row_station-20'),
    );
  });

  testWidgets('Arabic Admin overview text remains visible in both themes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    const catalog = AdminTransitCatalog(
      metrics: AdminTransitMetrics(
        stationCount: 973,
        trainPairCount: 625,
        verifiedFareCount: 6,
        verifiedCoordinateCount: 58,
        coordinateTarget: 221,
        todoManualCount: 125,
      ),
      stations: [],
      missingCoordinates: [],
    );

    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            adminTransitCatalogProvider.overrideWith((ref) async => catalog),
            firestoreAdminStationsProvider.overrideWith(
              (ref) => Stream.value(_adminStations(84)),
            ),
            adminLiveEventsProvider.overrideWith((ref) => Stream.value([])),
            adminAiReportsProvider.overrideWith((ref) async => []),
            adminRatingsProvider.overrideWith((ref) async => []),
          ],
          child: MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: theme,
            home: const AdminShell(
              location: '/overview',
              child: OverviewScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('973'), findsOneWidget);
      expect(find.text('58 / 221'), findsOneWidget);
      expect(find.text('125'), findsOneWidget);
      expect(find.text('المستخدمون'), findsNothing);
      expect(find.text('—'), findsNothing);
      expect(find.text('بلاغات الرحلات والتأخير'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('973')).style?.color,
        const Color(0xFFF59E0B),
      );
    }
  });

  testWidgets(
    'admin language picker matches Passenger locales and language list',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: SingleChildScrollView(child: SettingsPanel()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final passengerPicker = find.byType(LanguagePickerOptions);
      final passengerTiles = find.descendant(
        of: passengerPicker,
        matching: find.byType(Material),
      );
      expect(passengerTiles, findsNWidgets(6));
      expect(appLanguages.map((language) => language.code), [
        'ar',
        'en',
        'fr',
        'de',
        'it',
      ]);
      expect(appLanguages.map((language) => language.name), [
        'العربية',
        'English',
        'Français',
        'Deutsch',
        'Italiano',
      ]);
      expect(appSupportedLocales.map((locale) => locale.languageCode), [
        'ar',
        'en',
        'fr',
        'de',
        'it',
      ]);
      expect(appLanguages.length, 5);
      expect(appSupportedLocales.length, 5);
      expect(
        find.descendant(of: passengerPicker, matching: find.byType(GridView)),
        findsNothing,
      );
      final passengerLanguageNames = tester
          .widgetList<Text>(
            find.descendant(of: passengerPicker, matching: find.byType(Text)),
          )
          .map((text) => text.data)
          .toList();
      expect(passengerLanguageNames, [
        'Phone language',
        'Arabic',
        'English',
        'French',
        'German',
        'Italian',
      ]);
      for (final language in appLanguages) {
        expect(
          tester
              .getSize(find.byKey(ValueKey('language_picker_${language.code}')))
              .height,
          56,
        );
        expect(
          find.descendant(
            of: passengerPicker,
            matching: find.text(switch (language.code) {
              'ar' => 'Arabic',
              'en' => 'English',
              'fr' => 'French',
              'de' => 'German',
              _ => 'Italian',
            }),
          ),
          findsOneWidget,
        );
      }

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.lightTheme,
            home: const AdminShell(
              location: '/settings',
              child: AdminSettingsScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final languagePicker = find.byKey(
        const ValueKey<String>('admin_language_picker'),
      );
      final languageTiles = find.descendant(
        of: languagePicker,
        matching: find.byType(Material),
      );
      expect(languageTiles, findsNWidgets(6));
      expect(find.byTooltip('Sign out'), findsNothing);
      expect(find.textContaining('Walking'), findsNothing);
      for (final language in appLanguages) {
        expect(
          find.descendant(
            of: languagePicker,
            matching: find.text(switch (language.code) {
              'ar' => 'Arabic',
              'en' => 'English',
              'fr' => 'French',
              'de' => 'German',
              _ => 'Italian',
            }),
          ),
          findsOneWidget,
        );
      }
      final languageTexts = tester.widgetList<Text>(
        find.descendant(of: languagePicker, matching: find.byType(Text)),
      );
      expect(
        languageTexts.every(
          (text) => !(text.data ?? '').runes.any(
            (rune) => rune >= 0x1F1E6 && rune <= 0x1F1FF,
          ),
        ),
        isTrue,
      );
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('ar'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: LanguagePickerOptions(
              systemLabel: 'لغة الجهاز',
              selectedLanguageCode: 'ar',
              onChanged: _ignoreLocaleChange,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('العربية'), findsOneWidget);
      expect(find.text('الإنجليزية'), findsOneWidget);
      expect(find.text('الفرنسية'), findsOneWidget);
      expect(find.text('الألمانية'), findsOneWidget);
      expect(find.text('الإيطالية'), findsOneWidget);
      expect(find.text('English'), findsNothing);

      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('it'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: LanguagePickerOptions(
              systemLabel: 'Lingua del dispositivo',
              selectedLanguageCode: 'it',
              onChanged: _ignoreLocaleChange,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Italiano'), findsOneWidget);
      expect(find.text('Francese'), findsOneWidget);
      expect(find.text('Tedesco'), findsOneWidget);
    },
  );

  test('admin and passenger language selections share app_language', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);

    for (final code in ['ar', 'en', 'fr', 'de', 'it']) {
      await container
          .read(adminSettingsProvider.notifier)
          .setLocale(Locale(code));

      expect(container.read(adminSettingsProvider).locale, Locale(code));
      expect(preferences.getString('app_language'), code);
    }
    expect(container.read(settingsProvider).locale, const Locale('it'));
    expect(preferences.getString('settings.locale'), isNull);
  });

  test(
    'passenger locale updates before its preference write completes',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(container.dispose);

      final persistence = container
          .read(settingsProvider.notifier)
          .setLocale(const Locale('it'));

      expect(container.read(settingsProvider).locale, const Locale('it'));
      await persistence;
    },
  );

  test('unsupported passenger locales fall back to Arabic', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);

    await container
        .read(settingsProvider.notifier)
        .setLocale(const Locale('es'));

    expect(container.read(settingsProvider).locale, const Locale('ar'));
    expect(preferences.getString('app_language'), 'ar');
  });

  testWidgets('theme picker labels and rows are localized and compact', (
    tester,
  ) async {
    const expectedLabels = <String, (String, String)>{
      'ar': ('وضع نهاري', 'وضع ليلي'),
      'en': ('Day mode', 'Night mode'),
    };

    for (final entry in expectedLabels.entries) {
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(entry.key),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(
            body: ThemePickerOptions(
              selectedThemeMode: ThemeMode.dark,
              onChanged: _ignoreThemeChange,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(entry.value.$1), findsOneWidget);
      expect(find.text(entry.value.$2), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const ValueKey('theme_picker_dark'))).height,
        56,
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('theme_picker_light'))).height,
        56,
      );
    }
  });

  testWidgets(
    'passenger locale changes update the current screen immediately',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(container.dispose);
      await container
          .read(settingsProvider.notifier)
          .setLocale(const Locale('en'));

      final router = GoRouter(
        initialLocation: '/map',
        routes: [
          GoRoute(
            path: '/map',
            builder: (context, state) => Scaffold(
              body: Column(
                children: [
                  Text(AppLocalizations.of(context).nearestStationsTitle),
                  Text(AppLocalizations.of(context).aiChatTitle),
                ],
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TransitMaterialApp(router: router, showSplashOverlay: false),
        ),
      );
      await tester.pumpAndSettle();
      const localizedTitles = <String, (String, String)>{
        'ar': ('محطات قريبة مني', 'مساعد الرحلات'),
        'en': ('Stations near me', 'Trip assistant'),
      };
      for (final entry in localizedTitles.entries) {
        await container
            .read(settingsProvider.notifier)
            .setLocale(Locale(entry.key));
        await tester.pumpAndSettle();

        expect(find.text(entry.value.$1), findsOneWidget);
        expect(find.text(entry.value.$2), findsOneWidget);
        expect(
          Directionality.of(tester.element(find.text(entry.value.$1))),
          entry.key == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        );
      }
      expect(find.text('Stations near me'), findsOneWidget);
    },
  );
}

void _ignoreThemeChange(ThemeMode _) {}
void _ignoreLocaleChange(Locale? _) {}

List<AdminStationRecord> _adminStations([int count = 1]) => [
  for (var index = 0; index < count; index++)
    AdminStationRecord(
      id: 'station-$index',
      name: index == 0 ? 'حلوان' : 'Station $index',
      englishName: index == 0 ? 'Helwan' : null,
      lineId: 'line-1',
      lat: null,
      lng: null,
      order: index,
      isActive: true,
      city: 'القاهرة',
      transportType: 'metro',
    ),
];

class _AdminStringsProbe extends StatelessWidget {
  const _AdminStringsProbe();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _SignedInAdminAuthNotifier extends AdminAuthNotifier {
  @override
  bool build() => true;

  @override
  String? get apiToken => 'test-token';

  @override
  String get currentAdminLabel => 'deveesa.media@gmail.com';

  @override
  Future<void> signOut() async {
    state = false;
  }
}
